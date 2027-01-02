namespace Supprocom.MathBlocks;

// The operation of every masked expanding or recursive block and of its validity sibling, built over MathBlockMaskedWindow.Expanding.
// The inputs are the series, its presence, the parameters of the base operation, the window width W, the maximum missing K and, for the
// value form, the fill: EMA (alpha), cumulative sum (none), cumulative deviation (reference), hysteresis (lower, upper), reflected
// cumulative sum (none). The whole call is invalid when the lengths differ, when W is not an integer of at least 1, when K is not an
// integer with 0 <= K < W, or when a parameter leaves the base operation's domain (alpha outside (0, 1], lower not below upper).
// The output holds one row per series row: the value (or true) for a valid row and the fill (or false) otherwise.
internal static unsafe class MathBlockMaskedExpansion
{
    internal const int ExponentialMovingAverage = 0;
    internal const int CumulativeSum = 1;
    internal const int CumulativeDeviation = 2;
    internal const int Hysteresis = 3;
    internal const int ReflectedCumulativeSum = 4;

    // UGG override: UGG7001
    // Why: the fill value of the operation's own sample case, test data and no bound.
    private const float SampleFill = -1f;

    // UGG override: UGG7001
    // Why: a kind with more than one (1) parameter reads a second one.
    private const int FirstParameterCount = 1;

    [ThreadStatic]
    private static int[]? flagsScratch;

    [ThreadStatic]
    private static int[]? validScratch;

    [ThreadStatic]
    private static float[]? decayScratch;

    [ThreadStatic]
    private static float[]? valuesScratch;

    internal static MathBlockEvaluation RunInto(
        ReadOnlySpan<MathBlockValue> inputs,
        int kind,
        bool validity,
        Span<float> output)
    {
        var x = inputs[0].AsVector().Span;
        var present = inputs[1].AsBooleanVector().Span;
        var parameters = ParameterCount(kind);
        var first = parameters > 0 ? inputs[2].AsScalar() : 0f;
        var second = parameters > FirstParameterCount ? inputs[3].AsScalar() : 0f;
        var widthValue = inputs[2 + parameters].AsScalar();
        var missingValue = inputs[3 + parameters].AsScalar();
        var count = x.Length;
        if (!IsDomainValid(kind, count, present.Length, first, second, widthValue, missingValue))
            return new MathBlockEvaluation(false, present.Length == count ? count : 0, 0);
        if (count == 0)
            return new MathBlockEvaluation(true, 0, 0);

        var width = widthValue < (float)count + MathBlockSampleSizes.Single ? (int)widthValue : count + MathBlockSampleSizes.Single;
        var missing = missingValue < count ? (int)missingValue : count;
        var fill = validity ? 0f : inputs[4 + parameters].AsScalar();
        return ExecuteExpandingInto(kind, validity, x, present, count, first, second, width, missing, fill, output);
    }

    private static bool IsDomainValid(
        int kind,
        int count,
        int presentCount,
        float first,
        float second,
        float widthValue,
        float missingValue)
    {
        if (presentCount != count)
            return false;
        if (kind == ExponentialMovingAverage && !(first > 0f && first <= MathBlockBounds.UnitMaximum))
            return false;
        if (kind == Hysteresis && !(first < second))
            return false;
        if (!float.IsFinite(widthValue) || !(widthValue >= MathBlockBounds.UnitMinimum) || widthValue != Math.Truncate(widthValue))
            return false;
        return missingValue >= 0f && missingValue == Math.Truncate(missingValue) && missingValue < widthValue;
    }

    private static MathBlockEvaluation ExecuteExpandingInto(
        int kind,
        bool validity,
        ReadOnlySpan<float> x,
        ReadOnlySpan<bool> present,
        int count,
        float first,
        float second,
        int width,
        int missing,
        float fill,
        Span<float> output)
    {
        var flags = flagsScratch;
        if (flags is null || flags.Length < count)
            flagsScratch = flags = new int[count];
        for (var index = 0; index < count; index++)
            flags[index] = present[index] ? 1 : 0;

        var valid = validScratch;
        var validLength = validity ? count : 1;
        if (valid is null || valid.Length < validLength)
            validScratch = valid = new int[validLength];

        var decayTable = decayScratch;
        var decayLength = missing + 2;
        if (decayTable is null || decayTable.Length < decayLength)
            decayScratch = decayTable = new float[decayLength];

        var writeDirect = !validity && output.Length >= count;
        float[]? scratchValues = null;
        if (!writeDirect)
        {
            var needed = validity ? 1 : count;
            scratchValues = valuesScratch;
            if (scratchValues is null || scratchValues.Length < needed)
                valuesScratch = scratchValues = new float[needed];
        }

        int finite;
        fixed (float* seriesPointer = x)
        fixed (int* flagsPointer = flags)
        fixed (float* tablePointer = decayTable)
        fixed (float* directPointer = output)
        fixed (float* scratchPointer = scratchValues)
        fixed (int* validPointer = valid)
        {
            var targetPointer = writeDirect ? directPointer : scratchPointer;
            finite = MathBlockMaskedWindow.Expanding(
                kind, validity ? 1 : 0, seriesPointer, flagsPointer, count, first, second, width, missing, fill, tablePointer, targetPointer, validPointer);
        }

        if (finite == 0)
            return new MathBlockEvaluation(false, count, 0);

        MathBlockSpanKernels.RequireLength(output, count);
        if (validity)
        {
            for (var index = 0; index < count; index++)
                output[index] = valid[index] != 0 ? 1f : 0f;
        }
        else if (!writeDirect)
        {
            scratchValues.AsSpan(0, count).CopyTo(output);
        }

        return new MathBlockEvaluation(true, count, 0);
    }

    internal static MathBlockOperation Create(string identifier, int kind, bool validity)
    {
        MathBlockTypeResolver resolver = types => ResolveType(types, kind, validity);
        var sample = CreateSample(kind, validity);
        return MathBlockOperationFactory.Create(
            identifier,
            resolver,
            inputs => Evaluate(inputs, resolver, kind, validity),
            sample,
            CreateExpected(kind, validity),
            2e-6f,
            64);
    }

    private static int ParameterCount(int kind) => kind switch
    {
        Hysteresis => MathBlockSampleSizes.Pair,
        ExponentialMovingAverage or CumulativeDeviation => MathBlockSampleSizes.Single,
        _ => 0,
    };

    // The sample: four rows, the second absent; W = 2 and K = 1, so the gap holds the state, the first row is warm-up and the
    // last two rows are valid (the window of row 2 holds the one absent slot that K allows).
    private static MathBlockValue[] CreateSample(int kind, bool validity)
    {
        var inputs = new List<MathBlockValue>
        {
            MathBlockValue.Vector(kind == ReflectedCumulativeSum ? [-2f, 2f, 1f, 3f] : [1f, 2f, 3f, 4f]),
            MathBlockValue.BooleanVector([true, false, true, true])
        };
        switch (kind)
        {
            case ExponentialMovingAverage:
                inputs.Add(MathBlockValue.Scalar(0.5f));
                break;
            case CumulativeDeviation:
                inputs.Add(MathBlockValue.Scalar(1f));
                break;
            case Hysteresis:
                inputs.Add(MathBlockValue.Scalar(1.5f));
                inputs.Add(MathBlockValue.Scalar(3.5f));
                break;
        }

        inputs.Add(MathBlockValue.Scalar(2f));
        inputs.Add(MathBlockValue.Scalar(1f));
        if (!validity)
            inputs.Add(MathBlockValue.Scalar(kind == Hysteresis ? 0f : SampleFill));
        return [.. inputs];
    }

    private static MathBlockValue CreateExpected(int kind, bool validity)
    {
        if (validity)
            return MathBlockValue.BooleanVector([false, false, true, true]);
        var fill = kind == Hysteresis ? 0f : SampleFill;
        return kind switch
        {
            ExponentialMovingAverage => MathBlockValue.Vector([fill, fill, 2.5f, 3.25f]),
            CumulativeSum => MathBlockValue.Vector([fill, fill, 4f, 8f]),
            CumulativeDeviation => MathBlockValue.Vector([fill, fill, 2f, 5f]),
            Hysteresis => MathBlockValue.Vector([fill, fill, -1f, 1f]),
            _ => MathBlockValue.Vector([fill, fill, 1f, 4f]),
        };
    }

    private static MathBlockType ResolveType(IReadOnlyList<MathBlockType> types, int kind, bool validity)
    {
        MathBlockTypeRules.RequireKind(types[0], MathBlockValueKind.Vector);
        MathBlockTypeRules.RequireKind(types[1], MathBlockValueKind.BooleanVector);
        var parameters = ParameterCount(kind);
        for (var index = MathBlockSampleSizes.Pair; index < MathBlockSampleSizes.Pair + parameters; index++)
        {
            MathBlockTypeRules.RequireKind(types[index], MathBlockValueKind.Scalar);
            if (kind == ExponentialMovingAverage)
                MathBlockTypeRules.RequireDimensionless(types[index]);
            else if (types[index].Unit != types[0].Unit)
                throw new InvalidOperationException("The input units must be equal.");
        }

        for (var index = MathBlockSampleSizes.Pair + parameters; index < MathBlockSampleSizes.Pair + parameters + MathBlockSampleSizes.Pair; index++)
        {
            MathBlockTypeRules.RequireKind(types[index], MathBlockValueKind.Scalar);
            MathBlockTypeRules.RequireDimensionless(types[index]);
        }

        if (validity)
            return MathBlockType.BooleanVector(types[0].Rows);
        var fill = types[4 + parameters];
        MathBlockTypeRules.RequireKind(fill, MathBlockValueKind.Scalar);
        if (kind == Hysteresis)
        {
            MathBlockTypeRules.RequireDimensionless(fill);
            return MathBlockType.Vector(length: types[0].Rows);
        }

        if (fill.Unit != types[0].Unit)
            throw new InvalidOperationException("The fill unit must equal the series unit.");
        return MathBlockType.Vector(types[0].Unit, types[0].Rows);
    }

    private static MathBlockValue Evaluate(
        IReadOnlyList<MathBlockValue> inputs,
        MathBlockTypeResolver resolver,
        int kind,
        bool validity)
    {
        var x = inputs[0].AsVector();
        var present = inputs[1].AsBooleanVector();
        var parameters = ParameterCount(kind);
        var first = parameters > 0 ? inputs[2].AsScalar() : 0f;
        var second = parameters > FirstParameterCount ? inputs[3].AsScalar() : 0f;
        var widthValue = inputs[2 + parameters].AsScalar();
        var missingValue = inputs[3 + parameters].AsScalar();
        var count = x.Count;
        if (present.Count != count)
            return MathBlockOperationFactory.Invalid(resolver, inputs, "The series and its presence differ in length.");
        if (kind == ExponentialMovingAverage && !(first > 0f && first <= MathBlockBounds.UnitMaximum))
            return MathBlockOperationFactory.Invalid(resolver, inputs, "The smoothing input is outside the operation domain.");
        if (kind == Hysteresis && !(first < second))
            return MathBlockOperationFactory.Invalid(resolver, inputs, "The lower threshold must be less than the upper threshold.");
        if (!float.IsFinite(widthValue) || !(widthValue >= MathBlockBounds.UnitMinimum) || widthValue != Math.Truncate(widthValue))
            return MathBlockOperationFactory.Invalid(resolver, inputs, "The width is not an integer of at least 1.");
        if (!(missingValue >= 0f) || missingValue != Math.Truncate(missingValue) || !(missingValue < widthValue))
            return MathBlockOperationFactory.Invalid(resolver, inputs, "The maximum missing is not an integer below the width.");

        if (count == 0)
        {
            return validity
                ? MathBlockValue.BooleanVector([], true)
                : MathBlockValue.Vector([], kind == Hysteresis ? default : inputs[0].Type.Unit, true);
        }

        // A width of more than count + 1 rows leaves every row invalid (the seed is at row 0 or later) and a maximum missing of
        // count or more never fires, so both are limited, which keeps the arithmetic in int and the work bounded.
        var width = widthValue < (float)count + MathBlockSampleSizes.Single ? (int)widthValue : count + MathBlockSampleSizes.Single;
        var missing = missingValue < count ? (int)missingValue : count;
        var fill = validity ? 0f : inputs[4 + parameters].AsScalar();
        var flags = flagsScratch;
        if (flags is null || flags.Length < count)
            flagsScratch = flags = new int[count];
        var presence = present.Span;
        for (var index = 0; index < count; index++)
            flags[index] = presence[index] ? 1 : 0;

        var validLength = validity ? count : MathBlockSampleSizes.Single;
        var valid = validScratch;
        if (valid is null || valid.Length < validLength)
            validScratch = valid = new int[validLength];

        var decayLength = missing + MathBlockSampleSizes.Pair;
        var decayTable = decayScratch;
        if (decayTable is null || decayTable.Length < decayLength)
            decayScratch = decayTable = new float[decayLength];

        float[] values;
        if (validity)
        {
            var scratchValues = valuesScratch;
            if (scratchValues is null || scratchValues.Length < MathBlockSampleSizes.Single)
                valuesScratch = scratchValues = new float[MathBlockSampleSizes.Single];
            values = scratchValues;
        }
        else
        {
            values = new float[count];
        }

        int finite;
        fixed (float* seriesPointer = x.Span)
        fixed (int* flagsPointer = flags)
        fixed (float* tablePointer = decayTable)
        fixed (float* valuesPointer = values)
        fixed (int* validPointer = valid)
        {
            finite = MathBlockMaskedWindow.Expanding(
                kind, validity ? 1 : 0, seriesPointer, flagsPointer, count, first, second, width, missing, fill, tablePointer, valuesPointer, validPointer);
        }

        if (finite == 0)
            return MathBlockOperationFactory.Invalid(resolver, inputs, "The result contains a nonfinite value.");

        if (validity)
        {
            var rows = new bool[count];
            for (var index = 0; index < count; index++)
                rows[index] = valid[index] != 0;
            return MathBlockValue.BooleanVector(rows, true);
        }

        return MathBlockValue.Vector(values, kind == Hysteresis ? default : inputs[0].Type.Unit, true);
    }
}
