
namespace Supprocom.MathBlocks;

public static partial class MathBlockPath
{
    /// <summary>Computes the <c>path.maximum-relative-decline@1</c> mathematical operation.</summary>
    public static float MaximumRelativeDecline(IReadOnlyList<float> values)
    {
        ArgumentNullException.ThrowIfNull(values);
        if (MathBlockSpans.TryGet(values, out var span))
            return MaximumRelativeDeclineSpan(span);

        var maximum = values[0];
        var decline = 0f;
        for (var index = 1; index < values.Count; index++)
        {
            maximum = Math.Max(maximum, values[index]);
            decline = Math.Max(decline, (maximum - values[index]) / maximum);
        }

        return decline;
    }

    // The span form of MaximumRelativeDecline, shared with the window kernels: the same running maximum in the same order.
    internal static float MaximumRelativeDeclineSpan(ReadOnlySpan<float> values)
    {
        var maximum = values[0];
        var decline = 0f;
        for (var index = 1; index < values.Length; index++)
        {
            maximum = Math.Max(maximum, values[index]);
            decline = Math.Max(decline, (maximum - values[index]) / maximum);
        }

        return decline;
    }
}
