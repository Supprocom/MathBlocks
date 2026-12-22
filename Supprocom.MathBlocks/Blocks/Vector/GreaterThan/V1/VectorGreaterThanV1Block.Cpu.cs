namespace Supprocom.MathBlocks;

public static partial class MathBlockVectorMath
{
    /// <summary>Computes the <c>vector.greater-than@1</c> mathematical operation. Inputs whose lengths do not fit are an <see cref="ArgumentException"/>.</summary>
    public static bool[] GreaterThan(IReadOnlyList<float> left, IReadOnlyList<float> right)
    {
        ArgumentNullException.ThrowIfNull(left);
        ArgumentNullException.ThrowIfNull(right);
        return Compare(left, right, (a, b) => a > b);
    }
}
