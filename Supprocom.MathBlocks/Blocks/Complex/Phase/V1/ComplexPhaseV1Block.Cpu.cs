
namespace Supprocom.MathBlocks;

internal static partial class MathBlockComplex
{
    /// <summary>Computes the <c>complex.phase@1</c> mathematical operation.</summary>
    public static float Phase(Complex value) => MathBlockScalar.ArcTangent2(value.Imaginary, value.Real);
}
