namespace Supprocom.MathBlocks;

public static partial class MathBlockVectorMath
{
    /// <summary>Computes the <c>vector.dot@1</c> mathematical operation.</summary>
    public static float Dot(IReadOnlyList<float> left, IReadOnlyList<float> right)
    {
        ArgumentNullException.ThrowIfNull(left);
        ArgumentNullException.ThrowIfNull(right);
        if (MathBlockSpans.TryGet(left, out var leftSpan) && MathBlockSpans.TryGet(right, out var rightSpan) && rightSpan.Length >= leftSpan.Length)
            return DotSpan(leftSpan, rightSpan, new float[leftSpan.Length]);

        var products = new float[left.Count];
        for (var index = 0; index < left.Count; index++)
            products[index] = left[index] * right[index];
        return Sum(products);
    }

    // The span form of Dot, shared with the window kernels: the products in the caller's scratch (at least
    // left.Length long), then the compensated SumSpan. right is at least as long as left.
    internal static float DotSpan(ReadOnlySpan<float> left, ReadOnlySpan<float> right, Span<float> scratch)
    {
        var products = scratch[..left.Length];
        for (var index = 0; index < products.Length; index++)
            products[index] = left[index] * right[index];
        return SumSpan(products);
    }

    // Dot(x, x) over a span with the same product-then-SumSpan order, for l2-norm, root-mean-square and gini.
    internal static float DotSelfSpan(ReadOnlySpan<float> values, Span<float> scratch) =>
        DotSpan(values, values, scratch);
}
