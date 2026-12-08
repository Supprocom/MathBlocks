namespace Supprocom.MathBlocks;

public static partial class MathBlockStatistics
{
    /// <summary>Computes the <c>statistics.population-skewness@1</c> mathematical operation.</summary>
    public static float PopulationSkewness(IReadOnlyList<float> values)
    {
        ArgumentNullException.ThrowIfNull(values);
        if (MathBlockSpans.TryGet(values, out var span))
            return PopulationSkewnessSpan(span);

        var mean = MathBlockVectorMath.Mean(values);
        var second = 0f;
        var third = 0f;
        for (var index = 0; index < values.Count; index++)
        {
            var difference = values[index] - mean;
            var square = difference * difference;
            second += square;
            third += square * difference;
        }

        second /= values.Count;
        third /= values.Count;
        return third / MathBlockScalar.Power(second, 1.5f);
    }

    // The span form of PopulationSkewness, shared with the window kernels: the same accumulation in the same order.
    internal static float PopulationSkewnessSpan(ReadOnlySpan<float> span)
    {
        var mean = MathBlockVectorMath.SumSpan(span) / span.Length;
        var second = 0f;
        var third = 0f;
        for (var index = 0; index < span.Length; index++)
        {
            var difference = span[index] - mean;
            var square = difference * difference;
            second += square;
            third += square * difference;
        }

        second /= span.Length;
        third /= span.Length;
        return third / MathBlockScalar.Power(second, 1.5f);
    }

    // The span form of PopulationSkewness, shared with the window kernels: the same accumulation in the same order.
    internal static float PopulationSkewnessSpan(ReadOnlySpan<float> span)
    {
        var mean = MathBlockVectorMath.SumSpan(span) / span.Length;
        var second = 0f;
        var third = 0f;
        for (var index = 0; index < span.Length; index++)
        {
            var difference = span[index] - mean;
            var square = difference * difference;
            second += square;
            third += square * difference;
        }

        second /= span.Length;
        third /= span.Length;
        return third / Math.Pow(second, 1.5f);
    }
}
