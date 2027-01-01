using Supprocom.MathBlocks.Cuda;
using static Supprocom.MathBlocks.Tests.MathBlockWindowM2TestSupport;
using static Supprocom.MathBlocks.Tests.MathBlockWindowTestSupport;

namespace Supprocom.MathBlocks.Tests;

// CoreCLR/CUDA parity of the window-accurate forms and siblings, and of the median and quantile forms whose CUDA
// threads slide a sorted window over a block of rows: value bits, type, shape and invalid state of the CUDA output
// equal the CoreCLR result on the same inputs.
public sealed partial class MathBlockCudaWorkerTests
{
    // The accurate cases, built once for the sample test and the launch-option runs.
    private static readonly Lazy<WindowCase[]> AccurateCases = new(() => CreateAccurateCases().ToArray());

    /// <summary>Gets the input families of the window-accurate parity tests.</summary>
    public static TheoryData<string> WindowAccurateFamilies =>
        ["random", "offset-1e9", "near-constant", "alternating", "random-walk", "spike", "equal-runs", "out-of-range"];

    /// <summary>
    /// Verifies the twelve window-accurate operations, and the median and quantile forms and siblings, on the
    /// regression samples, every family at 700 rows and widths 1, 2, 3, 17, 96 and 700, overflowing, tiny, huge,
    /// subnormal, signed-zero and constant windows, a fill equal to a computed value, and run-time widths above n,
    /// non-integer and different from the planned width.
    /// </summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    [Trait("Category", "WindowCuda")]
    public void CUDAWindowAccurateFormsMatchCoreCLROnSamplesAndEdgeCases()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var worker = new MathBlocksCUDAWorker();
        var failures = new List<string>();
        var cases = AccurateCases.Value;
        var results = ExecuteWindowCases(worker, cases);
        var caseCount = 0;
        var computedFamilies = new HashSet<string>(StringComparer.Ordinal);
        for (var index = 0; index < cases.Length; index++)
        {
            var windowCase = cases[index];
            caseCount++;
            var coreclr = windowCase.Operation.Evaluate(windowCase.Inputs);
            if (coreclr.IsValid && coreclr.Type.Kind == MathBlockValueKind.BooleanVector &&
                coreclr.AsBooleanVector().Any(value => value))
                computedFamilies.Add(windowCase.Name.Split(' ')[0]);
            var cuda = results[index];
            if (DescribeWindowDifference(coreclr, cuda) is { } difference)
                failures.Add($"{windowCase.Operation.Identity}/{windowCase.Name}: {difference}");
        }

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures.Take(60)));
        // Every generated case ran, and every family computed sibling rows on CoreCLR, so the parity above covered
        // computed rows of each family and not only filled ones.
        Assert.Equal(cases.Length, caseCount);
        var uncomputed = WindowAccurateFamilies.Cast<object[]>().Select(row => (string)row[0]).Where(family => !computedFamilies.Contains(family)).ToArray();
        Assert.True(uncomputed.Length == 0, $"No sibling row was computed for: {string.Join(", ", uncomputed)}");
    }

    /// <summary>
    /// Verifies the twelve window-accurate operations, and the median and quantile forms and siblings, at the full
    /// series length of 302,893 rows and widths 2, 17 and 96 on one input family, row for row.
    /// </summary>
    [Theory]
    [Trait("Category", "CudaDevice")]
    [MemberData(nameof(WindowAccurateFamilies))]
    [Trait("Category", "WindowCudaFullScale")]
    public void CUDAWindowAccurateFormsMatchCoreCLRAtFullLength(string family)
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var worker = new MathBlocksCUDAWorker();
        var failures = new List<string>();
        var values = CreateAccurateFamily(family, WindowFullLength, 41);
        var computed = 0;
        foreach (var width in new[] { 2, 17, 96 })
        {
            foreach (var windowCase in AccurateSeriesCases($"w={width}", values, width))
            {
                var coreclr = windowCase.Operation.Evaluate(windowCase.Inputs);
                var cuda = ExecuteWindowCase(worker, windowCase.Operation, windowCase.Inputs, windowCase.Inputs);
                if (DescribeWindowDifference(coreclr, cuda) is { } difference)
                    failures.Add($"{windowCase.Operation.Identity} {windowCase.Name}: {difference}");
                if (coreclr.IsValid && coreclr.Type.Kind == MathBlockValueKind.BooleanVector &&
                    coreclr.AsBooleanVector().Any(value => value))
                    computed++;
            }
        }

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures.Take(60)));
        // The parity above covered computed rows, not only filled ones.
        Assert.True(computed > 0, $"{family}: no sibling computed a row.");
    }

    /// <summary>
    /// Verifies the CUDA window batch: each width's result (widths 1, 2, 3, 17, 96 and 400) is bit-identical to the
    /// form evaluated alone on CUDA and on CoreCLR, and the paired entry point equals the form and its sibling
    /// evaluated alone, for every form the batch supports.
    /// </summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    [Trait("Category", "WindowCuda")]
    public void CUDAWindowBatchEqualsEachFormEvaluatedAlone()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var worker = new MathBlocksCUDAWorker();
        var failures = new List<string>();
        int[] widths = [1, 2, 3, 17, 96, 400];
        var random = new Random(47);
        var values = new float[400];
        for (var row = 0; row < values.Length; row++)
            values[row] = row is >= 100 and < 220 ? 7f : random.Next(5) == 0 ? -0f : random.NextSingle() * 50f;
        var series = MathBlockValue.Vector(values);
        var checkedResults = 0;
        var expectedResults = 0;
        foreach (var identity in MathBlocksWindowBatchTests.Identities.Cast<object[]>().Select(row => (string)row[0]))
        {
            var operation = MathBlocksWindowBatchTests.Resolve(identity);
            var sibling = Windowed.Get(MathBlocksWindowBatchTests.SiblingIdentifier(identity));
            foreach (var parameters in MathBlocksWindowBatchTests.Parameters(identity))
            {
                expectedResults += widths.Length;
                var batch = parameters.Length == 0
                    ? MathBlocksWindowBatch.EvaluateCUDA(worker, series, identity, widths, WindowSentinel)
                    : MathBlocksWindowBatch.EvaluateCUDA(worker, series, identity, parameters, widths, WindowSentinel);
                for (var index = 0; index < widths.Length; index++)
                {
                    MathBlockValue[] inputs = [series, .. parameters, MathBlockValue.Scalar(widths[index]), MathBlockValue.Scalar(WindowSentinel)];
                    var coreclr = operation.Evaluate(inputs);
                    var alone = ExecuteWindowCase(worker, operation, inputs, inputs);
                    if (DescribeWindowDifference(coreclr, batch[index]) is { } coreclrDifference)
                        failures.Add($"{identity} w={widths[index]} batch against CoreCLR: {coreclrDifference}");
                    if (DescribeWindowDifference(alone, batch[index]) is { } cudaDifference)
                        failures.Add($"{identity} w={widths[index]} batch against CUDA alone: {cudaDifference}");
                    checkedResults++;
                }
                MathBlockValue[] paired = [series, .. parameters, MathBlockValue.Scalar(17f), MathBlockValue.Scalar(WindowSentinel)];
                var result = MathBlocksWindowBatch.EvaluateWithValidityCUDA(worker, identity, paired);
                if (DescribeWindowDifference(operation.Evaluate(paired), result.Values) is { } valuesDifference)
                    failures.Add($"{identity} paired values: {valuesDifference}");
                if (DescribeWindowDifference(sibling.Evaluate(paired[..^1]), result.Validity) is { } validityDifference)
                    failures.Add($"{identity} paired validity: {validityDifference}");
            }
        }

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures.Take(60)));
        // One result per width for every supported form and parameter set the batch tests define: 12 forms, the
        // quantile with three probabilities.
        Assert.Equal(expectedResults, checkedResults);
        Assert.Equal((MathBlocksWindowBatchTests.Identities.Cast<object[]>().Count() + 2) * widths.Length, checkedResults);
    }

    /// <summary>
    /// Verifies the twelve window-accurate operations at width 256 and row counts whose plans give a segment one, two
    /// and eight threads.
    /// </summary>
    [Theory]
    [Trait("Category", "CudaDevice")]
    [Trait("Category", "WindowCuda")]
    [InlineData(1_048_576)]
    [InlineData(524_288)]
    [InlineData(65_536)]
    public void CUDAWindowAccurateSegmentsSharedByThreadsMatchCoreCLR(int count)
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var worker = new MathBlocksCUDAWorker();
        var failures = new List<string>();
        var x = MathBlockValue.Vector(CreateAccurateFamily("random-walk", count, 29));
        var width = MathBlockValue.Scalar(256);
        foreach (var accurate in AccurateNames)
        {
            var form = AccurateForm(accurate);
            var unit = form.ResolveOutputType([x.Type, MathBlockType.Scalar(), MathBlockType.Scalar()]).Unit;
            foreach (var (operation, inputs) in new (MathBlockOperation, MathBlockValue[])[]
                {
                    (form, [x, width, MathBlockValue.Scalar(WindowSentinel, unit)]),
                    (AccurateValidity(accurate), [x, width])
                })
            {
                var cuda = ExecuteWindowCase(worker, operation, inputs, inputs);
                if (DescribeWindowDifference(operation.Evaluate(inputs), cuda) is { } difference)
                    failures.Add($"{operation.Identity} n={count}: {difference}");
            }
        }

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures));
    }

    // The families of MathBlockWindowAccurateTests, runs of 60 equal full-significand values (and of signed zeros)
    // between varied rows, and segments outside the double-double range (tiny, large, huge, overflowing values
    // between normal ones).
    private static float[] CreateAccurateFamily(string family, int count, int seed)
    {
        if (family is not ("equal-runs" or "out-of-range"))
            return MathBlockWindowAccurateTests.CreateFamily(family, count, seed);
        var random = new Random(seed);
        var values = new float[count];
        var constant = 0f;
        for (var row = 0; row < count; row++)
        {
            if (row % 80 == 0)
                constant = (random.NextSingle() * 2f - 1f) * MathF.Pow(10f, random.Next(-12, 13));
            values[row] = string.Equals(family, "equal-runs", StringComparison.Ordinal)
                ? row % 80 < 60 ? constant : row % 160 < 80 ? -0f : 1_000f + random.NextSingle() * 3f
                : (row / 300 % 6) switch
                {
                    0 => 1.88e-20f * (1f + random.NextSingle()),
                    1 => 5.62e18f * (1f + 0.1f * random.NextSingle()),
                    2 => 1.63e19f * (1f + 0.02f * random.NextSingle()),
                    3 => random.Next(5) == 0 ? 0f : random.NextSingle() * 2f - 1f,
                    4 => random.Next(2) == 0 ? 4.69e-13f * (1f + random.NextSingle()) : 4.22e18f * (1f + random.NextSingle()),
                    _ => random.Next(3) == 0 ? 3.16e38f : -3.16e38f
                };
        }
        return values;
    }

    // Max(4w, 1024) rows of -0.0 and +0.0 (seven in eight rows), with 1 and -1 as the remaining rows.
    private static float[] CreateMixedZeroSeries(int width)
    {
        var random = new Random(4100 + width);
        var values = new float[Math.Max(4 * width, 8 * 128)];
        for (var row = 0; row < values.Length; row++)
            values[row] = random.Next(16) switch { 0 => 1f, 1 => -1f, var pick => pick % 2 == 0 ? -0f : 0f };
        return values;
    }

    // Each window-accurate form and sibling, the median form and sibling, and the quantile form and sibling at
    // probabilities 0, 0.25, 0.9 and 1, on one series and width.
    private static IEnumerable<WindowCase> AccurateSeriesCases(string name, float[] values, int width)
    {
        var x = MathBlockValue.Vector(values);
        var w = MathBlockValue.Scalar(width);
        foreach (var accurate in AccurateNames)
        {
            var form = AccurateForm(accurate);
            var unit = form.ResolveOutputType([x.Type, MathBlockType.Scalar(), MathBlockType.Scalar()]).Unit;
            MathBlockValue[] formInputs = [x, w, MathBlockValue.Scalar(WindowSentinel, unit)];
            MathBlockValue[] validityInputs = [x, w];
            yield return new WindowCase(name, form, formInputs, formInputs);
            yield return new WindowCase(name, AccurateValidity(accurate), validityInputs, validityInputs);
        }
        MathBlockValue[] median = [x, w, MathBlockValue.Scalar(WindowSentinel)];
        MathBlockValue[] medianValidity = [x, w];
        yield return new WindowCase(name, Form("vector.median"), median, median);
        yield return new WindowCase(name, Validity("vector.median"), medianValidity, medianValidity);
        foreach (var probability in new[] { 0f, 0.25f, 0.9f, 1f })
        {
            var p = MathBlockValue.Scalar(probability);
            MathBlockValue[] quantile = [x, p, w, MathBlockValue.Scalar(WindowSentinel)];
            MathBlockValue[] quantileValidity = [x, p, w];
            yield return new WindowCase($"{name} p={probability}", Form("vector.quantile"), quantile, quantile);
            yield return new WindowCase($"{name} p={probability}", Validity("vector.quantile"), quantileValidity, quantileValidity);
        }
    }

    private static IEnumerable<WindowCase> CreateAccurateCases()
    {
        foreach (var accurate in AccurateNames)
        {
            foreach (var operation in new[] { AccurateForm(accurate), AccurateValidity(accurate) })
            {
                var inputs = operation.RegressionCases[0].Inputs.ToArray();
                yield return new WindowCase("regression", operation, inputs, inputs);
            }
        }

        const int count = 700;
        foreach (var family in WindowAccurateFamilies)
        {
            var values = CreateAccurateFamily(family, count, 23);
            foreach (var width in new[] { 1, 2, 3, 17, 96, count })
                foreach (var item in AccurateSeriesCases($"{family} w={width}", values, width))
                    yield return item;
        }

        var edges = new (string Name, float[] Values, int[] Widths)[]
        {
            ("overflow", [3.16e38f, 3.16e38f, -3.16e38f, 2f, 3f], [1, 2, 3]),
            ("tiny", [1.88e-20f, 2.05e-20f, 2.15e-20f, 2.23e-20f], [1, 2]),
            ("huge", [1.63e19f, 1.63e19f, 1.63e19f, 1.63e19f], [2, 3]),
            ("large", [5.62e18f, 5.69e18f, 5.62e18f, 5.69e18f], [2]),
            ("inside", [4.69e-13f, 5.11e-13f, 4.22e18f, 4.27e18f], [2]),
            ("subnormal", [1.4e-45f, -1.4e-45f, 5.28e-41f, 1.19e-38f, -1.4e-45f, 0f, float.Epsilon, 1.4e-45f, -1.16e-38f, 3.7e-45f], [1, 2, 3, 10]),
            ("square underflow", [1.4e-45f, -1.4e-45f, 5.49e-18f, -5.49e-18f, 1.1e-21f, 0f, 0f, -0f], [2, 3]),
            ("constant", [.. Enumerable.Repeat(-1.0101787042252373e+32f, 20), 1f, 2f], [2, 7, 20]),
            ("extremes", [float.MaxValue, float.Epsilon, -float.MaxValue, 1f, -float.Epsilon, 1.03e-37f, 3.16e37f], [1, 2, 3, 7])
        };
        foreach (var (name, values, widths) in edges)
            foreach (var width in widths)
                foreach (var item in AccurateSeriesCases($"{name} w={width}", values, width))
                    yield return item;

        // Windows that mix -0.0 and +0.0 with a few ones. A thread removes a value only from its second row on, and a
        // launch of up to 128 rows gives every thread one row; so each series has at least 4w rows and at least eight
        // rows for each of the 128 threads of a one-block launch. A removal then has to pick the leaving zero's own
        // bit pattern among equal values, which the 8-row series of the first version never exercised.
        foreach (var width in new[] { 1, 2, 3, 8, 17 })
            foreach (var item in AccurateSeriesCases($"signed zeros w={width}", CreateMixedZeroSeries(width), width))
                yield return item;

        // A fill equal to a computed value; run-time widths above n, non-integer, and wider or narrower than the
        // planned width (the scratch is sized for the series, so every width fits).
        var series = MathBlockValue.Vector(CreateAccurateFamily("random-walk", 300, 5));
        foreach (var accurate in AccurateNames)
        {
            var form = AccurateForm(accurate);
            var validity = AccurateValidity(accurate);
            var unit = form.ResolveOutputType([series.Type, MathBlockType.Scalar(), MathBlockType.Scalar()]).Unit;
            var computed = form.Evaluate(series, MathBlockValue.Scalar(17f), MathBlockValue.Scalar(WindowSentinel, unit)).AsVector()[20];
            MathBlockValue[] realFill = [series, MathBlockValue.Scalar(17f), MathBlockValue.Scalar(computed, unit)];
            yield return new WindowCase("fill equal to a computed value", form, realFill, realFill);
            MathBlockValue[] plannedForm = [series, MathBlockValue.Scalar(17f), MathBlockValue.Scalar(WindowSentinel, unit)];
            MathBlockValue[] plannedValidity = [series, MathBlockValue.Scalar(17f)];
            foreach (var runtimeWidth in new[] { 301f, 2.5f, 2f, 96f, 300f })
            {
                var formInputs = (MathBlockValue[])plannedForm.Clone();
                formInputs[1] = MathBlockValue.Scalar(runtimeWidth);
                var validityInputs = (MathBlockValue[])plannedValidity.Clone();
                validityInputs[1] = MathBlockValue.Scalar(runtimeWidth);
                yield return new WindowCase($"run-time width {runtimeWidth}", form, plannedForm, formInputs);
                yield return new WindowCase($"run-time width {runtimeWidth}", validity, plannedValidity, validityInputs);
            }
        }
    }
}
