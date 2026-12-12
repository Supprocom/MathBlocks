using System.Diagnostics;
using System.Globalization;
using System.Text;
using Supprocom.MathBlocks.Cuda;
using Xunit.Abstractions;

namespace Supprocom.MathBlocks.Tests.Proof;

/// <summary>
/// The cost of the span overload EvaluateCoreCLR(ReadOnlySpan, Span, MathBlockDomainOptions) at 100,000 and 300,000 rows for inputs with and without a unit.
/// Operations: vector.scale (k = 2), vector.subtract, window.vector.geometric-mean, window.statistics.interquartile-range,
/// window.statistics.median-absolute-deviation, window.vector.quantile (q = 0.25) and window.vector.maximum; windows use width 89 and fill 0 with the series' unit.
/// The series is the seeded spoof price column tiled to the length. Cases: UNITS (series unit [1,0,0,0]; the second operand of subtract the same series shifted by
/// one row), DIMENSIONLESS (the same values without a unit, the control), INVALID (the first input an invalid value of the unit type) and UNEQUAL (vector.subtract only:
/// the second vector one row shorter). Per cell: two warm-up calls, then the median of nine timed calls with the output reused, in ns per row, and the median bytes
/// allocated per call. Reports only; it asserts that every cell ran. The TSV (op, case, rows, ns_per_row, bytes_per_call) goes to the test output and, when the
/// environment variable MATHBLOCKS_SPAN_COST_TSV names a file, to that file. A call that throws is reported with ns_per_row "threw:" and the exception type.
/// </summary>
public sealed class SpanOverloadCostTests(ITestOutputHelper output)
{
    private const string TsvVariable = "MATHBLOCKS_SPAN_COST_TSV";
    private const int Width = 89;
    private const int WarmUps = 2;
    private const int Timed = 9;
    private const float Quantile = 0.25f;

    private static readonly string[] Operations =
    [
        "vector.scale@1",
        "vector.subtract@1",
        "window.vector.geometric-mean@1",
        "window.statistics.interquartile-range@1",
        "window.statistics.median-absolute-deviation@1",
        "window.vector.quantile@1",
        "window.vector.maximum@1"
    ];

    private static readonly int[] RowCounts = [100_000, 300_000];

    private static readonly MathBlockUnit Price = new(new MathRational(1), default, default, default);

    /// <summary>Reports the span overload's time and allocation per row for unit-bearing, dimensionless, invalid and unequal inputs.</summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void SpanOverloadCostWithUnits()
    {
        var tsv = new StringBuilder("op\tcase\trows\tns_per_row\tbytes_per_call\n");
        var cells = 0;
        var expectedCells = 0;
        foreach (var rows in RowCounts)
        {
            var series = Tile(ProofSpoofMarketData.Get().Close, rows);
            foreach (var identity in Operations)
            {
                var contract = MathBlockCudaDeviceModule.GetOperation(identity);
                foreach (var (name, inputs) in Cases(identity, series))
                {
                    expectedCells++;
                    tsv.Append(Measure(contract, identity, name, rows, inputs)).Append('\n');
                    cells++;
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

    private static float[] Tile(float[] source, int rows)
    {
        var result = new float[rows];
        for (var row = 0; row < rows; row++)
            result[row] = source[row % source.Length];
        return result;
    }

    private static IEnumerable<(string Name, MathBlockValue[] Inputs)> Cases(string identity, float[] series)
    {
        yield return ("UNITS", Build(identity, series, Price, shorten: false));
        yield return ("DIMENSIONLESS", Build(identity, series, default, shorten: false));
        var invalid = Build(identity, series, Price, shorten: false);
        invalid[0] = MathBlockValue.Invalid(MathBlockType.Vector(Price, series.Length), "pinned reason");
        yield return ("INVALID", invalid);
        if (string.Equals(identity, "vector.subtract@1", StringComparison.Ordinal))
            yield return ("UNEQUAL", Build(identity, series, Price, shorten: true));
    }

    private static MathBlockValue[] Build(string identity, float[] series, MathBlockUnit unit, bool shorten)
    {
        var first = MathBlockValue.VectorOwned(series.ToArray(), unit);
        switch (identity)
        {
            case "vector.scale@1":
                return [first, MathBlockValue.Scalar(2f)];
            case "vector.subtract@1":
                var shifted = new float[shorten ? series.Length - 1 : series.Length];
                for (var row = 0; row < shifted.Length; row++)
                    shifted[row] = series[(row + 1) % series.Length];
                return [first, MathBlockValue.VectorOwned(shifted, unit)];
            case "window.vector.quantile@1":
                return [first, MathBlockValue.Scalar(Quantile), MathBlockValue.Scalar(Width), MathBlockValue.Scalar(0f, unit)];
            default:
                return [first, MathBlockValue.Scalar(Width), MathBlockValue.Scalar(0f, unit)];
        }
    }

    private static string Measure(MathBlockCudaOperationContract contract, string identity, string name, int rows, MathBlockValue[] inputs)
    {
        var buffer = new float[rows];
        var failure = Record.Exception(() => { _ = contract.EvaluateCoreCLR(inputs, buffer, MathBlockDomainOptions.Default); });
        if (failure is not null)
            return string.Create(CultureInfo.InvariantCulture, $"{identity}\t{name}\t{rows}\tthrew:{failure.GetType().Name}\t0");
        for (var warm = 1; warm < WarmUps; warm++)
            _ = contract.EvaluateCoreCLR(inputs, buffer, MathBlockDomainOptions.Default);
        var ticks = new double[Timed];
        var bytes = new long[Timed];
        for (var run = 0; run < Timed; run++)
        {
            var before = GC.GetAllocatedBytesForCurrentThread();
            var start = Stopwatch.GetTimestamp();
            _ = contract.EvaluateCoreCLR(inputs, buffer, MathBlockDomainOptions.Default);
            ticks[run] = Stopwatch.GetTimestamp() - start;
            bytes[run] = GC.GetAllocatedBytesForCurrentThread() - before;
        }

        Array.Sort(ticks);
        Array.Sort(bytes);
        var nanosecondsPerRow = ticks[Timed / 2] * 1e9 / Stopwatch.Frequency / rows;
        return string.Create(CultureInfo.InvariantCulture, $"{identity}\t{name}\t{rows}\t{nanosecondsPerRow:F2}\t{bytes[Timed / 2]}");
    }
}
