
namespace Supprocom.MathBlocks;

internal static partial class MathBlockComplex
{
    /// <summary>Computes the <c>complex.exponential@1</c> mathematical operation.</summary>
    public static Complex Exponential(Complex value)
    {
        var scale = MathBlockScalar.Exponential(value.Real);
        return new Complex(scale * MathBlockScalar.Cosine(value.Imaginary), scale * MathBlockScalar.Sine(value.Imaginary));
    }
}
