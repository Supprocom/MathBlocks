
namespace Supprocom.MathBlocks;

public static partial class MathBlockComplex
{
    /// <summary>Computes the <c>complex.divide@1</c> mathematical operation.</summary>
    public static Complex Divide(Complex left, Complex right)
    {
        // The divisor and the dividend each have their own scale, from their larger part; the quotient of the scaled numbers is
        // moved by the difference of the two exponents.
        var leftPower = MathBlockSquareScale.Power(MathBlockSquareScale.Larger(MathBlockSquareScale.Larger(0f, left.Real), left.Imaginary));
        var rightPower = MathBlockSquareScale.Power(MathBlockSquareScale.Larger(MathBlockSquareScale.Larger(0f, right.Real), right.Imaginary));
        var leftScale = MathBlockSquareScale.OfPower(leftPower);
        var rightScale = MathBlockSquareScale.OfPower(rightPower);
        var a = left.Real * leftScale;
        var b = left.Imaginary * leftScale;
        var c = right.Real * rightScale;
        var d = right.Imaginary * rightScale;
        var denominator = c * c + d * d;
        // A divisor that is not finite would divide both parts by an infinity and give zeros; the result is not finite instead.
        if (!Math.IsFinite(denominator))
            return new Complex(Math.NaN, Math.NaN);
        return new Complex(
            Math.ScaleB((a * c + b * d) / denominator, rightPower - leftPower),
            Math.ScaleB((b * c - a * d) / denominator, rightPower - leftPower));
    }
}
