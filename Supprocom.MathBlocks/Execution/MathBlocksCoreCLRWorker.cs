using System.Diagnostics;
using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks;

/// <summary>Executes MathBlocks programs on CoreCLR.</summary>
public sealed class MathBlocksCoreCLRWorker
{
    private static readonly Lazy<MathBlocksCoreCLRWorker> shared = new(
        () => new MathBlocksCoreCLRWorker(),
        LazyThreadSafetyMode.ExecutionAndPublication);
    private const int SequentialConcurrency = 1;

    // UGG override: UGG7001
    // Why: the rows of a chunk of a program that calls a function for each row: enough work to be worth a task.
    private const int EachRowChunkRows = 1024;

    // UGG override: UGG7001
    // Why: the fewest rows of a chunk of a program with a function that iterates: below it, a task costs more than its rows.
    private const int IteratingChunkRows = 64;

    private readonly ParallelOptions parallelOptions;
    private readonly MathBlockDomainOptions domainOptions;

    /// <summary>Creates a CoreCLR executor with an optional concurrency limit.</summary>
    public MathBlocksCoreCLRWorker(int maximumConcurrency = -1)
        : this(MathBlockDomainOptions.Default, maximumConcurrency)
    {
    }

    private MathBlocksCoreCLRWorker(MathBlockDomainOptions domainOptions, int maximumConcurrency)
    {
        if (maximumConcurrency == 0 || maximumConcurrency < -1)
            throw new ArgumentOutOfRangeException(nameof(maximumConcurrency));

        this.domainOptions = domainOptions;
        MaximumConcurrency = maximumConcurrency;
        parallelOptions = new ParallelOptions { MaxDegreeOfParallelism = maximumConcurrency };
    }

    /// <summary>Creates a CoreCLR executor that applies the given domain limits and an optional concurrency limit.</summary>
    /// <exception cref="ArgumentOutOfRangeException">A domain option is outside the range its limit allows.</exception>
    public static MathBlocksCoreCLRWorker Create(MathBlockDomainOptions domainOptions, int maximumConcurrency = -1)
    {
        ArgumentNullException.ThrowIfNull(domainOptions);
        domainOptions.Validate();
        return new MathBlocksCoreCLRWorker(domainOptions, maximumConcurrency);
    }

    /// <summary>Gets the shared value.</summary>
    public static MathBlocksCoreCLRWorker Shared => shared.Value;
    /// <summary>Gets the domain limits applied to the program's operations.</summary>
    public MathBlockDomainOptions DomainOptions => domainOptions;
    /// <summary>Gets the maximum concurrency value.</summary>
    public int MaximumConcurrency { get; }

    /// <summary>Executes a program over named inputs on CoreCLR.</summary>
    public IReadOnlyDictionary<string, MathBlockValue> Execute(
        MathBlockProgram program,
        IReadOnlyDictionary<string, MathBlockValue> inputs) => ExecuteWithDiagnostics(program, inputs).Outputs;

    /// <summary>Executes a program over named inputs on CoreCLR and reports the evaluations that ended without converging.</summary>
    public MathBlockExecutionResult ExecuteWithDiagnostics(
        MathBlockProgram program,
        IReadOnlyDictionary<string, MathBlockValue> inputs)
    {
        ArgumentNullException.ThrowIfNull(program);
        ArgumentNullException.ThrowIfNull(inputs);

        // Before anything runs: an operation that does not support the precision, or a value of another precision, fails here.
        MathBlockPrecisionSupport.Require(program, domainOptions.Precision);
        MathBlockPrecisionSupport.RequireValues(inputs.Values, domainOptions.Precision);
        var values = program.CreateValueBuffer(inputs);
        var nonConverged = new long[program.Nodes.Length];
        foreach (var depth in program.Depths)
        {
            var level = depth.Operations;
            if (level.Length <= MathBlockSampleSizes.Single || MaximumConcurrency == SequentialConcurrency)
            {
                foreach (var nodeIndex in level)
                    ExecuteNode(program.Nodes[nodeIndex], values, nodeIndex, nonConverged);
            }
            else
            {
                Parallel.For(
                    0,
                    level.Length,
                    parallelOptions,
                    levelIndex =>
                    {
                        var nodeIndex = level[levelIndex];
                        ExecuteNode(program.Nodes[nodeIndex], values, nodeIndex, nonConverged);
                    });
            }

            if (depth.RowOperations.Length > 0)
                ExecuteRows(program, depth.RowOperations, values, nonConverged);
        }

        var counts = new Dictionary<string, long>(StringComparer.Ordinal);
        for (var nodeIndex = 0; nodeIndex < nonConverged.Length; nodeIndex++)
        {
            if (nonConverged[nodeIndex] != 0)
            {
                var identity = program.Nodes[nodeIndex].AppliedOperation.Identity;
                counts[identity] = counts.GetValueOrDefault(identity) + nonConverged[nodeIndex];
            }
        }

        return new MathBlockExecutionResult(program.CreateOutputs(values), counts, domainOptions.Precision, null);
    }

    private void ExecuteNode(
        MathBlockProgram.Node node,
        MathBlockValue[] values,
        int nodeIndex,
        long[] nonConverged)
    {
        var arguments = new MathBlockValue[node.Inputs.Length];
        for (var inputIndex = 0; inputIndex < arguments.Length; inputIndex++)
            arguments[inputIndex] = values[node.Inputs[inputIndex]];
        var context = new MathBlockDomainContext(domainOptions);
        values[nodeIndex] = node.AppliedOperation.Evaluate(arguments, context);
        nonConverged[nodeIndex] = context.NonConverged;
    }

    // Runs the row operations of one depth. Before the rows, each node in order gets the type rule, its first invalid
    // argument and its row count; after them, its state. A node that is invalid before the rows does not run.
    private void ExecuteRows(
        MathBlockProgram program,
        int[] rowNodes,
        MathBlockValue[] values,
        long[] nonConverged)
    {
        var rowStates = new RowNode[rowNodes.Length];
        var nodesByRows = new Dictionary<int, List<RowNode>>();
        for (var position = 0; position < rowNodes.Length; position++)
        {
            var nodeIndex = rowNodes[position];
            var node = program.Nodes[nodeIndex];
            var argumentTypes = MathBlockCollectionPrimitives.Map(node.Inputs, input => values[input].Type);
            var type = node.AppliedOperation.ResolveEvaluationType(argumentTypes);
            var state = rowStates[position] = new RowNode(nodeIndex, type);
            if (FirstInvalidReason(node, values) is { } reason)
            {
                values[nodeIndex] = MathBlockValue.Invalid(type, reason);
                continue;
            }

            var rows = -1;
            var equal = true;
            foreach (var argument in argumentTypes)
            {
                if (argument.Kind == MathBlockValueKind.Scalar)
                    continue;
                equal &= rows < 0 || rows == argument.Rows;
                rows = argument.Rows;
            }

            // UGG override: UGG4003
            // Why: a node of a row program has an entry in the table of row operations.
            var operation = program.RowOperation(nodeIndex)!;
            if (!equal)
            {
                values[nodeIndex] = MathBlockValue.Invalid(type, operation.UnequalRows);
                continue;
            }

            values[nodeIndex] = MathBlockValue.Pending(operation.Result == MathBlockFusedKind.Flag
                ? MathBlockType.BooleanVector(rows)
                : MathBlockType.Vector(type.Unit, rows));
            if (!nodesByRows.TryGetValue(rows, out var group))
                nodesByRows.Add(rows, group = []);
            group.Add(state);
        }

        foreach (var (rows, group) in nodesByRows)
            RunRowProgram(program, group, rows, values);

        foreach (var state in rowStates)
        {
            var nodeIndex = state.Index;
            if (FirstInvalidReason(program.Nodes[nodeIndex], values) is { } reason)
                values[nodeIndex] = MathBlockValue.Invalid(state.Type, reason);
            else if (!values[nodeIndex].IsValid)
                continue;
            else if (state.Failed)
                values[nodeIndex] = MathBlockValue.Invalid(state.Type, "The vector result contains a nonfinite value.");
            else
            {
                nonConverged[nodeIndex] = state.Context?.NonConverged ?? 0;
                // A result that only its own row program reads lives in a register and keeps its pending value.
                if (state.Result?.NumberArray is { } numbers)
                    values[nodeIndex] = MathBlockValue.ComputedVector(numbers, state.Type.Unit);
                else if (state.Result?.FlagArray is { } flags)
                    values[nodeIndex] = MathBlockValue.BooleanVector(flags, true);
            }
        }
    }

    // The row operations of one depth that have the same number of rows, as one row program.
    private void RunRowProgram(
        MathBlockProgram program,
        List<RowNode> group,
        int rows,
        MathBlockValue[] values)
    {
        var rowProgram = new MathBlockRowProgram();
        // What the steps read and write, by node: the results of earlier steps and the sources.
        var rowValues = new Dictionary<int, MathBlockRowValue>();
        var heaviest = MathBlockRowWork.Block;
        foreach (var state in group)
        {
            var nodeIndex = state.Index;
            var node = program.Nodes[nodeIndex];
            var arguments = MathBlockCollectionPrimitives.Map(node.Inputs, input =>
            {
                if (!rowValues.TryGetValue(input, out var value))
                    rowValues.Add(input, value = Source(values[input]));
                return value;
            });
            // UGG override: UGG4003
            // Why: a node of a row program has an entry in the table of row operations.
            var operation = program.RowOperation(nodeIndex)!;
            if (operation.Work > heaviest)
                heaviest = operation.Work;
            MathBlockElementwiseForm? lift = null;
            var context = MathBlockDomainContext.Default;
            if (operation.IsElementwise)
            {
                if (!ElementwiseMathBlocks.TryGetLift(node.AppliedOperation, out lift))
                    throw new UnreachableException($"Operation '{operation.Identity}' has no elementwise lift.");
                context = new MathBlockDomainContext(domainOptions);
                state.Context = context;
            }

            var result = new MathBlockRowValue();
            if (program.IsKeptWhole(nodeIndex))
            {
                if (operation.Result == MathBlockFusedKind.Flag)
                    result.FlagArray = GC.AllocateUninitializedArray<bool>(rows);
                else
                    result.NumberArray = GC.AllocateUninitializedArray<float>(rows);
            }

            rowProgram.Add(operation, lift, arguments, result, null, context);
            rowValues.Add(nodeIndex, result);
            state.Result = result;
        }

        // The heaviest step sets the chunk: the row block, less where a function is called for each row, and one chunk for
        // each processor, of 64 rows at least, where a function iterates.
        var chunkRows = MathBlocksCudaOptions.Default.FusedRowBlock;
        if (heaviest == MathBlockRowWork.EachRow)
        {
            chunkRows = Math.Min(chunkRows, EachRowChunkRows);
        }
        else if (heaviest == MathBlockRowWork.Iterating)
        {
            var processors = MaximumConcurrency < 0 ? Environment.ProcessorCount : MaximumConcurrency;
            chunkRows = Math.Min(chunkRows, Math.Max(IteratingChunkRows, (int)(((long)rows + processors - 1) / processors)));
        }

        var failedSteps = rowProgram.Run(rows, chunkRows, MaximumConcurrency);
        for (var step = 0; step < failedSteps.Length; step++)
            group[step].Failed = failedSteps[step];
    }

    // One row operation of a depth: its type, and what its row program gave.
    private sealed class RowNode(int index, MathBlockType type)
    {
        internal int Index => index;
        internal MathBlockType Type => type;
        internal MathBlockDomainContext? Context { get; set; }
        internal MathBlockRowValue? Result { get; set; }
        internal bool Failed { get; set; }
    }

    private static MathBlockRowValue Source(MathBlockValue value) => value.Type.Kind switch
    {
        MathBlockValueKind.Vector => new(value.AsVector().Memory),
        MathBlockValueKind.BooleanVector => new(value.AsBooleanVector().Memory),
        _ => new(value.AsScalar())
    };

    // The reason of the first invalid argument, which the node takes over; null when all are valid.
    private static string? FirstInvalidReason(MathBlockProgram.Node node, MathBlockValue[] values)
    {
        foreach (var input in node.Inputs)
            if (!values[input].IsValid)
                return values[input].InvalidReason ?? "An input value is invalid.";
        return null;
    }
}
