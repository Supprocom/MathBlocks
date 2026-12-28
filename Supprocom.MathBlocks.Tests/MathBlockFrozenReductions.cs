namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Reference <see cref="IReadOnlyList{T}"/> enumeration implementations of the reductions that the span paths must
/// match bit for bit. Only the library's internal primitive calls are replaced by local copies of the same bit
/// operations.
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

    [System.Diagnostics.CodeAnalysis.SuppressMessage("Performance", "CA1859", Justification = "Frozen copy keeps the interface signature of fc7f140.")]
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
        var leftMean = MeanScaled(left);
        var rightMean = MeanScaled(right);
        return ScaleByPowerOfTwo(PairwiseCovariance(left, right, leftMean, rightMean, out var shift), -shift);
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

    [System.Diagnostics.CodeAnalysis.SuppressMessage("Performance", "CA1859", Justification = "Frozen copy keeps the interface signature of fc7f140.")]
    public static float WeightedMean(IReadOnlyList<float> values, IReadOnlyList<float> weights)
    {
        ArgumentNullException.ThrowIfNull(values);
        ArgumentNullException.ThrowIfNull(weights);
        WeightedScales(values, weights, out var valueScale, out var weightScale);
        var weightSum = ScaledSum(weights, weightScale);
        return ScaledWeightedSum(values, weights, valueScale, weightScale) / weightSum / valueScale;
    }

    [System.Diagnostics.CodeAnalysis.SuppressMessage("Performance", "CA1859", Justification = "Frozen copy keeps the interface signature of fc7f140.")]
    public static float WeightedPopulationVariance(IReadOnlyList<float> values, IReadOnlyList<float> weights)
    {
        ArgumentNullException.ThrowIfNull(values);
        ArgumentNullException.ThrowIfNull(weights);
        WeightedScales(values, weights, out var valueScale, out var weightScale);
        var weightSum = ScaledSum(weights, weightScale);
        var mean = ScaledWeightedSum(values, weights, valueScale, weightScale) / weightSum;
        var numerator = 0f;
        for (var index = 0; index < values.Count; index++)
        {
            var difference = values[index] * valueScale - mean;
            numerator += weights[index] != 0f ? weights[index] * weightScale * difference * difference : 0f;
        }

        return numerator / weightSum / valueScale / valueScale;
    }

    private static float Larger(float largest, float value)
    {
        var magnitude = Abs(value);
        return magnitude > largest ? magnitude : largest;
    }

    private static float ScaledSum(IReadOnlyList<float> values, float scale)
    {
        var sum = 0f;
        var correction = 0f;
        for (var index = 0; index < values.Count; index++)
        {
            var value = values[index] * scale;
            var next = sum + value;
            correction += Abs(sum) >= Abs(value) ? sum - next + value : value - next + sum;
            sum = next;
        }

        return sum + correction;
    }

    private static float MeanScaled(IReadOnlyList<float> values)
    {
        var largest = 0f;
        for (var index = 0; index < values.Count; index++)
            largest = Larger(largest, values[index]);
        var exponent = (BitConverter.SingleToInt32Bits(largest) >> 23) - 127;
        var useScale = exponent <= 127 && exponent >= 96;
        var scale = useScale ? BitConverter.Int32BitsToSingle((127 + 96 - 1 - exponent) << 23) : 1f;
        return useScale ? ScaledSum(values, scale) / values.Count / scale : ScaledSum(values, 1f) / values.Count;
    }

    private static int PairProductShift(int maxProductExponent) =>
        maxProductExponent >= 93 ? 93 - maxProductExponent
        : maxProductExponent < -14 ? -maxProductExponent
        : 0;

    private static float ScaleByPowerOfTwo(float value, int power)
    {
        if (power == 0 || value == 0f || !float.IsFinite(value))
            return value;
        var step = power > 0 ? 100 : -100;
        var stepScale = BitConverter.Int32BitsToSingle((127 + step) << 23);
        var remaining = power;
        while (remaining > 100 || remaining < -100)
        {
            value *= stepScale;
            if (value == 0f || !float.IsFinite(value))
                return value;
            remaining -= step;
        }

        return value * BitConverter.Int32BitsToSingle((127 + remaining) << 23);
    }

    private static float ScalePairProduct(float first, float second, int shift)
    {
        if (shift == 0 || first == 0f || second == 0f)
            return first * second;
        if (Abs(first) < Abs(second))
            (first, second) = (second, first);

        if (shift > 0)
        {
            var headroom = 126 - MathF.ILogB(first);
            var firstShift = Math.Max(0, Math.Min(shift, headroom));
            return ScaleByPowerOfTwo(first, firstShift) * ScaleByPowerOfTwo(second, shift - firstShift);
        }

        var downFirst = Math.Max(shift, -126);
        return ScaleByPowerOfTwo(first, downFirst) * ScaleByPowerOfTwo(second, shift - downFirst);
    }

    private static float PairwiseCovariance(IReadOnlyList<float> left, IReadOnlyList<float> right, float leftMean, float rightMean, out int shift)
    {
        var hasProduct = false;
        var maxProductExponent = int.MinValue;
        var allFinite = true;
        for (var index = 0; index < left.Count; index++)
        {
            var leftDeviation = left[index] - leftMean;
            var rightDeviation = right[index] - rightMean;
            if (!float.IsFinite(leftDeviation) || !float.IsFinite(rightDeviation))
            {
                allFinite = false;
                break;
            }

            if (leftDeviation == 0f || rightDeviation == 0f)
                continue;
            var productExponent = MathF.ILogB(leftDeviation) + MathF.ILogB(rightDeviation);
            if (!hasProduct || productExponent > maxProductExponent)
            {
                maxProductExponent = productExponent;
                hasProduct = true;
            }
        }

        shift = allFinite && hasProduct ? PairProductShift(maxProductExponent) : 0;
        var sum = 0f;
        for (var index = 0; index < left.Count; index++)
            sum += ScalePairProduct(left[index] - leftMean, right[index] - rightMean, shift);
        return sum / left.Count;
    }

    private static float WeightedScaleOf(float largest)
    {
        var exponent = (BitConverter.SingleToInt32Bits(largest) >> 23) - 127;
        var power = exponent > 127 ? 0 : exponent >= 47 ? 46 - exponent : exponent < -7 ? -exponent : 0;
        return BitConverter.Int32BitsToSingle((127 + power) << 23);
    }

    private static void WeightedScales(IReadOnlyList<float> values, IReadOnlyList<float> weights, out float valueScale, out float weightScale)
    {
        var largestValue = 0f;
        for (var index = 0; index < values.Count; index++)
            largestValue = weights[index] != 0f ? Larger(largestValue, values[index]) : largestValue;
        var largestWeight = 0f;
        for (var index = 0; index < weights.Count; index++)
            largestWeight = Larger(largestWeight, weights[index]);
        valueScale = WeightedScaleOf(largestValue);
        weightScale = WeightedScaleOf(largestWeight);
    }

    private static float ScaledWeightedSum(IReadOnlyList<float> values, IReadOnlyList<float> weights, float valueScale, float weightScale)
    {
        var products = new float[values.Count];
        for (var index = 0; index < products.Length; index++)
            products[index] = weights[index] != 0f ? values[index] * valueScale * (weights[index] * weightScale) : 0f;
        return Sum(products);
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
