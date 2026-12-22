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
        var scale = MathF.ScaleB(1f, SquarePower(values));
        var scaled = SquareScaled(values);
        var mean = Mean(scaled);
        var sum = 0f;
        for (var index = 0; index < scaled.Length; index++)
        {
            var difference = scaled[index] - mean;
            sum += difference * difference;
        }

        return sum / scaled.Length / scale / scale;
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

    [System.Diagnostics.CodeAnalysis.SuppressMessage("Performance", "CA1859", Justification = "Frozen copy keeps the interface signature of fc7f140.")]
    public static float PopulationCovariance(IReadOnlyList<float> left, IReadOnlyList<float> right)
    {
        ArgumentNullException.ThrowIfNull(left);
        ArgumentNullException.ThrowIfNull(right);
        var scaledLeft = SquareScaled(left);
        var scaledRight = SquareScaled(right);
        var leftMean = Mean(scaledLeft);
        var rightMean = Mean(scaledRight);
        var sum = 0f;
        for (var index = 0; index < scaledLeft.Length; index++)
            sum += (scaledLeft[index] - leftMean) * (scaledRight[index] - rightMean);
        return MathF.ScaleB(sum / scaledLeft.Length, -(SquarePower(left) + SquarePower(right)));
    }

    public static float PopulationSkewness(IReadOnlyList<float> values)
    {
        ArgumentNullException.ThrowIfNull(values);
        values = SquareScaled(values);
        var mean = Mean(values);
        var second = 0f;
        var third = 0f;
        for (var index = 0; index < values.Count; index++)
        {
            var difference = values[index] - mean;
            var square = difference * difference;
            second += square;
            third += square * difference;
        }

        second /= values.Count;
        third /= values.Count;
        return third / MathBlockScalar.Power(second, 1.5f);
    }

    public static float PopulationExcessKurtosis(IReadOnlyList<float> values)
    {
        ArgumentNullException.ThrowIfNull(values);
        values = SquareScaled(values);
        var mean = Mean(values);
        var second = 0f;
        var fourth = 0f;
        for (var index = 0; index < values.Count; index++)
        {
            var difference = values[index] - mean;
            var square = difference * difference;
            second += square;
            fourth += square * square;
        }

        second /= values.Count;
        fourth /= values.Count;
        return fourth / (second * second) - 3f;
    }

    public static float WeightedMean(IReadOnlyList<float> values, IReadOnlyList<float> weights) => Dot(values, weights) / Sum(weights);

    [System.Diagnostics.CodeAnalysis.SuppressMessage("Performance", "CA1859", Justification = "Frozen copy keeps the interface signature of fc7f140.")]
    public static float WeightedPopulationVariance(IReadOnlyList<float> values, IReadOnlyList<float> weights)
    {
        ArgumentNullException.ThrowIfNull(values);
        ArgumentNullException.ThrowIfNull(weights);
        var scale = MathF.ScaleB(1f, SquarePower(values));
        var scaled = SquareScaled(values);
        var mean = WeightedMean(scaled, weights);
        var numerator = 0f;
        for (var index = 0; index < scaled.Length; index++)
        {
            var difference = scaled[index] - mean;
            numerator += weights[index] * difference * difference;
        }

        return numerator / Sum(weights) / scale / scale;
    }

    private static int SquarePower(IReadOnlyList<float> values)
    {
        var largest = values.Select(MathF.Abs).Where(magnitude => !float.IsNaN(magnitude)).DefaultIfEmpty(0f).Max();
        if (float.IsInfinity(largest))
            return 0;
        var exponent = largest == 0f ? -127 : Math.Max(-127, MathF.ILogB(largest));
        return exponent >= 16 ? 15 - exponent : exponent < -7 ? -exponent : 0;
    }

    // The values times the power of two that keeps the powers of their deviations in range, written out apart from the
    // library: 1 when the largest magnitude is in [2^-7, 2^16), or NaN or infinite; else it brings the magnitude into
    // that range.
    private static float[] SquareScaled(IReadOnlyList<float> values)
    {
        var scale = MathF.ScaleB(1f, SquarePower(values));
        return [.. values.Select(value => value * scale)];
    }

    /// <summary>The frozen standardize, on the scaled values; the elements come back as an array.</summary>
    public static float[] Standardize(IReadOnlyList<float> values)
    {
        ArgumentNullException.ThrowIfNull(values);
        values = SquareScaled(values);
        var mean = Mean(values);
        var variance = 0f;
        for (var index = 0; index < values.Count; index++)
        {
            var difference = values[index] - mean;
            variance += difference * difference;
        }

        variance /= values.Count;
        var deviation = float.IsFinite(variance) ? MathBlockScalar.SquareRoot(variance) : FromBits(0x7fc0_0000u);
        var result = new float[values.Count];
        for (var index = 0; index < result.Length; index++)
            result[index] = (values[index] - mean) / deviation;
        return result;
    }
}
