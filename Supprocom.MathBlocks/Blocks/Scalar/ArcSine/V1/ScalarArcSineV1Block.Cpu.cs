namespace Supprocom.MathBlocks;

internal static partial class MathBlockScalar
{
    /// <summary>Computes the <c>scalar.arc-sine@1</c> mathematical operation.</summary>
    public static float ArcSine(float value)
    {
        if (value < -MathBlockBounds.SineMagnitude || value > MathBlockBounds.SineMagnitude || Math.IsNaN(value))
            return MathBlockPrimitives.FromBits(0x7fc0_0000u);
        return ArcTangent2(value, Math.Sqrt((1f - value) * (1f + value)));
    }
}
