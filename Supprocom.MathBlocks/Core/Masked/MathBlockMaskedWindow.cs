namespace Supprocom.MathBlocks;

// The shared core of the masked expanding and recursive operations: sequence.exponential-moving-average, vector.cumulative-sum,
// path.cumulative-deviation, path.hysteresis and path.reflected-cumulative-sum. One source for CoreCLR and the device: this file is
// compiled into Supprocom.MathBlocks, and MathBlocks.CudaSourceGenerator transpiles it together with SequencePathModule.cs, as it does
// for the type rules (TypeRuleUnit.cs). It holds no CSharp2CUDA type, only plain static methods over ints, floats and pointers: no
// LINQ, no allocation, no exceptions, no generics. The caller validates the inputs (equal lengths, W >= 1, 0 <= K < W, K an integer,
// the parameters of the base operation) and supplies the arrays; the presence and validity flags are ints (0 or 1).
//
// A slot is absent when presence is 0 and only then; only absent slots count toward K. A present non-finite value is a data error,
// not missing data: it enters the state as today's operation would, and the call reports it (the return value), whatever K is. The
// same holds for a present slot whose result is non-finite (an overflow of the state), which today's operation turns into an invalid
// result: one bad row invalidates the whole output. A re-seed does not undo it. The state holds across an absent slot (the
// EMA decays by delta, the slots since the previous present one). A gap of more than K absent slots re-seeds the state at the next
// present slot, as at today's index 0. Row t is valid when slot t is present, t - seed + 1 >= W and the W slots ending at t hold at
// most K absent; an invalid row holds the fill (or 0 in the validity form). The work per row is constant: the EMA decay comes from
// a table of K + 2 products formed once per call in the order of repeated multiplication (so the bits are those of the loop), and
// the absent count of the window slides by one slot per row (an integer, so it is exact). The mask only selects.
internal static unsafe class MathBlockMaskedWindow
{
    private enum ExpandingKind
    {
        ExponentialMovingAverage = 0,
        CumulativeSum = 1,
        CumulativeDeviation = 2,
        Hysteresis = 3,
        ReflectedCumulativeSum = 4
    }

    internal const int ExponentialMovingAverageKind = (int)ExpandingKind.ExponentialMovingAverage;
    internal const int CumulativeSumKind = (int)ExpandingKind.CumulativeSum;
    internal const int CumulativeDeviationKind = (int)ExpandingKind.CumulativeDeviation;
    internal const int HysteresisKind = (int)ExpandingKind.Hysteresis;
    internal const int ReflectedCumulativeSumKind = (int)ExpandingKind.ReflectedCumulativeSum;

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

    // 1 when slot is before the series or absent; 0 when it is present.
    internal static int AbsentSlot(int* present, int slot)
    {
        var usable = slot >= 0 && present[slot] != 0;
        return usable ? 0 : 1;
    }

    // One masked pass over n rows. kind selects the operation; first and second are its parameters: alpha for the EMA, the reference
    // for the cumulative deviation, the lower and upper thresholds (first, second) for the hysteresis; the other kinds ignore them.
    // validity 0 writes the values (the fill on invalid rows) to values; validity 1 writes 1 or 0 to valid; the other array is not
    // written, so the device passes its one output buffer as both. decayTable holds maxMissing + 2 floats and is read and written for
    // the EMA only. The result is 1, or 0 when a present value or a present row's result is non-finite: the whole output is then invalid,
    // as today's operation gives, at any K (the arrays hold the rows that were computed).
    internal static int Expanding(
        int kind, int validity, float* x, int* present, int n, float first, float second, int width, int maxMissing, float fill,
        float* decayTable, float* values, int* valid)
    {
        var decay = 1f - first;
        var decayTableEnd = maxMissing + 1;
        var warmupSpan = width - 1;
        if (kind == ExponentialMovingAverageKind)
        {
            decayTable[0] = 1f;
            for (var d = 1; d <= decayTableEnd; d++)
                decayTable[d] = decayTable[d - 1] * decay;
        }

        var seeded = false;
        var seed = 0;
        var last = 0;
        var state = 0f;
        var minimum = 0f;
        var absent = width;
        var finite = 1;
        for (var t = 0; t < n; t++)
        {
            var value = x[t];
            var here = present[t] != 0;
            var delta = t - last;
            var reseed = !seeded || delta > decayTableEnd;

            // The EMA decay a = (1 - alpha)^delta, delta capped at maxMissing + 1 (a larger delta re-seeds); c = alpha for delta 1,
            // today's exact form, and 1 - a otherwise.
            var a = 1f;
            if (kind == ExponentialMovingAverageKind)
                a = decayTable[delta < decayTableEnd ? delta : decayTableEnd];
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

            // The window of the W slots ending at t: slot t enters and slot t - W leaves.
            absent += AbsentSlot(present, t) - AbsentSlot(present, t - width);
            finite = here && !(IsFinite(value) && IsFinite(output)) ? 0 : finite;
            var ok = here && t - seed >= warmupSpan && absent <= maxMissing;
            if (validity == 0)
                values[t] = ok ? output : fill;
            else
                valid[t] = ok ? 1 : 0;
        }

        return finite;
    }
}
