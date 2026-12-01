namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// The reductions exactly as they were enumerated through <see cref="IReadOnlyList{T}"/> in pack 0.8.1-local.1 (fc7f140):
/// the reference the span paths must match bit for bit. Only the library's primitive calls are replaced by local copies of
/// the same bit operations, because the primitives are internal.
/// </summary>
internal static class MathBlockFrozenReductions
{
    private static float FromBits(uint bits) => BitConverter.UInt32BitsToSingle(bits);

    private static uint ToBits(float value) => BitConverter.SingleToUInt32Bits(value);

    private static float Abs(float value) => FromBits(ToBits(value) & 0x7fff_ffffu);

    private static bool IsNaN(float value) => (ToBits(value) & 0x7fff_ffffu) > 0x7f80_0000u;

    private static bool IsNegative(float value) => (ToBits(value) & 0x8000_0000u) != 0u;

    private static float Min(float left, float right)
    {
        if (IsNaN(left) || IsNaN(right))
            return FromBits(0x7fc0_0000u);
        if (left < right)
            return left;
        if (right < left)
            return right;
        if (left == 0f)
            return IsNegative(left) ? left : right;
        return left;
    }

    private static float Max(float left, float right)
    {
        if (IsNaN(left) || IsNaN(right))
            return FromBits(0x7fc0_0000u);
        if (left > right)
            return left;
        if (right > left)
            return right;
        if (left == 0f)
            return IsNegative(left) ? right : left;
        return left;
    }

    public static float Sum(IReadOnlyList<float> values)
    {
        ArgumentNullException.ThrowIfNull(values);
        var sum = 0f;
        var correction = 0f;
        for (var index = 0; index < values.Count; index++)
        {
            var value = values[index];
            var next = sum + value;
            correction += Abs(sum) >= Abs(value) ? sum - next + value : value - next + sum;
            sum = next;
        }

        return sum + correction;
    }

    public static float Mean(IReadOnlyList<float> values)
    {
        ArgumentNullException.ThrowIfNull(values);
        return Sum(values) / values.Count;
    }

    public static float L1Norm(IReadOnlyList<float> values)
    {
        ArgumentNullException.ThrowIfNull(values);
        var absolute = new float[values.Count];
        for (var index = 0; index < values.Count; index++)
            absolute[index] = Abs(values[index]);
        return Sum(absolute);
    }

    public static float PopulationVariance(IReadOnlyList<float> values)
    {
        ArgumentNullException.ThrowIfNull(values);
        var mean = Mean(values);
        var sum = 0f;
        for (var index = 0; index < values.Count; index++)
        {
            var difference = values[index] - mean;
            sum += difference * difference;
        }

        return sum / values.Count;
    }

    public static float Dot(IReadOnlyList<float> left, IReadOnlyList<float> right)
    {
        ArgumentNullException.ThrowIfNull(left);
        ArgumentNullException.ThrowIfNull(right);
        var products = new float[left.Count];
        for (var index = 0; index < left.Count; index++)
            products[index] = left[index] * right[index];
        return Sum(products);
    }

    public static float Maximum(IReadOnlyList<float> values)
    {
        ArgumentNullException.ThrowIfNull(values);
        var result = values[0];
        for (var index = 1; index < values.Count; index++)
            result = Max(result, values[index]);
        return result;
    }

    public static float Minimum(IReadOnlyList<float> values)
    {
        ArgumentNullException.ThrowIfNull(values);
        var result = values[0];
        for (var index = 1; index < values.Count; index++)
            result = Min(result, values[index]);
        return result;
    }

    public static float Product(IReadOnlyList<float> values)
    {
        ArgumentNullException.ThrowIfNull(values);
        var product = 1f;
        for (var index = 0; index < values.Count; index++)
            product *= values[index];
        return product;
    }
}
