using System.Diagnostics;
using System.Globalization;
using System.Text;
using Supprocom.MathBlocks.Cuda;
using Xunit.Abstractions;

namespace Supprocom.MathBlocks.Tests.Proof;

/// <summary>
/// Measures the CoreCLR span overloads across PatternResearcher's input class: row counts 4,000, 100,000 and 1,000,000,
/// all eight PatternResearcher default window widths [3, 5, 8, 13, 21, 34, 55, 89], cases UNITS ([1,0,0,0]), DIMENSIONLESS,
/// INVALID and UNEQUAL, and both reused and newly allocated output spans as separate columns.
/// </summary>
public sealed class SpanOverloadCostTests(ITestOutputHelper output)
{
    private const string TsvVariable = "MATHBLOCKS_SPAN_COST_TSV";
    private const string RowsVariable = "MATHBLOCKS_SPAN_COST_ROWS";
    private const string WidthsVariable = "MATHBLOCKS_SPAN_COST_WIDTHS";
    private const string WarmUpsVariable = "MATHBLOCKS_SPAN_COST_WARMUPS";
    private const string TimedVariable = "MATHBLOCKS_SPAN_COST_TIMED";
    private const int DefaultWarmUps = 2;
    private const int DefaultTimed = 9;
    private const float Quantile = 0.25f;
    private const string RowValidSuffix = "[rowValid]";

    private static readonly string[] Operations =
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

    private static readonly int[] DefaultRowCounts = [4_000, 100_000, 1_000_000];
    private static readonly int[] PrWidths = [3, 5, 8, 13, 21, 34, 55, 89];

    private static readonly MathBlockUnit Price = new(new MathRational(1), default, default, default);

    /// <summary>Reports the span overload's time and allocation per row for unit-bearing, dimensionless, invalid and unequal inputs.</summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void SpanOverloadCostWithUnits()
    {
        var tsv = new StringBuilder(
            "op\twidth\tcase\trows\tns_per_row_reused\tmin_ns_reused\tmax_ns_reused\tbytes_per_call_reused\tns_per_row_alloc\tmin_ns_alloc\tmax_ns_alloc\tbytes_per_call_alloc\n");
        var cells = 0;
        var expectedCells = 0;
        foreach (var rows in ResolveRowCounts())
        {
            var series = Tile(ProofSpoofMarketData.Get().Close, rows);
            foreach (var entry in Operations)
            {
                var rowValidMode = entry.EndsWith(RowValidSuffix, StringComparison.Ordinal);
                var identity = rowValidMode ? entry[..^RowValidSuffix.Length] : entry;
                var contract = MathBlockCudaDeviceModule.GetOperation(identity);
                var isWindow = identity.StartsWith("window.", StringComparison.Ordinal);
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

    private static int ResolvePositiveInt(string variable, int fallback)
    {
        var configured = Environment.GetEnvironmentVariable(variable);
        return string.IsNullOrWhiteSpace(configured) ? fallback : int.Parse(configured, CultureInfo.InvariantCulture);
    }

    private static int[] ResolveRowCounts()
    {
        var configured = Environment.GetEnvironmentVariable(RowsVariable);
        if (string.IsNullOrWhiteSpace(configured))
            return DefaultRowCounts;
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
        if (!string.Equals(identity, "elementwise.scalar.natural-logarithm@1", StringComparison.Ordinal))
            yield return ("UNITS", Build(identity, width, series, Price, shorten: false));
        yield return ("DIMENSIONLESS", Build(identity, width, series, default, shorten: false));
        var invalidUnit = string.Equals(identity, "elementwise.scalar.natural-logarithm@1", StringComparison.Ordinal) ? default : Price;
        var invalid = Build(identity, width, series, invalidUnit, shorten: false);
        invalid[0] = MathBlockValue.Invalid(MathBlockType.Vector(invalidUnit, series.Length), "pinned reason");
        yield return ("INVALID", invalid);
        if (string.Equals(identity, "vector.subtract@1", StringComparison.Ordinal))
            yield return ("UNEQUAL", Build(identity, width, series, Price, shorten: true));
    }

    private static MathBlockValue[] Build(string identity, int width, float[] series, MathBlockUnit unit, bool shorten)
    {
        var first = MathBlockValue.VectorOwned(series.ToArray(), unit);
        switch (identity)
        {
            case "vector.scale@1":
                return [first, MathBlockValue.Scalar(2f)];
            case "vector.subtract@1":
                var shifted = Shifted(series, shorten);
                return [first, MathBlockValue.VectorOwned(shifted, unit)];
            case "elementwise.scalar.natural-logarithm@1":
                return [first, MathBlockValue.Scalar(0f)];
            case "elementwise.scalar.divide@1":
                return [first, MathBlockValue.VectorOwned(Shifted(series, shorten: false), unit), MathBlockValue.Scalar(0f)];
            case "window.vector.quantile@1":
                return [first, MathBlockValue.Scalar(Quantile), MathBlockValue.Scalar(width), MathBlockValue.Scalar(0f, unit)];
            default:
                return [first, MathBlockValue.Scalar(width), MathBlockValue.Scalar(0f, unit)];
        }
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
