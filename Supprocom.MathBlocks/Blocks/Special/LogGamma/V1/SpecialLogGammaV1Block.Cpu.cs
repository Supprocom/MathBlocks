namespace Supprocom.MathBlocks;

internal static partial class MathBlockProbability
{
    // UGG override: UGG7001
    // Why: the reflection formula serves the arguments below one half.
    private const float ReflectionPoint = 0.5f;

    /// <summary>Computes the <c>special.log-gamma@1</c> mathematical operation.</summary>
    public static float LogGamma(float value)
    {
        // The poles: a whole number at or below zero has no value. Without this test the result at a negative whole number would follow the sign of the
        // rounding error of pi times the value.
        if (value <= 0f && value == Math.Floor(value))
            return Math.NaN;
        if (value < ReflectionPoint)
            return MathBlockScalar.NaturalLogarithm(Math.PI) - MathBlockScalar.NaturalLogarithm(Math.Abs(MathBlockScalar.Sine(Math.PI * value))) - LogGamma(1f - value);
        value -= 1f;
        var sum = 0.99999999999980993f;
        for (var index = 0; index < lanczosCoefficients.Length; index++)
            sum += lanczosCoefficients[index] / (value + index + 1f);
        var t = value + lanczosCoefficients.Length - 0.5f;
        return 0.5f * MathBlockScalar.NaturalLogarithm(2f * Math.PI) + (value + 0.5f) * MathBlockScalar.NaturalLogarithm(t) - t + MathBlockScalar.NaturalLogarithm(sum);
    }
}
