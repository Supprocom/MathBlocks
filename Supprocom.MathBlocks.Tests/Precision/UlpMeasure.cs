namespace Supprocom.MathBlocks.Tests;

/// <summary>Measures the error of a double result against a high-precision reference in units in the last place.</summary>
internal static class UlpMeasure
{
    /// <summary>
    /// |result - reference| divided by the spacing of the doubles at the reference (2^(floor(log2 |reference|) - 52), not below 2^-1074).
    /// An infinite result counts as +-2^1024; a reference at or beyond 2^1024 needs an infinite result (error 0, else infinity). NaN gives infinity.
    /// </summary>
    public static double ErrorInUlps(double result, HighPrecisionValue reference)
    {
        if (double.IsNaN(result))
            return double.PositiveInfinity;
        var leading = reference.LeadingExponent;
        if (leading >= 1024)
            return double.IsInfinity(result) && double.IsPositive(result) == reference.Mantissa.Sign > 0 ? 0d : double.PositiveInfinity;
        var spacing = leading == int.MinValue ? -1074 : Math.Max(leading - 52, -1074);
        var value = double.IsInfinity(result)
            ? new HighPrecisionValue(double.IsPositiveInfinity(result) ? 1 : -1, 1024)
            : HighPrecisionValue.FromDouble(result);
        var difference = value.Subtract(reference);
        return Math.Abs(new HighPrecisionValue(difference.Mantissa, difference.Exponent - spacing).Approximate());
    }
}
