namespace Supprocom.MathBlocks;

// The scaling that one-series and two-series statistics use, one source for CoreCLR and the device. Values are multiplied by
// an exact power of two, the unchanged formula runs, and the power is taken out of the result.
internal static unsafe class MathBlockScale
{
    // Fewer than 2^31 deviations below 2^(HighExponent + 1) have fourth powers below 2^99, and with a largest magnitude of at least
    // 2^LowExponent the smallest nonzero deviation (~2^-31) has a normal fourth power (~2^-124) in IEEE single.
    public const int HighExponent = 16, LowExponent = -7;

    // The weighted variance multiplies three numbers: a weight below 2^31 and twice a deviation below 2^32, so fewer than 2^31
    // products add up to less than 2^126.
    public const int WeightedHighExponent = 31;

    // Exact single power-of-two scaling steps within [-126, 126].
    private const int PowerStep = 100;

    // The scale for a largest magnitude: 1 for ordinary data, which keeps its bits, and for a NaN or infinite one. Zero and
    // subnormal values have the exponent -127 here, so their power is 127; an infinity and a NaN have the exponent 128, above
    // that of every finite value.
    public static float Of(float largest, int highExponent)
    {
        int exponent = (System.BitConverter.SingleToInt32Bits(largest) >> 23) - 127;
        int power = 0;
        if (exponent > 127)
        {
            MathBlockTrace.RecordBranch(210);
        }
        else if (exponent >= highExponent)
        {
            MathBlockTrace.RecordLimit(211, exponent, highExponent);
            power = highExponent - 1 - exponent;
        }
        else if (exponent < LowExponent)
        {
            MathBlockTrace.RecordLimit(212, exponent, LowExponent);
            power = -exponent;
        }

        return System.BitConverter.Int32BitsToSingle((127 + power) << 23);
    }

    public static float Of(float largest) => Of(largest, HighExponent);

    // The same scale, halved where needed so that it is an even power of two.
    public static float EvenOf(float largest, int highExponent)
    {
        float scale = Of(largest, highExponent);
        return ((System.BitConverter.SingleToInt32Bits(scale) >> 23) & 1) == 0 ? scale * 0.5f : scale;
    }

    // Multiplies value by 2^power in exact power-of-two steps without an intermediate leaving the normal range unless the result does.
    public static float ScaleByPowerOfTwo(float value, int power)
    {
        if (power == 0 || value == 0.0f || !float.IsFinite(value))
            return value;
        int step = power > 0 ? PowerStep : -PowerStep;
        float stepScale = System.BitConverter.Int32BitsToSingle((127 + step) << 23);
        int remaining = power;
        while (remaining > PowerStep || remaining < -PowerStep)
        {
            MathBlockTrace.RecordLimit(213, remaining, step);
            value *= stepScale;
            if (value == 0.0f || !float.IsFinite(value))
                return value;
            remaining -= step;
        }

        return value * System.BitConverter.Int32BitsToSingle((127 + remaining) << 23);
    }

    // The compensated sum of the values times scale, in the order of Sum.
    public static float ScaledSum([CudaReadOnly] float* values, int count, float scale)
    {
        float sum = 0.0f;
        float correction = 0.0f;
        for (int index = 0; index < count; index++)
        {
            float value = values[index] * scale;
            float next = sum + value;
            correction += MathBlockBits32.Abs(sum) >= MathBlockBits32.Abs(value) ? sum - next + value : value - next + sum;
            sum = next;
        }

        return sum + correction;
    }

    // The population variance of the values times scale.
    public static float ScaledVariance([CudaReadOnly] float* values, int count, float scale)
    {
        return ScaledVariance(values, count, scale, ScaledSum(values, count, scale) / count);
    }

    // The same from the mean of the scaled values, the loop of the variances and the standard deviations.
    public static float ScaledVariance([CudaReadOnly] float* values, int count, float scale, float mean)
    {
        float sum = 0.0f;
        for (int index = 0; index < count; index++)
        {
            float difference = values[index] * scale - mean;
            sum += difference * difference;
        }

        return sum / count;
    }
}
