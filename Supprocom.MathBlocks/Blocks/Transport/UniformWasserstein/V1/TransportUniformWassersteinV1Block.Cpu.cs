namespace Supprocom.MathBlocks;

internal static partial class MathBlockTransport
{
    /// <summary>Computes the <c>transport.uniform-wasserstein@1</c> mathematical operation. Inputs whose lengths do not fit are an <see cref="ArgumentException"/>.</summary>
    public static float UniformWasserstein(IReadOnlyList<float> left, IReadOnlyList<float> right, float order)
    {
        ArgumentNullException.ThrowIfNull(left);
        ArgumentNullException.ThrowIfNull(right);
        MathBlockGuard.RequireAtLeast(right.Count, left.Count, nameof(right));
        var leftSorted = MathBlockCollectionPrimitives.SortedCopy(
            left,
            MathBlockCollectionPrimitives.CompareDoubleAscending);
        var rightSorted = MathBlockCollectionPrimitives.SortedCopy(
            right,
            MathBlockCollectionPrimitives.CompareDoubleAscending);
        var bases = MathBlockWindowScratch.Products(leftSorted.Length)[..leftSorted.Length];
        for (var index = 0; index < bases.Length; index++)
            bases[index] = MathBlockScalar.Absolute(leftSorted[index] - rightSorted[index]);
        var sum = MathBlockSingleElementaryVector.PowerSum(bases, order);
        return MathBlockScalar.Power(sum / leftSorted.Length, 1f / order);
    }
}
