namespace Supprocom.MathBlocks;

internal static partial class MathBlockScalar
{
    /// <summary>Computes the <c>scalar.binary-logarithm@1</c> mathematical operation.</summary>
    public static float BinaryLogarithm(float value)
    {
        var bits = Math.ToBits(value);
        var exponent = (int)((bits >> 23) & 0xffu);
        var fraction = bits & MathBlockBits32.MantissaMask;
        if (exponent is > 0 and < MathBlockBits32.ExponentFieldMax && fraction == 0u)
            return exponent - 127;
        return DeterministicNaturalLogarithm(value) / 0.69314718055994530942f;
    }
}
