
namespace Supprocom.MathBlocks;

internal static partial class MathBlockPath
{
    /// <summary>Computes the <c>path.reflected-cumulative-sum@1</c> mathematical operation.</summary>
    public static float[] ReflectedCumulativeSum(IReadOnlyList<float> increments)
    {
        ArgumentNullException.ThrowIfNull(increments);
        var result = new float[increments.Count];
        ReflectedCumulativeSumSpan(MathBlockSpans.AsSpan(increments), result);
        return result;
    }

    internal static void ReflectedCumulativeSumSpan(ReadOnlySpan<float> increments, Span<float> output)
    {
        var cumulative = 0f;
        var minimum = 0f;
        for (var index = 0; index < increments.Length; index++)
        {
            cumulative += increments[index];
            minimum = Math.Min(minimum, cumulative);
            output[index] = cumulative - minimum;
        }
    }
}
