namespace Supprocom.MathBlocks;

// Sums over all pairs of rows of sorted columns, each in one pass, one source for CoreCLR and the device. The order of
// equal values changes no bit: their difference is zero.
internal static unsafe class MathBlockSortedColumns
{
    private enum GiniScale
    {
        // Fewer than 2^31 rows times weights below 2^31 times differences below 2^(HighExponent + 2) stay below 2^127, and
        // so does the row count times the sum.
        HighExponent = 62
    }

    // The Gini coefficient of the ascending column: the sum over i of (2i - count + 1) x[i], over count times the sum of the
    // column. The members i and count - 1 - i have opposite weights and are taken as one difference, so that no term is
    // negative and a constant column gives exactly 0. Both sums are of the values times one power of two, which the ratio
    // does not depend on. A column with a value that is not finite gives NaN.
    public static float Gini([CudaReadOnly] float* sorted, int count)
    {
        float largest = 0.0f;
        for (int index = 0; index < count; index++)
        {
            float magnitude = MathBlockBits32.Abs(sorted[index]);
            largest = magnitude > largest ? magnitude : largest;
        }

        float scale = MathBlockScale.Of(largest, (int)GiniScale.HighExponent);
        float sum = 0.0f;
        float correction = 0.0f;
        // Each step takes two members, one from each end, so half the count of steps takes all of them.
        int pairCount = count / MathBlockSampleSizes.Pair;
        for (int index = 0; index < pairCount; index++)
        {
            float value = (count - 1 - (2 * index)) * ((sorted[count - 1 - index] * scale) - (sorted[index] * scale));
            float next = sum + value;
            correction += MathBlockBits32.Abs(sum) >= MathBlockBits32.Abs(value) ? sum - next + value : value - next + sum;
            sum = next;
        }

        float total = MathBlockScale.ScaledSum(sorted, count, scale);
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
                correction += MathBlockBits32.Abs(sum) >= MathBlockBits32.Abs(value) ? sum - total + value : value - total + sum;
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
        return (2.0f * (sum + correction)) + (zero / product);
    }

    // 0 for finite values and NaN where one of them is not finite.
    public static float Zero([CudaReadOnly] float* values, int count)
    {
        float zero = 0.0f;
        for (int index = 0; index < count; index++)
            zero += values[index] * 0.0f;
        return zero;
    }
}
