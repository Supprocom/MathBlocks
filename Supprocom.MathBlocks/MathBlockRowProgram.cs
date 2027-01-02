using System.Buffers;
using System.Runtime.Intrinsics;

namespace Supprocom.MathBlocks;

// Row operations that follow each other, as steps over registers. The rows run block by block, every step on one block
// before the next block, and chunks of blocks run in parallel.
internal sealed class MathBlockRowProgram
{
    // The rows of one register: 1024 single-precision numbers (32 * 32 = 4 KB), so a chain stays in L1 cache.
    private static readonly int BlockRows = Vector256<byte>.Count * Vector256<byte>.Count;

    // The rows of a chunk of a program that calls a function for each row: enough work to be worth a task.
    private const int EachRowChunkRows = 1024;

    // The fewest rows of a chunk of a program with a function that iterates: below it, a task costs more than its rows.
    private const int IteratingChunkRows = 64;

    private readonly List<Step> steps = [];
    private MathBlockRowWork heaviest = MathBlockRowWork.Block;
    private int numberRegisters;
    private int flagRegisters;

    // Adds one operation node. An elementwise form takes the fill as its last argument, writes its values to result
    // and, when asked for, whether each row is computed to computed.
    internal void Add(
        MathBlockFusedOperation operation,
        MathBlockElementwiseForm? lift,
        MathBlockRowValue[] arguments,
        MathBlockRowValue result,
        MathBlockRowValue? computed,
        MathBlockDomainContext domain)
    {
        if (operation.Work > heaviest)
            heaviest = operation.Work;
        var flagResult = operation.Result == MathBlockFusedKind.Flag;
        if (lift is null)
        {
            var kernel = operation.Kernel
                ?? throw new InvalidOperationException($"Row operation '{operation.Identity}' has no kernel.");
            AddStep(new Step(kernel, arguments, flagResult ? null : result, flagResult ? result : null, false, 0f, domain));
        }
        else if (flagResult)
        {
            AddStep(new Step(lift.Kernel, arguments, null, result, true, 0f, domain));
        }
        else
        {
            AddStep(new Step(lift.Kernel, arguments[..^1], result, computed, true, arguments[^1].Number, domain));
        }
    }

    // Adds the step that joins two columns of row validity.
    internal void AddAnd(MathBlockRowValue first, MathBlockRowValue second, MathBlockRowValue result) =>
        AddStep(new Step(MathBlockRowKernels.For("boolean.and@1"), [first, second], null, result, false, 0f, MathBlockDomainContext.Default));

    private void AddStep(Step step)
    {
        if (step.Numbers is { } numbers)
            numbers.Step = steps.Count;
        if (step.Flags is { } flags)
        {
            flags.Step = steps.Count;
            flags.IsFlag = true;
        }

        steps.Add(step);
    }

    // Runs the steps over the rows with unlimited concurrency.
    internal bool[] Run(int rows, int largestChunk) => Run(rows, largestChunk, maximumConcurrency: null);

    // Runs the steps over the rows and returns, for each step, whether it failed: its kernel did not compute every row.
    // An elementwise form never fails, because it writes its fill. The heaviest step sets the chunk: the largest chunk,
    // less where a function is called for each row, and IteratingChunkRows (or one chunk per concurrency slot when bounded)
    // where a function iterates. A null or non-positive maximum concurrency stands for no limit.
    internal bool[] Run(int rows, int largestChunk, int? maximumConcurrency)
    {
        var chunkRows = largestChunk;
        if (heaviest == MathBlockRowWork.EachRow)
        {
            if (chunkRows > EachRowChunkRows)
            {
                MathBlockTrace.RecordLimit(33, chunkRows, EachRowChunkRows);
                chunkRows = EachRowChunkRows;
            }
        }
        else if (heaviest == MathBlockRowWork.Iterating)
        {
            var iteratingChunk = maximumConcurrency is { } concurrency && concurrency > 0
                ? (int)(((long)rows + concurrency - 1) / concurrency)
                : 0;
            if (iteratingChunk < IteratingChunkRows)
            {
                MathBlockTrace.RecordLimit(34, iteratingChunk, IteratingChunkRows);
                iteratingChunk = IteratingChunkRows;
            }

            chunkRows = Math.Min(chunkRows, iteratingChunk);
        }

        AssignRegisters();
        var failed = new bool[steps.Count];
        var chunks = (int)(((long)rows + chunkRows - 1) / chunkRows);
        if (chunks <= 1 || maximumConcurrency == 1)
        {
            MathBlockTrace.RecordBranch(35);
            RunChunk(0, rows, failed);
        }
        else
        {
            var options = new ParallelOptions();
            if (maximumConcurrency is { } degree && degree > 0)
                options.MaxDegreeOfParallelism = degree;
            Parallel.For(
                0,
                chunks,
                options,
                chunk => RunChunk((int)((long)chunk * chunkRows), (int)Math.Min(rows, ((long)chunk + 1) * chunkRows), failed));
        }

        return failed;
    }

    // A register is given back once its last reader has run; a result that nobody reads keeps it for its own step.
    private void AssignRegisters()
    {
        for (var index = 0; index < steps.Count; index++)
            foreach (var argument in steps[index].Arguments)
                argument.LastReader = index;

        var freeNumbers = new Stack<int>();
        var freeFlags = new Stack<int>();
        for (var index = 0; index < steps.Count; index++)
        {
            var step = steps[index];
            var numbers = step.Numbers is { NumberArray: null } ? step.Numbers : null;
            var flags = step.Flags is { FlagArray: null } ? step.Flags : null;
            if (numbers is not null)
                numbers.Register = freeNumbers.Count > 0 ? freeNumbers.Pop() : numberRegisters++;
            if (flags is not null)
                flags.Register = freeFlags.Count > 0 ? freeFlags.Pop() : flagRegisters++;

            foreach (var argument in step.Arguments)
            {
                if (argument.Register < 0 || argument.LastReader != index)
                    continue;
                (argument.IsFlag ? freeFlags : freeNumbers).Push(argument.Register);
                // A value that the step reads twice gives its register back once.
                argument.LastReader = -1;
            }

            if (numbers is { LastReader: < 0 })
                freeNumbers.Push(numbers.Register);
            if (flags is { LastReader: < 0 })
                freeFlags.Push(flags.Register);
        }
    }

    private void RunChunk(int start, int end, bool[] failed)
    {
        var remaining = end - start;
        var registerRows = remaining;
        if (registerRows > BlockRows)
        {
            MathBlockTrace.RecordLimit(32, remaining, BlockRows);
            registerRows = BlockRows;
        }

        var numbers = ArrayPool<float>.Shared.Rent(numberRegisters * registerRows);
        var flags = ArrayPool<bool>.Shared.Rent(flagRegisters * registerRows);
        try
        {
            var failedInBlock = new bool[steps.Count];
            while (start < end)
            {
                var length = Math.Min(registerRows, end - start);
                for (var index = 0; index < steps.Count; index++)
                {
                    var step = steps[index];
                    var arguments = step.Arguments;
                    var mayFail = false;
                    foreach (var argument in arguments)
                        mayFail |= argument.Step >= 0 && failedInBlock[argument.Step];
                    var block = new MathBlockRowBlock
                    {
                        First = Read(arguments[0], start, length, numbers, flags, registerRows),
                        Second = arguments.Length > MathBlockSampleSizes.Single ? Read(arguments[1], start, length, numbers, flags, registerRows) : default,
                        Third = arguments.Length > MathBlockSampleSizes.Pair
                            ? Read(arguments[MathBlockSampleSizes.Pair], start, length, numbers, flags, registerRows)
                            : default,
                        IsForm = step.IsForm,
                        Fill = step.Fill,
                        ArgumentsMayFail = mayFail,
                        Numbers = step.Numbers is not { } number ? default
                            : number.NumberArray is { } numberArray ? numberArray.AsSpan(start, length)
                            : numbers.AsSpan(number.Register * registerRows, length),
                        Flags = step.Flags is not { } flag ? default
                            : flag.FlagArray is { } flagArray ? flagArray.AsSpan(start, length)
                            : flags.AsSpan(flag.Register * registerRows, length),
                        Domain = step.Domain
                    };
                    var computed = step.IsForm && mayFail ? RunTestedRows(step.Kernel, in block) : step.Kernel(in block);
                    failedInBlock[index] = !computed && !step.IsForm;
                    if (failedInBlock[index])
                        failed[index] = true;
                }

                start += length;
            }
        }
        finally
        {
            ArrayPool<float>.Shared.Return(numbers);
            ArrayPool<bool>.Shared.Return(flags);
        }
    }

    // A form behind a failed step: a row with an argument that is not finite is not computed, without a call.
    private static bool RunTestedRows(MathBlockRowKernel kernel, in MathBlockRowBlock block)
    {
        var computed = true;
        for (var row = 0; row < block.Rows; row++)
        {
            if (Math.IsFinite(block.First[row]) && Math.IsFinite(block.Second[row]) && Math.IsFinite(block.Third[row]))
            {
                var one = block with
                {
                    First = block.First.Slice(row, MathBlockSampleSizes.Single),
                    Second = block.Second.Slice(row, MathBlockSampleSizes.Single),
                    Third = block.Third.Slice(row, MathBlockSampleSizes.Single),
                    Numbers = block.Numbers.IsEmpty ? default : block.Numbers.Slice(row, MathBlockSampleSizes.Single),
                    Flags = block.Flags.IsEmpty ? default : block.Flags.Slice(row, MathBlockSampleSizes.Single)
                };
                computed &= kernel(in one);
            }
            else
            {
                computed &= MathBlockSimd.WriteRow(float.NaN, row, true, block.Fill, block.Numbers, block.Flags);
            }
        }

        return computed;
    }

    private static MathBlockRowArgument Read(MathBlockRowValue value, int start, int length, float[] numbers, bool[] flags, int registerRows)
    {
        if (value.IsFlag)
        {
            return value.Register >= 0
                ? new MathBlockRowArgument((ReadOnlySpan<bool>)flags.AsSpan(value.Register * registerRows, length))
                : new MathBlockRowArgument(value.FlagArray is { } flagArray
                    ? flagArray.AsSpan(start, length)
                    : value.FlagColumn.Span.Slice(start, length));
        }

        if (value.Register >= 0)
            return new MathBlockRowArgument((ReadOnlySpan<float>)numbers.AsSpan(value.Register * registerRows, length));
        if (value.NumberArray is { } numberArray)
            return new MathBlockRowArgument((ReadOnlySpan<float>)numberArray.AsSpan(start, length));
        return value.NumberColumn.IsEmpty
            ? new MathBlockRowArgument(value.Number)
            : new MathBlockRowArgument(value.NumberColumn.Span.Slice(start, length));
    }

    private sealed record Step(
        MathBlockRowKernel Kernel,
        MathBlockRowValue[] Arguments,
        MathBlockRowValue? Numbers,
        MathBlockRowValue? Flags,
        bool IsForm,
        float Fill,
        MathBlockDomainContext Domain);
}
