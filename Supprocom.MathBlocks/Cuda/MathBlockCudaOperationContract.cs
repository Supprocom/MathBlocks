using System.Globalization;
using System.Text;

namespace Supprocom.MathBlocks.Cuda;

/// <summary>Defines the Math Block Cuda Operation Contract contract.</summary>
public sealed class MathBlockCudaOperationContract
{
    private readonly MathBlockOperation operation;
    private readonly IReadOnlyList<MathBlockCudaContractCase> contractCases;
    private MathBlockSpanKernels.SpanEvaluator? spanKernel;
    private MathBlockSpanKernels.RowEvaluator? spanRowKernel;
    private bool spanKernelResolved;
    private bool spanRowKernelResolved;

    internal MathBlockCudaOperationContract(
        MathBlockOperation operation,
        MathBlockCudaOperationFamily family,
        int opcode,
        uint nativeBlockSize,
        string deviceSourceFingerprint)
    {
        this.operation = operation;
        Family = family;
        Opcode = opcode;
        NativeBlockSize = nativeBlockSize;
        ExecutionBehavior = nativeBlockSize == 1
            ? MathBlockCudaExecutionBehavior.SingleThread
            : MathBlockCudaExecutionBehavior.CooperativeBlock;
        OperandTypeRule = $"{operation.Identity}/operand-type";
        OutputTypeRule = $"{operation.Identity}/output-type";
        UnitRule = $"{operation.Identity}/unit";
        ShapeRule = $"{operation.Identity}/shape";
        CapacityRule = $"{operation.Identity}/capacity";
        ScratchRule = $"{operation.Identity}/scratch";
        ValidityRule = $"{operation.Identity}/validity";
        ExecutionRule = $"{operation.Identity}/execution";
        var cases = new MathBlockCudaContractCase[operation.RegressionCases.Count];
        PerformanceEvidenceFingerprint = CreatePerformanceEvidenceFingerprint(
            operation.PerformanceCase);
        var fingerprintSource = new StringBuilder(
            $"mathblocks-cuda-operation-contract-v3\n" +
            $"{operation.Identifier}\n{operation.Version}\n{operation.Arity}\n" +
            $"{(int)family}\n{opcode}\n{RequiredBlockSize}\n{nativeBlockSize}\n" +
            $"{(int)ExecutionBehavior}\n" +
            $"{OperandTypeRule}\n{OutputTypeRule}\n{UnitRule}\n{ShapeRule}\n" +
            $"{CapacityRule}\n{ScratchRule}\n{ValidityRule}\n{ExecutionRule}\n" +
            deviceSourceFingerprint + "\n");
        for (var index = 0; index < operation.RegressionCases.Count; index++)
        {
            var regression = operation.RegressionCases[index];
            var operandTypes = new MathBlockType[regression.Inputs.Count];
            var evidence = new StringBuilder(regression.Name).Append('\n');
            for (var operandIndex = 0; operandIndex < regression.Inputs.Count; operandIndex++)
            {
                var input = regression.Inputs[operandIndex];
                operandTypes[operandIndex] = input.Type;
                evidence.Append(input.Type).Append('\n')
                    .Append(MathBlockCudaContractHash.CreateValue(input)).Append('\n')
                    .Append(input.InvalidReason).Append('\n');
            }
            var plan = PlanCUDA(regression.Inputs);
            evidence.Append(regression.Expected.Type).Append('\n')
                .Append(MathBlockCudaContractHash.CreateValue(regression.Expected)).Append('\n')
                .Append(regression.Expected.InvalidReason).Append('\n')
                .Append(regression.Tolerance.ToString("R", CultureInfo.InvariantCulture)).Append('\n')
                .Append(plan.OutputType).Append('\n')
                .Append(plan.OutputCapacity).Append('\n')
                .Append(plan.OutputRows).Append('\n')
                .Append(plan.OutputColumns).Append('\n')
                .Append(plan.ScratchBytes).Append('\n');
            var evidenceFingerprint = MathBlockCudaContractHash.Create(evidence.ToString());
            cases[index] = new MathBlockCudaContractCase(
                regression.Name,
                Array.AsReadOnly(operandTypes),
                plan,
                evidenceFingerprint);
            fingerprintSource.Append(evidenceFingerprint).Append('\n');
        }
        fingerprintSource.Append(PerformanceEvidenceFingerprint).Append('\n');
        contractCases = Array.AsReadOnly(cases);
        Fingerprint = MathBlockCudaContractHash.Create(fingerprintSource.ToString());
    }

    /// <summary>Gets the identifier value.</summary>
    public string Identifier => operation.Identifier;
    /// <summary>Gets the version value.</summary>
    public int Version => operation.Version;
    /// <summary>Gets the arity value.</summary>
    public int Arity => operation.Arity;
    /// <summary>Gets the identity value.</summary>
    public string Identity => operation.Identity;
    /// <summary>Gets the family value.</summary>
    public MathBlockCudaOperationFamily Family { get; }
    /// <summary>Gets the opcode value.</summary>
    public int Opcode { get; }
    /// <summary>Gets the default block size of the dispatcher; any block size from 1 up to the CUDA device maximum gives the same results.</summary>
    public int RequiredBlockSize => MathBlockCudaDeviceModule.DispatcherBlockSize;
    /// <summary>Gets the native block size value.</summary>
    public uint NativeBlockSize { get; }
    /// <summary>Gets the execution behavior value.</summary>
    public MathBlockCudaExecutionBehavior ExecutionBehavior { get; }
    /// <summary>Gets the operand type rule value.</summary>
    public string OperandTypeRule { get; }
    /// <summary>Gets the output type rule value.</summary>
    public string OutputTypeRule { get; }
    /// <summary>Gets the unit rule value.</summary>
    public string UnitRule { get; }
    /// <summary>Gets the shape rule value.</summary>
    public string ShapeRule { get; }
    /// <summary>Gets the capacity rule value.</summary>
    public string CapacityRule { get; }
    /// <summary>Gets the scratch rule value.</summary>
    public string ScratchRule { get; }
    /// <summary>Gets the validity rule value.</summary>
    public string ValidityRule { get; }
    /// <summary>Gets the execution rule value.</summary>
    public string ExecutionRule { get; }
    /// <summary>Gets the performance evidence fingerprint value.</summary>
    public string PerformanceEvidenceFingerprint { get; }
    /// <summary>Gets the fingerprint value.</summary>
    public string Fingerprint { get; }
    /// <summary>Gets the regression cases value.</summary>
    public IReadOnlyList<MathBlockRegressionCase> RegressionCases => operation.RegressionCases;
    /// <summary>Gets the performance case value.</summary>
    public MathBlockPerformanceCase PerformanceCase => operation.PerformanceCase;

    /// <summary>Gets the regression cases for this CUDA operation contract.</summary>
    // Retain the published method shape for binary and source compatibility.
#pragma warning disable CA1024
    public IReadOnlyList<MathBlockCudaContractCase> GetContractCases()
    {
        return contractCases;
    }
#pragma warning restore CA1024

    /// <summary>Resolves the output type using the shared CoreCLR/CUDA type contract.</summary>
    public MathBlockType ResolveOutputType(IReadOnlyList<MathBlockType> inputTypes) =>
        operation.ResolveOutputType(inputTypes);

    /// <summary>Evaluates the operation on CoreCLR with positional values.</summary>
    public MathBlockValue EvaluateCoreCLR(params MathBlockValue[] inputs) =>
        operation.Evaluate(inputs);

    /// <summary>Evaluates the operation on CoreCLR with a read-only input list.</summary>
    public MathBlockValue EvaluateCoreCLR(IReadOnlyList<MathBlockValue> inputs) =>
        operation.Evaluate(inputs);

    /// <summary>Evaluates the operation on CoreCLR under the given domain options, which are the options the CUDA device source is compiled with.</summary>
    /// <exception cref="ArgumentOutOfRangeException">An option is outside the range its limit allows.</exception>
    public MathBlockValue EvaluateCoreCLR(IReadOnlyList<MathBlockValue> inputs, MathBlockDomainOptions domainOptions) =>
        operation.Evaluate(inputs, domainOptions);

    /// <summary>Evaluates a vector-to-vector operation on CoreCLR into a caller-owned span without allocating in the common case.</summary>
    /// <remarks>
    /// Rows are written as doubles; a Boolean vector writes 1 and 0. The span holds the rows of a valid result; for an
    /// invalid result its contents are unspecified. The result equals the one of <see cref="EvaluateCoreCLR(IReadOnlyList{MathBlockValue})"/>
    /// bit for bit, and a type or unit rejection throws the exception that evaluation throws. An operation without a span
    /// evaluator takes that allocating evaluation and copies its rows.
    /// </remarks>
    /// <exception cref="ArgumentException">The output span is shorter than the rows of the result; the message names the needed length.</exception>
    public MathBlockEvaluation EvaluateCoreCLR(ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions)
    {
        ArgumentNullException.ThrowIfNull(domainOptions);
        domainOptions.EnsureValid();
        var outputType = ResolveOutputType(inputs);
        if (AnyInvalid(inputs))
            return new MathBlockEvaluation(false, outputType.Rows, 0);
        if (SpanKernel is { } evaluate)
        {
            var context = RentContext(domainOptions);
            try
            {
                var result = evaluate(inputs, output, domainOptions, context);
                if (!result.IsValid)
                    return new MathBlockEvaluation(false, outputType.Rows, result.NonConvergedCount);
                RequireDeclaredShape(outputType, result.Rows);
                RequireOutput(output, result.Rows);
                return result;
            }
            catch (ArithmeticException)
            {
                return new MathBlockEvaluation(false, outputType.Rows, context.NonConverged);
            }
            catch (ArgumentOutOfRangeException)
            {
                return new MathBlockEvaluation(false, outputType.Rows, context.NonConverged);
            }
            catch (IndexOutOfRangeException)
            {
                return new MathBlockEvaluation(false, outputType.Rows, context.NonConverged);
            }
            finally
            {
                ReturnContext(context);
            }
        }

        // TEMPORARY-FALLBACK (single span path, chunks B-G): an operation without a span evaluator keeps the allocating evaluation.
        var values = inputs.ToArray();
        var fallbackContext = new MathBlockDomainContext(domainOptions);
        var evaluated = operation.Evaluate(values, fallbackContext);
        return CopyResult(evaluated, output, fallbackContext.NonConverged);
    }

    /// <summary>Evaluates an elementwise form on CoreCLR into caller-owned spans with a validity flag per row, without allocating in the common case.</summary>
    /// <remarks>
    /// <paramref name="output"/> equals the value of the form bit for bit, with the fill in every row that was not
    /// computed, and <paramref name="rowValid"/> equals the validity sibling. The result is invalid only when the
    /// evaluation as a whole cannot run, such as an input of the wrong kind; invalid rows alone never make it so.
    /// </remarks>
    /// <exception cref="InvalidOperationException">The operation is not an <c>elementwise.*</c> form.</exception>
    /// <exception cref="ArgumentException">A span is shorter than the rows of the result; the message names the needed length.</exception>
    public MathBlockEvaluation EvaluateCoreCLR(ReadOnlySpan<MathBlockValue> inputs, Span<float> output, Span<bool> rowValid, MathBlockDomainOptions domainOptions)
    {
        ArgumentNullException.ThrowIfNull(domainOptions);
        domainOptions.EnsureValid();
        const string formPrefix = "elementwise.";
        if (SpanRowKernel is { } evaluate)
        {
            var outputType = ResolveOutputType(inputs);
            if (AnyInvalid(inputs))
                return new MathBlockEvaluation(false, outputType.Rows, 0);
            var context = RentContext(domainOptions);
            try
            {
                var result = evaluate(inputs, output, rowValid, domainOptions, context);
                if (!result.IsValid)
                    return new MathBlockEvaluation(false, outputType.Rows, result.NonConvergedCount);
                RequireDeclaredShape(outputType, result.Rows);
                RequireOutput(output, result.Rows);
                return result;
            }
            catch (ArithmeticException)
            {
                return new MathBlockEvaluation(false, outputType.Rows, context.NonConverged);
            }
            catch (ArgumentOutOfRangeException)
            {
                return new MathBlockEvaluation(false, outputType.Rows, context.NonConverged);
            }
            catch (IndexOutOfRangeException)
            {
                return new MathBlockEvaluation(false, outputType.Rows, context.NonConverged);
            }
            finally
            {
                ReturnContext(context);
            }
        }

        if (!Identity.StartsWith(formPrefix, StringComparison.Ordinal))
            throw new InvalidOperationException($"'{Identity}' is not an elementwise form.");

        // TEMPORARY-FALLBACK (single span path, chunks B-G): a form without a row evaluator keeps the allocating evaluation.
        var values = inputs.ToArray();
        var fallbackContext = new MathBlockDomainContext(domainOptions);
        var form = operation.Evaluate(values, fallbackContext);
        if (!form.IsValid)
            return new MathBlockEvaluation(false, form.Type.Rows, fallbackContext.NonConverged);
        var validityIdentity = "elementwise-valid." + Identity[formPrefix.Length..];
        var validityOperation = MathBlockCatalog.Standard.Get(validityIdentity[..^2], 1);
        var validity = validityOperation.Evaluate(values.AsSpan(0, values.Length - 1).ToArray(), new MathBlockDomainContext(domainOptions, counting: false));
        if (!validity.IsValid)
            return new MathBlockEvaluation(false, validity.Type.Rows, fallbackContext.NonConverged);
        var vector = form.AsVector();
        var flags = validity.AsBooleanVector();
        RequireOutput(output, vector.Count);
        if (rowValid.Length < flags.Count)
        {
            throw new ArgumentException(
                string.Create(System.Globalization.CultureInfo.InvariantCulture, $"The row validity span needs {flags.Count} elements; it has {rowValid.Length}."),
                nameof(rowValid));
        }

        vector.Span.CopyTo(output);
        for (var index = 0; index < flags.Count; index++)
            rowValid[index] = flags[index];
        return new MathBlockEvaluation(true, vector.Count, fallbackContext.NonConverged);
    }

    // The span evaluators are resolved once and kept: the identity text is built on every Identity read.
    private MathBlockSpanKernels.SpanEvaluator? SpanKernel => spanKernelResolved ? spanKernel : ResolveSpanKernel();

    private MathBlockSpanKernels.RowEvaluator? SpanRowKernel => spanRowKernelResolved ? spanRowKernel : ResolveSpanRowKernel();

    private MathBlockSpanKernels.SpanEvaluator? ResolveSpanKernel()
    {
        spanKernel = MathBlockSpanKernels.Find(Identity) ?? MathBlockSpanKernels.FindWindow(operation);
        spanKernelResolved = true;
        return spanKernel;
    }

    private MathBlockSpanKernels.RowEvaluator? ResolveSpanRowKernel()
    {
        spanRowKernel = MathBlockSpanKernels.FindRows(Identity);
        spanRowKernelResolved = true;
        return spanRowKernel;
    }

    // One type array per input count and thread, refilled on every call, so resolving the output type allocates nothing.
    // Input counts beyond the table are rare enough to allocate.
    [ThreadStatic]
    private static MathBlockType[][]? typeBuffers;

    [ThreadStatic]
    private static MathBlockDomainContext? spanContext;

    private static MathBlockDomainContext RentContext(MathBlockDomainOptions domainOptions)
    {
        if (spanContext is { } cached)
        {
            spanContext = null;
            cached.Reset(domainOptions);
            return cached;
        }

        return new MathBlockDomainContext(domainOptions);
    }

    private static void ReturnContext(MathBlockDomainContext context)
    {
        context.Reset(MathBlockDomainOptions.Default);
        spanContext = context;
    }

    private MathBlockType ResolveOutputType(ReadOnlySpan<MathBlockValue> inputs)
    {
        if (inputs.Length == operation.Arity && inputs.Length <= 8 && operation.TypeSignature is { } signature)
        {
            Span<MathBlockType> stackTypes = stackalloc MathBlockType[8];
            for (var index = 0; index < inputs.Length; index++)
                stackTypes[index] = inputs[index].Type;
            if (MathBlockTypeSignatures.ResolveStatus(signature, stackTypes[..inputs.Length], out var resolved) == MathBlockTypeRuleStatus.Ok)
                return resolved;
        }

        var buffers = typeBuffers ??= new MathBlockType[8][];
        MathBlockType[] types;
        if (inputs.Length < buffers.Length && buffers[inputs.Length] is { } cached)
        {
            buffers[inputs.Length] = null!;
            types = cached;
        }
        else
        {
            types = new MathBlockType[inputs.Length];
        }

        for (var index = 0; index < inputs.Length; index++)
            types[index] = inputs[index].Type;
        try
        {
            return operation.ResolveOutputTypeForSpan(types);
        }
        finally
        {
            for (var index = 0; index < types.Length; index++)
                types[index] = default;
            if (inputs.Length < buffers.Length)
                buffers[inputs.Length] = types;
        }
    }

    private void RequireDeclaredShape(MathBlockType outputType, int actualRows)
    {
        if (outputType.Kind is not (MathBlockValueKind.Vector or MathBlockValueKind.BooleanVector))
            throw new InvalidOperationException("The operation does not return a vector or a Boolean vector.");
        if ((outputType.Rows != 0 && outputType.Rows != actualRows) || outputType.Columns != 0)
        {
            var actualType = new MathBlockType(outputType.Kind, outputType.Unit, actualRows);
            throw new InvalidOperationException(
                $"Operation '{operation.Identity}' returned '{actualType}', but its declared type is '{outputType}'.");
        }
    }

    // The invalid-input rule of MathBlockOperation.EvaluateWith: any invalid input gives an invalid result.
    private static bool AnyInvalid(ReadOnlySpan<MathBlockValue> inputs)
    {
        for (var index = 0; index < inputs.Length; index++)
        {
            if (!inputs[index].IsValid)
                return true;
        }

        return false;
    }

    private static MathBlockEvaluation CopyResult(MathBlockValue result, Span<float> output, long nonConverged)
    {
        if (!result.IsValid)
            return new MathBlockEvaluation(false, result.Type.Rows, nonConverged);
        switch (result.Type.Kind)
        {
            case MathBlockValueKind.Vector:
                var vector = result.AsVector();
                RequireOutput(output, vector.Count);
                vector.Span.CopyTo(output);
                return new MathBlockEvaluation(true, vector.Count, nonConverged);
            case MathBlockValueKind.BooleanVector:
                var flags = result.AsBooleanVector();
                RequireOutput(output, flags.Count);
                for (var index = 0; index < flags.Count; index++)
                    output[index] = flags[index] ? 1f : 0f;
                return new MathBlockEvaluation(true, flags.Count, nonConverged);
            default:
                throw new InvalidOperationException("The operation does not return a vector or a Boolean vector.");
        }
    }

    private static void RequireOutput(Span<float> output, int rows)
    {
        if (output.Length < rows)
        {
            throw new ArgumentException(
                string.Create(System.Globalization.CultureInfo.InvariantCulture, $"The output span needs {rows} elements; it has {output.Length}."),
                nameof(output));
        }
    }


    /// <summary>Plans CUDA shape, capacity, and scratch storage for inputs, for the default block size of <see cref="MathBlockCudaDeviceModule.DispatcherBlockSize"/> threads.</summary>
    public MathBlockCudaOperationPlan PlanCUDA(IReadOnlyList<MathBlockValue> prototypeInputs) =>
        PlanCUDA(prototypeInputs, MathBlockDomainOptions.Default, MathBlockCudaDeviceModule.DispatcherBlockSize);

    /// <summary>Plans CUDA shape, capacity, and scratch storage for inputs when the dispatcher runs in blocks of <paramref name="blockSize"/> threads.</summary>
    /// <param name="prototypeInputs">The inputs the plan is made for.</param>
    /// <param name="domainOptions">The domain limits the consumer compiles the device source with (<see cref="MathBlockCudaDeviceModule.GetSource(MathBlockDomainOptions)"/>).</param>
    /// <param name="blockSize">The threads per block the consumer launches the dispatcher with, from 1 up to the CUDA device maximum.</param>
    /// <remarks>
    /// The dispatcher gives every operation the same results at every block size. Only the scratch of the window forms depends on it: each of
    /// the block's threads owns its own slice of the scratch, so <see cref="MathBlockCudaOperationPlan.ScratchBytes"/> grows with <paramref name="blockSize"/>
    /// (and the largest window width shrinks with it). The scratch of every other operation, including the rolling median and quantile, does not depend on it.
    /// </remarks>
    /// <exception cref="ArgumentOutOfRangeException"><paramref name="blockSize"/> is below 1.</exception>
    public MathBlockCudaOperationPlan PlanCUDA(
        IReadOnlyList<MathBlockValue> prototypeInputs,
        MathBlockDomainOptions domainOptions,
        int blockSize)
    {
        ArgumentNullException.ThrowIfNull(prototypeInputs);
        ArgumentNullException.ThrowIfNull(domainOptions);
        domainOptions.Validate();
        ArgumentOutOfRangeException.ThrowIfLessThan(blockSize, 1);
        var options = blockSize == MathBlockCudaDeviceModule.DispatcherBlockSize
            ? MathBlocksCudaOptions.Default
            : new MathBlocksCudaOptions { BlockSize = blockSize };
        if (prototypeInputs.Count != Arity)
        {
            throw new ArgumentException(
                $"Operation '{Identity}' requires {Arity} prototype inputs.",
                nameof(prototypeInputs));
        }

        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var indexes = new int[prototypeInputs.Count];
        var prototypes = new Dictionary<string, MathBlockValue>(prototypeInputs.Count, StringComparer.Ordinal);
        for (var index = 0; index < prototypeInputs.Count; index++)
        {
            var value = prototypeInputs[index];
            if (!value.IsValid)
                throw new ArgumentException("A CUDA prototype input must be valid.", nameof(prototypeInputs));
            var name = $"input{index}";
            indexes[index] = builder.Input(name, value.Type);
            prototypes.Add(name, value);
        }

        var output = builder.Apply(Identifier, Version, indexes);
        var program = builder.Output("output", output).Build();
        MathBlocksCUDAProgram.ValidateProgram(program);
        var layout = MathBlocksCUDAProgram.ResolvePayloadLayout(program.PlanNodes, prototypes, domainOptions: domainOptions);
        var outputNode = program.PlanNodes[output];
        // An always-invalid output (inputs outside the domain for this plan) has no payload and no scratch.
        var scratchBytes = MathBlocksCUDAProgram.ResolveScratchBytesOrMarkInvalid(
            outputNode,
            program.PlanNodes,
            layout,
            options,
            domainOptions,
            enforceWindowBudget: false);
        return new MathBlockCudaOperationPlan(
            outputNode.Type,
            layout.Capacities[output],
            layout.ShapeRows[output],
            layout.ShapeColumns[output],
            scratchBytes);
    }

    private static string CreatePerformanceEvidenceFingerprint(
        MathBlockPerformanceCase performanceCase)
    {
        var evidence = new StringBuilder("mathblocks-cuda-performance-evidence-v1\n");
        evidence.Append(performanceCase.Inputs.Count.ToString(CultureInfo.InvariantCulture))
            .Append('\n');
        for (var index = 0; index < performanceCase.Inputs.Count; index++)
        {
            var input = performanceCase.Inputs[index];
            evidence.Append(input.Type).Append('\n')
                .Append(MathBlockCudaContractHash.CreateValue(input)).Append('\n')
                .Append(input.InvalidReason).Append('\n');
        }
        evidence.Append(performanceCase.Iterations.ToString(CultureInfo.InvariantCulture))
            .Append('\n')
            .Append(performanceCase.MaximumWarmLatencyMicroseconds.ToString(
                "R",
                CultureInfo.InvariantCulture))
            .Append('\n');
        return MathBlockCudaContractHash.Create(evidence.ToString());
    }
}
