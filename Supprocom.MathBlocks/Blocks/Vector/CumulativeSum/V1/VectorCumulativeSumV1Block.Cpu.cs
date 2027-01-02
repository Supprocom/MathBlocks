namespace Supprocom.MathBlocks;

internal static partial class MathBlockVectorMath
{
    /// <summary>Computes the <c>vector.cumulative-sum@1</c> mathematical operation.</summary>
    public static float[] CumulativeSum(IReadOnlyList<float> values)
    {
        ArgumentNullException.ThrowIfNull(values);
        var result = new float[values.Count];
        CumulativeSumSpan(MathBlockSpans.AsSpan(values), result);
        return result;
    }

    internal static void CumulativeSumSpan(ReadOnlySpan<float> values, Span<float> output)
    {
        var sum = 0f;
        for (var index = 0; index < values.Length; index++)
        {
            sum += values[index];
            output[index] = sum;
        }
    }
}
