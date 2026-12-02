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
// monotone deque over the present slots (MathBlockMaskedExtreme), with the bits of the gather path on every row.
internal sealed class MathBlockMaskedWindowForm
{
    private readonly MathBlockWindowForm lifted;
    private readonly int seriesCount;
    private readonly bool mapsIndex;
    private readonly bool slides;
    private readonly bool slidesMaximum;
    private readonly FoldKind fold;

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
        fold = lifted.Source.Identifier switch
        {
            "vector.sum" => FoldKind.Sum,
            "vector.mean" => FoldKind.Mean,
            "statistics.root-mean-square" => FoldKind.RootMeanSquare,
            "path.total-variation" => FoldKind.TotalVariation,
            _ => FoldKind.None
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

    // The masked inputs in the lifted form's layout: the presence and maxMissing inputs removed.
    private List<MathBlockType> ToLiftedTypes(IReadOnlyList<MathBlockType> types, bool withFill)
    {
        MathBlockTypeRules.RequireKind(types[seriesCount], MathBlockValueKind.BooleanVector);
        MathBlockTypeRules.RequireKind(types[WidthIndex + 1], MathBlockValueKind.Scalar);
        MathBlockTypeRules.RequireDimensionless(types[WidthIndex + 1]);
        var result = new List<MathBlockType>(lifted.SourceArity + 2);
        for (var index = 0; index < lifted.SourceArity; index++)
            result.Add(types[index < seriesCount ? index : index + 1]);
        result.Add(types[WidthIndex]);
        if (withFill)
            result.Add(types[WidthIndex + 2]);
        return result;
    }

    private MathBlockType ResolveFormType(IReadOnlyList<MathBlockType> types) =>
        lifted.FormTypeResolver(ToLiftedTypes(types, withFill: true));

    private MathBlockType ResolveValidityType(IReadOnlyList<MathBlockType> types) =>
        lifted.ValidityTypeResolver(ToLiftedTypes(types, withFill: false));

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
        var presenceInts = ToInts(inputs[seriesCount].AsBooleanVector().Span);
        if (slide && slides)
            RunSliding(inputs[0].AsVector().Span, presenceInts, count, width, maxMissing, fill, values, valid);
        else if (fold != FoldKind.None && inputs[0].Type.Kind == MathBlockValueKind.Vector)
            RunFold(inputs[0].AsVector().Span, presenceInts, count, width, maxMissing, fill, values, valid);
        else
            RunGather(inputs, presenceInts, count, width, maxMissing, fill, values, valid);
    }

    // The sum, mean, root-mean-square and total-variation sources. Each is a compensated fold of its own window in window order, so a
    // running update would change bits; the gather path is kept, with the per-row allocation, the wrapped values and the source
    // evaluation taken out: the present slots go into one reused buffer and the source's own span function folds them.
    private unsafe void RunFold(
        ReadOnlySpan<float> series,
        int[] presenceInts,
        int count,
        int width,
        int maxMissing,
        float fill,
        float[]? values,
        bool[]? valid)
    {
        var offsets = new int[width];
        var gathered = new float[width];
        var products = new float[width];
        for (var row = 0; row < width - 1; row++)
        {
            if (values is not null)
                values[row] = fill;
        }
        fixed (float* x = series)
        fixed (int* mask = presenceInts)
        fixed (int* positions = offsets)
        fixed (float* buffer = gathered)
        {
            for (var end = width - 1; end < count; end++)
            {
                var computed = false;
                var value = fill;
                var present = MathBlockMaskedGather.Row(mask, end, width, maxMissing, positions);
                if (present >= 0)
                {
                    MathBlockMaskedGather.GatherValues(x, end - width + 1, positions, present, buffer);
                    var result = FoldWindow(gathered, products, present);
                    if (Math.IsFinite(result))
                    {
                        computed = true;
                        value = result;
                    }
                }
                if (valid is not null)
                    valid[end] = computed;
                if (values is not null)
                    values[end] = value;
            }
        }
    }

    // The source's value on the first count gathered values, with the source's own expressions (VectorMathBlocks Sum and Mean,
    // StatisticsRootMeanSquare through Dot, PathTotalVariation).
    private float FoldWindow(float[] gathered, float[] products, int count)
    {
        var window = gathered.AsSpan(0, count);
        switch (fold)
        {
            case FoldKind.Sum:
                return MathBlockVectorMath.SumSpan(window);
            case FoldKind.Mean:
                return MathBlockVectorMath.SumSpan(window) / count;
            case FoldKind.RootMeanSquare:
                for (var index = 0; index < count; index++)
                    products[index] = window[index] * window[index];
                return Math.Sqrt(MathBlockVectorMath.SumSpan(products.AsSpan(0, count)) / count);
            default:
                var result = 0f;
                for (var index = 1; index < count; index++)
                    result += Math.Abs(window[index] - window[index - 1]);
                return result;
        }
    }

    private enum FoldKind
    {
        None,
        Sum,
        Mean,
        RootMeanSquare,
        TotalVariation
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
        var rowValues = values ?? new float[1];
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
