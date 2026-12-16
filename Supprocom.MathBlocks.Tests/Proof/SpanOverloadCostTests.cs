using System.Diagnostics;
using System.Globalization;
using System.Reflection;
using System.Text;
using Supprocom.MathBlocks.Cuda;
using Xunit.Abstractions;

namespace Supprocom.MathBlocks.Tests.Proof;

/// <summary>
/// Measures the CoreCLR span overloads across PatternResearcher's input class: row counts 4,000, 100,000 and 1,000,000,
/// all eight PatternResearcher default window widths [3, 5, 8, 13, 21, 34, 55, 89], cases UNITS ([1,0,0,0]), DIMENSIONLESS,
/// INVALID and UNEQUAL, both reused and newly allocated output spans as separate columns, and adversarial single-route
/// sequence inputs (d1-d3).
/// </summary>
public sealed class SpanOverloadCostTests(ITestOutputHelper output)
{
    private const string TsvVariable = "MATHBLOCKS_SPAN_COST_TSV";
    private const string RowsVariable = "MATHBLOCKS_SPAN_COST_ROWS";
    private const string WidthsVariable = "MATHBLOCKS_SPAN_COST_WIDTHS";
    private const string WarmUpsVariable = "MATHBLOCKS_SPAN_COST_WARMUPS";
    private const string TimedVariable = "MATHBLOCKS_SPAN_COST_TIMED";
    private const string SetVariable = "MATHBLOCKS_SPAN_COST_SET";
    private const string AdvTsvVariable = "MATHBLOCKS_ADV_COST_TSV";
    private const string AdvRowsVariable = "MATHBLOCKS_ADV_ROWS";
    private const int DefaultWarmUps = 2;
    private const int DefaultTimed = 9;
    private const float Quantile = 0.25f;
    private const string RowValidSuffix = "[rowValid]";

    private static readonly string[] CoreOperations =
    [
        "vector.scale@1",
        "vector.subtract@1",
        "elementwise.scalar.natural-logarithm@1",
        "elementwise.scalar.divide@1",
        "elementwise.scalar.divide@1[rowValid]",
        "window.vector.geometric-mean@1",
        "window.statistics.interquartile-range@1",
        "window.statistics.median-absolute-deviation@1",
        "window.vector.quantile@1",
        "window.vector.maximum@1"
    ];

    private static readonly string[] Local4WindowOperations =
    [
        "window.information.renyi-entropy@1",
        "window.information.tsallis-entropy@1",
        "window.path.first-passage-index@1",
        "window-valid.path.first-passage-index@1",
        "window.path.power-variation@1",
        "window.statistics.autocorrelation@1",
        "window.statistics.central-moment@1",
        "window.statistics.linear-intercept@1",
        "window.statistics.linear-r-squared@1",
        "window.statistics.linear-slope@1",
        "window.statistics.pearson-correlation@1",
        "window.statistics.population-covariance@1",
        "window.statistics.raw-moment@1",
        "window.statistics.sample-covariance@1",
        "window.statistics.weighted-mean@1",
        "window.statistics.weighted-population-variance@1"
    ];

    private static readonly string[] DevMaskedOperations =
    [
        "window-masked.vector.maximum@1",
        "window-masked.vector.mean@1",
        "window-masked.statistics.interquartile-range@1",
        "sequence.exponential-moving-average-masked@1",
        "vector.cumulative-sum-masked@1"
    ];

    private static readonly HashSet<string> DimensionlessOnlyOperations = new(StringComparer.Ordinal)
    {
        "elementwise.scalar.natural-logarithm@1",
        "window.information.renyi-entropy@1",
        "window.information.tsallis-entropy@1",
        "window.path.power-variation@1",
        "window.statistics.central-moment@1",
        "window.statistics.raw-moment@1"
    };

    private static readonly HashSet<string> BinarySeriesOperations = new(StringComparer.Ordinal)
    {
        "vector.subtract@1",
        "window.statistics.linear-intercept@1",
        "window.statistics.linear-r-squared@1",
        "window.statistics.linear-slope@1",
        "window.statistics.pearson-correlation@1",
        "window.statistics.population-covariance@1",
        "window.statistics.sample-covariance@1",
        "window.statistics.weighted-mean@1",
        "window.statistics.weighted-population-variance@1"
    };

    private static readonly int[] DefaultRowCounts = [4_000, 100_000, 1_000_000];
    private static readonly int[] DefaultAdvRowCounts = [100_000, 300_000];
    private static readonly int[] PrWidths = [3, 5, 8, 13, 21, 34, 55, 89];
    private static readonly int[] SumAdvWidths = [16, 64, 65, 89, 256];
    private static readonly int[] PrefixAdvWidths = [1, 2, 16, 64, 65, 89, 256];

    private static readonly MathBlockUnit Price = new(new MathRational(1), default, default, default);
    private static readonly MathBlockUnit PriceSquared = Price.Multiply(Price);

    private static readonly FieldInfo? DecidedCounterField = typeof(MathBlockVectorMath)
        .GetField("OverflowDecidedRows", BindingFlags.Static | BindingFlags.NonPublic);

    private static readonly FieldInfo? BandCounterField = typeof(MathBlockVectorMath)
        .GetField("OverflowBandRows", BindingFlags.Static | BindingFlags.NonPublic);

    /// <summary>Reports the span overload's time and allocation per row for unit-bearing, dimensionless, invalid and unequal inputs.</summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void SpanOverloadCostWithUnits()
    {
        var tsv = new StringBuilder(
            "op\twidth\tcase\trows\tns_per_row_reused\tmin_ns_reused\tmax_ns_reused\tbytes_per_call_reused\tns_per_row_alloc\tmin_ns_alloc\tmax_ns_alloc\tbytes_per_call_alloc\n");
        var cells = 0;
        var expectedCells = 0;
        var selectedOperations = ResolveOperationSet();
        foreach (var rows in ResolveIntList(RowsVariable, DefaultRowCounts))
        {
            var series = Tile(ProofSpoofMarketData.Get().Close, rows);
            foreach (var entry in selectedOperations)
            {
                var rowValidMode = entry.EndsWith(RowValidSuffix, StringComparison.Ordinal);
                var identity = rowValidMode ? entry[..^RowValidSuffix.Length] : entry;
                var contract = MathBlockCudaDeviceModule.GetOperation(identity);
                var isWindow = identity.StartsWith("window.", StringComparison.Ordinal) ||
                    identity.StartsWith("window-valid.", StringComparison.Ordinal) ||
                    identity.StartsWith("window-masked.", StringComparison.Ordinal) ||
                    identity.StartsWith("window-masked-valid.", StringComparison.Ordinal) ||
                    identity.EndsWith("-masked@1", StringComparison.Ordinal);
                var widths = ResolveWidths(isWindow);
                foreach (var width in widths)
                {
                    foreach (var (name, inputs) in Cases(identity, width, series))
                    {
                        expectedCells++;
                        tsv.Append(Measure(contract, entry, width, name, rows, inputs, rowValidMode)).Append('\n');
                        cells++;
                    }
                }
            }
        }

        var text = tsv.ToString();
        output.WriteLine(text);
        var path = Environment.GetEnvironmentVariable(TsvVariable);
        if (!string.IsNullOrEmpty(path))
            File.WriteAllText(path, text);
        Assert.Equal(expectedCells, cells);
        Assert.Equal(expectedCells, text.Split('\n', StringSplitOptions.RemoveEmptyEntries).Length - 1);
    }

    /// <summary>
    /// Measures single-route sequence cost on PE1's 21 Nov adversarial overflow classes (d1/d2) and mixed subnormal/normal
    /// classes (d3), recording per-row time, allocations, OverflowDecidedRows and OverflowBandRows.
    /// </summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void SequenceAdversarialSingleRouteCost()
    {
        var tsv = new StringBuilder(
            "op\twidth\tclass\trows\tns_per_row_reused\tmin_ns_reused\tmax_ns_reused\tbytes_per_call\tdecided_rows\tband_rows\n");
        var sumValid = MathBlockCudaDeviceModule.GetOperation("sequence.sum-over-offsets-valid@1");
        var prefixForm = MathBlockCudaDeviceModule.GetOperation("sequence.prefix-difference-over-offsets@1");
        var prefixValid = MathBlockCudaDeviceModule.GetOperation("sequence.prefix-difference-over-offsets-valid@1");

        foreach (var rows in ResolveIntList(AdvRowsVariable, DefaultAdvRowCounts))
        {
            var typicalRaw = Tile(ProofSpoofMarketData.Get().Close, rows);
            var available = new bool[rows];
            Array.Fill(available, true);
            var availVal = MathBlockValue.BooleanVector(available);
            var contiguousRaw = new float[rows];
            for (var i = 0; i < rows; i++)
                contiguousRaw[i] = i;
            var contiguousCounts = MathBlockValue.VectorOwned(contiguousRaw, default);
            var buffer = new float[rows];

            (string Name, float[] Values)[] sumClasses =
            [
                ("Typical", typicalRaw),
                ("Adversarial1e35", Filled(rows, 1e35f)),
                ("AdversarialNearMaxValid", Filled(rows, 1.3e36f)),
                ("AdversarialNearMaxOverflow", Filled(rows, 1e38f))
            ];
            foreach (var (className, values) in sumClasses)
            {
                var xVal = MathBlockValue.VectorOwned(values, default);
                foreach (var width in SumAdvWidths)
                {
                    MathBlockValue[] inputs = [xVal, availVal, contiguousCounts, MathBlockValue.Scalar(0f), MathBlockValue.Scalar(width - 1f)];
                    var stats = TimeMode(sumValid, inputs, rows, rowValidMode: false, allocateOutput: false, buffer, []);
                    var decidedBefore = (long)(DecidedCounterField?.GetValue(null) ?? 0L);
                    var bandBefore = (long)(BandCounterField?.GetValue(null) ?? 0L);
                    _ = sumValid.EvaluateCoreCLR(inputs, buffer, MathBlockDomainOptions.Default);
                    var decided = (long)(DecidedCounterField?.GetValue(null) ?? 0L) - decidedBefore;
                    var band = (long)(BandCounterField?.GetValue(null) ?? 0L) - bandBefore;
                    tsv.Append(string.Create(
                        CultureInfo.InvariantCulture,
                        $"{sumValid.Identity}\t{width}\t{className}\t{rows}\t{stats.MedianNs:F2}\t{stats.MinNs:F2}\t{stats.MaxNs:F2}\t{stats.MedianBytes}\t{decided}\t{band}\n"));
                }
            }

            foreach (var (className, values, counts) in BuildPrefixAdversarialClasses(rows, typicalRaw, contiguousCounts))
            {
                var xVal = MathBlockValue.VectorOwned(values, default);
                foreach (var width in PrefixAdvWidths)
                {
                    MathBlockValue[] formInputs = [xVal, availVal, counts, MathBlockValue.Scalar(0f), MathBlockValue.Scalar(width - 1f), MathBlockValue.Scalar(-1f)];
                    var formStats = TimeMode(prefixForm, formInputs, rows, rowValidMode: false, allocateOutput: false, buffer, []);
                    tsv.Append(string.Create(
                        CultureInfo.InvariantCulture,
                        $"{prefixForm.Identity}\t{width}\t{className}\t{rows}\t{formStats.MedianNs:F2}\t{formStats.MinNs:F2}\t{formStats.MaxNs:F2}\t{formStats.MedianBytes}\t0\t0\n"));

                    MathBlockValue[] validInputs = [xVal, availVal, counts, MathBlockValue.Scalar(0f), MathBlockValue.Scalar(width - 1f)];
                    var validStats = TimeMode(prefixValid, validInputs, rows, rowValidMode: false, allocateOutput: false, buffer, []);
                    tsv.Append(string.Create(
                        CultureInfo.InvariantCulture,
                        $"{prefixValid.Identity}\t{width}\t{className}\t{rows}\t{validStats.MedianNs:F2}\t{validStats.MinNs:F2}\t{validStats.MaxNs:F2}\t{validStats.MedianBytes}\t0\t0\n"));
                }
            }
        }

        var text = tsv.ToString();
        output.WriteLine(text);
        var path = Environment.GetEnvironmentVariable(AdvTsvVariable);
        if (!string.IsNullOrEmpty(path))
            File.WriteAllText(path, text);
    }

    private static IEnumerable<(string Name, float[] Values, MathBlockValue Counts)> BuildPrefixAdversarialClasses(
        int rows,
        float[] typicalRaw,
        MathBlockValue contiguousCounts)
    {
        var seg1000Raw = new float[rows];
        for (var i = 0; i < rows; i++)
            seg1000Raw[i] = i % 1000;
        var pureSubnormal = ProofData.Series(ProofClass.Subnormal, rows, 304, 0, nonFinite: false);

        var seg1000Counts = MathBlockValue.VectorOwned(seg1000Raw, default);
        var subAfterOneNormal = pureSubnormal.ToArray();
        subAfterOneNormal[0] = 1.0f;

        var seg4Raw = new float[rows];
        var mixedSameWarp = new float[rows];
        for (var i = 0; i < rows; i++)
        {
            seg4Raw[i] = i % 4;
            mixedSameWarp[i] = (i & 3) switch
            {
                0 => 1.5e-38f,
                1 => -1.1e-38f,
                2 => 1.0f,
                _ => 2.5f
            };
        }

        var seg4Counts = MathBlockValue.VectorOwned(seg4Raw, default);
        yield return ("Normal", typicalRaw, contiguousCounts);
        yield return ("PureSubnormal", pureSubnormal, seg1000Counts);
        yield return ("SubnormalAfterOneNormalRow", subAfterOneNormal, seg1000Counts);
        yield return ("MixedSubnormalAndNormalSameWarp", mixedSameWarp, seg4Counts);
    }

    private static float[] Filled(int rows, float value)
    {
        var array = new float[rows];
        Array.Fill(array, value);
        return array;
    }

    private static string[] ResolveOperationSet()
    {
        var configured = Environment.GetEnvironmentVariable(SetVariable);
        return configured switch
        {
            "local4-windows" => Local4WindowOperations,
            "dev-masked" => DevMaskedOperations,
            "all" => [.. CoreOperations, .. Local4WindowOperations, .. DevMaskedOperations],
            _ => CoreOperations
        };
    }

    private static int ResolvePositiveInt(string variable, int fallback)
    {
        var configured = Environment.GetEnvironmentVariable(variable);
        return string.IsNullOrWhiteSpace(configured) ? fallback : int.Parse(configured, CultureInfo.InvariantCulture);
    }

    private static int[] ResolveIntList(string variable, int[] fallback)
    {
        var configured = Environment.GetEnvironmentVariable(variable);
        if (string.IsNullOrWhiteSpace(configured))
            return fallback;
        return [.. configured.Split(',', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries)
            .Select(static item => int.Parse(item, CultureInfo.InvariantCulture))];
    }

    private static int[] ResolveWidths(bool isWindow)
    {
        var configured = Environment.GetEnvironmentVariable(WidthsVariable);
        if (string.IsNullOrWhiteSpace(configured))
            return isWindow ? PrWidths : [0];
        var parsed = configured.Split(',', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries)
            .Select(static item => int.Parse(item, CultureInfo.InvariantCulture))
            .ToArray();
        return isWindow
            ? [.. parsed.Where(static width => width > 0)]
            : parsed.Contains(0) ? [0] : [];
    }

    private static float[] Tile(float[] source, int rows)
    {
        var result = new float[rows];
        for (var row = 0; row < rows; row++)
            result[row] = source[row % source.Length];
        return result;
    }

    private static IEnumerable<(string Name, MathBlockValue[] Inputs)> Cases(string identity, int width, float[] series)
    {
        var dimOnly = DimensionlessOnlyOperations.Contains(identity);
        if (!dimOnly)
            yield return ("UNITS", Build(identity, width, series, Price, shorten: false));
        yield return ("DIMENSIONLESS", Build(identity, width, series, default, shorten: false));
        var invalidUnit = dimOnly ? default : Price;
        var invalid = Build(identity, width, series, invalidUnit, shorten: false);
        invalid[0] = MathBlockValue.Invalid(MathBlockType.Vector(invalidUnit, series.Length), "pinned reason");
        yield return ("INVALID", invalid);
        if (BinarySeriesOperations.Contains(identity))
            yield return ("UNEQUAL", Build(identity, width, series, Price, shorten: true));
    }

    private static MathBlockValue[] Build(string identity, int width, float[] series, MathBlockUnit unit, bool shorten)
    {
        if (string.Equals(identity, "window.information.renyi-entropy@1", StringComparison.Ordinal) ||
            string.Equals(identity, "window.information.tsallis-entropy@1", StringComparison.Ordinal))
        {
            var probs = BuildPeriodicDistribution(series.Length, Math.Max(1, width));
            return [MathBlockValue.VectorOwned(probs, default), MathBlockValue.Scalar(2f), MathBlockValue.Scalar(width), MathBlockValue.Scalar(0f)];
        }

        var first = MathBlockValue.VectorOwned(series.ToArray(), unit);
        var fillSquared = unit == default ? default : PriceSquared;
        switch (identity)
        {
            case "vector.scale@1":
                return [first, MathBlockValue.Scalar(2f)];
            case "vector.subtract@1":
                return [first, MathBlockValue.VectorOwned(Shifted(series, shorten), unit)];
            case "elementwise.scalar.natural-logarithm@1":
                return [first, MathBlockValue.Scalar(0f)];
            case "elementwise.scalar.divide@1":
                return [first, MathBlockValue.VectorOwned(Shifted(series, shorten: false), unit), MathBlockValue.Scalar(0f)];
            case "window.vector.quantile@1":
                return [first, MathBlockValue.Scalar(Quantile), MathBlockValue.Scalar(width), MathBlockValue.Scalar(0f, unit)];
            case "window.path.first-passage-index@1":
                return [first, MathBlockValue.Scalar(series[0], unit), MathBlockValue.Boolean(true), MathBlockValue.Scalar(width), MathBlockValue.Scalar(-1f)];
            case "window-valid.path.first-passage-index@1":
                return [first, MathBlockValue.Scalar(series[0], unit), MathBlockValue.Boolean(true), MathBlockValue.Scalar(width)];
            case "window.path.power-variation@1":
            case "window.statistics.central-moment@1":
            case "window.statistics.raw-moment@1":
                return [first, MathBlockValue.Scalar(2f), MathBlockValue.Scalar(width), MathBlockValue.Scalar(0f)];
            case "window.statistics.autocorrelation@1":
                return [first, MathBlockValue.Scalar(1f), MathBlockValue.Scalar(width), MathBlockValue.Scalar(0f)];
            case "window.statistics.linear-intercept@1":
                return [first, MathBlockValue.VectorOwned(Shifted(series, shorten), unit), MathBlockValue.Scalar(width), MathBlockValue.Scalar(0f, unit)];
            case "window.statistics.linear-r-squared@1":
            case "window.statistics.linear-slope@1":
            case "window.statistics.pearson-correlation@1":
                return [first, MathBlockValue.VectorOwned(Shifted(series, shorten), unit), MathBlockValue.Scalar(width), MathBlockValue.Scalar(0f)];
            case "window.statistics.population-covariance@1":
            case "window.statistics.sample-covariance@1":
                return [first, MathBlockValue.VectorOwned(Shifted(series, shorten), unit), MathBlockValue.Scalar(width), MathBlockValue.Scalar(0f, fillSquared)];
            case "window.statistics.weighted-mean@1":
                return [first, MathBlockValue.VectorOwned(PositiveWeights(series, shorten), default), MathBlockValue.Scalar(width), MathBlockValue.Scalar(0f, unit)];
            case "window.statistics.weighted-population-variance@1":
                return [first, MathBlockValue.VectorOwned(PositiveWeights(series, shorten), default), MathBlockValue.Scalar(width), MathBlockValue.Scalar(0f, fillSquared)];
            case "window-masked.vector.maximum@1":
            case "window-masked.vector.mean@1":
            case "window-masked.statistics.interquartile-range@1":
            case "vector.cumulative-sum-masked@1":
                return [first, BuildPeriodicPresence(series.Length), MathBlockValue.Scalar(width), MathBlockValue.Scalar(Math.Min(1, width - 1)), MathBlockValue.Scalar(0f, unit)];
            case "sequence.exponential-moving-average-masked@1":
                return [first, BuildPeriodicPresence(series.Length), MathBlockValue.Scalar(0.25f), MathBlockValue.Scalar(width), MathBlockValue.Scalar(Math.Min(1, width - 1)), MathBlockValue.Scalar(0f, unit)];
            default:
                return [first, MathBlockValue.Scalar(width), MathBlockValue.Scalar(0f, unit)];
        }
    }

    private static MathBlockValue BuildPeriodicPresence(int rows)
    {
        var flags = new bool[rows];
        for (var row = 0; row < rows; row++)
            flags[row] = (row % 11) != 4;
        return MathBlockValue.BooleanVector(flags);
    }

    private static float[] BuildPeriodicDistribution(int rows, int width)
    {
        var period = new float[width];
        var sum = 0f;
        for (var i = 0; i < width - 1; i++)
        {
            var p = 1f / (width + 1);
            period[i] = p;
            sum += p;
        }

        period[width - 1] = 1f - sum;
        var probs = new float[rows];
        for (var row = 0; row < rows; row++)
            probs[row] = period[row % width];
        return probs;
    }

    private static float[] PositiveWeights(float[] series, bool shorten)
    {
        var weights = new float[shorten ? series.Length - 1 : series.Length];
        for (var row = 0; row < weights.Length; row++)
            weights[row] = 1f + (row % 5) * 0.5f;
        return weights;
    }

    private static float[] Shifted(float[] series, bool shorten)
    {
        var shifted = new float[shorten ? series.Length - 1 : series.Length];
        for (var row = 0; row < shifted.Length; row++)
            shifted[row] = series[(row + 1) % series.Length];
        return shifted;
    }

    private static string Measure(
        MathBlockCudaOperationContract contract,
        string entry,
        int width,
        string name,
        int rows,
        MathBlockValue[] inputs,
        bool rowValidMode)
    {
        var reusedBuffer = new float[rows];
        var reusedValid = rowValidMode ? new bool[rows] : [];
        var failure = Record.Exception(() => Invoke(contract, inputs, reusedBuffer, reusedValid, rowValidMode));
        if (failure is not null)
        {
            return string.Create(
                CultureInfo.InvariantCulture,
                $"{entry}\t{width}\t{name}\t{rows}\tthrew:{failure.GetType().Name}\t0\t0\t0\tthrew:{failure.GetType().Name}\t0\t0\t0");
        }

        var reused = TimeMode(contract, inputs, rows, rowValidMode, allocateOutput: false, reusedBuffer, reusedValid);
        var allocated = TimeMode(contract, inputs, rows, rowValidMode, allocateOutput: true, reusedBuffer, reusedValid);
        return string.Create(
            CultureInfo.InvariantCulture,
            $"{entry}\t{width}\t{name}\t{rows}\t{reused.MedianNs:F2}\t{reused.MinNs:F2}\t{reused.MaxNs:F2}\t{reused.MedianBytes}\t{allocated.MedianNs:F2}\t{allocated.MinNs:F2}\t{allocated.MaxNs:F2}\t{allocated.MedianBytes}");
    }

    private static (double MedianNs, double MinNs, double MaxNs, long MedianBytes) TimeMode(
        MathBlockCudaOperationContract contract,
        MathBlockValue[] inputs,
        int rows,
        bool rowValidMode,
        bool allocateOutput,
        float[] reusedBuffer,
        bool[] reusedValid)
    {
        var warmUps = ResolvePositiveInt(WarmUpsVariable, DefaultWarmUps);
        var timed = ResolvePositiveInt(TimedVariable, DefaultTimed);
        for (var warm = 0; warm < warmUps; warm++)
        {
            var outBuf = allocateOutput ? new float[rows] : reusedBuffer;
            var valBuf = !rowValidMode ? [] : allocateOutput ? new bool[rows] : reusedValid;
            Invoke(contract, inputs, outBuf, valBuf, rowValidMode);
        }

        var ticks = new double[timed];
        var bytes = new long[timed];
        for (var run = 0; run < timed; run++)
        {
            var before = GC.GetAllocatedBytesForCurrentThread();
            var start = Stopwatch.GetTimestamp();
            var outBuf = allocateOutput ? new float[rows] : reusedBuffer;
            var valBuf = !rowValidMode ? [] : allocateOutput ? new bool[rows] : reusedValid;
            Invoke(contract, inputs, outBuf, valBuf, rowValidMode);
            ticks[run] = Stopwatch.GetTimestamp() - start;
            bytes[run] = GC.GetAllocatedBytesForCurrentThread() - before;
        }

        Array.Sort(ticks);
        Array.Sort(bytes);
        var scale = 1e9 / Stopwatch.Frequency / rows;
        return (ticks[timed / 2] * scale, ticks[0] * scale, ticks[timed - 1] * scale, bytes[timed / 2]);
    }

    private static void Invoke(
        MathBlockCudaOperationContract contract,
        MathBlockValue[] inputs,
        Span<float> output,
        Span<bool> rowValid,
        bool rowValidMode)
    {
        if (rowValidMode)
            _ = contract.EvaluateCoreCLR(inputs, output, rowValid, MathBlockDomainOptions.Default);
        else
            _ = contract.EvaluateCoreCLR(inputs, output, MathBlockDomainOptions.Default);
    }
}
