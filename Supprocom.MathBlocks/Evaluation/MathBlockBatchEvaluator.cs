using System.Numerics;
using System.Runtime.CompilerServices;
using System.Runtime.Intrinsics;

namespace Supprocom.MathBlocks;

/// <summary>
/// Stateful zero-allocation CPU batch formula-list evaluator fusing row operations in L1-resident blocks
/// and accelerating sliding windows with bit-identical SIMD kernels.
/// </summary>
/// <remarks>
/// Every evaluated row writes exact IEEE 754 bits matching CoreCLR and CUDA for valid rows, and canonical
/// quiet <see cref="float.NaN"/> (<c>0x7fc00000</c>) plus an explicit invalid flag for every prefix, gap,
/// or domain-error row. Once warmed or sized via <see cref="EnsureCapacity"/>, subsequent evaluations
/// perform zero managed heap allocations.
/// </remarks>
public sealed unsafe class MathBlockBatchEvaluator
{
    private static readonly int BlockRows = MathBlockBatchTuningOptions.Default.RowBlockRows;
    private static readonly int BitsPerWord = sizeof(ulong) * Vector256<float>.Count;

    private float[][] stepBuffers = [];
    private float[][] blockBuffers = [];
    private float[] fireScratch = [];
    private float[] spearmanRing = [];
    private int[] spearmanRanks = [];
    private ReadOnlyMemory<float>[] columnScratch = [];
    private MathBlockBatchStep[] cachedPrefixSteps = [];
    private int cachedPrefixLength;
    private int cachedRowCount;
    private int rowCapacity;

    /// <summary>Initializes a new <see cref="MathBlockBatchEvaluator"/> with empty initial scratch buffers.</summary>
    public MathBlockBatchEvaluator()
    {
    }

    /// <summary>Initializes a new <see cref="MathBlockBatchEvaluator"/> pre-sized for the given row and step counts.</summary>
    /// <param name="initialRowCapacity">The initial number of rows to pre-allocate per materialized step buffer.</param>
    /// <param name="initialStepCapacity">The initial number of formula steps to pre-allocate buffers for.</param>
    public MathBlockBatchEvaluator(int initialRowCapacity, int initialStepCapacity)
    {
        ArgumentOutOfRangeException.ThrowIfNegative(initialRowCapacity);
        ArgumentOutOfRangeException.ThrowIfNegative(initialStepCapacity);
        EnsureCapacity(initialRowCapacity, initialStepCapacity);
    }

    /// <summary>Computes the number of 64-bit bitset words needed to hold one bit per row.</summary>
    /// <param name="rowCount">The non-negative number of rows.</param>
    /// <returns>The minimum number of <see cref="ulong"/> words required.</returns>
    public static int RequiredBitsetWords(int rowCount)
    {
        ArgumentOutOfRangeException.ThrowIfNegative(rowCount);
        return (rowCount + BitsPerWord - MathBlockSampleSizes.Single) / BitsPerWord;
    }

    /// <summary>Pre-sizes internal scratch buffers so subsequent evaluations allocate zero bytes.</summary>
    /// <param name="rowCount">The number of rows to accommodate.</param>
    /// <param name="stepCount">The number of steps to accommodate.</param>
    public void EnsureCapacity(int rowCount, int stepCount)
    {
        ArgumentOutOfRangeException.ThrowIfNegative(rowCount);
        ArgumentOutOfRangeException.ThrowIfNegative(stepCount);

        var growRows = rowCount > rowCapacity;
        if (growRows)
            rowCapacity = rowCount;

        if (fireScratch.Length < rowCapacity)
            fireScratch = new float[rowCapacity];

        if (stepBuffers.Length < stepCount)
        {
            var oldCount = stepBuffers.Length;
            Array.Resize(ref stepBuffers, stepCount);
            Array.Resize(ref blockBuffers, stepCount);
            for (var index = oldCount; index < stepCount; index++)
            {
                stepBuffers[index] = rowCapacity > 0 ? new float[rowCapacity] : [];
                blockBuffers[index] = new float[BlockRows];
            }
        }

        if (growRows)
        {
            for (var index = 0; index < stepBuffers.Length; index++)
                stepBuffers[index] = new float[rowCapacity];
            cachedPrefixLength = 0;
        }
    }

    /// <summary>Evaluates a formula over shared columns into caller-owned value and byte validity spans.</summary>
    /// <param name="formula">The compiled formula to evaluate.</param>
    /// <param name="columns">The shared input columns, each having at least <paramref name="rowCount"/> rows.</param>
    /// <param name="rowCount">The number of rows to evaluate.</param>
    /// <param name="values">Destination span receiving one float per row (quiet NaN <c>0x7fc00000</c> on invalid rows).</param>
    /// <param name="validMask">Destination span receiving <c>1</c> for valid rows and <c>0</c> for invalid rows.</param>
    /// <returns>The count of valid rows.</returns>
    public int Evaluate(
        MathBlockBatchFormula formula,
        ReadOnlySpan<ReadOnlyMemory<float>> columns,
        int rowCount,
        Span<float> values,
        Span<byte> validMask)
    {
        ArgumentNullException.ThrowIfNull(formula);
        ValidateInputs(formula, columns, rowCount, values.Length);
        if (validMask.Length < rowCount)
            throw new ArgumentException("The validity mask span is shorter than rowCount.", nameof(validMask));

        EnsureCapacity(rowCount, formula.StepCount);
        EvaluateFormulaCore(formula, columns, rowCount, values[..rowCount], reusablePrefix: 0, materializeAll: false);
        return ExtractValidBytes(values[..rowCount], validMask[..rowCount]);
    }

    /// <summary>Evaluates a formula over <c>float[]</c> columns into caller-owned value and byte validity spans.</summary>
    /// <param name="formula">The compiled formula to evaluate.</param>
    /// <param name="columns">The shared input column arrays.</param>
    /// <param name="rowCount">The number of rows to evaluate.</param>
    /// <param name="values">Destination span receiving one float per row.</param>
    /// <param name="validMask">Destination span receiving <c>1</c> for valid rows and <c>0</c> for invalid rows.</param>
    /// <returns>The count of valid rows.</returns>
    public int Evaluate(
        MathBlockBatchFormula formula,
        IReadOnlyList<float[]> columns,
        int rowCount,
        Span<float> values,
        Span<byte> validMask)
    {
        ArgumentNullException.ThrowIfNull(formula);
        ArgumentNullException.ThrowIfNull(columns);
        var wrapped = WrapColumns(columns);
        return Evaluate(formula, wrapped, rowCount, values, validMask);
    }

    /// <summary>Evaluates a formula over shared columns into caller-owned value and packed 64-bit validity bitset spans.</summary>
    /// <param name="formula">The compiled formula to evaluate.</param>
    /// <param name="columns">The shared input columns.</param>
    /// <param name="rowCount">The number of rows to evaluate.</param>
    /// <param name="values">Destination span receiving one float per row.</param>
    /// <param name="validBits">Destination bitset span receiving bit <c>1</c> on valid rows and <c>0</c> on invalid rows.</param>
    /// <returns>The count of valid rows.</returns>
    public int Evaluate(
        MathBlockBatchFormula formula,
        ReadOnlySpan<ReadOnlyMemory<float>> columns,
        int rowCount,
        Span<float> values,
        Span<ulong> validBits)
    {
        ArgumentNullException.ThrowIfNull(formula);
        ValidateInputs(formula, columns, rowCount, values.Length);
        var requiredWords = RequiredBitsetWords(rowCount);
        if (validBits.Length < requiredWords)
            throw new ArgumentException("The validity bitset span is too short for rowCount.", nameof(validBits));

        EnsureCapacity(rowCount, formula.StepCount);
        EvaluateFormulaCore(formula, columns, rowCount, values[..rowCount], reusablePrefix: 0, materializeAll: false);
        return ExtractValidBits(values[..rowCount], validBits[..requiredWords]);
    }

    /// <summary>Evaluates a formula and thresholds its output directly into packed 64-bit fire bits.</summary>
    /// <param name="formula">The compiled formula to evaluate.</param>
    /// <param name="columns">The shared input columns.</param>
    /// <param name="rowCount">The number of rows to evaluate.</param>
    /// <param name="cutoff">The scalar threshold value.</param>
    /// <param name="side">Which side of <paramref name="cutoff"/> fires a row bit.</param>
    /// <param name="fireBits">Destination packed bitset span (invalid/NaN rows always produce bit 0).</param>
    /// <returns>The number of firing rows.</returns>
    public int EvaluateFireBits(
        MathBlockBatchFormula formula,
        ReadOnlySpan<ReadOnlyMemory<float>> columns,
        int rowCount,
        float cutoff,
        MathBlockBatchComparisonSide side,
        Span<ulong> fireBits)
    {
        ArgumentNullException.ThrowIfNull(formula);
        var requiredWords = RequiredBitsetWords(rowCount);
        if (fireBits.Length < requiredWords)
            throw new ArgumentException("The fire-bits span is too short for rowCount.", nameof(fireBits));

        ValidateInputs(formula, columns, rowCount, rowCount);
        EnsureCapacity(rowCount, formula.StepCount);
        var output = fireScratch.AsSpan(0, rowCount);
        EvaluateFormulaCore(formula, columns, rowCount, output, reusablePrefix: 0, materializeAll: false);
        return ExtractFireBits(output, cutoff, side, fireBits[..requiredWords]);
    }

    /// <summary>Evaluates a formula over <c>float[]</c> columns and thresholds directly into packed fire bits.</summary>
    /// <param name="formula">The compiled formula to evaluate.</param>
    /// <param name="columns">The shared input column arrays.</param>
    /// <param name="rowCount">The number of rows to evaluate.</param>
    /// <param name="cutoff">The scalar threshold value.</param>
    /// <param name="side">Which side of <paramref name="cutoff"/> fires a row bit.</param>
    /// <param name="fireBits">Destination packed bitset span.</param>
    /// <returns>The number of firing rows.</returns>
    public int EvaluateFireBits(
        MathBlockBatchFormula formula,
        IReadOnlyList<float[]> columns,
        int rowCount,
        float cutoff,
        MathBlockBatchComparisonSide side,
        Span<ulong> fireBits)
    {
        ArgumentNullException.ThrowIfNull(formula);
        ArgumentNullException.ThrowIfNull(columns);
        var wrapped = WrapColumns(columns);
        return EvaluateFireBits(formula, wrapped, rowCount, cutoff, side, fireBits);
    }

    /// <summary>Evaluates a list of formulas over shared columns, reusing identical step prefixes across consecutive formulas.</summary>
    /// <param name="formulas">The list of formulas to evaluate.</param>
    /// <param name="columns">The shared input columns.</param>
    /// <param name="rowCount">The number of rows to evaluate.</param>
    /// <param name="outputValues">One destination value buffer per formula.</param>
    /// <param name="outputValidMasks">One destination byte validity mask buffer per formula.</param>
    /// <param name="validCounts">Destination span receiving the valid row count of each formula.</param>
    public void EvaluateBatch(
        ReadOnlySpan<MathBlockBatchFormula> formulas,
        ReadOnlySpan<ReadOnlyMemory<float>> columns,
        int rowCount,
        ReadOnlySpan<Memory<float>> outputValues,
        ReadOnlySpan<Memory<byte>> outputValidMasks,
        Span<int> validCounts)
    {
        ArgumentOutOfRangeException.ThrowIfNegative(rowCount);
        if (outputValues.Length < formulas.Length || outputValidMasks.Length < formulas.Length || validCounts.Length < formulas.Length)
            throw new ArgumentException("Output spans must have at least as many entries as formulas.", nameof(outputValues));

        var maxSteps = 0;
        for (var index = 0; index < formulas.Length; index++)
        {
            var formula = formulas[index];
            ArgumentNullException.ThrowIfNull(formula);
            if (formula.StepCount > maxSteps)
                maxSteps = formula.StepCount;
        }

        EnsureCapacity(rowCount, maxSteps);
        cachedPrefixLength = 0;
        cachedRowCount = rowCount;

        for (var index = 0; index < formulas.Length; index++)
        {
            var formula = formulas[index];
            var values = outputValues[index].Span;
            var validMask = outputValidMasks[index].Span;
            ValidateInputs(formula, columns, rowCount, values.Length);
            if (validMask.Length < rowCount)
                throw new ArgumentException($"Validity mask buffer {index} is shorter than rowCount.", nameof(outputValidMasks));

            var sharedPrefix = ComputeSharedPrefixLength(formula, rowCount);
            EvaluateFormulaCore(formula, columns, rowCount, values[..rowCount], sharedPrefix, materializeAll: true);
            UpdateCachedPrefix(formula, rowCount);
            validCounts[index] = ExtractValidBytes(values[..rowCount], validMask[..rowCount]);
        }
    }

    /// <summary>Evaluates a list of formulas over shared columns directly into packed fire bitsets with prefix sharing.</summary>
    /// <param name="formulas">The list of formulas to evaluate.</param>
    /// <param name="columns">The shared input columns.</param>
    /// <param name="rowCount">The number of rows to evaluate.</param>
    /// <param name="cutoffs">One scalar cutoff per formula.</param>
    /// <param name="sides">One comparison side per formula.</param>
    /// <param name="outputFireBits">One destination packed bitset buffer per formula.</param>
    /// <param name="fireCounts">Destination span receiving the firing row count of each formula.</param>
    public void EvaluateBatchFireBits(
        ReadOnlySpan<MathBlockBatchFormula> formulas,
        ReadOnlySpan<ReadOnlyMemory<float>> columns,
        int rowCount,
        ReadOnlySpan<float> cutoffs,
        ReadOnlySpan<MathBlockBatchComparisonSide> sides,
        ReadOnlySpan<Memory<ulong>> outputFireBits,
        Span<int> fireCounts)
    {
        ArgumentOutOfRangeException.ThrowIfNegative(rowCount);
        if (cutoffs.Length < formulas.Length || sides.Length < formulas.Length
            || outputFireBits.Length < formulas.Length || fireCounts.Length < formulas.Length)
            throw new ArgumentException("Batch cutoff, side, and output spans must cover all formulas.", nameof(outputFireBits));

        var requiredWords = RequiredBitsetWords(rowCount);
        var maxSteps = 0;
        for (var index = 0; index < formulas.Length; index++)
        {
            var formula = formulas[index];
            ArgumentNullException.ThrowIfNull(formula);
            if (formula.StepCount > maxSteps)
                maxSteps = formula.StepCount;
        }

        EnsureCapacity(rowCount, maxSteps);
        cachedPrefixLength = 0;
        cachedRowCount = rowCount;
        var output = fireScratch.AsSpan(0, rowCount);

        for (var index = 0; index < formulas.Length; index++)
        {
            var formula = formulas[index];
            var fireBits = outputFireBits[index].Span;
            ValidateInputs(formula, columns, rowCount, rowCount);
            if (fireBits.Length < requiredWords)
                throw new ArgumentException($"Fire-bits buffer {index} is too short for rowCount.", nameof(outputFireBits));

            var sharedPrefix = ComputeSharedPrefixLength(formula, rowCount);
            EvaluateFormulaCore(formula, columns, rowCount, output, sharedPrefix, materializeAll: true);
            UpdateCachedPrefix(formula, rowCount);
            fireCounts[index] = ExtractFireBits(output, cutoffs[index], sides[index], fireBits[..requiredWords]);
        }
    }

    private ReadOnlySpan<ReadOnlyMemory<float>> WrapColumns(IReadOnlyList<float[]> columns)
    {
        ArgumentNullException.ThrowIfNull(columns);
        if (columnScratch.Length < columns.Count)
            columnScratch = new ReadOnlyMemory<float>[columns.Count];
        for (var index = 0; index < columns.Count; index++)
        {
            var column = columns[index];
            ArgumentNullException.ThrowIfNull(column);
            columnScratch[index] = column;
        }

        return columnScratch.AsSpan(0, columns.Count);
    }

    private static void ValidateInputs(
        MathBlockBatchFormula formula,
        ReadOnlySpan<ReadOnlyMemory<float>> columns,
        int rowCount,
        int outputLength)
    {
        ArgumentOutOfRangeException.ThrowIfNegative(rowCount);
        if (outputLength < rowCount)
            throw new ArgumentException("The output values span is shorter than rowCount.", nameof(outputLength));
        if (formula.MaxColumnIndex >= columns.Length)
            throw new ArgumentException($"Formula references column {formula.MaxColumnIndex}, but only {columns.Length} columns were provided.", nameof(columns));

        var steps = formula.StepSpan;
        for (var index = 0; index < steps.Length; index++)
        {
            var step = steps[index];
            if (step.Kind == MathBlockBatchStepKind.Column && columns[step.ColumnIndex].Length < rowCount)
                throw new ArgumentException($"Input column {step.ColumnIndex} has fewer than {rowCount} rows.", nameof(columns));
        }
    }

    private int ComputeSharedPrefixLength(MathBlockBatchFormula formula, int rowCount)
    {
        var shared = 0;
        if (cachedRowCount == rowCount && cachedPrefixLength > 0)
        {
            var steps = formula.StepSpan;
            var limit = System.Math.Min(cachedPrefixLength, formula.ResultStepIndex + MathBlockSampleSizes.Single);
            while (shared < limit && cachedPrefixSteps[shared] == steps[shared])
                shared++;
        }

        return shared;
    }

    private void UpdateCachedPrefix(MathBlockBatchFormula formula, int rowCount)
    {
        var count = formula.ResultStepIndex + MathBlockSampleSizes.Single;
        if (cachedPrefixSteps.Length < count)
            cachedPrefixSteps = new MathBlockBatchStep[count];
        formula.StepSpan[..count].CopyTo(cachedPrefixSteps);
        cachedPrefixLength = count;
        cachedRowCount = rowCount;
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private void EvaluateFormulaCore(
        MathBlockBatchFormula formula,
        ReadOnlySpan<ReadOnlyMemory<float>> columns,
        int rowCount,
        Span<float> finalOutput,
        int reusablePrefix,
        bool materializeAll)
    {
        var steps = formula.StepSpan;
        var opCodes = formula.OpCodes;
        var catalogKernels = formula.CatalogKernels;
        var catalogArities = formula.CatalogArities;
        var isWindowStep = formula.IsWindowStep;
        var needsMaterialized = formula.NeedsMaterializedBuffer;
        var resultIndex = formula.ResultStepIndex;

        if (reusablePrefix > resultIndex)
        {
            var resultStep = steps[resultIndex];
            if (MathBlockBatchFormula.IsZeroLagColumn(resultStep))
                MathBlockBatchRowKernels.SanitizeCopy(columns[resultStep.ColumnIndex].Span[..rowCount], finalOutput);
            else
                stepBuffers[resultIndex].AsSpan(0, rowCount).CopyTo(finalOutput);
        }
        else
        {
            var stepIndex = reusablePrefix;
            while (stepIndex <= resultIndex)
            {
                if (isWindowStep[stepIndex])
                {
                    var step = steps[stepIndex];
                    var dst = stepIndex == resultIndex && !materializeAll
                        ? finalOutput
                        : stepBuffers[stepIndex].AsSpan(0, rowCount);
                    var first = ResolveSeries(steps, columns, step.FirstOperand, rowCount);
                    var second = step.SecondOperand >= 0 ? ResolveSeries(steps, columns, step.SecondOperand, rowCount) : default;
                    MathBlockBatchWindowKernels.Execute(
                        opCodes[stepIndex],
                        first,
                        second,
                        rowCount,
                        step.WindowWidth,
                        step.Constant,
                        step.SecondaryConstant,
                        dst,
                        ref spearmanRing,
                        ref spearmanRanks);
                    if (stepIndex == resultIndex && materializeAll)
                        dst.CopyTo(finalOutput);
                    stepIndex++;
                }
                else
                {
                    var runStart = stepIndex;
                    while (stepIndex <= resultIndex && !isWindowStep[stepIndex])
                        stepIndex++;
                    var runEnd = stepIndex - MathBlockSampleSizes.Single;
                    RunFusedRowBlockRange(
                        steps,
                        opCodes,
                        catalogKernels,
                        catalogArities,
                        needsMaterialized,
                        columns,
                        rowCount,
                        runStart,
                        runEnd,
                        resultIndex,
                        materializeAll,
                        finalOutput);
                }
            }
        }
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private void RunFusedRowBlockRange(
        ReadOnlySpan<MathBlockBatchStep> steps,
        ReadOnlySpan<MathBlockBatchOpCode> opCodes,
        ReadOnlySpan<MathBlockRowKernel?> catalogKernels,
        ReadOnlySpan<int> catalogArities,
        ReadOnlySpan<bool> needsMaterialized,
        ReadOnlySpan<ReadOnlyMemory<float>> columns,
        int rowCount,
        int runStart,
        int runEnd,
        int resultIndex,
        bool materializeAll,
        Span<float> finalOutput)
    {
        if (HasExecutableStepsInRange(steps, runStart, runEnd, resultIndex))
        {
            for (var rowStart = 0; rowStart < rowCount; rowStart += BlockRows)
            {
                var length = System.Math.Min(BlockRows, rowCount - rowStart);
                for (var index = runStart; index <= runEnd; index++)
                {
                    var step = steps[index];
                    if (MathBlockBatchFormula.IsZeroLagColumn(step))
                    {
                        if (index == resultIndex)
                        {
                            MathBlockBatchRowKernels.SanitizeCopy(
                                columns[step.ColumnIndex].Span.Slice(rowStart, length),
                                finalOutput.Slice(rowStart, length));
                        }
                    }
                    else
                    {
                        var writeToResult = index == resultIndex && !materializeAll;
                        var materialized = materializeAll || needsMaterialized[index];
                        var dst = writeToResult
                            ? finalOutput.Slice(rowStart, length)
                            : materialized
                                ? stepBuffers[index].AsSpan(rowStart, length)
                                : blockBuffers[index].AsSpan(0, length);

                        switch (step.Kind)
                        {
                            case MathBlockBatchStepKind.Column:
                                MathBlockBatchRowKernels.CopyColumnBlock(columns[step.ColumnIndex].Span, rowStart, length, step.Lag, dst);
                                break;
                            case MathBlockBatchStepKind.Constant:
                                MathBlockBatchRowKernels.FillConstant(step.Constant, dst);
                                break;
                            case MathBlockBatchStepKind.Operation:
                                var first = ResolveOperandBlock(steps, columns, step.FirstOperand, runStart, needsMaterialized, materializeAll, rowStart, length);
                                var second = step.SecondOperand >= 0
                                    ? ResolveOperandBlock(steps, columns, step.SecondOperand, runStart, needsMaterialized, materializeAll, rowStart, length)
                                    : default;
                                var third = step.ThirdOperand >= 0
                                    ? ResolveOperandBlock(steps, columns, step.ThirdOperand, runStart, needsMaterialized, materializeAll, rowStart, length)
                                    : default;
                                MathBlockBatchRowKernels.ExecuteRowOp(
                                    opCodes[index],
                                    catalogKernels[index],
                                    catalogArities[index],
                                    step.Constant,
                                    first,
                                    second,
                                    third,
                                    dst);
                                break;
                            default:
                                throw new ArgumentOutOfRangeException(nameof(steps), $"Unknown step kind '{step.Kind}'.");
                        }

                        if (index == resultIndex && materializeAll)
                            dst.CopyTo(finalOutput.Slice(rowStart, length));
                    }
                }
            }
        }
    }

    private static bool HasExecutableStepsInRange(
        ReadOnlySpan<MathBlockBatchStep> steps,
        int runStart,
        int runEnd,
        int resultIndex)
    {
        var hasWork = false;
        for (var index = runStart; index <= runEnd && !hasWork; index++)
            hasWork = index == resultIndex || !MathBlockBatchFormula.IsZeroLagColumn(steps[index]);
        return hasWork;
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private ReadOnlySpan<float> ResolveSeries(
        ReadOnlySpan<MathBlockBatchStep> steps,
        ReadOnlySpan<ReadOnlyMemory<float>> columns,
        int operandIndex,
        int rowCount)
    {
        var operandStep = steps[operandIndex];
        return MathBlockBatchFormula.IsZeroLagColumn(operandStep)
            ? columns[operandStep.ColumnIndex].Span[..rowCount]
            : stepBuffers[operandIndex].AsSpan(0, rowCount);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private ReadOnlySpan<float> ResolveOperandBlock(
        ReadOnlySpan<MathBlockBatchStep> steps,
        ReadOnlySpan<ReadOnlyMemory<float>> columns,
        int operandIndex,
        int runStart,
        ReadOnlySpan<bool> needsMaterialized,
        bool materializeAll,
        int rowStart,
        int length)
    {
        var operandStep = steps[operandIndex];
        if (MathBlockBatchFormula.IsZeroLagColumn(operandStep))
            return columns[operandStep.ColumnIndex].Span.Slice(rowStart, length);
        if (operandIndex < runStart || materializeAll || needsMaterialized[operandIndex])
            return stepBuffers[operandIndex].AsSpan(rowStart, length);
        return blockBuffers[operandIndex].AsSpan(0, length);
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static int ExtractValidBytes(ReadOnlySpan<float> values, Span<byte> validMask)
    {
        var count = 0;
        var index = 0;
        var lanes = Vector256<float>.Count;
        var blockRows = Vector256<byte>.Count;
        if (Vector256.IsHardwareAccelerated && values.Length >= blockRows)
        {
            var oneByte = Vector256.Create((byte)MathBlockSampleSizes.Single);
            var pairLanes = lanes * MathBlockSampleSizes.Pair;
            var tripleLanes = lanes * MathBlockSampleSizes.Triangle;
            fixed (float* pVal = values)
            fixed (byte* pMask = validMask)
            {
                var limit = values.Length - blockRows;
                for (; index <= limit; index += blockRows)
                {
                    var f0 = MathBlockBatchRowKernels.FiniteMask(Vector256.Load(pVal + index));
                    var f1 = MathBlockBatchRowKernels.FiniteMask(Vector256.Load(pVal + index + lanes));
                    var f2 = MathBlockBatchRowKernels.FiniteMask(Vector256.Load(pVal + index + pairLanes));
                    var f3 = MathBlockBatchRowKernels.FiniteMask(Vector256.Load(pVal + index + tripleLanes));
                    var maskBytes = Vector256.Narrow(Vector256.Narrow(f0, f1), Vector256.Narrow(f2, f3));
                    Vector256.Store(maskBytes & oneByte, pMask + index);
                    count += BitOperations.PopCount(Vector256.ExtractMostSignificantBits(maskBytes));
                }
            }
        }

        for (; index < values.Length; index++)
        {
            var valid = float.IsFinite(values[index]);
            validMask[index] = valid ? (byte)MathBlockSampleSizes.Single : (byte)0;
            if (valid)
                count++;
        }

        return count;
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static int ExtractValidBits(ReadOnlySpan<float> values, Span<ulong> validBits)
    {
        var count = 0;
        var fullWords = values.Length / BitsPerWord;

        if (Vector256.IsHardwareAccelerated && fullWords > 0)
        {
            var halfWordRows = Vector256<byte>.Count;
            fixed (float* pVal = values)
            fixed (ulong* pOut = validBits)
            {
                for (var wordIdx = 0; wordIdx < fullWords; wordIdx++)
                {
                    var pRow = pVal + (wordIdx * BitsPerWord);
                    var word = (ulong)ExtractFiniteBits32(pRow)
                        | ((ulong)ExtractFiniteBits32(pRow + halfWordRows) << halfWordRows);
                    pOut[wordIdx] = word;
                    count += BitOperations.PopCount(word);
                }
            }
        }
        else
        {
            fullWords = 0;
        }

        var rowStart = fullWords * BitsPerWord;
        for (var wordIdx = fullWords; wordIdx < validBits.Length; wordIdx++)
        {
            var word = 0UL;
            var limit = System.Math.Min(BitsPerWord, values.Length - rowStart);
            for (var bit = 0; bit < limit; bit++)
            {
                if (float.IsFinite(values[rowStart + bit]))
                    word |= 1UL << bit;
            }

            validBits[wordIdx] = word;
            count += BitOperations.PopCount(word);
            rowStart += BitsPerWord;
        }

        return count;
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static uint ExtractFiniteBits32(float* pVal)
    {
        var lanes = Vector256<float>.Count;
        var b0 = Vector256.ExtractMostSignificantBits(Vector256.AsSingle(MathBlockBatchRowKernels.FiniteMask(Vector256.Load(pVal))));
        var b1 = Vector256.ExtractMostSignificantBits(Vector256.AsSingle(MathBlockBatchRowKernels.FiniteMask(Vector256.Load(pVal + lanes))));
        var b2 = Vector256.ExtractMostSignificantBits(Vector256.AsSingle(MathBlockBatchRowKernels.FiniteMask(Vector256.Load(pVal + (lanes * MathBlockSampleSizes.Pair)))));
        var b3 = Vector256.ExtractMostSignificantBits(Vector256.AsSingle(MathBlockBatchRowKernels.FiniteMask(Vector256.Load(pVal + (lanes * MathBlockSampleSizes.Triangle)))));
        return b0 | (b1 << lanes) | (b2 << (lanes * MathBlockSampleSizes.Pair)) | (b3 << (lanes * MathBlockSampleSizes.Triangle));
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static int ExtractFireBits(
        ReadOnlySpan<float> values,
        float cutoff,
        MathBlockBatchComparisonSide side,
        Span<ulong> fireBits)
    {
        var count = 0;
        if (!float.IsFinite(cutoff))
        {
            fireBits.Clear();
        }
        else
        {
            count = side switch
            {
                MathBlockBatchComparisonSide.GreaterOrEqual => ExtractFireBitsCore<GreaterOrEqualSide>(values, cutoff, fireBits),
                MathBlockBatchComparisonSide.GreaterThan => ExtractFireBitsCore<GreaterThanSide>(values, cutoff, fireBits),
                MathBlockBatchComparisonSide.LessOrEqual => ExtractFireBitsCore<LessOrEqualSide>(values, cutoff, fireBits),
                MathBlockBatchComparisonSide.LessThan => ExtractFireBitsCore<LessThanSide>(values, cutoff, fireBits),
                _ => throw new ArgumentOutOfRangeException(nameof(side), $"Unknown comparison side '{side}'.")
            };
        }

        return count;
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static int ExtractFireBitsCore<TSide>(ReadOnlySpan<float> values, float cutoff, Span<ulong> fireBits)
        where TSide : struct, IComparisonSide
    {
        var count = 0;
        var fullWords = values.Length / BitsPerWord;
        var lanes = Vector256<float>.Count;

        if (Vector256.IsHardwareAccelerated && fullWords > 0)
        {
            var cutoffVec = Vector256.Create(cutoff);
            fixed (float* pVal = values)
            fixed (ulong* pOut = fireBits)
            {
                for (var wordIdx = 0; wordIdx < fullWords; wordIdx++)
                {
                    var rowBase = wordIdx * BitsPerWord;
                    var word = 0UL;
                    for (var chunk = 0; chunk < lanes; chunk++)
                    {
                        var v = Vector256.Load(pVal + rowBase + (chunk * lanes));
                        var fire = TSide.CompareVector(v, cutoffVec) & Vector256.AsSingle(MathBlockBatchRowKernels.FiniteMask(v));
                        word |= (ulong)Vector256.ExtractMostSignificantBits(fire) << (chunk * lanes);
                    }

                    pOut[wordIdx] = word;
                    count += BitOperations.PopCount(word);
                }
            }
        }
        else
        {
            fullWords = 0;
        }

        var rowStart = fullWords * BitsPerWord;
        for (var wordIdx = fullWords; wordIdx < fireBits.Length; wordIdx++)
        {
            var word = 0UL;
            var limit = System.Math.Min(BitsPerWord, values.Length - rowStart);
            for (var bit = 0; bit < limit; bit++)
            {
                var value = values[rowStart + bit];
                if (float.IsFinite(value) && TSide.CompareScalar(value, cutoff))
                    word |= 1UL << bit;
            }

            fireBits[wordIdx] = word;
            count += BitOperations.PopCount(word);
            rowStart += BitsPerWord;
        }

        return count;
    }

    private interface IComparisonSide
    {
        static abstract Vector256<float> CompareVector(Vector256<float> value, Vector256<float> cutoff);
        static abstract bool CompareScalar(float value, float cutoff);
    }

    private readonly struct GreaterOrEqualSide : IComparisonSide
    {
        public static Vector256<float> CompareVector(Vector256<float> value, Vector256<float> cutoff) =>
            Vector256.GreaterThanOrEqual(value, cutoff);
        public static bool CompareScalar(float value, float cutoff) => value >= cutoff;
    }

    private readonly struct GreaterThanSide : IComparisonSide
    {
        public static Vector256<float> CompareVector(Vector256<float> value, Vector256<float> cutoff) =>
            Vector256.GreaterThan(value, cutoff);
        public static bool CompareScalar(float value, float cutoff) => value > cutoff;
    }

    private readonly struct LessOrEqualSide : IComparisonSide
    {
        public static Vector256<float> CompareVector(Vector256<float> value, Vector256<float> cutoff) =>
            Vector256.LessThanOrEqual(value, cutoff);
        public static bool CompareScalar(float value, float cutoff) => value <= cutoff;
    }

    private readonly struct LessThanSide : IComparisonSide
    {
        public static Vector256<float> CompareVector(Vector256<float> value, Vector256<float> cutoff) =>
            Vector256.LessThan(value, cutoff);
        public static bool CompareScalar(float value, float cutoff) => value < cutoff;
    }
}
