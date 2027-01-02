namespace Supprocom.MathBlocks;

internal static partial class MathBlockScalar
{
    /// <summary>Computes the <c>scalar.arc-cosine@1</c> mathematical operation.</summary>
    public static float ArcCosine(float value) => value is < -MathBlockBounds.SineMagnitude or > MathBlockBounds.SineMagnitude ? Math.NaN : ArcTangent2(SquareRoot((1f - value) * (1f + value)), value);
}
