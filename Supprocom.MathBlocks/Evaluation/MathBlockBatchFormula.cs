namespace Supprocom.MathBlocks;

/// <summary>
/// Represents an immutable, topologically ordered formula compiled once for zero-allocation CPU batch evaluation
/// over a shared column matrix.
/// </summary>
public sealed class MathBlockBatchFormula
{
    private readonly record struct OperationSpec(MathBlockBatchOpCode OpCode, bool IsWindow, int Arity);

    private static readonly Dictionary<string, OperationSpec> KnownOperations = CreateKnownOperations();

    private readonly MathBlockBatchStep[] steps;
    private readonly MathBlockBatchOpCode[] opCodes;
    private readonly MathBlockRowKernel?[] catalogKernels;
    private readonly int[] catalogArities;
    private readonly bool[] isWindowStep;
    private readonly bool[] needsMaterializedBuffer;

    /// <summary>Initializes a formula from a span of steps whose final step is the formula result.</summary>
    /// <param name="steps">The topologically ordered steps.</param>
    public MathBlockBatchFormula(ReadOnlySpan<MathBlockBatchStep> steps)
        : this(steps, steps.Length - MathBlockSampleSizes.Single)
    {
    }

    /// <summary>Initializes a formula from a span of steps with an explicit result step index.</summary>
    /// <param name="steps">The topologically ordered steps.</param>
    /// <param name="resultStepIndex">The zero-based index of the step producing the formula output.</param>
    public MathBlockBatchFormula(ReadOnlySpan<MathBlockBatchStep> steps, int resultStepIndex)
    {
        if (steps.IsEmpty)
            throw new ArgumentException("A batch formula must contain at least one step.", nameof(steps));
        ArgumentOutOfRangeException.ThrowIfNegative(resultStepIndex);
        ArgumentOutOfRangeException.ThrowIfGreaterThanOrEqual(resultStepIndex, steps.Length);

        this.steps = steps.ToArray();
        ResultStepIndex = resultStepIndex;
        opCodes = new MathBlockBatchOpCode[this.steps.Length];
        catalogKernels = new MathBlockRowKernel?[this.steps.Length];
        catalogArities = new int[this.steps.Length];
        isWindowStep = new bool[this.steps.Length];
        needsMaterializedBuffer = new bool[this.steps.Length];
        CompileAndValidate(steps);
    }

    /// <summary>Initializes a formula from a list of steps whose final step is the formula result.</summary>
    /// <param name="steps">The topologically ordered steps.</param>
    public MathBlockBatchFormula(IReadOnlyList<MathBlockBatchStep> steps)
        : this(CopyList(steps), CopyListLength(steps) - MathBlockSampleSizes.Single)
    {
    }

    /// <summary>Initializes a formula from a list of steps with an explicit result step index.</summary>
    /// <param name="steps">The topologically ordered steps.</param>
    /// <param name="resultStepIndex">The zero-based index of the step producing the formula output.</param>
    public MathBlockBatchFormula(IReadOnlyList<MathBlockBatchStep> steps, int resultStepIndex)
        : this(CopyList(steps), resultStepIndex)
    {
    }

    /// <summary>Gets the ordered steps of the formula.</summary>
    public IReadOnlyList<MathBlockBatchStep> Steps => Array.AsReadOnly(steps);

    /// <summary>Gets the number of steps in the formula.</summary>
    public int StepCount => steps.Length;

    /// <summary>Gets the zero-based index of the step producing the formula's output.</summary>
    public int ResultStepIndex { get; }

    /// <summary>Gets whether the formula contains any trailing-window step.</summary>
    public bool HasWindowSteps { get; private set; }

    /// <summary>Gets the highest column index referenced by the formula, or <see cref="MathBlockBatchStep.UnusedIndex"/> when none.</summary>
    public int MaxColumnIndex { get; private set; } = MathBlockBatchStep.UnusedIndex;

    internal ReadOnlySpan<MathBlockBatchStep> StepSpan => steps;

    internal ReadOnlySpan<MathBlockBatchOpCode> OpCodes => opCodes;

    internal ReadOnlySpan<MathBlockRowKernel?> CatalogKernels => catalogKernels;

    internal ReadOnlySpan<int> CatalogArities => catalogArities;

    internal ReadOnlySpan<bool> IsWindowStep => isWindowStep;

    internal ReadOnlySpan<bool> NeedsMaterializedBuffer => needsMaterializedBuffer;

    private static MathBlockBatchStep[] CopyList(IReadOnlyList<MathBlockBatchStep> steps)
    {
        ArgumentNullException.ThrowIfNull(steps);
        var copy = new MathBlockBatchStep[steps.Count];
        for (var index = 0; index < steps.Count; index++)
            copy[index] = steps[index];
        return copy;
    }

    private static int CopyListLength(IReadOnlyList<MathBlockBatchStep> steps)
    {
        ArgumentNullException.ThrowIfNull(steps);
        return steps.Count;
    }

    private void CompileAndValidate(ReadOnlySpan<MathBlockBatchStep> formulaSteps)
    {
        var maxColumn = MathBlockBatchStep.UnusedIndex;
        var hasWindow = false;
        for (var index = 0; index < formulaSteps.Length; index++)
        {
            var step = formulaSteps[index];
            switch (step.Kind)
            {
                case MathBlockBatchStepKind.Column:
                    ValidateColumnStep(step, index, ref maxColumn);
                    break;
                case MathBlockBatchStepKind.Constant:
                    break;
                case MathBlockBatchStepKind.Operation:
                    ValidateOperationStep(step, index, ref hasWindow);
                    break;
                default:
                    throw new ArgumentOutOfRangeException(nameof(formulaSteps), $"Step {index} has an unknown step kind '{step.Kind}'.");
            }
        }

        MaxColumnIndex = maxColumn;
        HasWindowSteps = hasWindow;
        MarkMaterializedBuffers();
    }

    private static void ValidateColumnStep(MathBlockBatchStep step, int index, ref int maxColumn)
    {
        if (step.ColumnIndex < 0)
            throw new ArgumentException($"Column step {index} requires a non-negative column index.", nameof(step));
        if (step.Lag < 0)
            throw new ArgumentException($"Column step {index} requires a non-negative lag.", nameof(step));
        if (step.ColumnIndex > maxColumn)
            maxColumn = step.ColumnIndex;
    }

    private void ValidateOperationStep(MathBlockBatchStep step, int index, ref bool hasWindow)
    {
        var opCode = ResolveOpCode(step.OperationIdentity, out var isWindow, out var requiredOperands, out var kernel);
        opCodes[index] = opCode;
        catalogKernels[index] = kernel;
        catalogArities[index] = requiredOperands;
        isWindowStep[index] = isWindow;
        if (isWindow)
        {
            hasWindow = true;
            if (step.WindowWidth <= 0)
                throw new ArgumentException($"Window step {index} ('{step.OperationIdentity}') requires a positive window width.", nameof(step));
        }

        ValidateOperandIndex(step.FirstOperand, index, requiredOperands >= MathBlockSampleSizes.Single);
        ValidateOperandIndex(step.SecondOperand, index, requiredOperands >= MathBlockSampleSizes.Pair);
        ValidateOperandIndex(step.ThirdOperand, index, requiredOperands >= MathBlockSampleSizes.Triangle);
    }

    private static void ValidateOperandIndex(int operand, int stepIndex, bool required)
    {
        if (required && (operand < 0 || operand >= stepIndex))
            throw new ArgumentException($"Step {stepIndex} references invalid operand index {operand}.", nameof(operand));
    }

    internal static bool IsZeroLagColumn(MathBlockBatchStep step) =>
        step.Kind == MathBlockBatchStepKind.Column && step.Lag == 0;

    private void MarkMaterializedBuffers()
    {
        var stepLimit = ResultStepIndex + MathBlockSampleSizes.Single;
        var runIds = new int[stepLimit];
        var currentRun = 0;
        for (var index = 0; index < stepLimit; index++)
        {
            if (isWindowStep[index])
            {
                currentRun++;
                runIds[index] = currentRun;
                currentRun++;
                needsMaterializedBuffer[index] = true;
            }
            else
            {
                runIds[index] = currentRun;
            }
        }

        if (!IsZeroLagColumn(steps[ResultStepIndex]))
            needsMaterializedBuffer[ResultStepIndex] = true;

        for (var index = 0; index < stepLimit; index++)
        {
            var step = steps[index];
            if (step.Kind == MathBlockBatchStepKind.Operation)
            {
                var arity = catalogArities[index];
                var consumerRun = runIds[index];
                if (arity >= MathBlockSampleSizes.Single)
                    MarkCrossRunOperand(step.FirstOperand, consumerRun, runIds);
                if (arity >= MathBlockSampleSizes.Pair)
                    MarkCrossRunOperand(step.SecondOperand, consumerRun, runIds);
                if (arity >= MathBlockSampleSizes.Triangle)
                    MarkCrossRunOperand(step.ThirdOperand, consumerRun, runIds);
            }
        }
    }

    private void MarkCrossRunOperand(int operandIndex, int consumerRun, int[] runIds)
    {
        if (operandIndex >= 0 && runIds[operandIndex] != consumerRun && !IsZeroLagColumn(steps[operandIndex]))
            needsMaterializedBuffer[operandIndex] = true;
    }

    private static MathBlockBatchOpCode ResolveOpCode(
        string identity,
        out bool isWindow,
        out int operandCount,
        out MathBlockRowKernel? catalogKernel)
    {
        catalogKernel = null;
        if (KnownOperations.TryGetValue(identity, out var spec))
        {
            isWindow = spec.IsWindow;
            operandCount = spec.Arity;
            return spec.OpCode;
        }

        if (TryResolveCatalogElementwise(identity, out catalogKernel, out operandCount))
        {
            isWindow = false;
            return MathBlockBatchOpCode.RowCatalogElementwise;
        }

        throw new ArgumentException($"Unsupported batch formula operation '{identity}'.", nameof(identity));
    }

    private static bool TryResolveCatalogElementwise(
        string identity,
        out MathBlockRowKernel? kernel,
        out int operandCount)
    {
        const string elementwisePrefix = "elementwise.";
        var scalarIdentity = identity.StartsWith(elementwisePrefix, StringComparison.Ordinal)
            ? identity[elementwisePrefix.Length..]
            : identity;
        var source = MathBlockSpanKernels.FindSource(scalarIdentity);
        if (source is null || source.Arity < MathBlockSampleSizes.Single || source.Arity > MathBlockSampleSizes.Triangle)
        {
            kernel = null;
            operandCount = 0;
            return false;
        }

        kernel = MathBlockRowKernels.For(source);
        operandCount = source.Arity;
        return true;
    }

    private static Dictionary<string, OperationSpec> CreateKnownOperations()
    {
        var table = new Dictionary<string, OperationSpec>(StringComparer.Ordinal);
        AddRowOperations(table);
        AddWindowOperations(table);
        return table;
    }

    private static void AddRowOperations(Dictionary<string, OperationSpec> table)
    {
        RegisterRowAliases(table, "absolute", MathBlockBatchOpCode.RowAbsolute, MathBlockSampleSizes.Single);
        RegisterRowAliases(table, "negate", MathBlockBatchOpCode.RowNegate, MathBlockSampleSizes.Single);
        RegisterRowAliases(table, "positive-part", MathBlockBatchOpCode.RowPositivePart, MathBlockSampleSizes.Single);
        RegisterScalarAliases(table, "reciprocal", MathBlockBatchOpCode.RowReciprocal, MathBlockSampleSizes.Single);
        RegisterRowAliases(table, "sign", MathBlockBatchOpCode.RowSign, MathBlockSampleSizes.Single);
        RegisterRowAliases(table, "square", MathBlockBatchOpCode.RowSquare, MathBlockSampleSizes.Single);
        RegisterRowAliases(table, "square-root", MathBlockBatchOpCode.RowSquareRoot, MathBlockSampleSizes.Single);
        RegisterRowAliases(table, "exponential", MathBlockBatchOpCode.RowExponential, MathBlockSampleSizes.Single);
        RegisterRowAliases(table, "natural-logarithm", MathBlockBatchOpCode.RowNaturalLogarithm, MathBlockSampleSizes.Single);
        table["vector.add-scalar@1"] = new(MathBlockBatchOpCode.RowAddScalar, false, MathBlockSampleSizes.Single);
        table["vector.scale@1"] = new(MathBlockBatchOpCode.RowScale, false, MathBlockSampleSizes.Single);
        table["vector.power@1"] = new(MathBlockBatchOpCode.RowPowerScalar, false, MathBlockSampleSizes.Single);
        RegisterRowAliases(table, "add", MathBlockBatchOpCode.RowAdd, MathBlockSampleSizes.Pair);
        RegisterRowAliases(table, "subtract", MathBlockBatchOpCode.RowSubtract, MathBlockSampleSizes.Pair);
        RegisterRowAliases(table, "multiply", MathBlockBatchOpCode.RowMultiply, MathBlockSampleSizes.Pair);
        RegisterRowAliases(table, "divide", MathBlockBatchOpCode.RowDivide, MathBlockSampleSizes.Pair);
        RegisterScalarAliases(table, "minimum", MathBlockBatchOpCode.RowMinimum, MathBlockSampleSizes.Pair);
        RegisterScalarAliases(table, "maximum", MathBlockBatchOpCode.RowMaximum, MathBlockSampleSizes.Pair);
        RegisterScalarAliases(table, "power", MathBlockBatchOpCode.RowPower, MathBlockSampleSizes.Pair);
        table["vector.equal@1"] = new(MathBlockBatchOpCode.RowEqual, false, MathBlockSampleSizes.Pair);
        table["scalar.equal@1"] = new(MathBlockBatchOpCode.RowEqual, false, MathBlockSampleSizes.Pair);
        table["vector.less-than@1"] = new(MathBlockBatchOpCode.RowLessThan, false, MathBlockSampleSizes.Pair);
        table["scalar.less-than@1"] = new(MathBlockBatchOpCode.RowLessThan, false, MathBlockSampleSizes.Pair);
        table["vector.greater-than@1"] = new(MathBlockBatchOpCode.RowGreaterThan, false, MathBlockSampleSizes.Pair);
        table["scalar.greater-than@1"] = new(MathBlockBatchOpCode.RowGreaterThan, false, MathBlockSampleSizes.Pair);
        table["vector.select@1"] = new(MathBlockBatchOpCode.RowSelect, false, MathBlockSampleSizes.Triangle);
        table["scalar.select@1"] = new(MathBlockBatchOpCode.RowSelect, false, MathBlockSampleSizes.Triangle);
        table["boolean-vector.and@1"] = new(MathBlockBatchOpCode.RowBooleanAnd, false, MathBlockSampleSizes.Pair);
        table["boolean.and@1"] = new(MathBlockBatchOpCode.RowBooleanAnd, false, MathBlockSampleSizes.Pair);
        table["boolean-vector.or@1"] = new(MathBlockBatchOpCode.RowBooleanOr, false, MathBlockSampleSizes.Pair);
        table["boolean.or@1"] = new(MathBlockBatchOpCode.RowBooleanOr, false, MathBlockSampleSizes.Pair);
        table["boolean-vector.xor@1"] = new(MathBlockBatchOpCode.RowBooleanXor, false, MathBlockSampleSizes.Pair);
        table["boolean.xor@1"] = new(MathBlockBatchOpCode.RowBooleanXor, false, MathBlockSampleSizes.Pair);
        table["boolean-vector.not@1"] = new(MathBlockBatchOpCode.RowBooleanNot, false, MathBlockSampleSizes.Single);
        table["boolean.not@1"] = new(MathBlockBatchOpCode.RowBooleanNot, false, MathBlockSampleSizes.Single);
    }

    private static void RegisterRowAliases(Dictionary<string, OperationSpec> table, string name, MathBlockBatchOpCode opCode, int arity)
    {
        var spec = new OperationSpec(opCode, false, arity);
        table[$"vector.{name}@1"] = spec;
        table[$"scalar.{name}@1"] = spec;
        table[$"elementwise.scalar.{name}@1"] = spec;
    }

    private static void RegisterScalarAliases(Dictionary<string, OperationSpec> table, string name, MathBlockBatchOpCode opCode, int arity)
    {
        var spec = new OperationSpec(opCode, false, arity);
        table[$"scalar.{name}@1"] = spec;
        table[$"elementwise.scalar.{name}@1"] = spec;
    }

    private static void AddWindowOperations(Dictionary<string, OperationSpec> table)
    {
        table["window.vector.sum@1"] = new(MathBlockBatchOpCode.WindowSum, true, MathBlockSampleSizes.Single);
        table["window.vector.mean@1"] = new(MathBlockBatchOpCode.WindowMean, true, MathBlockSampleSizes.Single);
        table["window.statistics.population-variance@1"] = new(MathBlockBatchOpCode.WindowPopulationVariance, true, MathBlockSampleSizes.Single);
        table["window.statistics.sample-variance@1"] = new(MathBlockBatchOpCode.WindowSampleVariance, true, MathBlockSampleSizes.Single);
        table["window.statistics.population-standard-deviation@1"] = new(MathBlockBatchOpCode.WindowPopulationStandardDeviation, true, MathBlockSampleSizes.Single);
        table["window.statistics.sample-standard-deviation@1"] = new(MathBlockBatchOpCode.WindowSampleStandardDeviation, true, MathBlockSampleSizes.Single);
        table["window.vector.minimum@1"] = new(MathBlockBatchOpCode.WindowMinimum, true, MathBlockSampleSizes.Single);
        table["window.vector.maximum@1"] = new(MathBlockBatchOpCode.WindowMaximum, true, MathBlockSampleSizes.Single);
        table["window.vector.arg-minimum@1"] = new(MathBlockBatchOpCode.WindowArgMinimum, true, MathBlockSampleSizes.Single);
        table["window.vector.arg-maximum@1"] = new(MathBlockBatchOpCode.WindowArgMaximum, true, MathBlockSampleSizes.Single);
        table["window.statistics.pearson-correlation@1"] = new(MathBlockBatchOpCode.WindowPearsonCorrelation, true, MathBlockSampleSizes.Pair);
        table["window.statistics.linear-r-squared@1"] = new(MathBlockBatchOpCode.WindowLinearRSquared, true, MathBlockSampleSizes.Pair);
        table["window.statistics.population-covariance@1"] = new(MathBlockBatchOpCode.WindowPopulationCovariance, true, MathBlockSampleSizes.Pair);
        table["window.statistics.sample-covariance@1"] = new(MathBlockBatchOpCode.WindowSampleCovariance, true, MathBlockSampleSizes.Pair);
        table["window.statistics.linear-slope@1"] = new(MathBlockBatchOpCode.WindowLinearSlope, true, MathBlockSampleSizes.Pair);
        table["window.statistics.linear-intercept@1"] = new(MathBlockBatchOpCode.WindowLinearIntercept, true, MathBlockSampleSizes.Pair);
        table["window.statistics.weighted-mean@1"] = new(MathBlockBatchOpCode.WindowWeightedMean, true, MathBlockSampleSizes.Pair);
        table["window.statistics.weighted-population-variance@1"] = new(MathBlockBatchOpCode.WindowWeightedPopulationVariance, true, MathBlockSampleSizes.Pair);
        table["window.vector.median@1"] = new(MathBlockBatchOpCode.WindowMedian, true, MathBlockSampleSizes.Single);
        table["window.vector.quantile@1"] = new(MathBlockBatchOpCode.WindowQuantile, true, MathBlockSampleSizes.Single);
        table["window.statistics.interquartile-range@1"] = new(MathBlockBatchOpCode.WindowInterquartileRange, true, MathBlockSampleSizes.Single);
        table["window.statistics.median-absolute-deviation@1"] = new(MathBlockBatchOpCode.WindowMedianAbsoluteDeviation, true, MathBlockSampleSizes.Single);
        table["window.statistics.pseudomedian@2"] = new(MathBlockBatchOpCode.WindowPseudomedian, true, MathBlockSampleSizes.Single);
        table["window.vector.rank@1"] = new(MathBlockBatchOpCode.WindowRank, true, MathBlockSampleSizes.Single);
        table["window.statistics.spearman-correlation@1"] = new(MathBlockBatchOpCode.WindowSpearmanCorrelation, true, MathBlockSampleSizes.Pair);
        table["window.statistics.distance-correlation@2"] = new(MathBlockBatchOpCode.WindowDistanceCorrelation, true, MathBlockSampleSizes.Pair);
        table["window.statistics.theil-sen-slope@2"] = new(MathBlockBatchOpCode.WindowTheilSenSlope, true, MathBlockSampleSizes.Pair);
        table["window-accurate.sum@1"] = new(MathBlockBatchOpCode.WindowAccurateSum, true, MathBlockSampleSizes.Single);
        table["window-accurate.mean@1"] = new(MathBlockBatchOpCode.WindowAccurateMean, true, MathBlockSampleSizes.Single);
        table["window-accurate.population-variance@1"] = new(MathBlockBatchOpCode.WindowAccuratePopulationVariance, true, MathBlockSampleSizes.Single);
        table["window-accurate.sample-variance@1"] = new(MathBlockBatchOpCode.WindowAccurateSampleVariance, true, MathBlockSampleSizes.Single);
        table["window-accurate.population-standard-deviation@1"] = new(MathBlockBatchOpCode.WindowAccuratePopulationStandardDeviation, true, MathBlockSampleSizes.Single);
        table["window-accurate.sample-standard-deviation@1"] = new(MathBlockBatchOpCode.WindowAccurateSampleStandardDeviation, true, MathBlockSampleSizes.Single);
        table["window.vector.l1-norm@1"] = new(MathBlockBatchOpCode.WindowL1Norm, true, MathBlockSampleSizes.Single);
        table["window.vector.l2-norm@1"] = new(MathBlockBatchOpCode.WindowL2Norm, true, MathBlockSampleSizes.Single);
        table["window.statistics.root-mean-square@1"] = new(MathBlockBatchOpCode.WindowRootMeanSquare, true, MathBlockSampleSizes.Single);
        table["window.vector.standardize@1"] = new(MathBlockBatchOpCode.WindowStandardize, true, MathBlockSampleSizes.Single);
        table["window.statistics.autocorrelation@1"] = new(MathBlockBatchOpCode.WindowAutocorrelation, true, MathBlockSampleSizes.Single);
        table["window.vector.geometric-mean@1"] = new(MathBlockBatchOpCode.WindowGeometricMean, true, MathBlockSampleSizes.Single);
        table["window.path.total-variation@1"] = new(MathBlockBatchOpCode.WindowTotalVariation, true, MathBlockSampleSizes.Single);
        table["window.path.quadratic-variation@1"] = new(MathBlockBatchOpCode.WindowQuadraticVariation, true, MathBlockSampleSizes.Single);
        table["window.path.maximum-decline@1"] = new(MathBlockBatchOpCode.WindowMaximumDecline, true, MathBlockSampleSizes.Single);
        table["window.path.turning-point-count@1"] = new(MathBlockBatchOpCode.WindowTurningPointCount, true, MathBlockSampleSizes.Single);
        table["window.path.zero-crossing-count@1"] = new(MathBlockBatchOpCode.WindowZeroCrossingCount, true, MathBlockSampleSizes.Single);
        table["window.path.first-passage-index@1"] = new(MathBlockBatchOpCode.WindowFirstPassageIndex, true, MathBlockSampleSizes.Single);
    }
}
