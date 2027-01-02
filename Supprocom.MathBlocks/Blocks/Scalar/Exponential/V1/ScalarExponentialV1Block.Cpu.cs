using System.Runtime.CompilerServices;

namespace Supprocom.MathBlocks;

internal static partial class MathBlockScalar
{
    /// <summary>Computes the <c>scalar.exponential@1</c> mathematical operation.</summary>
    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    public static float Exponential(float value) => DeterministicExponential(value);
}
