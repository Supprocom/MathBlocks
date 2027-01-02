
namespace Supprocom.MathBlocks;

internal static partial class MathBlockPolynomial
{
    /// <summary>Computes the <c>polynomial.derivative@1</c> mathematical operation.</summary>
    public static float[] Derivative(IReadOnlyList<float> coefficients)
    {
        ArgumentNullException.ThrowIfNull(coefficients);
        var result = new float[Math.Max(coefficients.Count - 1, MathBlockSampleSizes.Single)];
        DerivativeSpan(MathBlockSpans.AsSpan(coefficients), result);
        return result;
    }

    internal static void DerivativeSpan(ReadOnlySpan<float> coefficients, Span<float> output)
    {
        // The derivative of a constant or empty polynomial is the single zero coefficient.
        output[0] = 0f;
        for (var index = 1; index < coefficients.Length; index++)
            output[index - 1] = index * coefficients[index];
    }
}
