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

    // 2 E|X - Y| - E|X - X'| - E|Y - Y'| of the ascending columns times scale, as the integral of 2 (F - G)^2 over the merged
    // values, F and G being the shares of each column's rows up to the value: no term is negative and nothing cancels.
    // F - G is difference / (leftCount * rightCount) with a whole difference. NaN for an empty column and for a value
    // that is not finite.
    public static float EnergySquared(
        [CudaReadOnly] float* left, int leftCount, [CudaReadOnly] float* right, int rightCount, float scale)
    {
        float product = (long)leftCount * rightCount;
        long difference = 0L;
        float previous = 0.0f;
        float sum = 0.0f;
        float correction = 0.0f;
        int leftIndex = 0;
        int rightIndex = 0;
        while (leftIndex < leftCount || rightIndex < rightCount)
        {
            bool takeLeft = rightIndex >= rightCount || (leftIndex < leftCount && left[leftIndex] <= right[rightIndex]);
            float next = (takeLeft ? left[leftIndex] : right[rightIndex]) * scale;
            if (leftIndex + rightIndex > 0)
            {
                float share = difference / product;
                float value = share * (share * (next - previous));
                float total = sum + value;
                correction += System.MathF.Abs(sum) >= System.MathF.Abs(value) ? sum - total + value : value - total + sum;
                sum = total;
            }

            if (takeLeft)
            {
                leftIndex++;
                difference += rightCount;
            }
            else
            {
                rightIndex++;
                difference -= leftCount;
            }

            previous = next;
        }

        float zero = Zero(left, leftCount) + Zero(right, rightCount);
        // UGG override: UGG7001
        // Why: the factor 2 of the integral form of the energy distance.
        return (2.0f * (sum + correction)) + (zero / product);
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
