
namespace Supprocom.MathBlocks;

internal static partial class MathBlockComplex
{
    /// <summary>Computes the <c>complex.natural-logarithm@1</c> mathematical operation.</summary>
    public static Complex NaturalLogarithm(Complex value) => new(MathBlockScalar.NaturalLogarithm(Magnitude(value)), Phase(value));
}
