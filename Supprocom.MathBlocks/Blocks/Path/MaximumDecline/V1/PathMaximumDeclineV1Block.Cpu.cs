
namespace Supprocom.MathBlocks;

public static partial class MathBlockPath
{
    /// <summary>Computes the <c>path.maximum-decline@1</c> mathematical operation.</summary>
    public static float MaximumDecline(IReadOnlyList<float> values)
    {
        ArgumentNullException.ThrowIfNull(values);
        if (MathBlockSpans.TryGet(values, out var span))
            return MaximumDeclineSpan(span);

        var maximum = values[0];
        var decline = 0f;
        for (var index = 1; index < values.Count; index++)
        {
            maximum = Math.Max(maximum, values[index]);
            decline = Math.Max(decline, maximum - values[index]);
        }

        return decline;
    }

    // The span form of MaximumDecline, shared with the window kernels: the same running maximum in the same order.
    internal static float MaximumDeclineSpan(ReadOnlySpan<float> values)
    {
        var maximum = values[0];
        var decline = 0f;
        for (var index = 1; index < values.Length; index++)
        {
            maximum = Math.Max(maximum, values[index]);
            decline = Math.Max(decline, maximum - values[index]);
        }

        return decline;
    }
}
