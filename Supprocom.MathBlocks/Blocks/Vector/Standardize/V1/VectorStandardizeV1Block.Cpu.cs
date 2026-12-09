namespace Supprocom.MathBlocks;

public static partial class MathBlockVectorMath
{
    /// <summary>Computes the <c>vector.standardize@1</c> mathematical operation.</summary>
    public static float[] Standardize(IReadOnlyList<float> values)
    {
        ArgumentNullException.ThrowIfNull(values);
        if (MathBlockSpans.TryGet(values, out var span))
        {
            var standardized = new float[span.Length];
            StandardizeSpan(span, standardized);
            return standardized;
        }

        var mean = Mean(values);
        var variance = 0f;
        for (var index = 0; index < values.Count; index++)
        {
            var difference = values[index] - mean;
            variance += difference * difference;
        }

        variance /= values.Count;
        // A variance that overflows would divide every difference by an infinity and give zeros; every element is then NaN (invalid).
        var deviation = Math.IsFinite(variance) ? Math.Sqrt(variance) : Math.NaN;
        return Map(values, value => (value - mean) / deviation);
    }

    // The span form of Standardize: the same mean, variance and division, in the same order, into destination,
    // which must have the length of values. The public method and the window kernel both call it.
    internal static void StandardizeSpan(ReadOnlySpan<float> values, Span<float> destination)
    {
        var mean = SumSpan(values) / values.Length;
        var deviation = StandardizeDeviation(values, mean);
        for (var index = 0; index < destination.Length; index++)
            destination[index] = (values[index] - mean) / deviation;
    }

    // The deviation Standardize divides by: the square root of the population variance around mean, or NaN when
    // the variance is not finite.
    internal static float StandardizeDeviation(ReadOnlySpan<float> values, float mean)
    {
        var variance = 0f;
        for (var index = 0; index < values.Length; index++)
        {
            var difference = values[index] - mean;
            variance += difference * difference;
        }

        variance /= values.Length;
        return Math.IsFinite(variance) ? Math.Sqrt(variance) : Math.NaN;
    }

    // The same deviation, and the largest magnitude of the rounded numerators fl(values[i] - mean) that the
    // division uses. The maximum is Math.Max, which returns NaN when either operand is NaN, so one NaN numerator
    // anywhere makes maxNumerator NaN and it stays NaN (a plain "if (x > m)" would drop it).
    internal static float StandardizeDeviation(ReadOnlySpan<float> values, float mean, out float maxNumerator)
    {
        var variance = 0f;
        var largest = 0f;
        for (var index = 0; index < values.Length; index++)
        {
            var difference = values[index] - mean;
            variance += difference * difference;
            var magnitude = Math.Abs(difference);
            if (magnitude > largest)
                largest = magnitude;
        }

        maxNumerator = float.IsNaN(variance) ? Math.NaN : largest;
        variance /= values.Length;
        return Math.IsFinite(variance) ? Math.Sqrt(variance) : Math.NaN;
    }

    // True when every element fl(numerator / deviation) of a standardized window is finite, decided from the
    // largest numerator magnitude alone, with the same float division the elements use.
    //
    // Argument. Every element is e_i = fl(d_i / deviation), d_i the rounded numerator fl(values[i] - mean), in
    // float. Float division is correctly rounded and rounding is symmetric, so |e_i| = fl(|d_i| / deviation).
    //  - deviation > 0 and finite: fl(|d| / deviation) is nondecreasing in |d|, so max |e_i| = fl(max |d_i| /
    //    deviation), which is finite exactly when every |e_i| is. A NaN numerator makes the maximum NaN
    //    (Math.Max propagates it) and e_i NaN; an overflowing numerator is inf in both.
    //  - deviation is 0: every e_i is +-inf or NaN (0 / 0), and so is maxNumerator / 0, so both say not finite.
    //  - deviation is NaN: every e_i and the quotient are NaN.
    //  - deviation is +inf: a finite numerator gives 0 in both, an inf numerator gives NaN in both.
    // So the quotient is finite exactly when the lift's whole standardized vector is finite.
    internal static bool StandardizedFinite(float maxNumerator, float deviation) =>
        Math.IsFinite(maxNumerator / deviation);

    // The last element of Standardize(values), and whether every element is finite, without standardizing the
    // other elements. The element is computed by the same expression as in StandardizeSpan, so its bits (signed
    // zero included) are the same.
    internal static bool StandardizeLast(ReadOnlySpan<float> values, out float last)
    {
        var mean = SumSpan(values) / values.Length;
        var deviation = StandardizeDeviation(values, mean, out var maxNumerator);
        last = (values[^1] - mean) / deviation;
        return StandardizedFinite(maxNumerator, deviation);
    }
}
