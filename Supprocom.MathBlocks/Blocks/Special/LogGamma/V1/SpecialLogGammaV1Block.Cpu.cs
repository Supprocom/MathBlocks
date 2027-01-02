namespace Supprocom.MathBlocks;

internal static partial class MathBlockProbability
{
    /// <summary>Computes the <c>special.log-gamma@1</c> mathematical operation.</summary>
    public static float LogGamma(float value)
    {
        // The poles: a whole number at or below zero has no value. Without this test the result at a negative whole number would follow the sign of the
        // rounding error of pi times the value.
        if (value <= 0f && value == Math.Floor(value))
            return Math.NaN;
        if (value < 0.5f)
        {
            MathBlockTrace.RecordBranch(304);
            return MathBlockScalar.NaturalLogarithm(Math.PI) - MathBlockScalar.NaturalLogarithm(Math.Abs(MathBlockScalar.Sine(Math.PI * value))) - LogGamma(1f - value);
        }

        ReadOnlySpan<float> coefficients =
        [
            676.5203681218851f,
            -1259.1392167224028f,
            771.32342877765313f,
            -176.61502916214059f,
            12.507343278686905f,
            -0.13857109526572012f,
            9.9843695780195716e-6f,
            1.5056327351493116e-7f
        ];
        value -= 1f;
        var sum = 0.99999999999980993f;
        for (var index = 0; index < coefficients.Length; index++)
            sum += coefficients[index] / (value + index + 1f);
        var t = value + coefficients.Length - 0.5f;
        return 0.5f * MathBlockScalar.NaturalLogarithm(2f * Math.PI) + (value + 0.5f) * MathBlockScalar.NaturalLogarithm(t) - t + MathBlockScalar.NaturalLogarithm(sum);
    }
}
