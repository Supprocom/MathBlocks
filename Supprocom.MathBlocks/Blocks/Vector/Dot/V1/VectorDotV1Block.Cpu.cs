namespace Supprocom.MathBlocks;

public static partial class MathBlockVectorMath
{
    /// <summary>Computes the <c>vector.dot@1</c> mathematical operation.</summary>
    public static float Dot(IReadOnlyList<float> left, IReadOnlyList<float> right)
    {
        ArgumentNullException.ThrowIfNull(left);
        ArgumentNullException.ThrowIfNull(right);
        if (MathBlockSpans.TryGet(left, out var leftSpan) && MathBlockSpans.TryGet(right, out var rightSpan) && rightSpan.Length >= leftSpan.Length)
        {
            var spanProducts = new float[leftSpan.Length];
            for (var index = 0; index < spanProducts.Length; index++)
                spanProducts[index] = leftSpan[index] * rightSpan[index];
            return SumSpan(spanProducts);
        }

        var products = new float[left.Count];
        for (var index = 0; index < left.Count; index++)
            products[index] = left[index] * right[index];
        return Sum(products);
    }
}
