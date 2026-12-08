namespace Supprocom.MathBlocks;

public static partial class MathBlockStatistics
{
    /// <summary>Computes the <c>statistics.population-excess-kurtosis@1</c> mathematical operation.</summary>
    public static float PopulationExcessKurtosis(IReadOnlyList<float> values)
    {
        ArgumentNullException.ThrowIfNull(values);
        if (MathBlockSpans.TryGet(values, out var span))
            return PopulationExcessKurtosisSpan(span);

        var mean = MathBlockVectorMath.Mean(values);
        var second = 0f;
        var fourth = 0f;
        for (var index = 0; index < values.Count; index++)
        {
            var difference = values[index] - mean;
            var square = difference * difference;
            second += square;
            fourth += square * square;
        }

        second /= values.Count;
        fourth /= values.Count;
        return fourth / (second * second) - 3f;
    }

    // The span form of PopulationExcessKurtosis, shared with the window kernels: the same accumulation in the same order.
    internal static float PopulationExcessKurtosisSpan(ReadOnlySpan<float> span)
    {
        var mean = MathBlockVectorMath.SumSpan(span) / span.Length;
        var second = 0f;
        var fourth = 0f;
        for (var index = 0; index < span.Length; index++)
        {
            var difference = span[index] - mean;
            var square = difference * difference;
            second += square;
            fourth += square * square;
        }

        second /= span.Length;
        fourth /= span.Length;
        return fourth / (second * second) - 3f;
    }
}
