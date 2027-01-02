
namespace Supprocom.MathBlocks;

internal static partial class MathBlockComplex
{
    /// <summary>Computes the <c>complex.divide@1</c> mathematical operation.</summary>
    public static Complex Divide(Complex left, Complex right)
    {
        // Products and sums of singles neither overflow nor underflow in doubles, so the squared magnitude of every single divisor is in range.
        double a = left.Real, b = left.Imaginary, c = right.Real, d = right.Imaginary;
        var reciprocal = 1.0 / (c * c + d * d);
        return new Complex((float)((a * c + b * d) * reciprocal), (float)((b * c - a * d) * reciprocal));
    }
}
