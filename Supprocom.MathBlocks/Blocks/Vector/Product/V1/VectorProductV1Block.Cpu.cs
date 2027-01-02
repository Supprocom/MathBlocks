namespace Supprocom.MathBlocks;

internal static partial class MathBlockVectorMath
{
    /// <summary>Computes the <c>vector.product@1</c> mathematical operation.</summary>
    public static float Product(IReadOnlyList<float> values)
    {
        ArgumentNullException.ThrowIfNull(values);
        var span = MathBlockSpans.AsSpan(values);
        var product = 1f;
        for (var index = 0; index < span.Length; index++)
            product *= span[index];
        return product;
    }
}
