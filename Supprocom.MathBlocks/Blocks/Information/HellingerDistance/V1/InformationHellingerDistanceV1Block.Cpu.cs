namespace Supprocom.MathBlocks;

internal static partial class MathBlockProbability
{
    /// <summary>Computes the <c>information.hellinger-distance@1</c> mathematical operation. Inputs whose lengths do not fit are an <see cref="ArgumentException"/>.</summary>
    public static float HellingerDistance(IReadOnlyList<float> left, IReadOnlyList<float> right)
    {
        ArgumentNullException.ThrowIfNull(left);
        ArgumentNullException.ThrowIfNull(right);
        MathBlockGuard.RequireAtLeast(right.Count, left.Count, nameof(right));
        var sum = 0f;
        for (var index = 0; index < left.Count; index++)
        {
            var difference = Math.Sqrt(left[index]) - Math.Sqrt(right[index]);
            sum += difference * difference;
        }

        return Math.Sqrt(sum / 2f);
    }
}
