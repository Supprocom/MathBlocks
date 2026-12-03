
namespace Supprocom.MathBlocks;

public static partial class MathBlockPath
{
    /// <summary>Computes the <c>path.zero-crossing-count@1</c> mathematical operation.</summary>
    public static int ZeroCrossingCount(IReadOnlyList<float> values)
    {
        ArgumentNullException.ThrowIfNull(values);
        if (MathBlockSpans.TryGet(values, out var span))
            return ZeroCrossingCountSpan(span);

        var count = 0;
        var previous = 0;
        for (var index = 0; index < values.Count; index++)
        {
            var current = Math.Sign(values[index]);
            if (current == 0)
                continue;
            if (previous != 0 && current != previous)
                count++;
            previous = current;
        }

        return count;
    }

    // The span form of ZeroCrossingCount, shared with the window kernels: the same sign scan in the same order.
    internal static int ZeroCrossingCountSpan(ReadOnlySpan<float> values)
    {
        var count = 0;
        var previous = 0;
        for (var index = 0; index < values.Length; index++)
        {
            var current = Math.Sign(values[index]);
            if (current == 0)
                continue;
            if (previous != 0 && current != previous)
                count++;
            previous = current;
        }

        return count;
    }
}
