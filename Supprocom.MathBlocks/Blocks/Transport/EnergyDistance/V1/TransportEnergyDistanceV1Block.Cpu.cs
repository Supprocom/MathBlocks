namespace Supprocom.MathBlocks;

public static partial class MathBlockTransport
{
    /// <summary>Computes the <c>transport.energy-distance@1</c> mathematical operation.</summary>
    public static unsafe float EnergyDistance(IReadOnlyList<float> left, IReadOnlyList<float> right)
    {
        ArgumentNullException.ThrowIfNull(left);
        ArgumentNullException.ThrowIfNull(right);
        // The distances of the values times one even power of two, whose root is taken out of the result: the mean distance of values near the largest
        // single does not fit a single, its root does.
        var largest = 0f;
        for (var index = 0; index < left.Count; index++)
            largest = MathBlockSquareScale.Larger(largest, left[index]);
        for (var index = 0; index < right.Count; index++)
            largest = MathBlockSquareScale.Larger(largest, right[index]);
        var scale = MathBlockScale.EvenOf(largest, MathBlockSquareScale.SlopeHighExponent);
        var leftSorted = MathBlockVectorMath.Sort(left);
        var rightSorted = MathBlockVectorMath.Sort(right);
        fixed (float* leftFirst = leftSorted, rightFirst = rightSorted)
        {
            var squared = MathBlockSortedColumns.EnergySquared(leftFirst, leftSorted.Length, rightFirst, rightSorted.Length, scale);
            return MathBlockScalar.SquareRoot(squared) / MathBlockScalar.SquareRoot(scale);
        }
    }
}
