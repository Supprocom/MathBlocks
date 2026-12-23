namespace Supprocom.MathBlocks;

// The pseudomedian from a few values of the data in ascending order. The samples are the values at Count ranks spread evenly
// over the sorted data, the upper half the mirror image of the lower, so that negating the data negates the samples. Up to
// Samples values the samples are the data, and the result is the median of the pair averages (v[i] + v[j]) / 2 over i <= j.
// Above, it is the mean of the pair averages at 0.47 and 0.53 of the samples' pair averages: the middle of a narrow band, so
// that a jump of the median between two levels shows as the level between them. The pair averages are never written out: an
// order statistic of them is found by counting along the staircase of the samples, in at most 32 steps. Zeros are held as +0.
// Plain static methods over pointers, one source for CoreCLR and the device.
internal static unsafe class MathBlockPseudomedian
{
    // The number of samples, even. It sets the error and the cost of every value.
    internal const int Samples = 16;

    // The floats of a float's bit pattern are 2^32, so halving the range between two of them ends in as many steps.
    private const int MostSteps = 32;

    internal static int Count(int width) => width < Samples ? width : Samples;

    // The rank of sample index among count samples of width values: the middle of the index-th of count equal parts, and in
    // the upper half the mirror of the lower.
    internal static int Rank(int index, int count, int width)
    {
        if (count == width)
            return index;
        var lower = index < count / 2 ? index : count - 1 - index;
        var rank = (int)((2L * lower + 1L) * width / (2L * count));
        return lower == index ? rank : width - 1 - rank;
    }

    // count samples in ascending order, of width values. A result that is not finite makes the row invalid.
    internal static float Value(float* samples, int count, int width)
    {
        var total = count * (count + 1) / 2;
        var lower = width <= Samples ? (total - 1) / 2 : total * 47 / 100;
        var upper = total - 1 - lower;
        var first = Select(samples, count, lower);
        if (upper == lower)
            return first;
        return Middle(first, Select(samples, count, upper));
    }

    // The mean of two pair averages, rounded once, ties to even. A sum below 2^-125 is exact, so halving it is the one
    // rounding; a sum that overflows is of halves that are exact.
    internal static float Middle(float lower, float upper)
    {
        var sum = lower + upper;
        return float.IsFinite(sum) ? sum * 0.5f : (lower * 0.5f) + (upper * 0.5f);
    }

    // The pair average of the given rank, from 0: between the smallest and the largest average, each step counts the averages
    // not above the middle float and moves one end to an average.
    private static float Select(float* samples, int count, int rank)
    {
        var low = Average(samples[0], samples[0]);
        var high = Average(samples[count - 1], samples[count - 1]);
        for (var step = 0; step < MostSteps && low < high; step++)
        {
            var lowOrdinal = Ordinal(low);
            var trial = FromOrdinal(lowOrdinal + (int)(((long)Ordinal(high) - lowOrdinal) >> 1));
            var notAbove = 0;
            var largest = float.NegativeInfinity;
            var smallest = float.PositiveInfinity;
            var last = count - 1;
            for (var index = 0; index < count; index++)
            {
                var value = samples[index];
                while (last >= index && Average(value, samples[last]) > trial)
                    last--;
                if (last >= index)
                {
                    notAbove += last - index + 1;
                    var pair = Average(value, samples[last]);
                    if (pair > largest)
                        largest = pair;
                }
                var next = last + 1 > index ? last + 1 : index;
                if (next < count)
                {
                    var pair = Average(value, samples[next]);
                    if (pair < smallest)
                        smallest = pair;
                }
            }
            if (notAbove > rank)
                high = largest;
            else
                low = smallest;
        }
        return low;
    }

    // The floats in order as whole numbers, both zeros 0.
    private static int Ordinal(float value)
    {
        var bits = System.BitConverter.SingleToInt32Bits(value);
        return bits < 0 ? -(bits & int.MaxValue) : bits;
    }

    private static float FromOrdinal(int ordinal) =>
        System.BitConverter.Int32BitsToSingle(ordinal < 0 ? int.MinValue | -ordinal : ordinal);

    // Halved by a multiplication, which has the bits of a division by 2: the card divides by a longer path for numbers near
    // zero.
    private static float Average(float left, float right) => (left + right) * 0.5f;
}
