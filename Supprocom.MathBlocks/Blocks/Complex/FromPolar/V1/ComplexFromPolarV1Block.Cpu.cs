
namespace Supprocom.MathBlocks;

internal static partial class MathBlockComplex
{
    /// <summary>Computes the <c>complex.from-polar@1</c> mathematical operation.</summary>
    public static Complex FromPolar(float magnitude, float phase) => new(magnitude * MathBlockScalar.Cosine(phase), magnitude * MathBlockScalar.Sine(phase));
}
