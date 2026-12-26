using System.Globalization;
using System.Reflection;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Checks the shared core of the masked expanding and recursive operations against today's operations and a naive reference.</summary>
public sealed class MathBlockMaskedWindowTests
{
    private const float Fill = -7.5f;
    private const float Alpha = 0.3f;
    private const float Reference = 0.75f;
    private const float Lower = -2f;
    private const float Upper = 3f;

    // The kind numbers of MathBlockMaskedWindow (internal; the tests reach the core through the registered operations).
    private const int ExponentialMovingAverageKind = 0;
    private const int CumulativeSumKind = 1;
    private const int CumulativeDeviationKind = 2;
    private const int HysteresisKind = 3;
    private const int ReflectedCumulativeSumKind = 4;

    private static readonly int[] Kinds = [ExponentialMovingAverageKind, CumulativeSumKind, CumulativeDeviationKind, HysteresisKind, ReflectedCumulativeSumKind];

    private static int Bits(float value) => BitConverter.SingleToInt32Bits(value);

    private static float[] RandomSeries(Random random, int count)
    {
        var values = new float[count];
        for (var index = 0; index < count; index++)
        {
            values[index] = random.Next(8) switch
            {
                0 => 0f,
                1 => -0f,
                2 => random.Next(-3, 4),
                3 => (float)(random.NextDouble() * 1e6),
                _ => (float)((random.NextDouble() - 0.5) * 20.0),
            };
        }

        return values;
    }

    private static (float[] Values, bool[] Valid) Masked(int kind, float[] x, bool[] present, int width, int missing)
    {
        var value = MathBlockCatalog.Standard.Get(Identifiers[kind] + "-masked", 1)
            .Evaluate(OperationInputs(kind, x, present, width, missing, validity: false));
        var sibling = MathBlockCatalog.Standard.Get(Identifiers[kind] + "-masked-valid", 1)
            .Evaluate(OperationInputs(kind, x, present, width, missing, validity: true));
        Assert.True(value.IsValid);
        Assert.True(sibling.IsValid);
        return (value.AsVector().ToArray(), sibling.AsBooleanVector().ToArray());
    }

    private static (float First, float Second) Parameters(int kind) => kind switch
    {
        ExponentialMovingAverageKind => (Alpha, 0f),
        CumulativeDeviationKind => (Reference, 0f),
        HysteresisKind => (Lower, Upper),
        _ => (0f, 0f),
    };

    private static float[] Today(int kind, float[] x) => kind switch
    {
        ExponentialMovingAverageKind => MathBlockVectorMath.ExponentialMovingAverage(x, Alpha),
        CumulativeSumKind => MathBlockVectorMath.CumulativeSum(x),
        CumulativeDeviationKind => MathBlockPath.CumulativeDeviation(x, Reference),
        HysteresisKind => MathBlockPath.Hysteresis(x, Lower, Upper),
        _ => MathBlockPath.ReflectedCumulativeSum(x),
    };

    private unsafe delegate int CoreDelegate(
        int kind,
        int validity,
        float* x,
        int* present,
        int n,
        float first,
        float second,
        int width,
        int maxMissing,
        float fill,
        float* decayTable,
        float* values,
        int* valid);

    private static readonly CoreDelegate CoreCall = typeof(MathBlockCatalog).Assembly
        .GetType("Supprocom.MathBlocks.MathBlockMaskedWindow", throwOnError: true)!
        .GetMethod("Expanding", BindingFlags.Static | BindingFlags.NonPublic)!
        .CreateDelegate<CoreDelegate>();

    // The core itself (internal, bound once as a typed delegate), so a series can hold NaN and infinities, which no public vector can.
    private static unsafe (int Finite, float[] Values, bool[] Valid) Core(int kind, float[] x, bool[] present, int width, int missing)
    {
        var count = x.Length;
        var flags = new int[count];
        for (var index = 0; index < count; index++)
            flags[index] = present[index] ? 1 : 0;
        var values = new float[count];
        var valid = new int[count];
        var rows = new bool[count];
        var table = new float[missing + 2];
        var (first, second) = Parameters(kind);
        int finite;
        fixed (float* seriesPointer = x)
        fixed (int* flagsPointer = flags)
        fixed (float* tablePointer = table)
        fixed (float* valuesPointer = values)
        fixed (int* validPointer = valid)
        {
            finite = CoreCall(kind, 0, seriesPointer, flagsPointer, count, first, second, width, missing, Fill, tablePointer, valuesPointer, validPointer);
            var again = CoreCall(kind, 1, seriesPointer, flagsPointer, count, first, second, width, missing, Fill, tablePointer, valuesPointer, validPointer);
            Assert.Equal(finite, again);
        }

        for (var index = 0; index < count; index++)
            rows[index] = valid[index] != 0;
        return (finite, values, rows);
    }

    private static bool SameBits(float left, float right) => (float.IsNaN(left) && float.IsNaN(right)) || Bits(left) == Bits(right);

    private static float[] SeriesWithBadValues(Random random, int count)
    {
        var x = RandomSeries(random, count);
        if (random.Next(8) == 0)
        {
            float[] bad = [float.NaN, float.PositiveInfinity, float.NegativeInfinity, float.MaxValue, -float.MaxValue];
            var injected = random.Next(1, 3);
            for (var i = 0; i < injected; i++)
                x[random.Next(count)] = bad[random.Next(bad.Length)];
        }

        return x;
    }

    private static unsafe long ProveAllPresentEqualsToday(int series, int seed)
    {
        var random = new Random(seed);
        const int maxCount = 25;
        var flags = new int[maxCount];
        Array.Fill(flags, 1);
        var values = new float[maxCount];
        var valid = new int[maxCount];
        var table = new float[2];
        long rows = 0;
        fixed (int* flagsPointer = flags)
        fixed (float* tablePointer = table)
        fixed (float* valuesPointer = values)
        fixed (int* validPointer = valid)
        {
            for (var round = 0; round < series; round++)
            {
                var count = random.Next(1, maxCount + 1);
                var x = SeriesWithBadValues(random, count);
                var width = random.Next(1, count + 1);
                var inputFinite = true;
                for (var index = 0; index < count; index++)
                {
                    if (!float.IsFinite(x[index]))
                    {
                        inputFinite = false;
                        break;
                    }
                }

                fixed (float* seriesPointer = x)
                {
                    foreach (var kind in Kinds)
                    {
                        var today = Today(kind, x);
                        var (first, second) = Parameters(kind);
                        var finite = CoreCall(kind, 0, seriesPointer, flagsPointer, count, first, second, width, 0, Fill, tablePointer, valuesPointer, validPointer);
                        var again = CoreCall(kind, 1, seriesPointer, flagsPointer, count, first, second, width, 0, Fill, tablePointer, valuesPointer, validPointer);
                        Assert.Equal(finite, again);

                        var allFinite = inputFinite;
                        if (allFinite)
                        {
                            for (var index = 0; index < count; index++)
                            {
                                if (!float.IsFinite(today[index]))
                                {
                                    allFinite = false;
                                    break;
                                }
                            }
                        }

                        // The whole output is invalid exactly when today's input or result holds a non-finite value.
                        Assert.Equal(allFinite ? 1 : 0, finite);
                        for (var row = 0; row < count; row++)
                        {
                            Assert.Equal(row >= width - 1, valid[row] != 0);
                            if (valid[row] == 0)
                                continue;
                            Assert.True(SameBits(today[row], values[row]));
                            rows++;
                        }
                    }
                }
            }
        }

        return rows;
    }

    /// <summary>Verifies an all-present mask with K = 0 gives today's bits from row W-1 on 10^4 random series per operation.</summary>
    [Fact]
    public void AllPresentWithNoMissingEqualsTodayOnTenThousandSeries() =>
        Assert.True(ProveAllPresentEqualsToday(10_000, 17) > 0);

    /// <summary>Verifies an all-present mask with K = 0 gives today's bits from row W-1 on 10^6 random series per operation.</summary>
    [Fact]
    [Trait("Category", "Exhaustive")]
    public void AllPresentWithNoMissingEqualsTodayOnAMillionSeries() =>
        Assert.True(ProveAllPresentEqualsToday(1_000_000, 18) > 0);

    // The naive reference, written without the core. A state that holds across an absent slot is today's operation run on the
    // present values alone, so every segment (a run of present values with gaps of at most K) is compressed and handed to
    // today's function. The EMA, which decays over a gap, is a plain loop with repeated multiplication.
    private static (float[] Values, bool[] Valid) Expected(int kind, float[] x, bool[] present, int width, int missing)
    {
        var count = x.Length;
        var values = new float[count];
        var valid = new bool[count];
        var live = new bool[count];
        for (var slot = 0; slot < count; slot++)
            live[slot] = present[slot];

        var segmentStart = new int[count];
        var previous = -1;
        var start = -1;
        var outputs = new float[count];
        var members = new List<int>();
        void Flush()
        {
            if (members.Count == 0)
                return;
            var compressed = members.Select(slot => x[slot]).ToArray();
            if (kind == ExponentialMovingAverageKind)
            {
                var ema = compressed[0];
                outputs[members[0]] = ema;
                for (var i = 1; i < members.Count; i++)
                {
                    var delta = members[i] - members[i - 1];
                    var a = 1f;
                    for (var d = 0; d < delta; d++)
                        a *= 1f - Alpha;
                    var c = delta == 1 ? Alpha : 1f - a;
                    ema = c * compressed[i] + a * ema;
                    outputs[members[i]] = ema;
                }
            }
            else
            {
                var result = Today(kind, compressed);
                for (var i = 0; i < members.Count; i++)
                    outputs[members[i]] = result[i];
            }

            members.Clear();
        }

        for (var slot = 0; slot < count; slot++)
        {
            if (!live[slot])
                continue;
            if (previous < 0 || slot - previous - 1 > missing)
            {
                Flush();
                start = slot;
            }

            members.Add(slot);
            segmentStart[slot] = start;
            previous = slot;
        }

        Flush();
        for (var t = 0; t < count; t++)
        {
            var absent = 0;
            for (var slot = t - width + 1; slot <= t; slot++)
                absent += slot >= 0 && live[slot] ? 0 : 1;
            var ok = live[t] && t - segmentStart[t] + 1 >= width && absent <= missing;
            valid[t] = ok;
            values[t] = ok ? outputs[t] : Fill;
        }

        return (values, valid);
    }

    /// <summary>
    /// Verifies every one of the 2^9 masks, for widths 1 to 5 and every K below the width, against the naive reference. This
    /// covers 0, 1, K and K+1 absent slots, absence at the start, end and middle of a window, runs of K across window edges,
    /// an all-missing series, K = 0, K = W-1 and an absent slot t.
    /// </summary>
    [Fact]
    public void EveryMaskMatchesTheNaiveReferenceForEveryOperation()
    {
        var random = new Random(5);
        const int count = 9;
        for (var round = 0; round < 3; round++)
        {
            var x = RandomSeries(random, count);
            for (var mask = 0; mask < 1 << count; mask++)
            {
                var present = new bool[count];
                for (var slot = 0; slot < count; slot++)
                    present[slot] = (mask >> slot & 1) == 1;
                for (var width = 1; width <= 5; width++)
                {
                    for (var missing = 0; missing < width; missing++)
                    {
                        foreach (var kind in Kinds)
                        {
                            var (values, valid) = Masked(kind, x, present, width, missing);
                            var (expected, expectedValid) = Expected(kind, x, present, width, missing);
                            for (var row = 0; row < count; row++)
                            {
                                Assert.Equal(expectedValid[row], valid[row]);
                                Assert.Equal(Bits(expected[row]), Bits(values[row]));
                            }
                        }
                    }
                }
            }
        }
    }

    /// <summary>
    /// Verifies the core treats a present non-finite value as a data error and not as an absent slot: K absent slots plus one present
    /// NaN, infinity or overflow give an invalid output at any K, a re-seed after a longer gap does not undo it, and an absent slot
    /// holding NaN is ignored.
    /// </summary>
    [Fact]
    public void CorePresentNonFiniteValueInvalidatesAtAnyK()
    {
        foreach (var kind in Kinds)
        {
            foreach (var bad in new[] { float.NaN, float.PositiveInfinity, float.NegativeInfinity })
            {
                // Width 4, K 2: two absent slots plus the present bad value in one window.
                float[] x = [1f, 2f, bad, 4f, 5f, 6f, 7f, 8f];
                bool[] present = [true, false, true, false, true, true, true, true];
                Assert.Equal(0, Core(kind, x, present, 4, 2).Finite);
                Assert.Equal(0, Core(kind, x, present, 4, 3).Finite);

                // A gap of more than K re-seeds the state after the bad value, and the call stays invalid.
                bool[] gap = [true, true, true, false, false, false, true, true];
                float[] y = [1f, bad, 3f, 0f, 0f, 0f, 7f, 8f];
                Assert.Equal(0, Core(kind, y, gap, 2, 1).Finite);

                // The same value in an absent slot is ignored.
                bool[] hidden = [true, false, false, true, true, true, true, true];
                Assert.Equal(1, Core(kind, x, hidden, 4, 2).Finite);
            }
        }
    }

    /// <summary>Verifies a result that overflows (an infinity, as today's operation gives) invalidates the whole output at any K, also with absent slots.</summary>
    [Fact]
    public void OperationOverflowInvalidatesTheWholeOutputAtAnyK()
    {
        float[] x = [1f, float.MaxValue, float.MaxValue, 2f, 3f, 4f];
        bool[] present = [false, true, true, true, true, true];
        foreach (var kind in new[] { CumulativeSumKind, CumulativeDeviationKind, ReflectedCumulativeSumKind })
        {
            foreach (var (width, missing) in new[] { (3, 0), (3, 1), (3, 2), (1, 0) })
            {
                var value = MathBlockCatalog.Standard.Get(Identifiers[kind] + "-masked", 1)
                    .Evaluate(OperationInputs(kind, x, present, width, missing, validity: false));
                var sibling = MathBlockCatalog.Standard.Get(Identifiers[kind] + "-masked-valid", 1)
                    .Evaluate(OperationInputs(kind, x, present, width, missing, validity: true));
                Assert.False(value.IsValid, $"{kind} {width} {missing}");
                Assert.False(sibling.IsValid, $"{kind} {width} {missing}");
            }

            // The overflowing slot absent: the call is valid.
            bool[] skipped = [true, false, true, true, true, true];
            Assert.True(MathBlockCatalog.Standard.Get(Identifiers[kind] + "-masked", 1)
                .Evaluate(OperationInputs(kind, x, skipped, 3, 1, validity: false)).IsValid);
        }
    }

    /// <summary>Verifies an invalid series input (the result of an overflowing operation) gives an invalid result and sibling at K in {0, 2, W-1}.</summary>
    [Fact]
    public void InvalidSeriesInputGivesInvalidResultAndSibling()
    {
        var invalid = MathBlockCatalog.Standard.Get("vector.cumulative-sum", 1)
            .Evaluate([MathBlockValue.Vector([float.MaxValue, float.MaxValue, 1f, 2f])]);
        Assert.False(invalid.IsValid);
        bool[] present = [true, true, true, true];
        foreach (var kind in Kinds)
        {
            foreach (var missing in new[] { 0, 2, 3 })
            {
                foreach (var validity in new[] { false, true })
                {
                    var operation = MathBlockCatalog.Standard.Get(Identifiers[kind] + (validity ? "-masked-valid" : "-masked"), 1);
                    var inputs = OperationInputs(kind, [1f, 2f, 3f, 4f], present, 4, missing, validity);
                    inputs[0] = invalid;
                    Assert.False(operation.Evaluate(inputs).IsValid);
                }
            }
        }
    }

    /// <summary>Hand-checked rows: the cumulative sum holds across a gap of K, re-seeds after a longer one, and waits W rows after a seed.</summary>
    [Fact]
    public void CumulativeSumHoldsAndReseeds()
    {
        float[] x = [1f, 2f, 3f, 4f, 5f, 6f, 7f];
        bool[] present = [true, false, true, false, false, true, true];
        var (values, valid) = Masked(CumulativeSumKind, x, present, 2, 1);
        Assert.Equal([false, false, true, false, false, false, true], valid);
        Assert.Equal(4f, values[2]);
        Assert.Equal(13f, values[6]);
        var (_, windowed) = Masked(CumulativeSumKind, x, present, 3, 1);
        Assert.Equal([false, false, true, false, false, false, false], windowed);
    }

    /// <summary>Hand-checked EMA: a gap of one inside K = 1 decays by a = (1 - alpha)^2; a gap of two re-seeds.</summary>
    [Fact]
    public void ExponentialMovingAverageDecaysOverAGapAndReseedsAfterOne()
    {
        float[] y = [10f, 0f, 20f, 0f, 0f, 30f, 40f];
        bool[] presence = [true, false, true, false, false, true, true];
        var average = MathBlockCatalog.Standard.Get("sequence.exponential-moving-average-masked", 1);
        var outValues = average.Evaluate(
        [
            MathBlockValue.Vector(y), MathBlockValue.BooleanVector(presence), MathBlockValue.Scalar(0.5f), MathBlockValue.Scalar(2f),
            MathBlockValue.Scalar(1f), MathBlockValue.Scalar(Fill)
        ]).AsVector().ToArray();
        var outValid = Masked(ExponentialMovingAverageKind, y, presence, 2, 1).Valid;
        Assert.Equal([false, false, true, false, false, false, true], outValid);
        Assert.Equal(Fill, outValues[0]);
        Assert.Equal(0.75f * 20f + 0.25f * 10f, outValues[2]);
        Assert.Equal(0.5f * 40f + 0.5f * 30f, outValues[6]);
    }

    private static readonly string[] Identifiers =
    [
        "sequence.exponential-moving-average",
        "vector.cumulative-sum",
        "path.cumulative-deviation",
        "path.hysteresis",
        "path.reflected-cumulative-sum"
    ];

    private static MathBlockValue[] OperationInputs(int kind, float[] x, bool[] present, float width, float missing, bool validity)
    {
        var inputs = new List<MathBlockValue> { MathBlockValue.Vector(x), MathBlockValue.BooleanVector(present) };
        var (first, second) = Parameters(kind);
        if (kind is ExponentialMovingAverageKind or CumulativeDeviationKind or HysteresisKind)
            inputs.Add(MathBlockValue.Scalar(first));
        if (kind == HysteresisKind)
            inputs.Add(MathBlockValue.Scalar(second));
        inputs.Add(MathBlockValue.Scalar(width));
        inputs.Add(MathBlockValue.Scalar(missing));
        if (!validity)
            inputs.Add(MathBlockValue.Scalar(Fill));
        return [.. inputs];
    }

    /// <summary>Verifies each masked operation and its validity sibling give the reference's values and validity, with the fill on invalid rows.</summary>
    [Fact]
    public void RegisteredOperationsAndSiblingsFollowTheReference()
    {
        var random = new Random(11);
        foreach (var kind in Kinds)
        {
            var value = MathBlockCatalog.Standard.Get(Identifiers[kind] + "-masked", 1);
            var sibling = MathBlockCatalog.Standard.Get(Identifiers[kind] + "-masked-valid", 1);
            Assert.Equal(MathBlockCausality.Expanding, value.Causality.Kind);
            for (var round = 0; round < 300; round++)
            {
                var count = random.Next(1, 14);
                var x = RandomSeries(random, count);
                var present = new bool[count];
                for (var slot = 0; slot < count; slot++)
                    present[slot] = random.Next(4) != 0;
                var width = random.Next(1, 6);
                var missing = random.Next(0, width);
                var (expected, expectedValid) = Expected(kind, x, present, width, missing);
                var values = value.Evaluate(OperationInputs(kind, x, present, width, missing, validity: false));
                var flags = sibling.Evaluate(OperationInputs(kind, x, present, width, missing, validity: true));
                Assert.True(values.IsValid);
                Assert.Equal(count, values.AsVector().Count);
                Assert.Equal(expectedValid, flags.AsBooleanVector().ToArray());
                Assert.Equal(expected.Select(Bits), values.AsVector().ToArray().Select(Bits));
            }
        }
    }

    /// <summary>Verifies each whole-call invalid input gives an invalid value: widths, maximum missing, lengths and parameters.</summary>
    [Fact]
    public void WholeCallInvalidInputsAreInvalid()
    {
        float[] x = [1f, 2f, 3f, 4f];
        bool[] present = [true, true, true, true];
        foreach (var kind in Kinds)
        {
            foreach (var validity in new[] { false, true })
            {
                var operation = MathBlockCatalog.Standard.Get(Identifiers[kind] + (validity ? "-masked-valid" : "-masked"), 1);
                Assert.True(operation.Evaluate(OperationInputs(kind, x, present, 3f, 2f, validity)).IsValid);
                (float Width, float Missing)[] bad =
                [
                    (0f, 0f), (2.5f, 0f), (float.NaN, 0f), (float.PositiveInfinity, 0f), (3f, 3f), (3f, -1f), (3f, 0.5f), (3f, float.NaN)
                ];
                foreach (var (width, missing) in bad)
                    Assert.False(operation.Evaluate(OperationInputs(kind, x, present, width, missing, validity)).IsValid, string.Create(CultureInfo.InvariantCulture, $"{kind} {width} {missing}"));
                Assert.False(operation.Evaluate(OperationInputs(kind, x, present[..3], 3f, 1f, validity)).IsValid);
            }
        }

        var average = MathBlockCatalog.Standard.Get("sequence.exponential-moving-average-masked", 1);
        Assert.False(average.Evaluate([.. OperationInputs(ExponentialMovingAverageKind, x, present, 1f, 0f, false)
            .Select((input, index) => index == 2 ? MathBlockValue.Scalar(0f) : input)]).IsValid);
        var hysteresis = MathBlockCatalog.Standard.Get("path.hysteresis-masked", 1);
        Assert.False(hysteresis.Evaluate([.. OperationInputs(HysteresisKind, x, present, 1f, 0f, false)
            .Select((input, index) => index == 3 ? MathBlockValue.Scalar(Lower) : input)]).IsValid);
    }
}
