namespace Supprocom.MathBlocks;

internal static partial class MathBlockScalar
{
    /// <summary>Computes the <c>scalar.tangent@1</c> mathematical operation. Every finite value has a result, that of the number as it is stored (from 2^24 on, neighbouring numbers are at least 2 apart); for NaN and the infinities the result is NaN and the row is invalid.</summary>
    public static float Tangent(float value) => MathBlockSingleElementary.Tangent(value);
}
