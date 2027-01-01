namespace Supprocom.MathBlocks;

// Sums over all pairs of rows of sorted columns, each in one pass, one source for CoreCLR and the device. The order of
// equal values changes no bit: their difference is zero.
internal static unsafe class MathBlockSortedColumns
{
    // The Gini coefficient of the ascending column with the sum total: the sum over i of (2i - count + 1) x[i], over
    // count * total. The members i and count - 1 - i have opposite weights and are taken as one difference, so that no term is
    // negative and a constant column gives exactly 0. A column with a value that is not finite gives NaN.
    public static float Gini([CudaReadOnly] float* sorted, int count, float total)
    {
        float sum = 0.0f;
        float correction = 0.0f;
        // UGG override: UGG7001
        // Why: each step takes two members, one from each end, so half the count of steps takes all of them.
        for (int index = 0; index < count / 2; index++)
        {
            float value = (count - 1 - (2 * index)) * (sorted[count - 1 - index] - sorted[index]);
            float next = sum + value;
            correction += System.MathF.Abs(sum) >= System.MathF.Abs(value) ? sum - next + value : value - next + sum;
            sum = next;
        }

        return (sum + correction + Zero(sorted, count)) / (count * total);
    }

    // 0 for finite values and NaN where one of them is not finite.
    private static float Zero([CudaReadOnly] float* values, int count)
    {
        float zero = 0.0f;
        for (int index = 0; index < count; index++)
            zero += values[index] * 0.0f;
        return zero;
    }
}
