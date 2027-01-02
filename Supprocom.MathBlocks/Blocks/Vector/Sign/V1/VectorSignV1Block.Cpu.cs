namespace Supprocom.MathBlocks;

internal static partial class MathBlockVectorMath
{
    /// <summary>Computes the <c>vector.sign@1</c> mathematical operation.</summary>
    public static float[] Sign(IReadOnlyList<float> values)
    {
        ArgumentNullException.ThrowIfNull(values);
        return Map(values, value => Math.Sign(value));
    }
}
