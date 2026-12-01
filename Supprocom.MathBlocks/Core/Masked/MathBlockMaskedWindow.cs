namespace Supprocom.MathBlocks;

// The shared core of the masked expanding and recursive operations: sequence.exponential-moving-average, vector.cumulative-sum,
// path.cumulative-deviation, path.hysteresis and path.reflected-cumulative-sum. Plain static methods over arrays and indices,
// so the same source can be transpiled for the device: no LINQ, no allocation, no exceptions, no generics. The caller
// validates the inputs at plan time (equal lengths, W >= 1, 0 <= K < W, K an integer) and supplies the output arrays.
//
// A slot is absent when presence is false; a present non-finite value is treated as absent. The state holds across an absent
// slot (the EMA decays by delta, the slots since the previous present one). A gap of more than K absent slots re-seeds the
// state at the next present slot, as at today's index 0. Row t is valid when slot t is present, t - seed + 1 >= W and the
// W slots ending at t hold at most K absent; an invalid row holds the fill. The per-row work is the W slots of the window
// (and K + 1 products for the EMA decay) whatever the mask: every loop has a fixed trip count and the mask only selects.
internal static class MathBlockMaskedWindow
{
    internal const int ExponentialMovingAverageKind = 0;
    internal const int CumulativeSumKind = 1;
    internal const int CumulativeDeviationKind = 2;
    internal const int HysteresisKind = 3;
    internal const int ReflectedCumulativeSumKind = 4;

    // True when the value is finite: a finite value minus itself is 0; an infinity or a NaN gives a NaN.
    internal static bool IsFinite(float value) => value - value == 0f;

    // The smaller of two finite values, with -0 smaller than +0, as MathBlockPrimitives.Min gives.
    internal static float Minimum(float left, float right)
    {
        var leftSmaller = left < right;
        var rightSmaller = right < left;
        var leftNegativeZero = left == 0f && 1f / left < 0f;
        return leftSmaller ? left : (rightSmaller ? right : (leftNegativeZero ? left : right));
    }

    // One masked pass. kind selects the operation; first and second are its parameters: alpha for the EMA, the reference for
    // the cumulative deviation, the lower and upper thresholds (first, second) for the hysteresis; the other kinds ignore them.
    // The output holds n rows, as today's operation does.
    internal static void Expanding(
        int kind, float[] x, bool[] present, int n, float first, float second, int width, int maxMissing, float fill,
        float[] values, bool[] valid)
    {
        var seeded = false;
        var seed = 0;
        var last = 0;
        var state = 0f;
        var minimum = 0f;
        var decay = 1f - first;
        for (var t = 0; t < n; t++)
        {
            var here = present[t] && IsFinite(x[t]);
            var delta = t - last;
            var reseed = !seeded || delta - 1 > maxMissing;
            var value = x[t];

            // The EMA decay a = (1 - alpha)^delta by fixed-order products; c = alpha for delta 1, today's exact form.
            var a = 1f;
            for (var d = 0; d <= maxMissing; d++)
                a = d < delta ? a * decay : a;
            var c = delta == 1 ? first : 1f - a;
            var average = reseed ? value : c * value + a * state;

            // The other kinds run from today's initial state (0) at a seed.
            var baseState = reseed ? 0f : state;
            var baseMinimum = reseed ? 0f : minimum;
            var summed = baseState + value;
            var deviated = baseState + (value - first);
            var raised = value >= second ? 1f : (value <= first ? -1f : baseState);
            var reflectedMinimum = Minimum(baseMinimum, summed);
            var updated = kind == ExponentialMovingAverageKind ? average
                : (kind == CumulativeSumKind || kind == ReflectedCumulativeSumKind ? summed
                : (kind == CumulativeDeviationKind ? deviated : raised));
            var output = kind == ReflectedCumulativeSumKind ? summed - reflectedMinimum : updated;

            state = here ? updated : state;
            minimum = here ? (kind == ReflectedCumulativeSumKind ? reflectedMinimum : baseMinimum) : minimum;
            seed = here && reseed ? t : seed;
            seeded = seeded || here;
            last = here ? t : last;

            var absent = 0;
            for (var i = 0; i < width; i++)
            {
                var slot = t - width + 1 + i;
                absent += slot >= 0 && present[slot] && IsFinite(x[slot]) ? 0 : 1;
            }

            var ok = here && t - seed + 1 >= width && absent <= maxMissing;
            values[t] = ok ? output : fill;
            valid[t] = ok;
        }
    }
}
