using System.Globalization;
using System.Runtime.InteropServices;
using Supprocom.MathBlocks.Cuda;
using static Supprocom.MathBlocks.Tests.MathBlockWindowTestSupport;
using Driver = Supprocom.MathBlocks.Tests.MathBlockCudaWorkerTestsBaseOpcodeDispatch.CudaDriver;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Calls <c>mathblocks_window_pair_series</c> and <c>mathblocks_window_pair_values</c> from a consumer-owned kernel, as a caller has to: it asks
/// how many numbers a series keeps, makes its memory from the answer, fills it once a window, and tells both functions that room. Each of the
/// twelve values of every window is compared, bit for bit, with the plain sums computed in this test. Where all numbers lie in the usual range
/// (<see cref="PlainValues"/>) it is also compared with the window operation it stands for: with <c>mathblocks_window_value</c> for the source
/// in the same kernel, with the operation on CoreCLR, and with the operation as <see cref="MathBlocksCUDAWorker"/> runs it. Elsewhere the
/// operations scale the numbers and the pair function does not. A statistic without a valid result has to be the quiet NaN 0x7fc00000.
/// </summary>
public sealed class MathBlockWindowPairValuesDeviceTests
{
    private const uint NoValue = 0x7fc00000u;
    private const int Block = 128;
    private const int SeriesRows = 3_000;
    private const int RandomCases = 2_000;
    private const float Fill = -98_765.25f;

    // What the kept numbers hold before a launch, so that a number that was not written shows.
    private const float Mark = 4_242.25f;

    // NVRTC ignores source line endings; this is not a fingerprinted fixture.
#pragma warning disable MA0136
    private const string Kernel = """
        // Asked with no room, as a caller does before it makes its memory.
        extern "C" __global__ void pair_kept_count_probe(int* needed)
        {
            needed[0] = mathblocks_window_pair_series(nullptr, 0, nullptr, 0);
        }

        extern "C" __global__ void pair_values_probe(
            int windows, const float* data, const int* first, const int* second, const int* width, const int* sources,
            int needed, float* kept, unsigned int* together, unsigned int* alone)
        {
            int window = blockIdx.x * blockDim.x + threadIdx.x;
            if (window >= windows)
                return;
            const float* a = data + first[window];
            const float* b = data + second[window];
            int count = width[window];
            float* a_kept = kept + (2 * window) * needed;
            float* b_kept = a_kept + needed;
            mathblocks_window_pair_series(a, count, a_kept, needed);
            mathblocks_window_pair_series(b, count, b_kept, needed);
            float values[12];
            mathblocks_window_pair_values(a, b, count, a_kept, b_kept, needed, values);
            for (int index = 0; index < 12; ++index)
            {
                float value = 0.0f;
                bool valid = index < 8
                    ? mathblocks_window_value(sources[index], a, b, 0, count, 0, 0, 0, &value)
                    : mathblocks_window_value(sources[index], b, a, 0, count, 0, 0, 0, &value);
                together[12 * window + index] = __float_as_uint(values[index]);
                alone[12 * window + index] = valid ? __float_as_uint(value) : 0x7fc00000u;
            }
        }

        // No kept numbers may be read here: the room is smaller than a series needs, or the count is below 1. So the pair function is given
        // no_kept for them, which the test passes as a null pointer, and a read would end the launch with an error. The series function
        // gets memory that holds the needed number for each series, so that a number it writes into too little room shows.
        extern "C" __global__ void pair_no_kept_probe(
            int windows, const float* data, const int* first, const int* second, const int* width,
            int needed, int room, float* kept, const float* no_kept, int* returned, unsigned int* together)
        {
            int window = blockIdx.x * blockDim.x + threadIdx.x;
            if (window >= windows)
                return;
            const float* a = data + first[window];
            const float* b = data + second[window];
            int count = width[window];
            float* a_kept = kept + (2 * window) * needed;
            float* b_kept = a_kept + needed;
            returned[2 * window] = mathblocks_window_pair_series(a, count, a_kept, room);
            returned[2 * window + 1] = mathblocks_window_pair_series(b, count, b_kept, room);
            float values[12];
            mathblocks_window_pair_values(a, b, count, no_kept, no_kept, room, values);
            for (int index = 0; index < 12; ++index)
                together[12 * window + index] = __float_as_uint(values[index]);
        }
        """;
#pragma warning restore MA0136

    // The twelve values in the function's order: the source, and whether it gets the two series in the other order.
    private static readonly (string Source, bool Swapped)[] Statistics =
    [
        ("statistics.pearson-correlation", false), ("statistics.linear-r-squared", false),
        ("statistics.population-covariance", false), ("statistics.sample-covariance", false),
        ("statistics.linear-slope", false), ("statistics.linear-intercept", false),
        ("statistics.weighted-mean", false), ("statistics.weighted-population-variance", false),
        ("statistics.linear-slope", true), ("statistics.linear-intercept", true),
        ("statistics.weighted-mean", true), ("statistics.weighted-population-variance", true)
    ];

    private static readonly MathBlockOperation[] Forms = [.. Statistics.Select(statistic => Form(statistic.Source))];

    private static readonly MathBlockOperation[] Validities = [.. Statistics.Select(statistic => Validity(statistic.Source))];

    // The fill of each form for series without a unit.
    private static readonly MathBlockValue[] Fills =
    [
        .. Forms.Select(form => MathBlockValue.Scalar(
            Fill,
            form.ResolveOutputType([MathBlockType.Vector(default, 1), MathBlockType.Vector(default, 1), MathBlockType.Scalar(), MathBlockType.Scalar()]).Unit))
    ];

    private static readonly int[] Widths = [1, 2, 3, 6, 12, 89, 256];

    private static readonly float[] Special =
    [
        float.NaN, float.PositiveInfinity, float.NegativeInfinity, 0f, -0f, float.MaxValue, -float.MaxValue, float.MaxValue / 2f, 1e30f,
        1.17549435e-38f, -1.17549435e-38f, float.Epsilon, -float.Epsilon, 1e-40f, 1f, -1f, 2f, 0.5f, 3e38f, 1e-30f, 16_777_216f, 1e10f, -1e10f, 0.1f
    ];

    private static readonly float[] Scales = [1e38f, 3e38f, 1e30f, 1e20f, 1e-20f, 1e-30f, 1e-38f, 1e-42f, 1e-45f];

    /// <summary>
    /// Verifies the twelve values on single windows of 1, 2, 3, 6, 12, 89 and 256 rows: constant windows of NaN, both infinities, both zeros,
    /// the largest and the smallest numbers; one such number among ordinary ones; weights that are all zero, that add up to zero and that are
    /// negative; large and small magnitudes; random bit patterns; random finite numbers; ordinary numbers; small whole numbers; each also
    /// with the same series on both sides. The references are <c>mathblocks_window_value</c> in the same kernel and the operation on CoreCLR.
    /// </summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    [Trait("Category", "WindowCuda")]
    public void CUDAWindowPairValuesMatchEachWindowOperationOnSingleWindows()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var windows = new Windows();
        AddCases(windows);
        using var card = new Card();
        var (together, alone) = card.Values(windows);
        var differences = new Differences();
        var counts = CompareWithWindowValue(windows, together, alone, differences);
        CompareCasesWithCoreCLR(windows, together, differences);
        Assert.True(differences.None, differences.ToString());
        AssertBothOutcomes(counts, 20_000, 40_000);
    }

    /// <summary>
    /// Verifies the twelve values on every window of 1, 2, 3, 6, 12, 89 and 256 rows of two finite series that run through the same kinds of
    /// numbers, and of one series with itself. The references are <c>mathblocks_window_value</c> in the same kernel, the operation on CoreCLR
    /// and the operation as <see cref="MathBlocksCUDAWorker"/> runs it.
    /// </summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    [Trait("Category", "WindowCuda")]
    public void CUDAWindowPairValuesMatchEachWindowOperationOnEveryWindowOfTwoSeries()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var windows = new Windows();
        var series = Widths.Select(width => AddSeries(windows, width)).ToArray();
        using var card = new Card();
        var (together, alone) = card.Values(windows);
        var differences = new Differences();
        var counts = CompareWithWindowValue(windows, together, alone, differences);
        var worker = new MathBlocksCUDAWorker();
        foreach (var item in series)
            CompareSeries(windows, item, together, differences, worker);

        Assert.True(differences.None, differences.ToString());
        AssertBothOutcomes(counts, 5_000, 5_000);
    }

    /// <summary>
    /// Verifies the two cases without values, with a null pointer in place of both kept series, so that reading one ends the launch with an
    /// error. With less room than <c>mathblocks_window_pair_series</c> needs, for every smaller room and every single window of the other
    /// test: that function returns the number it needs and writes nothing, and <c>mathblocks_window_pair_values</c> gives twelve NaN. With
    /// the whole room and a count below 1: twelve NaN as well.
    /// </summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    [Trait("Category", "WindowCuda")]
    public void CUDAWindowPairValuesAreNaNAndNoKeptNumberIsReadWithTooLittleRoomOrNoRows()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var windows = new Windows();
        AddCases(windows);
        using var card = new Card();
        var needed = card.KeptCount();
        Assert.True(needed > 0, $"mathblocks_window_pair_series needs {needed} numbers.");
        var mark = BitConverter.SingleToUInt32Bits(Mark);
        var failures = new List<string>();
        for (var room = 0; room < needed; room++)
        {
            var (kept, returned, together) = card.WithoutKept(windows, needed, room);
            var wrongCount = returned.Count(value => value != needed);
            var written = kept.Count(value => value != mark);
            var numbers = together.Count(value => value != NoValue);
            if (wrongCount != 0 || written != 0 || numbers != 0)
            {
                failures.Add(string.Create(
                    CultureInfo.InvariantCulture,
                    $"Room for {room} of {needed} numbers, {windows.Count} windows: {wrongCount} calls returned another number than {needed}, {written} kept numbers were written, {numbers} of the twelve values are not NaN."));
            }
        }

        var withoutRows = new Windows();
        AddCountCases(withoutRows);
        var (_, returnedWithoutRows, togetherWithoutRows) = card.WithoutKept(withoutRows, needed, needed);
        var wrongCountWithoutRows = returnedWithoutRows.Count(value => value != needed);
        var numbersWithoutRows = togetherWithoutRows.Count(value => value != NoValue);
        if (wrongCountWithoutRows != 0 || numbersWithoutRows != 0)
        {
            failures.Add(string.Create(
                CultureInfo.InvariantCulture,
                $"A count below 1 with the whole room, {withoutRows.Count} windows: {wrongCountWithoutRows} calls returned another number than {needed}, {numbersWithoutRows} of the twelve values are not NaN."));
        }

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures));
    }

    // Each value against mathblocks_window_value for its source; returns in how many windows each value had a result and had none.
    private static (int[] With, int[] Without) CompareWithWindowValue(Windows windows, uint[] together, uint[] alone, Differences differences)
    {
        var with = new int[Statistics.Length];
        var without = new int[Statistics.Length];
        var usual = 0;
        for (var window = 0; window < windows.Count; window++)
        {
            var plain = windows.Plain(window);
            usual += plain.Usual ? 1 : 0;
            for (var index = 0; index < Statistics.Length; index++)
            {
                var value = together[(12 * window) + index];
                if (value == NoValue)
                    without[index]++;
                else
                    with[index]++;
                if (value != plain.Bits[index])
                    differences.Add("the plain sums", windows, window, index, value, plain.Bits[index]);
                if (plain.Usual && value != alone[(12 * window) + index])
                    differences.Add("mathblocks_window_value", windows, window, index, value, alone[(12 * window) + index]);
            }
        }

        Assert.True(usual >= 10_000, $"Only {usual} of {windows.Count} windows lie in the usual range.");
        return (with, without);
    }

    // The windows have to show both outcomes of every value, or the comparison says little.
    private static void AssertBothOutcomes((int[] With, int[] Without) counts, int with, int without)
    {
        for (var index = 0; index < Statistics.Length; index++)
        {
            Assert.True(counts.With[index] >= with, $"Value {index} had a result in only {counts.With[index]} windows.");
            Assert.True(counts.Without[index] >= without, $"Value {index} was without a result in only {counts.Without[index]} windows.");
        }
    }

    // A count below 1 is not a window and has no value in any of the twelve, whatever lies behind the two pointers.
    private static void AddCountCases(Windows windows)
    {
        var a = new float[12];
        var b = new float[12];
        for (var index = 0; index < a.Length; index++)
        {
            a[index] = index + 1.0f;
            b[index] = (2.0f * index) - 3.0f;
        }

        foreach (var count in new[] { 0, -1, -2, -7, int.MinValue })
            windows.AddCountCase(string.Create(CultureInfo.InvariantCulture, $"a count of {count}"), count, a, b);
    }

    // Each case is one window of each series, once with two series and once with the first series on both sides.
    private static void AddCases(Windows windows)
    {
        var random = new Random(20_270_101);
        var a = new float[256];
        var b = new float[256];
        AddCountCases(windows);
        foreach (var width in Widths)
        {
            AddSpecialCases(windows, random, width, a, b);
            AddRandomCases(windows, random, width, a, b);
            AddZeroWeightCases(windows, random, width, a, b);
        }

        AddCancellingWeightCases(windows);

        // The covariance of these four pairs, 5e-31, is lost when each series takes one power of two.
        windows.AddCase("large pairs with a zero, small pairs without", 4, [1e20f, -1e20f, 1e-30f, -1e-30f], [0f, 0f, 1f, -1f]);
    }

    // Weights that nearly cancel, so that the weighted mean is far beyond the values and the squares of the deviations from it overflow in the
    // scale of the single operation: with the smallest values, and with values above 2^31 whose largest has a weight of 0.
    private static void AddCancellingWeightCases(Windows windows)
    {
        const int half = 600;
        var small = new float[(2 * half) + 2];
        var weights = new float[small.Length];
        for (var row = 0; row < small.Length; row++)
        {
            small[row] = (row < half ? 1.5f : 1f) * MathF.ScaleB(1f, -26);
            weights[row] = row < half ? 16_000_000f : row < 2 * half ? -16_000_000f : 1e-5f;
        }

        windows.AddCase("small numbers, weights that nearly cancel", small.Length, small, weights);
        windows.AddCase("small numbers, weights that nearly cancel", small.Length, weights, small);

        for (var power = -20; power <= 20; power++)
        {
            float[] large = [MathF.ScaleB(1f, 34), MathF.ScaleB(1.5f, 33), MathF.ScaleB(1f, 70), MathF.ScaleB(1f, 30)];
            float[] cancelling = [MathF.ScaleB(1f, 10), -MathF.ScaleB(1f, 10), 0f, MathF.ScaleB(1f, power)];
            windows.AddCase("no weight on a huge number, weights that nearly cancel", large.Length, large, cancelling);
            windows.AddCase("no weight on a huge number, weights that nearly cancel", large.Length, cancelling, large);
        }
    }

    // A weight of 0 leaves its value out: also one that is not finite, and the largest one, by which the others are scaled.
    private static void AddZeroWeightCases(Windows windows, Random random, int width, float[] a, float[] b)
    {
        foreach (var (rest, left) in new[]
        {
            (1f, float.NaN), (1f, float.PositiveInfinity), (1f, float.NegativeInfinity), (1e-3f, 1f), (1e-3f, 1e-2f), (1e-20f, 1f), (1f, 1e20f), (1e15f, 1e20f)
        })
        {
            foreach (var at in new[] { 0, width / 2, width - 1 })
            {
                for (var row = 0; row < width; row++)
                {
                    a[row] = rest * Ordinary(random);
                    b[row] = Ordinary(random);
                }

                a[at] = left;
                b[at] = 0f;
                windows.AddCase("a weight of zero on the largest number or one that is not finite", width, a, b);
                windows.AddCase("a weight of zero on the largest number or one that is not finite", width, b, a);
            }
        }
    }

    private static float Unit(Random random) => random.NextSingle();

    private static float Ordinary(Random random) => (random.NextSingle() * 4f) - 2f;

    private static float Bits(Random random) => BitConverter.Int32BitsToSingle(random.Next(int.MinValue, int.MaxValue));

    private static float Finite(Random random)
    {
        while (true)
        {
            var value = Bits(random);
            if (float.IsFinite(value))
                return value;
        }
    }

    // Constant windows, one special number among ordinary ones, and the three kinds of weights.
    private static void AddSpecialCases(Windows windows, Random random, int width, float[] a, float[] b)
    {
        foreach (var x in Special)
        {
            foreach (var y in Special)
            {
                Array.Fill(a, x, 0, width);
                Array.Fill(b, y, 0, width);
                windows.AddCase("a constant window", width, a, b);
            }
        }

        foreach (var x in Special)
        {
            for (var place = 0; place < 3; place++)
            {
                for (var side = 0; side < 3; side++)
                {
                    for (var row = 0; row < width; row++)
                    {
                        a[row] = Ordinary(random);
                        b[row] = Ordinary(random);
                    }

                    var at = place == 0 ? 0 : place == 1 ? width / 2 : width - 1;
                    if (side != 1)
                        a[at] = x;
                    if (side != 0)
                        b[at] = x;
                    windows.AddCase("one special number among ordinary ones", width, a, b);
                }
            }
        }

        for (var form = 0; form < 3; form++)
        {
            for (var row = 0; row < width; row++)
            {
                a[row] = Ordinary(random);
                b[row] = form == 0 ? 0f : form == 1 ? -0f : row % 2 == 1 ? -0f : 0f;
            }

            windows.AddCase("weights all zero", width, a, b);
            windows.AddCase("weights all zero", width, b, a);
        }

        foreach (var x in new[] { 1f, 0.1f, 1e30f, 1e-30f })
        {
            for (var row = 0; row < width; row++)
            {
                a[row] = Ordinary(random);
                b[row] = width % 2 == 1 && row == width - 1 ? 0f : row % 2 == 1 ? -x : x;
            }

            windows.AddCase("weights that add up to zero", width, a, b);
            windows.AddCase("weights that add up to zero", width, b, a);
        }

        for (var form = 0; form < 2; form++)
        {
            for (var row = 0; row < width; row++)
            {
                a[row] = Ordinary(random);
                b[row] = form == 0 ? -MathF.Abs(Ordinary(random)) : -1f - Unit(random);
            }

            windows.AddCase("negative weights", width, a, b);
            windows.AddCase("negative weights", width, b, a);
        }
    }

    // Large and small magnitudes, random bit patterns, random finite numbers, ordinary numbers and small whole numbers.
    private static void AddRandomCases(Windows windows, Random random, int width, float[] a, float[] b)
    {
        foreach (var x in Scales)
        {
            foreach (var y in Scales)
            {
                for (var centred = 0; centred < 2; centred++)
                {
                    for (var row = 0; row < width; row++)
                    {
                        a[row] = x * (Unit(random) - (centred * 0.5f));
                        b[row] = y * (Unit(random) - (centred * 0.5f));
                    }

                    windows.AddCase("large and small magnitudes", width, a, b);
                }
            }
        }

        for (var draw = 0; draw < RandomCases; draw++)
        {
            for (var row = 0; row < width; row++)
            {
                a[row] = Bits(random);
                b[row] = Bits(random);
            }

            windows.AddCase("random bit patterns", width, a, b);
            for (var row = 0; row < width; row++)
            {
                a[row] = Finite(random);
                b[row] = Finite(random);
            }

            windows.AddCase("random finite numbers", width, a, b);
            for (var row = 0; row < width; row++)
            {
                a[row] = Ordinary(random);
                b[row] = Ordinary(random);
            }

            windows.AddCase("ordinary numbers", width, a, b);
            if (draw % 4 != 0)
                continue;
            for (var row = 0; row < width; row++)
            {
                a[row] = random.Next(5) - 2;
                b[row] = random.Next(5) - 2;
            }

            windows.AddCase("small whole numbers", width, a, b);
        }
    }

    // Two finite series that run through the kinds in stretches of 250 rows, and every window of the width in them: with both series, and with the
    // first series on both sides.
    private static Series AddSeries(Windows windows, int width)
    {
        var random = new Random(20_270_102 + width);
        var a = new float[SeriesRows];
        var b = new float[SeriesRows];
        for (var row = 0; row < SeriesRows; row++)
        {
            var ordinary = (random.NextSingle() * 4f) - 2f;
            var other = (random.NextSingle() * 4f) - 2f;
            float whole = random.Next(5) - 2;
            float otherWhole = random.Next(5) - 2;
            (a[row], b[row]) = (row / 250) switch
            {
                1 => (whole, otherWhole),
                2 => (1.25f, other),
                3 => (ordinary, row % 2 == 1 ? -0f : 0f),
                4 => (ordinary, -MathF.Abs(other) - 0.5f),
                5 => (1e30f * ordinary, 1e20f * other),
                6 => (1e-30f * ordinary, 1e-20f * other),
                7 => (1e-42f * ordinary, 1e-42f * other),
                8 => (1.5e38f * ordinary, other),
                9 => (ordinary, row % 2 == 1 ? -0.1f : 0.1f),
                10 => (-3f, 0.75f),
                _ => (ordinary, other)
            };
        }

        return windows.AddSeries(width, a, b);
    }

    // Each case in the usual range on CoreCLR: the operation on the window's rows alone; its last row is the window's value and the sibling's
    // last row says whether there is one. No operation has a window of fewer rows than one: every value has to be without a result.
    private static void CompareCasesWithCoreCLR(Windows windows, uint[] together, Differences differences)
    {
        for (var window = 0; window < windows.CaseCount; window++)
        {
            if (!windows.Plain(window).Usual)
                continue;
            var width = windows.Width[window];
            var a = width < 1 ? [] : windows.Rows(windows.First[window], width);
            var b = width < 1 ? [] : windows.Rows(windows.Second[window], width);
            var finite = width > 0 && Array.TrueForAll(a, float.IsFinite) && Array.TrueForAll(b, float.IsFinite);
            var first = finite ? MathBlockValue.Vector(a) : default;
            var second = finite ? MathBlockValue.Vector(b) : default;
            for (var index = 0; index < Statistics.Length; index++)
            {
                var expected = NoValue;
                if (finite)
                {
                    MathBlockValue[] inputs = Statistics[index].Swapped ? [second, first] : [first, second];
                    var validity = Validities[index].Evaluate(ValidityInputs(inputs, width));
                    if (validity.IsValid && validity.AsBooleanVector()[width - 1])
                    {
                        var value = Forms[index].Evaluate(FormInputs(inputs, width, Fills[index]));
                        expected = BitConverter.SingleToUInt32Bits(value.AsVector()[width - 1]);
                    }
                }

                var actual = together[(12 * window) + index];
                if (actual != expected)
                    differences.Add("the operation on CoreCLR", windows, window, index, actual, expected);
            }
        }
    }

    // Every window of the two series against the operation on the whole series, on CoreCLR and as the worker runs it on the device: one program
    // with the twelve forms and their siblings on the two series, and on the first series with itself.
    private static void CompareSeries(Windows windows, Series series, uint[] together, Differences differences, MathBlocksCUDAWorker worker)
    {
        var builder = new MathBlockProgramBuilder(Windowed);
        var inputs = new Dictionary<string, MathBlockValue>(StringComparer.Ordinal)
        {
            ["a"] = MathBlockValue.Vector(series.A),
            ["b"] = MathBlockValue.Vector(series.B),
            ["width"] = MathBlockValue.Scalar(series.Width)
        };
        var a = builder.Input("a", inputs["a"].Type);
        var b = builder.Input("b", inputs["b"].Type);
        var width = builder.Input("width", inputs["width"].Type);
        for (var index = 0; index < Statistics.Length; index++)
        {
            var fillName = string.Create(CultureInfo.InvariantCulture, $"fill-{index}");
            inputs[fillName] = Fills[index];
            var fill = builder.Input(fillName, Fills[index].Type);
            foreach (var same in new[] { false, true })
            {
                var left = Statistics[index].Swapped && !same ? b : a;
                var right = Statistics[index].Swapped || same ? a : b;
                _ = builder.Output(OutputName("form", index, same), builder.Apply(Forms[index].Identifier, Forms[index].Version, left, right, width, fill));
                _ = builder.Output(OutputName("valid", index, same), builder.Apply(Validities[index].Identifier, Validities[index].Version, left, right, width));
            }
        }

        var program = builder.Build();
        var coreclr = program.Evaluate(inputs);
        using var compiled = worker.Compile(program, inputs);
        var cuda = compiled.Execute(inputs);
        for (var index = 0; index < Statistics.Length; index++)
        {
            foreach (var same in new[] { false, true })
            {
                var form = OutputName("form", index, same);
                var valid = OutputName("valid", index, same);
                Assert.True(
                    coreclr[form].IsValid && coreclr[valid].IsValid && cuda[form].IsValid && cuda[valid].IsValid,
                    $"window.{Statistics[index].Source} gave no result for the series at width {series.Width}.");
                var first = same ? series.FirstSame : series.First;
                for (var row = series.Width - 1; row < SeriesRows; row++)
                {
                    var window = first + row - (series.Width - 1);
                    if (!windows.Plain(window).Usual)
                        continue;
                    var actual = together[(12 * window) + index];
                    var onCoreCLR = coreclr[valid].AsBooleanVector()[row] ? BitConverter.SingleToUInt32Bits(coreclr[form].AsVector()[row]) : NoValue;
                    var onCuda = cuda[valid].AsBooleanVector()[row] ? BitConverter.SingleToUInt32Bits(cuda[form].AsVector()[row]) : NoValue;
                    if (actual != onCoreCLR)
                        differences.Add("the operation on CoreCLR", windows, window, index, actual, onCoreCLR);
                    if (actual != onCuda)
                        differences.Add("the operation on CUDA", windows, window, index, actual, onCuda);
                }
            }
        }
    }

    private static string OutputName(string kind, int index, bool same) =>
        string.Create(CultureInfo.InvariantCulture, $"{kind}-{index}{(same ? "-same" : string.Empty)}");

    // The module with the probes, and the device and host memory of one test.
    private sealed class Card : IDisposable
    {
        private readonly List<ulong> buffers = [];
        private readonly List<IntPtr> host = [];
        private IntPtr module;

        public Card()
        {
            Driver.Initialize();
            Driver.Require(Driver.cuModuleLoadData(out module, MathBlockCudaTestPtx.Compile(Kernel, "window-pair-values.cu")), "cuModuleLoadData");
        }

        // How many numbers mathblocks_window_pair_series keeps for a series.
        public int KeptCount()
        {
            var needed = Allocate(sizeof(int));
            Launch("pair_kept_count_probe", 1, [Box(needed)]);
            return unchecked((int)Download(needed, 1)[0]);
        }

        // The twelve values of every window from mathblocks_window_pair_values and from mathblocks_window_value, as bits.
        public (uint[] Together, uint[] Alone) Values(Windows windows)
        {
            var count = windows.Count;
            var needed = KeptCount();
            var sources = Statistics.Select(statistic => Array.IndexOf(SourceIdentifiers, statistic.Source)).ToArray();
            var kept = Allocate(2 * count * needed * sizeof(float));
            var together = Allocate(12 * count * sizeof(uint));
            var alone = Allocate(12 * count * sizeof(uint));
            Launch(
                "pair_values_probe",
                count,
                [
                    Box(count), Box(Upload(MemoryMarshal.AsBytes<float>(windows.Data.ToArray()))),
                    Box(Upload(MemoryMarshal.AsBytes<int>(windows.First.ToArray()))), Box(Upload(MemoryMarshal.AsBytes<int>(windows.Second.ToArray()))),
                    Box(Upload(MemoryMarshal.AsBytes<int>(windows.Width.ToArray()))), Box(Upload(MemoryMarshal.AsBytes<int>(sources))),
                    Box(needed), Box(kept), Box(together), Box(alone)
                ]);
            return (Download(together, 12 * count), Download(alone, 12 * count));
        }

        // Every window with a null pointer in place of both kept series of the pair function, and the given room for both functions: the
        // memory of the kept numbers afterwards (it holds the needed number for each series and is filled with the mark before the launch),
        // what the two calls of the series function returned for each window, and the twelve values.
        public (uint[] Kept, int[] Returned, uint[] Together) WithoutKept(Windows windows, int needed, int room)
        {
            var count = windows.Count;
            var marks = new float[2 * count * needed];
            Array.Fill(marks, Mark);
            var kept = Upload(MemoryMarshal.AsBytes<float>(marks));
            var returned = Allocate(2 * count * sizeof(int));
            var together = Allocate(12 * count * sizeof(uint));
            Launch(
                "pair_no_kept_probe",
                count,
                [
                    Box(count), Box(Upload(MemoryMarshal.AsBytes<float>(windows.Data.ToArray()))),
                    Box(Upload(MemoryMarshal.AsBytes<int>(windows.First.ToArray()))), Box(Upload(MemoryMarshal.AsBytes<int>(windows.Second.ToArray()))),
                    Box(Upload(MemoryMarshal.AsBytes<int>(windows.Width.ToArray()))), Box(needed), Box(room), Box(kept), Box(0UL), Box(returned),
                    Box(together)
                ]);
            return (
                Download(kept, marks.Length),
                Array.ConvertAll(Download(returned, 2 * count), value => unchecked((int)value)),
                Download(together, 12 * count));
        }

        public void Dispose()
        {
            for (var index = 0; index < host.Count; index++)
                Marshal.FreeHGlobal(host[index]);
            host.Clear();
            for (var index = 0; index < buffers.Count; index++)
                _ = Driver.cuMemFree(buffers[index]);
            buffers.Clear();
            if (module != IntPtr.Zero)
                _ = Driver.cuModuleUnload(module);
            module = IntPtr.Zero;
        }

        private void Launch(string entryPoint, int threads, IntPtr[] arguments)
        {
            Driver.Require(Driver.cuModuleGetFunction(out var function, module, entryPoint), "cuModuleGetFunction");
            var parameterArray = Marshal.AllocHGlobal(arguments.Length * IntPtr.Size);
            host.Add(parameterArray);
            for (var index = 0; index < arguments.Length; index++)
                Marshal.WriteIntPtr(parameterArray, index * IntPtr.Size, arguments[index]);
            Driver.Require(
                Driver.cuLaunchKernel(function, (uint)((threads + Block - 1) / Block), 1, 1, Block, 1, 1, 0, IntPtr.Zero, parameterArray, IntPtr.Zero),
                "cuLaunchKernel");
            Driver.Require(Driver.cuStreamSynchronize(IntPtr.Zero), "cuStreamSynchronize");
        }

        private ulong Allocate(int bytes)
        {
            Driver.Require(Driver.cuMemAlloc(out var pointer, new UIntPtr((uint)bytes)), "cuMemAlloc");
            buffers.Add(pointer);
            return pointer;
        }

        private ulong Upload(ReadOnlySpan<byte> bytes)
        {
            var pointer = Allocate(bytes.Length);
            var staging = Marshal.AllocHGlobal(bytes.Length);
            try
            {
                Marshal.Copy(bytes.ToArray(), 0, staging, bytes.Length);
                Driver.Require(Driver.cuMemcpyHtoD(pointer, staging, new UIntPtr((uint)bytes.Length)), "cuMemcpyHtoD");
            }
            finally
            {
                Marshal.FreeHGlobal(staging);
            }

            return pointer;
        }

        private IntPtr Box(int value)
        {
            var pointer = Marshal.AllocHGlobal(sizeof(int));
            Marshal.WriteInt32(pointer, value);
            host.Add(pointer);
            return pointer;
        }

        private IntPtr Box(ulong value)
        {
            var pointer = Marshal.AllocHGlobal(sizeof(ulong));
            Marshal.WriteInt64(pointer, unchecked((long)value));
            host.Add(pointer);
            return pointer;
        }

        private static uint[] Download(ulong device, int count)
        {
            var staging = Marshal.AllocHGlobal(count * sizeof(uint));
            try
            {
                Driver.Require(Driver.cuMemcpyDtoH(staging, device, new UIntPtr((uint)(count * sizeof(uint)))), "cuMemcpyDtoH");
                var bits = new int[count];
                Marshal.Copy(staging, bits, 0, count);
                return Array.ConvertAll(bits, value => unchecked((uint)value));
            }
            finally
            {
                Marshal.FreeHGlobal(staging);
            }
        }
    }

    // The twelve values of one window from the plain sums, as bits, and whether the window lies in the usual range: every number is 0 or has a
    // magnitude from 2^-20 to 2^20, and no product or sum of the two passes overflows or underflows.
    private sealed class PlainValues
    {
        private bool usual = true;

        public PlainValues(ReadOnlySpan<float> a, ReadOnlySpan<float> b)
        {
            Bits = new uint[Statistics.Length];
            Array.Fill(Bits, NoValue);
            var count = a.Length;
            if (count < 1)
                return;
            foreach (var value in a)
                usual &= InUsualRange(value);
            foreach (var value in b)
                usual &= InUsualRange(value);
            var (aSum, aVariance) = Kept(a);
            var (bSum, bVariance) = Kept(b);
            var aMean = aSum / count;
            var bMean = bSum / count;
            var centred = 0f;
            var sum = 0f;
            var correction = 0f;
            for (var row = 0; row < count; row++)
            {
                centred = Held(centred + Product(a[row] - aMean, b[row] - bMean));
                AddCompensated(Product(a[row], b[row]), ref sum, ref correction);
            }

            var covariance = centred / count;
            var aWeighted = (sum + correction) / bSum;
            var bWeighted = (sum + correction) / aSum;
            var aNumerator = 0f;
            var bNumerator = 0f;
            for (var row = 0; row < count; row++)
            {
                var aDifference = a[row] - aWeighted;
                var bDifference = b[row] - bWeighted;
                aNumerator += Product(Product(b[row], aDifference), aDifference);
                bNumerator += Product(Product(a[row], bDifference), bDifference);
            }

            _ = Held(aNumerator);
            _ = Held(bNumerator);
            var deviations = MathF.Sqrt(aVariance) * MathF.Sqrt(bVariance);
            var correlation = float.IsFinite(deviations) ? covariance / deviations : float.NaN;
            var aSlope = float.IsFinite(aVariance) ? covariance / aVariance : float.NaN;
            var bSlope = float.IsFinite(bVariance) ? covariance / bVariance : float.NaN;
            float[] values =
            [
                correlation, correlation * correlation, covariance, covariance * count / (count - 1f), aSlope, bMean - (aSlope * aMean),
                aWeighted, aNumerator / bSum, bSlope, aMean - (bSlope * bMean), bWeighted, bNumerator / aSum
            ];
            for (var index = 0; index < values.Length; index++)
                Bits[index] = float.IsFinite(values[index]) ? BitConverter.SingleToUInt32Bits(values[index]) : NoValue;
        }

        public uint[] Bits { get; }

        public bool Usual => usual;

        private static bool InUsualRange(float value) => value == 0f || (MathF.Abs(value) >= 1f / (1 << 20) && MathF.Abs(value) <= 1 << 20);

        private static void AddCompensated(float value, ref float sum, ref float correction)
        {
            var next = sum + value;
            correction += MathF.Abs(sum) >= MathF.Abs(value) ? sum - next + value : value - next + sum;
            sum = next;
        }

        private (float Sum, float Variance) Kept(ReadOnlySpan<float> values)
        {
            var sum = 0f;
            var correction = 0f;
            foreach (var value in values)
                AddCompensated(value, ref sum, ref correction);
            var total = sum + correction;
            var mean = total / values.Length;
            var squares = 0f;
            foreach (var value in values)
                squares += Product(value - mean, value - mean);
            return (total, Held(squares / values.Length));
        }

        private float Product(float left, float right)
        {
            var product = left * right;
            usual &= product != 0f || left == 0f || right == 0f;
            return Held(product);
        }

        private float Held(float value)
        {
            usual &= value == 0f || (float.IsFinite(value) && MathF.Abs(value) >= 1.17549435e-38f);
            return value;
        }
    }

    private sealed record Series(int Width, float[] A, float[] B, int First, int FirstSame);

    // The values that differ: how many against each reference, and the first twelve of each in words.
    private sealed class Differences
    {
        private readonly Dictionary<string, int> counts = new(StringComparer.Ordinal);
        private readonly List<string> first = [];

        public bool None => counts.Count == 0;

        public void Add(string reference, Windows windows, int window, int index, uint actual, uint expected)
        {
            var count = counts.GetValueOrDefault(reference);
            counts[reference] = count + 1;
            if (count >= 12)
                return;
            var (source, swapped) = Statistics[index];
            first.Add(string.Create(
                CultureInfo.InvariantCulture,
                $"{windows.Kind[window]}, width {windows.Width[window]}, window {window}, value {index} ({source}{(swapped ? ", series swapped" : string.Empty)}): {actual:x8}, but {reference} gives {expected:x8}"));
        }

        public override string ToString() =>
            string.Join(
                Environment.NewLine,
                counts
                    .OrderBy(pair => pair.Key, StringComparer.Ordinal)
                    .Select(pair => string.Create(CultureInfo.InvariantCulture, $"{pair.Value} values differ from {pair.Key}"))
                    .Concat(first));
    }

    // The windows the kernel evaluates: where each starts in the data for the first and for the second series, and its width. The cases come
    // first, then the windows of the series.
    private sealed class Windows
    {
        public List<float> Data { get; } = [];

        public List<int> First { get; } = [];

        public List<int> Second { get; } = [];

        public List<int> Width { get; } = [];

        public List<string> Kind { get; } = [];

        public int CaseCount { get; private set; }

        public int Count => Width.Count;

        public float[] Rows(int start, int width) => Data.GetRange(start, width).ToArray();

        // The plain values of a window; a count below 1 has no rows.
        public PlainValues Plain(int window)
        {
            var width = Math.Max(Width[window], 0);
            var data = CollectionsMarshal.AsSpan(Data);
            return new PlainValues(data.Slice(First[window], width), data.Slice(Second[window], width));
        }

        public void AddCase(string kind, int width, float[] a, float[] b)
        {
            var first = Data.Count;
            Data.AddRange(new ReadOnlySpan<float>(a, 0, width));
            var second = Data.Count;
            Data.AddRange(new ReadOnlySpan<float>(b, 0, width));
            Add(kind, width, first, second);
            Add(kind + ", the same series twice", width, first, first);
            CaseCount = Count;
        }

        // A case whose count is not the number of rows behind its pointers: the whole of a and b is stored.
        public void AddCountCase(string kind, int count, float[] a, float[] b)
        {
            var first = Data.Count;
            Data.AddRange(a);
            var second = Data.Count;
            Data.AddRange(b);
            Add(kind, count, first, second);
            Add(kind + ", the same series twice", count, first, first);
            CaseCount = Count;
        }

        public Series AddSeries(int width, float[] a, float[] b)
        {
            var aStart = Data.Count;
            Data.AddRange(a);
            var bStart = Data.Count;
            Data.AddRange(b);
            var first = Count;
            for (var start = 0; start + width <= a.Length; start++)
                Add("two series", width, aStart + start, bStart + start);
            var firstSame = Count;
            for (var start = 0; start + width <= a.Length; start++)
                Add("two series, the same series twice", width, aStart + start, aStart + start);
            return new Series(width, a, b, first, firstSame);
        }

        private void Add(string kind, int width, int first, int second)
        {
            Kind.Add(kind);
            Width.Add(width);
            First.Add(first);
            Second.Add(second);
        }
    }
}
