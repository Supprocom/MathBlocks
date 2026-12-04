using System.Diagnostics;
using System.Globalization;
using Xunit.Abstractions;
using static Supprocom.MathBlocks.Tests.MathBlockWindowTestSupport;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Step 0 of the window kernel plan: times today's direct lift (the row-by-row source evaluation of
/// MathBlockWindowForm.Run) for the window forms that have no kernel, plus two kernel forms as reference rows.
/// Timing is data, not an assertion.
/// </summary>
public sealed class MathBlockWindowLiftBaselineTests(ITestOutputHelper output)
{
    private const string RealCloseFile =
        "/home/claude/data/patternresearcher/cushion60-frames-2021-2024/close-mark-low.csv";
    private const string TsvVariable = "MATHBLOCKS_WK_BASELINE_TSV";
    private const string DefaultTsv = "wk-baseline.tsv";
    private const float Sentinel = -98_765.25f;
    private const int ShortLength = 35_040;
    private const int LongLength = 864_000;
    private const double LongBudgetMinutes = 25;

    private static readonly int[] Widths = [3, 8, 21, 55, 89];

    // The 20 kernel-less forms, then the two reference forms that already have kernels (vector.median is the
    // identity of the median form; there is no statistics.median).
    private static readonly string[] Sources =
    [
        "vector.sum", "vector.mean", "vector.geometric-mean", "vector.l1-norm", "vector.l2-norm",
        "vector.standardize",
        "statistics.interquartile-range", "statistics.median-absolute-deviation",
        "statistics.population-standard-deviation", "statistics.sample-standard-deviation",
        "statistics.root-mean-square", "statistics.population-skewness", "statistics.population-excess-kurtosis",
        "path.maximum-decline", "path.maximum-relative-decline", "path.turning-point-count",
        "path.zero-crossing-count",
        "information.shannon-entropy", "information.gini-impurity", "information.binary-shannon-entropy",
        "vector.minimum", "vector.median"
    ];

    /// <summary>Times the direct lift per form, class, length and width and writes a TSV.</summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void DirectLiftBaselineIsTimedPerFormClassLengthAndWidth()
    {
        var path = Environment.GetEnvironmentVariable(TsvVariable);
        if (string.IsNullOrWhiteSpace(path))
            path = DefaultTsv;
        var close = LoadClose();
        var lines = new List<string> { "form\tclass\tlength\twidth\tmedian_ms\tmin_ms\tns_per_row\tvalid_rows" };
        var clock = Stopwatch.StartNew();
        var skippedLong = false;
        // Short lengths first for every cell (they also warm the JIT), then the long length with fewer rounds.
        foreach (var length in new[] { ShortLength, LongLength })
        {
            var isLong = length == LongLength;
            foreach (var source in Sources)
            {
                var isInformation = source.StartsWith("information.", StringComparison.Ordinal);
                var classes = new List<string> { "typical" };
                if (close is not null)
                    classes.Add("real-close");
                if (isInformation)
                    classes.Add("probability");
                foreach (var series in classes.ToArray())
                {
                    foreach (var width in Widths)
                    {
                        if (isLong && clock.Elapsed.TotalMinutes > LongBudgetMinutes)
                        {
                            skippedLong = true;
                            continue;
                        }
                        lines.Add(MeasureCell(source, series, length, width, close, isLong));
                    }
                }
            }
            File.WriteAllLines(path, lines);
        }
        if (close is null)
            output.WriteLine("real-close class skipped: " + RealCloseFile + " is missing.");
        if (skippedLong)
            output.WriteLine("Some long cells were skipped: the time budget was reached.");
        output.WriteLine("Rows written: " + (lines.Count - 1).ToString(CultureInfo.InvariantCulture) +
                         " to " + path + " in " +
                         clock.Elapsed.TotalMinutes.ToString("F1", CultureInfo.InvariantCulture) + " min.");
    }

    // The short length: 1 warm-up and 5 timed calls. The long length: 3 timed calls and no warm-up, so the
    // 864,000 x 89 cells stay inside the budget (the short pass has already warmed the JIT).
    private static string MeasureCell(
        string source,
        string series,
        int length,
        int width,
        float[]? close,
        bool isLong)
    {
        var inputs = BuildInputs(source, series, length, width, close);
        var unit = Form(source).ResolveOutputType(
            [.. inputs.Select(input => input.Type), MathBlockType.Scalar(), MathBlockType.Scalar()]).Unit;
        var formInputs = FormInputs(inputs, width, MathBlockValue.Scalar(Sentinel, unit));
        var form = Form(source);
        var validity = Validity(source).Evaluate(ValidityInputs(inputs, width));
        var validRows = 0;
        if (validity.IsValid)
        {
            foreach (var flag in validity.AsBooleanVector())
            {
                if (flag)
                    validRows++;
            }
        }
        var rounds = isLong ? 3 : 5;
        if (!isLong)
            Run(form, formInputs);
        var times = new double[rounds];
        for (var round = 0; round < rounds; round++)
        {
            var started = Stopwatch.GetTimestamp();
            Run(form, formInputs);
            times[round] = Stopwatch.GetElapsedTime(started).TotalMilliseconds;
        }
        Array.Sort(times);
        var median = times[rounds / 2];
        return string.Create(
            CultureInfo.InvariantCulture,
            $"{source}\t{series}\t{length}\t{width}\t{median:F3}\t{times[0]:F3}\t{median * 1e6 / length:F1}\t{validRows}");
    }

    private static void Run(MathBlockOperation form, MathBlockValue[] inputs)
    {
        var result = form.Evaluate(inputs);
        if (!result.IsValid)
            throw new InvalidOperationException("Whole output invalid: " + result.InvalidReason);
    }

    // Parameters and units come from a small template; the one series input is replaced by the class's series.
    private static MathBlockValue[] BuildInputs(string source, string series, int length, int width, float[]? close)
    {
        if (string.Equals(series, "probability", StringComparison.Ordinal))
            return CreateSourceInputs(source, length, width, 7_000 + width);
        var inputs = CreateSourceInputs(source, 8, width, 7_000 + width);
        var data = string.Equals(series, "real-close", StringComparison.Ordinal)
            ? Tile(close!, length)
            : RandomWalk(length, 12_345 + width);
        for (var index = 0; index < inputs.Length; index++)
        {
            if (inputs[index].Type.Kind == MathBlockValueKind.Vector)
            {
                inputs[index] = MathBlockValue.Vector(data, inputs[index].Type.Unit);
                break;
            }
        }
        return inputs;
    }

    private static float[] RandomWalk(int length, int seed)
    {
        var random = new Random(seed);
        var values = new float[length];
        var level = 100f;
        for (var row = 0; row < length; row++)
        {
            level *= 1f + (random.NextSingle() - 0.5f) * 0.02f;
            values[row] = level;
        }
        return values;
    }

    private static float[] Tile(float[] source, int length)
    {
        var values = new float[length];
        for (var row = 0; row < length; row++)
            values[row] = source[row % source.Length];
        return values;
    }

    // Field 0 must start with a year below 2025 (no 2025 or 2026 row is ever read); field 1 is the close.
    private static float[]? LoadClose()
    {
        if (!File.Exists(RealCloseFile))
            return null;
        var values = new List<float>();
        var first = true;
        foreach (var line in File.ReadLines(RealCloseFile))
        {
            if (first)
            {
                first = false;
                continue;
            }
            if (line.Length == 0)
                continue;
            var fields = line.Split(',');
            if (fields.Length < 2 || fields[0].Length < 4 ||
                !int.TryParse(fields[0].AsSpan(0, 4), NumberStyles.None, CultureInfo.InvariantCulture, out var year) ||
                year >= 2025)
            {
                throw new InvalidOperationException("The close file has a row outside 2021-2024 or a malformed row.");
            }
            values.Add(float.Parse(fields[1], NumberStyles.Float, CultureInfo.InvariantCulture));
        }
        return values.Count == 0 ? null : [.. values];
    }
}
