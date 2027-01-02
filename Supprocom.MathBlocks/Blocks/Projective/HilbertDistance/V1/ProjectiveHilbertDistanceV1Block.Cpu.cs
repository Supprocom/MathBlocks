
namespace Supprocom.MathBlocks;

internal static partial class MathBlockAdvanced
{
    /// <summary>Computes the <c>projective.hilbert-distance@1</c> mathematical operation. Inputs whose lengths do not fit are an <see cref="ArgumentException"/>.</summary>
    public static float HilbertProjectiveDistance(IReadOnlyList<float> left, IReadOnlyList<float> right)
    {
        ArgumentNullException.ThrowIfNull(left);
        ArgumentNullException.ThrowIfNull(right);
        MathBlockGuard.RequireAtLeast(right.Count, left.Count, nameof(right));
        var minimum = Math.PositiveInfinity;
        var maximum = Math.NegativeInfinity;
        for (var index = 0; index < left.Count; index++)
        {
            var ratio = left[index] / right[index];
            minimum = Math.Min(minimum, ratio);
            maximum = Math.Max(maximum, ratio);
        }

        return MathBlockScalar.NaturalLogarithm(maximum / minimum);
    }
}
