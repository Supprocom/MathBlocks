namespace Supprocom.MathBlocks;

internal static partial class MathBlockVectorMath
{
    /// <summary>Computes the <c>vector.greater-than@1</c> mathematical operation. A right list shorter than the left one is an <see cref="IndexOutOfRangeException"/>, as in 0.7.4.</summary>
    public static bool[] GreaterThan(IReadOnlyList<float> left, IReadOnlyList<float> right)
    {
        ArgumentNullException.ThrowIfNull(left);
        ArgumentNullException.ThrowIfNull(right);
        return Compare(left, right, (a, b) => a > b);
    }
}
