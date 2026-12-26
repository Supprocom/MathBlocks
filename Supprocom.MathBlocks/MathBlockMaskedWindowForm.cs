namespace Supprocom.MathBlocks;

// The masked form of a window.* source: window-masked.<source> with inputs (series..., presence, params..., width,
// maxMissing, fill) and its validity sibling without fill. Row t >= width - 1 gathers the present slots of the window
// ending at t, in order, and evaluates the source on them, the same function in the same order as the unmasked lift.
// With every slot present and maxMissing 0 the gathered window is the window, so each row equals the unmasked row.
// A row is invalid (fill, false) when slot t is absent, when more than maxMissing slots of the window are absent, or
// when the source result is invalid. The single presence input is the mask of the row frame, shared by every series.
// An index source (vector.arg-minimum, vector.arg-maximum) returns its index mapped back to the window offset of the
// gathered slot. All other sources see the gathered values as a shorter, contiguous series.
// The four sources of the extreme kernel (vector.minimum, maximum, arg-minimum, arg-maximum) do not gather: they slide a
// monotone deque over the present slots (MathBlockMaskedExtreme), with the bits of the gather path on every row. A source
// with a MathBlockWindowPresentKernel does not gather either: its kernel walks the presence, with the same bits.
// Median, quantile, interquartile range and median absolute deviation do not gather either: the present values enter and
// leave the set of ranks of the unmasked rows (MathBlockOrderRows), with the bits of the gather path on every row.
internal sealed class MathBlockMaskedWindowForm
{
    private readonly MathBlockWindowForm lifted;
    private readonly int seriesCount;
    private readonly bool mapsIndex;
    private readonly bool slides;
    private readonly bool slidesMaximum;
    // The MathBlockOrderStatistic kind of an order-statistic source, -1 for the others.
    private readonly int orderKind;

    internal MathBlockMaskedWindowForm(MathBlockWindowForm lifted)
    {
        this.lifted = lifted;
        for (var index = 0; index < lifted.SourceArity; index++)
        {
            if (lifted.IsSeries(index))
            {
                if (index != seriesCount)
                    throw new ArgumentException("The series inputs must come first.", nameof(lifted));
                seriesCount++;
            }
        }
        mapsIndex = string.Equals(lifted.Source.Identifier, "vector.arg-minimum", StringComparison.Ordinal) ||
            string.Equals(lifted.Source.Identifier, "vector.arg-maximum", StringComparison.Ordinal);
        // The extreme kernel's four sources slide over the present slots (MathBlockMaskedExtreme); every other source gathers.
        slides = string.Equals(lifted.Source.Identifier, "vector.minimum", StringComparison.Ordinal) ||
            string.Equals(lifted.Source.Identifier, "vector.maximum", StringComparison.Ordinal) || mapsIndex;
        slidesMaximum = string.Equals(lifted.Source.Identifier, "vector.maximum", StringComparison.Ordinal) ||
            string.Equals(lifted.Source.Identifier, "vector.arg-maximum", StringComparison.Ordinal);
        orderKind = lifted.Source.Identifier switch
        {
            "vector.median" or "vector.quantile" => MathBlockOrderStatistic.Quantile,
            "statistics.interquartile-range" => MathBlockOrderStatistic.InterquartileRange,
            "statistics.median-absolute-deviation" => MathBlockOrderStatistic.MedianAbsoluteDeviation,
            "statistics.pseudomedian" => MathBlockOrderStatistic.Pseudomedian,
            _ => -1
        };
        FormTypeResolver = ResolveFormType;
        ValidityTypeResolver = ResolveValidityType;
    }

    internal MathBlockWindowForm Lifted => lifted;

    internal MathBlockTypeResolver FormTypeResolver { get; }

    internal MathBlockTypeResolver ValidityTypeResolver { get; }

    internal int FormArity => lifted.SourceArity + 4;

    internal int ValidityArity => lifted.SourceArity + 3;

    // The signature of the form or of its validity sibling: the unmasked lift's window row, with the presence after the series and the
    // maximum missing before the fill added to the operands.
    internal MathBlockTypeSignature? CreateSignature(string identity, bool validity)
    {
        if (lifted.CreateSignature(identity, validity) is not { } inner)
            return null;
        var operands = new List<MathBlockTypeOperand>(inner.Operands.Count + 2);
        for (var index = 0; index < inner.Operands.Count; index++)
        {
            if (index == seriesCount)
            {
                operands.Add(new MathBlockTypeOperand(
                    MathBlockTypeOperand.KindBit(MathBlockValueKind.BooleanVector), MathBlockTypeOperand.AnyUnit, false));
            }
            if (index == lifted.SourceArity + 1)
            {
                operands.Add(new MathBlockTypeOperand(
                    MathBlockTypeOperand.KindBit(MathBlockValueKind.Scalar), MathBlockTypeOperand.DimensionlessUnit, true));
            }
            operands.Add(inner.Operands[index]);
        }
        if (validity)
        {
            operands.Add(new MathBlockTypeOperand(
                MathBlockTypeOperand.KindBit(MathBlockValueKind.Scalar), MathBlockTypeOperand.DimensionlessUnit, true));
        }
        return new MathBlockTypeSignature(identity, MathBlockTypeRuleKind.MaskedWindowForm, inner.Parameters, operands);
    }

    private int WidthIndex => lifted.SourceArity + 1;

    [ThreadStatic]
    private static MathBlockType[][]? liftedTypeBuffers;

    [ThreadStatic]
    private static int[]? presenceScratch;

    [ThreadStatic]
    private static int[]? dequeScratch;

    [ThreadStatic]
    private static int[]? rowFlagsScratch;

    [ThreadStatic]
    private static int[]? offsetsScratch;

    [ThreadStatic]
    private static int[]? flagSourceScratch;

    [ThreadStatic]
    private static int[]? flagTargetScratch;

    [ThreadStatic]
    private static float[]? dummyFloatScratch;

    [ThreadStatic]
    private static float[]? rowOutValuesScratch;

    [ThreadStatic]
    private static bool[]? rowOutValidScratch;

    [ThreadStatic]
    private static bool[]? gatherOutValidScratch;

    [ThreadStatic]
    private static MathBlockValue[][]? windowInputLists;

    [ThreadStatic]
    private static MathBlockValue[][]? liftedInputLists;

    [ThreadStatic]
    private static float[]?[][]? gatheredFloatBuffers;

    [ThreadStatic]
    private static MathBlockValue[][]? gatheredFloatValues;

    [ThreadStatic]
    private static bool[]?[]? gatheredBoolBuffers;

    [ThreadStatic]
    private static MathBlockValue[]? gatheredBoolValues;

    internal MathBlockEvaluation RunInto(
        ReadOnlySpan<MathBlockValue> inputs,
        bool validityForm,
        Span<float> output,
        MathBlockDomainContext context)
    {
        var count = inputs[seriesCount].AsBooleanVector().Count;
        for (var index = 0; index < seriesCount; index++)
        {
            var length = inputs[index].Type.Kind == MathBlockValueKind.Vector
                ? inputs[index].AsVector().Count
                : inputs[index].AsBooleanVector().Count;
            if (length != count)
                return new MathBlockEvaluation(false, 0, context.NonConverged);
        }

        var width = VectorMathBlocks.RequirePositiveInteger(inputs[WidthIndex].AsScalar());
        var missing = inputs[WidthIndex + 1].AsScalar();
        if (missing < 0f || missing >= width || missing != Math.Truncate(missing))
            throw new ArgumentOutOfRangeException(nameof(inputs), "maxMissing must be an integer with 0 <= maxMissing < width.");
        var maxMissing = (int)missing;
        if (width > count)
            return new MathBlockEvaluation(false, count, context.NonConverged);

        var fill = validityForm ? 0f : inputs[WidthIndex + 2].AsScalar();
        MathBlockSpanKernels.RequireLength(output, count);

        var presenceSpan = inputs[seriesCount].AsBooleanVector().Span;
        if (presenceSpan.IndexOf(false) < 0 && lifted.Kernel is { } directKernel)
        {
            RunLiftedInto(directKernel, inputs, count, width, fill, validityForm, output);
            return new MathBlockEvaluation(true, count, context.NonConverged);
        }

        var presenceInts = GrowInt(ref presenceScratch, count);
        for (var index = 0; index < count; index++)
            presenceInts[index] = presenceSpan[index] ? 1 : 0;

        if (lifted.Kernel is MathBlockWindowPresentKernel kernel)
            RunPresentInto(kernel, inputs, presenceInts.AsSpan(0, count), width, maxMissing, fill, validityForm, output);
        else if (slides)
            RunSlidingInto(inputs[0].AsVector().Span, presenceInts, count, width, maxMissing, fill, validityForm, output);
        else if (orderKind >= 0)
        {
            var rowValid = validityForm ? GrowBool(ref rowOutValidScratch, count).AsSpan(0, count) : default;
            RunOrder(
                inputs[0].AsVector().Span, presenceInts.AsSpan(0, count),
                lifted.SourceArity > seriesCount ? inputs[seriesCount + 1].AsScalar() : 0.5f, width, maxMissing, fill,
                validityForm ? default : output[..count], rowValid);
            for (var row = 0; row < rowValid.Length; row++)
                output[row] = rowValid[row] ? 1f : 0f;
        }
        else
        {
            var rowValid = validityForm ? GrowBool(ref rowOutValidScratch, count).AsSpan(0, count) : default;
            RunGatherInto(inputs, presenceInts, count, width, maxMissing, fill, validityForm ? default : output[..count], rowValid, validityForm);
            for (var row = 0; row < rowValid.Length; row++)
                output[row] = rowValid[row] ? 1f : 0f;
        }

        return new MathBlockEvaluation(true, count, context.NonConverged);
    }

    // The kernels that walk the presence themselves, without a gather.
    private void RunPresentInto(
        MathBlockWindowPresentKernel kernel,
        ReadOnlySpan<MathBlockValue> inputs,
        ReadOnlySpan<int> present,
        int width,
        int maxMissing,
        float fill,
        bool validityForm,
        Span<float> output)
    {
        var count = present.Length;
        var series = inputs[0].AsVector().Span;
        var parameter = lifted.SourceArity > 1 ? inputs[seriesCount + 1].AsScalar() : 0f;
        if (!validityForm)
        {
            kernel.RunPresent(series, parameter, present, width, maxMissing, fill, output[..count], default);
            return;
        }

        var rowValid = GrowBool(ref rowOutValidScratch, count).AsSpan(0, count);
        kernel.RunPresent(series, parameter, present, width, maxMissing, fill, default, rowValid);
        for (var row = 0; row < count; row++)
            output[row] = rowValid[row] ? 1f : 0f;
    }

    private unsafe void RunSlidingInto(
        ReadOnlySpan<float> series,
        int[] presenceInts,
        int count,
        int width,
        int maxMissing,
        float fill,
        bool validityForm,
        Span<float> output)
    {
        var deque = GrowInt(ref dequeScratch, width);
        var dummyValues = validityForm ? GrowFloat(ref dummyFloatScratch, 1) : null;
        var rowFlags = GrowInt(ref rowFlagsScratch, validityForm ? count : 1);
        fixed (float* x = series)
        fixed (int* mask = presenceInts)
        fixed (int* ring = deque)
        fixed (float* directTarget = output)
        fixed (float* dummyTarget = dummyValues)
        fixed (int* flags = rowFlags)
        {
            var target = validityForm ? dummyTarget : directTarget;
            MathBlockMaskedExtreme.Rows(
                x, mask, width, maxMissing, slidesMaximum, mapsIndex, 0, count, ring, fill, validityForm, target, flags);
        }

        if (validityForm)
        {
            for (var row = 0; row < count; row++)
                output[row] = rowFlags[row] != 0 ? 1f : 0f;
        }
    }

    private void RunGatherInto(
        ReadOnlySpan<MathBlockValue> inputs,
        int[] presenceInts,
        int count,
        int width,
        int maxMissing,
        float fill,
        Span<float> values,
        Span<bool> valid,
        bool validityForm)
    {
        var activeKernel = lifted.Kernel ?? throw new InvalidOperationException($"Window source '{lifted.Source.Identity}' has no span kernel.");
        var sourceArity = lifted.SourceArity;
        var offsets = GrowInt(ref offsetsScratch, width);
        var rowValues = GrowFloat(ref rowOutValuesScratch, width);
        var rowValid = GrowBool(ref gatherOutValidScratch, width);

        var windowInputs = RentListBuffer(ref windowInputLists, sourceArity);

        EnsureGatherTableCapacity(width);
        var firstIsVector = inputs[0].Type.Kind == MathBlockValueKind.Vector;
        var firstFloats = firstIsVector ? inputs[0].AsVector().Span : default;
        int[]? firstFlags = null;
        int[]? firstFlagTarget = null;
        if (!firstIsVector)
        {
            var boolSpan = inputs[0].AsBooleanVector().Span;
            firstFlags = GrowInt(ref flagSourceScratch, count);
            for (var index = 0; index < count; index++)
                firstFlags[index] = boolSpan[index] ? 1 : 0;
            firstFlagTarget = GrowInt(ref flagTargetScratch, width);
        }

        var secondFloats = seriesCount > 1 ? inputs[1].AsVector().Span : default;

        try
        {
            for (var index = seriesCount; index < sourceArity; index++)
                windowInputs[index] = inputs[index + 1];

            MathBlockWindowSliceKernel.FillPrefix(width - 1, fill, values, valid);

            for (var end = width - 1; end < count; end++)
            {
                var start = end - width + 1;
                var computed = false;
                var value = fill;
                var gathered = Row(presenceInts, end, width, maxMissing, offsets);
                if (gathered >= 0)
                {
                    PopulateGatheredInputs(
                        windowInputs,
                        firstIsVector,
                        firstFloats,
                        firstFlags,
                        firstFlagTarget,
                        secondFloats,
                        start,
                        offsets,
                        gathered);
                    computed = EvaluateGatheredKernel(activeKernel, windowInputs, gathered, rowValues, rowValid, fill, out value);
                }

                if (validityForm)
                    valid[end] = computed;
                else
                    values[end] = computed ? value : fill;
            }
        }
        finally
        {
            ReturnListBuffer(ref windowInputLists, windowInputs);
        }
    }

    private void PopulateGatheredInputs(
        MathBlockValue[] windowInputs,
        bool firstIsVector,
        ReadOnlySpan<float> firstFloats,
        int[]? firstFlags,
        int[]? firstFlagTarget,
        ReadOnlySpan<float> secondFloats,
        int start,
        int[] offsets,
        int gathered)
    {
        if (firstIsVector)
        {
            var buf0 = GetOrCreateGatheredFloat(0, gathered, out var val0);
            GatherValuesSpan(firstFloats, start, offsets, gathered, buf0);
            windowInputs[0] = val0;
        }
        else
        {
            var buf0 = GetOrCreateGatheredBool(gathered, out var val0);
            GatherFlags(firstFlags!, start, offsets, gathered, firstFlagTarget!);
            for (var slot = 0; slot < gathered; slot++)
                buf0[slot] = firstFlagTarget![slot] != 0;
            windowInputs[0] = val0;
        }

        if (seriesCount > 1)
        {
            var buf1 = GetOrCreateGatheredFloat(1, gathered, out var val1);
            GatherValuesSpan(secondFloats, start, offsets, gathered, buf1);
            windowInputs[1] = val1;
        }
    }

    private static bool EvaluateGatheredKernel(
        MathBlockWindowKernel activeKernel,
        MathBlockValue[] windowInputs,
        int gathered,
        float[] rowValues,
        bool[] rowValid,
        float fill,
        out float value)
    {
        value = fill;
        try
        {
            activeKernel.Run(
                null,
                windowInputs,
                gathered,
                gathered,
                0f,
                rowValues.AsSpan(0, gathered),
                rowValid.AsSpan(0, gathered));
            if (!rowValid[gathered - 1])
                return false;
            value = rowValues[gathered - 1];
            return true;
        }
        catch (Exception ex) when (ex is ArithmeticException or ArgumentOutOfRangeException or IndexOutOfRangeException)
        {
            return false;
        }
    }

    private static void EnsureGatherTableCapacity(int width)
    {
        var needed = width + 1;
        gatheredFloatBuffers ??= new float[]?[2][];
        gatheredFloatValues ??= new MathBlockValue[2][];
        for (var seriesIndex = 0; seriesIndex < 2; seriesIndex++)
        {
            if (gatheredFloatBuffers[seriesIndex] is null || gatheredFloatBuffers[seriesIndex].Length < needed)
            {
                var nextBuffers = new float[]?[needed];
                var nextValues = new MathBlockValue[needed];
                if (gatheredFloatBuffers[seriesIndex] is { } oldBuffers)
                {
                    oldBuffers.CopyTo(nextBuffers, 0);
                    gatheredFloatValues[seriesIndex].CopyTo(nextValues, 0);
                }
                gatheredFloatBuffers[seriesIndex] = nextBuffers;
                gatheredFloatValues[seriesIndex] = nextValues;
            }
        }

        if (gatheredBoolBuffers is null || gatheredBoolBuffers.Length < needed)
        {
            var nextBoolBuffers = new bool[]?[needed];
            var nextBoolValues = new MathBlockValue[needed];
            if (gatheredBoolBuffers is { } oldBools)
            {
                oldBools.CopyTo(nextBoolBuffers, 0);
                gatheredBoolValues!.CopyTo(nextBoolValues, 0);
            }
            gatheredBoolBuffers = nextBoolBuffers;
            gatheredBoolValues = nextBoolValues;
        }
    }

    private static float[] GetOrCreateGatheredFloat(int seriesIndex, int gathered, out MathBlockValue wrapped)
    {
        var buffers = gatheredFloatBuffers![seriesIndex];
        var values = gatheredFloatValues![seriesIndex];
        var buffer = buffers[gathered];
        if (buffer is null)
        {
            buffer = new float[gathered];
            buffers[gathered] = buffer;
            values[gathered] = MathBlockValue.Vector(buffer, default, true);
        }

        wrapped = values[gathered];
        return buffer;
    }

    private static bool[] GetOrCreateGatheredBool(int gathered, out MathBlockValue wrapped)
    {
        var buffer = gatheredBoolBuffers![gathered];
        if (buffer is null)
        {
            buffer = new bool[gathered];
            gatheredBoolBuffers[gathered] = buffer;
            gatheredBoolValues![gathered] = MathBlockValue.BooleanVector(buffer, true);
        }

        wrapped = gatheredBoolValues![gathered];
        return buffer;
    }

    private static unsafe void GatherValuesSpan(ReadOnlySpan<float> values, int start, int[] offsets, int count, float[] scratch)
    {
        fixed (float* source = values)
        fixed (int* positions = offsets)
        fixed (float* target = scratch)
            MathBlockMaskedGather.GatherValues(source, start, positions, count, target);
    }

    private static int[] GrowInt(ref int[]? slot, int length)
    {
        if (slot is null || slot.Length < length)
            slot = new int[length];
        return slot;
    }

    private static float[] GrowFloat(ref float[]? slot, int length)
    {
        if (slot is null || slot.Length < length)
            slot = new float[length];
        return slot;
    }

    private static bool[] GrowBool(ref bool[]? slot, int length)
    {
        if (slot is null || slot.Length < length)
            slot = new bool[length];
        return slot;
    }

    // The masked inputs in the lifted form's layout: the presence and maxMissing inputs removed.
    private MathBlockType ResolveWithLiftedTypes(IReadOnlyList<MathBlockType> types, bool withFill, MathBlockTypeResolver liftedResolver)
    {
        MathBlockTypeRules.RequireKind(types[seriesCount], MathBlockValueKind.BooleanVector);
        MathBlockTypeRules.RequireKind(types[WidthIndex + 1], MathBlockValueKind.Scalar);
        MathBlockTypeRules.RequireDimensionless(types[WidthIndex + 1]);
        var targetCount = lifted.SourceArity + (withFill ? 2 : 1);
        var buffers = liftedTypeBuffers ??= new MathBlockType[8][];
        MathBlockType[] buffer;
        if (targetCount < buffers.Length && buffers[targetCount] is { } cached)
        {
            buffers[targetCount] = null!;
            buffer = cached;
        }
        else
        {
            buffer = new MathBlockType[targetCount];
        }

        try
        {
            var write = 0;
            for (var index = 0; index < lifted.SourceArity; index++)
                buffer[write++] = types[index < seriesCount ? index : index + 1];
            buffer[write++] = types[WidthIndex];
            if (withFill)
                buffer[write] = types[WidthIndex + 2];
            return liftedResolver(buffer);
        }
        finally
        {
            for (var index = 0; index < buffer.Length; index++)
                buffer[index] = default;
            if (targetCount < buffers.Length)
                buffers[targetCount] = buffer;
        }
    }

    private MathBlockType ResolveFormType(IReadOnlyList<MathBlockType> types) =>
        ResolveWithLiftedTypes(types, withFill: true, lifted.FormTypeResolver);

    private MathBlockType ResolveValidityType(IReadOnlyList<MathBlockType> types) =>
        ResolveWithLiftedTypes(types, withFill: false, lifted.ValidityTypeResolver);

    internal MathBlockValue EvaluateForm(IReadOnlyList<MathBlockValue> inputs) => EvaluateFormMode(inputs, slide: true);

    // The gather path for every source: the reference the sliding path is proven against.
    internal MathBlockValue EvaluateFormGather(IReadOnlyList<MathBlockValue> inputs) => EvaluateFormMode(inputs, slide: false);

    internal MathBlockValue EvaluateValidity(IReadOnlyList<MathBlockValue> inputs) => EvaluateValidityMode(inputs, slide: true);

    internal MathBlockValue EvaluateValidityGather(IReadOnlyList<MathBlockValue> inputs) => EvaluateValidityMode(inputs, slide: false);

    private MathBlockValue EvaluateFormMode(IReadOnlyList<MathBlockValue> inputs, bool slide)
    {
        var type = FormTypeResolver(MathBlockCollectionPrimitives.Map(inputs, input => input.Type));
        if (!TryResolveExtent(inputs, type, out var count, out var width, out var maxMissing, out var invalid))
            return invalid;
        var values = new float[count];
        Run(inputs, count, width, maxMissing, inputs[WidthIndex + 2].AsScalar(), values, null, slide);
        return MathBlockValue.Vector(values, type.Unit, true);
    }

    private MathBlockValue EvaluateValidityMode(IReadOnlyList<MathBlockValue> inputs, bool slide)
    {
        var type = ValidityTypeResolver(MathBlockCollectionPrimitives.Map(inputs, input => input.Type));
        if (!TryResolveExtent(inputs, type, out var count, out var width, out var maxMissing, out var invalid))
            return invalid;
        var valid = new bool[count];
        Run(inputs, count, width, maxMissing, 0f, null, valid, slide);
        return MathBlockValue.BooleanVector(valid, true);
    }

    private bool TryResolveExtent(
        IReadOnlyList<MathBlockValue> inputs,
        MathBlockType type,
        out int count,
        out int width,
        out int maxMissing,
        out MathBlockValue invalid)
    {
        count = inputs[seriesCount].AsBooleanVector().Count;
        width = 0;
        maxMissing = 0;
        for (var index = 0; index < seriesCount; index++)
        {
            var length = inputs[index].Type.Kind == MathBlockValueKind.Vector
                ? inputs[index].AsVector().Count
                : inputs[index].AsBooleanVector().Count;
            if (length != count)
            {
                invalid = MathBlockValue.Invalid(type, "The window series and presence lengths differ.");
                return false;
            }
        }
        width = VectorMathBlocks.RequirePositiveInteger(inputs[WidthIndex].AsScalar());
        var missing = inputs[WidthIndex + 1].AsScalar();
        if (missing < 0f || missing >= width || missing != Math.Truncate(missing))
            throw new ArgumentOutOfRangeException(nameof(inputs), "maxMissing must be an integer with 0 <= maxMissing < width.");
        maxMissing = (int)missing;
        if (width > count)
        {
            invalid = MathBlockValue.Invalid(type, "The width is outside the sequence domain.");
            return false;
        }
        invalid = default;
        return true;
    }

    private void Run(
        IReadOnlyList<MathBlockValue> inputs,
        int count,
        int width,
        int maxMissing,
        float fill,
        float[]? values,
        bool[]? valid,
        bool slide)
    {
        var presenceSpan = inputs[seriesCount].AsBooleanVector().Span;
        if (slide && presenceSpan.IndexOf(false) < 0 && lifted.Kernel is { } directKernel)
        {
            RunLiftedFromList(directKernel, inputs, count, width, fill, values, valid);
            return;
        }

        int[] presenceInts;
        if (slide)
        {
            presenceInts = GrowInt(ref presenceScratch, count);
            for (var index = 0; index < count; index++)
                presenceInts[index] = presenceSpan[index] ? 1 : 0;
        }
        else
        {
            presenceInts = ToInts(presenceSpan);
        }

        // slide false is the gather reference: the source's own operation on the present values of each window.
        if (slide && lifted.Kernel is MathBlockWindowPresentKernel kernel)
        {
            var parameter = lifted.SourceArity > 1 ? inputs[seriesCount + 1].AsScalar() : 0f;
            kernel.RunPresent(inputs[0].AsVector().Span, parameter, presenceInts.AsSpan(0, count), width, maxMissing, fill, values, valid);
        }
        else if (slide && slides)
            RunSlidingFast(inputs[0].AsVector().Span, presenceInts, count, width, maxMissing, fill, values, valid);
        else if (slide && orderKind >= 0)
            RunOrder(
                inputs[0].AsVector().Span, presenceInts.AsSpan(0, count),
                lifted.SourceArity > seriesCount ? inputs[seriesCount + 1].AsScalar() : 0.5f, width, maxMissing, fill, values, valid);
        else if (slide && lifted.Kernel is not null)
        {
            var inputArray = RentListBuffer(ref liftedInputLists, inputs.Count);
            try
            {
                for (var index = 0; index < inputs.Count; index++)
                    inputArray[index] = inputs[index];
                RunGatherInto(inputArray.AsSpan(0, inputs.Count), presenceInts, count, width, maxMissing, fill, values, valid, valid is not null);
            }
            finally
            {
                ReturnListBuffer(ref liftedInputLists, inputArray);
            }
        }
        else
            RunGather(inputs, presenceInts, count, width, maxMissing, fill, values, valid);
    }

    private void RunLiftedInto(
        MathBlockWindowKernel directKernel,
        ReadOnlySpan<MathBlockValue> inputs,
        int count,
        int width,
        float fill,
        bool validityForm,
        Span<float> output)
    {
        var withFill = !validityForm;
        var targetCount = lifted.SourceArity + (withFill ? 2 : 1);
        var buffer = RentListBuffer(ref liftedInputLists, targetCount);
        try
        {
            var write = 0;
            for (var index = 0; index < lifted.SourceArity; index++)
                buffer[write++] = inputs[index < seriesCount ? index : index + 1];
            buffer[write++] = inputs[WidthIndex];
            if (withFill)
                buffer[write] = inputs[WidthIndex + 2];
            var prepared = directKernel.Prepare(buffer);
            var rowValid = validityForm ? GrowBool(ref rowOutValidScratch, count).AsSpan(0, count) : default;
            directKernel.Run(prepared, buffer, count, width, fill, validityForm ? default : output[..count], rowValid);
            for (var row = 0; row < rowValid.Length; row++)
                output[row] = rowValid[row] ? 1f : 0f;
        }
        finally
        {
            ReturnListBuffer(ref liftedInputLists, buffer);
        }
    }

    private void RunLiftedFromList(
        MathBlockWindowKernel directKernel,
        IReadOnlyList<MathBlockValue> inputs,
        int count,
        int width,
        float fill,
        float[]? values,
        bool[]? valid)
    {
        var withFill = values is not null;
        var targetCount = lifted.SourceArity + (withFill ? 2 : 1);
        var buffer = RentListBuffer(ref liftedInputLists, targetCount);
        try
        {
            var write = 0;
            for (var index = 0; index < lifted.SourceArity; index++)
                buffer[write++] = inputs[index < seriesCount ? index : index + 1];
            buffer[write++] = inputs[WidthIndex];
            if (withFill)
                buffer[write] = inputs[WidthIndex + 2];
            var prepared = directKernel.Prepare(buffer);
            directKernel.Run(prepared, buffer, count, width, fill, values, valid);
        }
        finally
        {
            ReturnListBuffer(ref liftedInputLists, buffer);
        }
    }

    private unsafe void RunSlidingFast(
        ReadOnlySpan<float> series,
        int[] presenceInts,
        int count,
        int width,
        int maxMissing,
        float fill,
        float[]? values,
        bool[]? valid)
    {
        var deque = GrowInt(ref dequeScratch, width);
        var dummyValues = values is null ? GrowFloat(ref dummyFloatScratch, 1) : null;
        var rowFlags = GrowInt(ref rowFlagsScratch, valid is null ? 1 : count);
        fixed (float* x = series)
        fixed (int* mask = presenceInts)
        fixed (int* ring = deque)
        fixed (float* directTarget = values)
        fixed (float* dummyTarget = dummyValues)
        fixed (int* flags = rowFlags)
        {
            var target = values is null ? dummyTarget : directTarget;
            MathBlockMaskedExtreme.Rows(
                x, mask, width, maxMissing, slidesMaximum, mapsIndex, 0, count, ring, fill, valid is not null, target, flags);
        }

        if (valid is not null)
        {
            for (var row = 0; row < count; row++)
                valid[row] = rowFlags[row] != 0;
        }
    }

    private static MathBlockValue[] RentListBuffer(ref MathBlockValue[][]? pool, int length)
    {
        var lists = pool ??= new MathBlockValue[8][];
        if (length < lists.Length && lists[length] is { } cached)
        {
            lists[length] = null!;
            return cached;
        }

        return new MathBlockValue[length];
    }

    private static void ReturnListBuffer(ref MathBlockValue[][]? pool, MathBlockValue[] buffer)
    {
        for (var index = 0; index < buffer.Length; index++)
            buffer[index] = default;
        if (pool is not null && buffer.Length < pool.Length)
            pool[buffer.Length] = buffer;
    }

    private void RunGather(
        IReadOnlyList<MathBlockValue> inputs,
        int[] presenceInts,
        int count,
        int width,
        int maxMissing,
        float fill,
        float[]? values,
        bool[]? valid)
    {
        var source = lifted.Source;
        var offsets = new int[width];
        var floatSeries = new float[]?[seriesCount];
        var flagSeries = new int[]?[seriesCount];
        var flagTargets = new int[seriesCount][];
        // One buffer per series and gathered count, wrapped once; the gathered values are written into it per window.
        var floatBuffers = new float[seriesCount][][];
        var flagBuffers = new bool[seriesCount][][];
        var wrapped = new MathBlockValue[seriesCount][];
        var windowInputs = new MathBlockValue[source.Arity];
        for (var index = 0; index < source.Arity; index++)
        {
            if (index >= seriesCount)
            {
                windowInputs[index] = inputs[index + 1];
                continue;
            }
            wrapped[index] = new MathBlockValue[width + 1];
            if (inputs[index].Type.Kind == MathBlockValueKind.Vector)
            {
                floatSeries[index] = inputs[index].AsVector().ToArray();
                floatBuffers[index] = new float[width + 1][];
            }
            else
            {
                flagSeries[index] = ToInts(inputs[index].AsBooleanVector().ToArray());
                flagTargets[index] = new int[width];
                flagBuffers[index] = new bool[width + 1][];
            }
        }

        if (values is not null)
            for (var row = 0; row < width - 1; row++)
                values[row] = fill;
        for (var end = width - 1; end < count; end++)
        {
            var start = end - width + 1;
            var computed = false;
            var value = fill;
            var gathered = Row(presenceInts, end, width, maxMissing, offsets);
            if (gathered >= 0)
            {
                for (var index = 0; index < seriesCount; index++)
                {
                    if (floatSeries[index] is { } floats)
                    {
                        var buffer = floatBuffers[index][gathered];
                        if (buffer is null)
                        {
                            buffer = new float[gathered];
                            floatBuffers[index][gathered] = buffer;
                            wrapped[index][gathered] = MathBlockValue.Vector(buffer, inputs[index].Type.Unit, true);
                        }
                        GatherValues(floats, start, offsets, gathered, buffer);
                    }
                    else
                    {
                        var buffer = flagBuffers[index][gathered];
                        if (buffer is null)
                        {
                            buffer = new bool[gathered];
                            flagBuffers[index][gathered] = buffer;
                            wrapped[index][gathered] = MathBlockValue.BooleanVector(buffer, true);
                        }
                        // UGG override: UGG4003
                        // Why: a series with a flag target has its flag series; both are set together.
                        GatherFlags(flagSeries[index]!, start, offsets, gathered, flagTargets[index]);
                        for (var slot = 0; slot < gathered; slot++)
                            buffer[slot] = flagTargets[index][slot] != 0;
                    }
                    windowInputs[index] = wrapped[index][gathered];
                }
                var result = source.Evaluate(windowInputs);
                if (result.IsValid)
                {
                    if (lifted.Lift == MathBlockWindowLift.Scalar)
                    {
                        value = Result(mapsIndex ? 1 : 0, result.AsScalar(), offsets, gathered);
                    }
                    else
                    {
                        value = result.AsVector()[gathered - 1];
                    }
                    computed = true;
                }
            }
            if (valid is not null)
                valid[end] = computed;
            if (values is not null)
                values[end] = computed ? value : fill;
        }
    }

    // The order statistics over the present slots (MathBlockOrderRows). Only vector.quantile has a parameter; a probability
    // outside [0, 1] makes every row invalid, as for the source.
    private void RunOrder(
        ReadOnlySpan<float> series,
        ReadOnlySpan<int> presence,
        float probability,
        int width,
        int maxMissing,
        float fill,
        Span<float> values,
        Span<bool> valid)
    {
        if (probability is not (>= 0f and <= MathBlockBounds.UnitMaximum))
        {
            MathBlockWindowSliceKernel.FillPrefix(presence.Length, fill, values, valid);
            return;
        }

        MathBlockOrderRows.MaskedWindow(orderKind, series, presence, width, maxMissing, probability, fill, values, valid);
    }

    // The extreme kernel over the present slots: one pass of the shared sliding core.
    private unsafe void RunSliding(
        ReadOnlySpan<float> series,
        int[] presenceInts,
        int count,
        int width,
        int maxMissing,
        float fill,
        float[]? values,
        bool[]? valid)
    {
        var deque = new int[width];
        var rowValues = values ?? new float[MathBlockSampleSizes.Single];
        var rowFlags = new int[valid is null ? 1 : count];
        fixed (float* x = series)
        fixed (int* mask = presenceInts)
        fixed (int* ring = deque)
        fixed (float* target = rowValues)
        fixed (int* flags = rowFlags)
            MathBlockMaskedExtreme.Rows(
                x, mask, width, maxMissing, slidesMaximum, mapsIndex, 0, count, ring, fill, valid is not null, target, flags);
        if (valid is not null)
            for (var row = 0; row < count; row++)
                valid[row] = rowFlags[row] != 0;
    }

    private static int[] ToInts(ReadOnlySpan<bool> flags)
    {
        var result = new int[flags.Length];
        for (var index = 0; index < flags.Length; index++)
            result[index] = flags[index] ? 1 : 0;
        return result;
    }

    // The pointer-based core, pinned for one call.
    private static unsafe int Row(int[] presence, int end, int width, int maxMissing, int[] offsets)
    {
        fixed (int* mask = presence)
        fixed (int* positions = offsets)
            return MathBlockMaskedGather.Row(mask, end, width, maxMissing, positions);
    }

    private static unsafe void GatherValues(float[] values, int start, int[] offsets, int count, float[] scratch)
    {
        fixed (float* source = values)
        fixed (int* positions = offsets)
        fixed (float* target = scratch)
            MathBlockMaskedGather.GatherValues(source, start, positions, count, target);
    }

    private static unsafe void GatherFlags(int[] values, int start, int[] offsets, int count, int[] scratch)
    {
        fixed (int* source = values)
        fixed (int* positions = offsets)
        fixed (int* target = scratch)
            MathBlockMaskedGather.GatherFlags(source, start, positions, count, target);
    }

    private static unsafe float Result(int mapsIndex, float value, int[] offsets, int count)
    {
        fixed (int* positions = offsets)
            return MathBlockMaskedGather.Result(mapsIndex, value, positions, count);
    }
}
