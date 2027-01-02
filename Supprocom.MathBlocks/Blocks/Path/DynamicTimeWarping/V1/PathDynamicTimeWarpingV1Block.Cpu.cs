
namespace Supprocom.MathBlocks;

internal static partial class MathBlockPath
{
    /// <summary>Computes the <c>path.dynamic-time-warping@1</c> mathematical operation.</summary>
    public static float DynamicTimeWarpingDistance(IReadOnlyList<float> left, IReadOnlyList<float> right)
    {
        ArgumentNullException.ThrowIfNull(left);
        ArgumentNullException.ThrowIfNull(right);
        var previous = MathBlockCollectionPrimitives.Repeat(
            Math.PositiveInfinity,
            right.Count + 1);
        var current = new float[right.Count + 1];
        previous[0] = 0f;
        for (var leftIndex = 0; leftIndex < left.Count; leftIndex++)
        {
            current[0] = Math.PositiveInfinity;
            for (var rightIndex = 0; rightIndex < right.Count; rightIndex++)
            {
                current[rightIndex + 1] = Math.Abs(left[leftIndex] - right[rightIndex]) + Math.Min(previous[rightIndex + 1], Math.Min(current[rightIndex], previous[rightIndex]));
            }

            (previous, current) = (current, previous);
        }

        return previous[^1];
    }
}
