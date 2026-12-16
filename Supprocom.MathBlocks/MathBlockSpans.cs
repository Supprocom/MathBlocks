using System.Runtime.InteropServices;

namespace Supprocom.MathBlocks;

// Reads the elements of a list as a span without copying when backed by contiguous storage, or copies any other
// IReadOnlyList<float> implementation once at entry into a per-thread reusable buffer so every operation has a
// single span loop with no duplicated per-index list loop.
internal static class MathBlockSpans
{
    [ThreadStatic]
    private static float[]? primaryScratch;

    [ThreadStatic]
    private static float[]? secondaryScratch;

    internal static ReadOnlySpan<float> AsSpan(IReadOnlyList<float> values) =>
        TryGet(values, out var span) ? span : CopyToScratch(values, ref primaryScratch);

    internal static ReadOnlySpan<float> AsSpanSecond(IReadOnlyList<float> values) =>
        TryGet(values, out var span) ? span : CopyToScratch(values, ref secondaryScratch);

    internal static bool TryGet(IReadOnlyList<float> values, out ReadOnlySpan<float> span)
    {
        switch (values)
        {
            case MathBlockVector vector:
                span = vector.Span;
                return true;
            case float[] array:
                span = array;
                return true;
            case List<float> list:
                span = CollectionsMarshal.AsSpan(list);
                return true;
            default:
                span = default;
                return false;
        }
    }

    private static ReadOnlySpan<float> CopyToScratch(IReadOnlyList<float> values, ref float[]? scratch)
    {
        var count = values.Count;
        if (count == 0)
            return ReadOnlySpan<float>.Empty;
        if (scratch is null || scratch.Length < count)
            scratch = new float[Math.Max(count, scratch is null ? 64 : scratch.Length * 2)];
        for (var index = 0; index < count; index++)
            scratch[index] = values[index];
        return scratch.AsSpan(0, count);
    }
}
