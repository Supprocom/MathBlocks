using System.Runtime.InteropServices;

namespace Supprocom.MathBlocks;

// The masked form of a window.* source: window-masked.<source> with inputs (series..., presence, params..., width,
// maxMissing, fill) and its validity sibling without fill. Row t >= width - 1 gathers the present slots of the window
// ending at t, in order, and evaluates the source on them, the same function in the same order as the unmasked lift.
// With every slot present and maxMissing 0 the gathered window is the window, so each row equals the unmasked row.
// A row is invalid (fill, false) when slot t is absent, when more than maxMissing slots of the window are absent, or
// when the source result is invalid. The single presence input is the mask of the row frame, shared by every series.
// An index source (vector.arg-minimum, vector.arg-maximum) returns its index mapped back to the window offset of the
// gathered slot. All other sources see the gathered values as a shorter, contiguous series.
internal sealed class MathBlockMaskedWindowForm
{
    private readonly MathBlockWindowForm lifted;
    private readonly int seriesCount;
    private readonly bool mapsIndex;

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
        FormTypeResolver = ResolveFormType;
        ValidityTypeResolver = ResolveValidityType;
    }

    internal MathBlockWindowForm Lifted => lifted;

    internal MathBlockTypeResolver FormTypeResolver { get; }

    internal MathBlockTypeResolver ValidityTypeResolver { get; }

    internal int FormArity => lifted.SourceArity + 4;

    internal int ValidityArity => lifted.SourceArity + 3;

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

    internal MathBlockValue EvaluateForm(IReadOnlyList<MathBlockValue> inputs)
    {
        var type = FormTypeResolver(MathBlockCollectionPrimitives.Map(inputs, input => input.Type));
        if (!TryResolveExtent(inputs, type, out var count, out var width, out var maxMissing, out var invalid))
            return invalid;
        var values = new float[count];
        Run(inputs, count, width, maxMissing, inputs[WidthIndex + 2].AsScalar(), values, null);
        return MathBlockValue.Vector(values, type.Unit, true);
    }

    internal MathBlockValue EvaluateValidity(IReadOnlyList<MathBlockValue> inputs)
    {
        var type = ValidityTypeResolver(MathBlockCollectionPrimitives.Map(inputs, input => input.Type));
        if (!TryResolveExtent(inputs, type, out var count, out var width, out var maxMissing, out var invalid))
            return invalid;
        var valid = new bool[count];
        Run(inputs, count, width, maxMissing, 0f, null, valid);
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
        bool[]? valid)
    {
        var source = lifted.Source;
        var presence = inputs[seriesCount].AsBooleanVector().ToArray();
        var presenceBytes = MemoryMarshal.Cast<bool, byte>(presence.AsSpan());
        var offsets = new int[width];
        var floatSeries = new float[]?[seriesCount];
        var flagSeries = new bool[]?[seriesCount];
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
                flagSeries[index] = inputs[index].AsBooleanVector().ToArray();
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
            if (presence[end])
            {
                var gathered = Positions(presenceBytes, start, width, offsets);
                if (MathBlockMaskedGather.IsAdmissible(true, width, gathered, maxMissing))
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
                            GatherFlags(
                                MemoryMarshal.Cast<bool, byte>(flagSeries[index]!.AsSpan()),
                                start,
                                offsets,
                                gathered,
                                MemoryMarshal.Cast<bool, byte>(buffer.AsSpan()));
                        }
                        windowInputs[index] = wrapped[index][gathered];
                    }
                    var result = source.Evaluate(windowInputs);
                    if (result.IsValid)
                    {
                        if (lifted.Lift == MathBlockWindowLift.Scalar)
                        {
                            value = result.AsScalar();
                            if (mapsIndex)
                                value = OriginalOffset(offsets, gathered, (int)value);
                        }
                        else
                        {
                            value = result.AsVector()[gathered - 1];
                        }
                        computed = true;
                    }
                }
            }
            if (valid is not null)
                valid[end] = computed;
            if (values is not null)
                values[end] = computed ? value : fill;
        }
    }

    // The pointer-based core, pinned for one call.
    private static unsafe int Positions(ReadOnlySpan<byte> presence, int start, int width, int[] offsets)
    {
        fixed (byte* mask = presence)
        fixed (int* positions = offsets)
            return MathBlockMaskedGather.Positions(mask, start, width, positions);
    }

    private static unsafe void GatherValues(float[] values, int start, int[] offsets, int count, float[] scratch)
    {
        fixed (float* source = values)
        fixed (int* positions = offsets)
        fixed (float* target = scratch)
            MathBlockMaskedGather.GatherValues(source, start, positions, count, target);
    }

    private static unsafe void GatherFlags(ReadOnlySpan<byte> values, int start, int[] offsets, int count, Span<byte> scratch)
    {
        fixed (byte* source = values)
        fixed (int* positions = offsets)
        fixed (byte* target = scratch)
            MathBlockMaskedGather.GatherFlags(source, start, positions, count, target);
    }

    private static unsafe int OriginalOffset(int[] offsets, int count, int gathered)
    {
        fixed (int* positions = offsets)
            return MathBlockMaskedGather.OriginalOffset(positions, count, gathered);
    }
}
