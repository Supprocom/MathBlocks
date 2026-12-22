namespace Supprocom.MathBlocks;

public static partial class MathBlockVectorMath
{
    /// <summary>Computes the <c>vector.standardize@1</c> mathematical operation.</summary>
    public static float[] Standardize(IReadOnlyList<float> values)
    {
        ArgumentNullException.ThrowIfNull(values);
        var span = MathBlockSpans.AsSpan(values);
        var standardized = new float[span.Length];
        StandardizeSpan(span, standardized);
        return standardized;
    }

    // The span form of Standardize: the mean, variance and division of the values scaled by MathBlockSquareScale, into
    // destination, which must have the length of values. The result has no unit of the values, so nothing is scaled back.
    // The public method and the window kernel both call it.
    internal static void StandardizeSpan(ReadOnlySpan<float> values, Span<float> destination)
    {
        MathBlockSquareScale.Apply(values, destination);
        var mean = SumSpan(destination) / values.Length;
        var deviation = StandardizeDeviation(destination, mean);
        for (var index = 0; index < destination.Length; index++)
            destination[index] = (destination[index] - mean) / deviation;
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
    // zero included) are the same. The scaled values are in the thread's scratch.
    internal static bool StandardizeLast(ReadOnlySpan<float> values, out float last)
    {
        var scaled = MathBlockWindowScratch.Products(values.Length)[..values.Length];
        MathBlockSquareScale.Apply(values, scaled);
        var mean = SumSpan(scaled) / values.Length;
        var deviation = StandardizeDeviation(scaled, mean, out var maxNumerator);
        last = (scaled[^1] - mean) / deviation;
        return StandardizedFinite(maxNumerator, deviation);
    }
}
