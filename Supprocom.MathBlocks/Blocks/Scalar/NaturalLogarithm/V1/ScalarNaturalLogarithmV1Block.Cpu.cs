using System.Runtime.CompilerServices;

namespace Supprocom.MathBlocks;

internal static partial class MathBlockScalar
{
    /// <summary>Computes the <c>scalar.natural-logarithm@1</c> mathematical operation.</summary>
    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    public static float NaturalLogarithm(float value) => DeterministicNaturalLogarithm(value);
}
