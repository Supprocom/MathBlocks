namespace Supprocom.MathBlocks;

// The pseudomedian of one window from its values in ascending order: the median of the pair averages (v[i] + v[j]) / 2 over
// i <= j, found by counting instead of listing the pairs. One walk with two indices over the sorted window counts the averages
// that are not above a trial value and gives the largest of them and the smallest above it. A few walks narrow the trial value down,
// three in wide windows and more in narrow ones, where a walk is cheap: up to width 12 there are walks enough for every pair
// and each walk passes at least one, so the result there is exact. When a walk has the wanted rank beside its trial value the result is the exact median; otherwise it is the
// last step's trial value, kept between the two nearest averages known. The result depends on the window's values only.
// Zeros are held as +0, so the sorted window is one function of the values. Plain static methods over pointers, one source
// for CoreCLR and the device.
internal static unsafe class MathBlockPseudomedian
{
    private const int LeastWalks = 3;

    // 12 * 12 * 85: at width 12 the walks number 85, more than the 78 pairs. It only trades speed for accuracy.
    private const int WalkBudget = 12_288;

    // Adds value to the size ascending values of sorted.
    internal static void Insert(float* sorted, int size, float value)
    {
        var entering = value + 0.0f;
        var position = size;
        while (position > 0 && sorted[position - 1] > entering)
        {
            sorted[position] = sorted[position - 1];
            position--;
        }
        sorted[position] = entering;
    }

    // Replaces the value leaving by the value entering in the width ascending values of sorted.
    internal static void Slide(float* sorted, int width, float leaving, float entering)
    {
        var low = 0;
        var high = width - 1;
        while (low < high)
        {
            var middle = low + ((high - low) >> 1);
            if (sorted[middle] < leaving)
                low = middle + 1;
            else
                high = middle;
        }
        for (var index = low; index < width - 1; index++)
            sorted[index] = sorted[index + 1];
        Insert(sorted, width - 1, entering);
    }

    // A result that is not finite makes the row invalid.
    internal static float Value(float* sorted, int width)
    {
        var total = (long)width * (width + 1) / 2;
        var lower = (total - 1) / 2;
        var upper = total / 2;
        // The nearest averages known on each side of the median.
        var below = Average(sorted[0], sorted[0]);
        var above = Average(sorted[width - 1], sorted[width - 1]);
        var median = Quantile(sorted, width, 0.5f);
        var first = Quantile(sorted, width, 0.25f);
        var third = Quantile(sorted, width, 0.75f);
        var trial = (median / 3.0f) + (first / 3.0f) + (third / 3.0f);
        var density = 0.75f * total / (third - first);
        var target = (0.5f * (lower + upper)) + 0.5f;
        var previous = 0.0f;
        var previousCount = 0L;
        var walks = WalkBudget / ((long)width * width);
        if (walks < LeastWalks)
            walks = LeastWalks;
        for (var walk = 0L; walk < walks && below != above; walk++)
        {
            var count = 0L;
            var largest = float.NegativeInfinity;
            var smallest = float.PositiveInfinity;
            var last = width - 1;
            for (var index = 0; index < width; index++)
            {
                var value = sorted[index];
                while (last >= index && Average(value, sorted[last]) > trial)
                    last--;
                if (last >= index)
                {
                    count += last - index + 1;
                    var pair = Average(value, sorted[last]);
                    if (pair > largest)
                        largest = pair;
                }
                var next = last + 1 > index ? last + 1 : index;
                if (next < width)
                {
                    var pair = Average(value, sorted[next]);
                    if (pair < smallest)
                        smallest = pair;
                }
            }
            // largest has rank count - 1 and smallest has rank count.
            if ((total & 1L) != 0L)
            {
                if (count - 1 == lower)
                    return largest;
                if (count == lower)
                    return smallest;
            }
            else if (count == upper)
            {
                return Middle(largest, smallest);
            }
            if (count <= lower)
                below = smallest;
            else
                above = largest;
            var missing = target - count;
            var step = walk == 0 ? trial + (missing / density) : trial + (missing * (trial - previous) / (count - previousCount));
            previous = trial;
            previousCount = count;
            if (!(step >= below && step <= above))
                step = trial + (missing / density);
            step = step < below ? below : (step > above ? above : step);
            trial = float.IsFinite(step) ? step : (below * 0.5f) + (above * 0.5f);
            // A trial at the upper end would count every pair up to it again: the float below it makes each walk pass a pair.
            if (trial >= above && above > below)
                trial = Under(above);
        }
        if (below == above)
            return below;
        return trial < below ? below : (trial > above ? above : trial);
    }

    // The mean of the two middle averages, rounded once, ties to even, for the source and this form alike. A sum below 2^-125
    // is exact, so halving it is the one rounding; a sum that overflows is of halves that are exact.
    internal static float Middle(float lower, float upper)
    {
        var sum = lower + upper;
        return float.IsFinite(sum) ? sum * 0.5f : (lower * 0.5f) + (upper * 0.5f);
    }

    private static float Under(float value)
    {
        if (value == 0.0f)
            return -float.Epsilon;
        var bits = System.BitConverter.SingleToInt32Bits(value);
        return System.BitConverter.Int32BitsToSingle(value > 0.0f ? bits - 1 : bits + 1);
    }

    // Halved by a multiplication, which has the bits of the source's division by 2: the card divides by a longer path for
    // numbers near zero, and a walk halves three sums per value.
    private static float Average(float left, float right) => (left + right) * 0.5f;

    private static float Quantile(float* sorted, int width, float probability)
    {
        var position = probability * (width - 1);
        var lower = (int)position;
        var upper = lower + 1 < width ? lower + 1 : width - 1;
        return sorted[lower] + ((position - lower) * (sorted[upper] - sorted[lower]));
    }
}
