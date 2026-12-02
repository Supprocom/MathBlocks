namespace Supprocom.MathBlocks;

public static partial class MathBlockVectorMath
{
    /// <summary>Computes the <c>vector.product@1</c> mathematical operation.</summary>
    public static float Product(IReadOnlyList<float> values)
    {
        ArgumentNullException.ThrowIfNull(values);
        var product = 1f;
        if (MathBlockSpans.TryGet(values, out var span))
        {
            for (var index = 0; index < span.Length; index++)
                product *= span[index];
            return product;
        }

        for (var index = 0; index < values.Count; index++)
            product *= values[index];
        return product;
    }
}
