namespace Supprocom.MathBlocks;

internal static partial class MathBlockVectorMath
{
    /// <summary>Computes the <c>sequence.exponential-moving-average@1</c> mathematical operation.</summary>
    public static float[] ExponentialMovingAverage(IReadOnlyList<float> values, float alpha)
    {
        ArgumentNullException.ThrowIfNull(values);
        var result = new float[values.Count];
        // An empty series fails here, with the list's own exception.
        result[0] = values[0];
        ExponentialMovingAverageSpan(MathBlockSpans.AsSpan(values), alpha, result);
        return result;
    }

    internal static void ExponentialMovingAverageSpan(ReadOnlySpan<float> values, float alpha, Span<float> output)
    {
        output[0] = values[0];
        var complement = 1f - alpha;
        for (var index = 1; index < values.Length; index++)
            output[index] = alpha * values[index] + complement * output[index - 1];
    }
}
