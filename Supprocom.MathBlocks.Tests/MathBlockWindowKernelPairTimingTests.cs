using System.Diagnostics;
using System.Globalization;
using Xunit.Abstractions;
using static Supprocom.MathBlocks.Tests.MathBlockWindowM2TestSupport;
using static Supprocom.MathBlocks.Tests.MathBlockWindowTestSupport;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// The 0.7.2 cost rule: a window kernel is never slower than the direct lift in any cell. Each cell runs the form with
/// its kernel and the same form without it (the direct reference registry) interleaved in one process, so load on the
/// machine hits both alike. The cross-run table of the first proof was dominated by load noise, not by the kernels.
/// </summary>
public sealed class MathBlockWindowKernelPairTimingTests(ITestOutputHelper output)
{
    // The measurement band: a cell fails when the median of the per-pair ratios lift / kernel is below 0.95, i.e. the
    // kernel is slower than the lift by more than 5%, which is beyond what interleaved pairs can resolve.
    private const double MinimumPairRatio = 0.95;

    private const string TsvVariable = "MATHBLOCKS_WK_AB_TSV";
    private const string DefaultTsv = "wk-ab.tsv";
    private const string ClassesVariable = "MATHBLOCKS_WK_AB_CLASSES";
    private const float Sentinel = -98_765.25f;
    private const int ShortLength = 35_040;
    private const int LongLength = 864_000;
    private const int Seed = 20_261_204;

    // One warm-up pair, then TimedPairs pairs. The count is even, and the order alternates per pair (kernel first,
    // then lift first), so a drift of the machine over the cell cancels in the per-pair ratios.
    private const int TimedPairs = 8;

    private static readonly int[] ShortWidths = [3, 8, 21, 55, 89];
    private static readonly int[] LongWidths = [8, 89];
    private static readonly int[] Width8 = [8];
    private static readonly int[] Width89 = [89];

    private static readonly string[] AllClasses =
        ["typical", "random-walk", "constant", "ties", "overflow-scale", "signed-zeros", "subnormals"];

    private static readonly string[] FirstClasses = ["typical", "random-walk", "constant", "ties"];
    private static readonly string[] LastClasses = ["overflow-scale", "signed-zeros", "subnormals"];

    // The series classes taken from the kernel proof matrix's generator; random-walk is made here.
    private static readonly string[] GeneratedClasses = ["ties", "signed-zeros", "constant", "overflow-scale", "subnormals"];

    private static readonly string[] Moments =
    [
        "vector.geometric-mean", "statistics.root-mean-square", "statistics.population-excess-kurtosis",
        "statistics.population-skewness", "statistics.population-standard-deviation",
        "statistics.sample-standard-deviation", "vector.standardize", "vector.l2-norm"
    ];

    private static readonly string[] Rest =
    [
        "vector.sum", "vector.mean", "vector.l1-norm", "vector.minimum", "vector.maximum", "vector.arg-minimum",
        "vector.arg-maximum", "vector.median", "vector.quantile", "path.maximum-decline",
        "path.maximum-relative-decline", "path.turning-point-count", "path.zero-crossing-count",
        "information.shannon-entropy", "information.gini-impurity", "information.binary-shannon-entropy",
        "path.total-variation"
    ];

    private static readonly string[] Interquartile = ["statistics.interquartile-range"];
    private static readonly string[] MedianAbsolute = ["statistics.median-absolute-deviation"];
    private static readonly string[] Sorting = [.. Interquartile, .. MedianAbsolute];

    // Every form of the run: the 26 kernel forms, then path.total-variation (its row path is not a kernel; included
    // for information).
    private static readonly string[] AllForms = [.. MathBlockWindowKernelTestSupport.AllKernelSources, "path.total-variation"];

    private static readonly Dictionary<string, (string[] Forms, int[] Widths, string[] Classes)> Slices =
        new(StringComparer.Ordinal)
        {
            ["iqr-w89-first"] = (Interquartile, Width89, FirstClasses),
            ["iqr-w89-last"] = (Interquartile, Width89, LastClasses),
            ["mad-w89-first"] = (MedianAbsolute, Width89, FirstClasses),
            ["mad-w89-last"] = (MedianAbsolute, Width89, LastClasses),
            ["sorting-w8"] = (Sorting, Width8, AllClasses),
            ["moments"] = (Moments, LongWidths, AllClasses),
            ["rest"] = (Rest, LongWidths, AllClasses)
        };

    /// <summary>
    /// Verifies that at length 35,040, for every form, class and width of the matrix, the kernel is not slower than the
    /// lift. 27 forms x 7 classes x 5 widths = 945 cells. Estimated 12 minutes at most, from the baseline's logged
    /// ns per row (8 pairs and 2 validity passes per cell).
    /// </summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void ShortLengthKernelsAreNotSlowerThanTheLift() =>
        RunMatrix("short", AllForms, ShortLength, ShortWidths, AllClasses);

    /// <summary>
    /// Verifies that at the full length 864,000, for the widths 8 and 89, the kernel is not slower than the lift. The
    /// work is split into slices so that each run stays under 30 minutes. 27 forms x 7 classes x 2 widths = 378
    /// cells in all, spread over the slices (iqr-w89-first, iqr-w89-last, mad-w89-first, mad-w89-last, sorting-w8,
    /// moments, rest).
    /// </summary>
    /// <param name="slice">The name of the slice of the matrix to run.</param>
    [Theory]
    [Trait("Category", "Performance")]
    [InlineData("iqr-w89-first")]
    [InlineData("iqr-w89-last")]
    [InlineData("mad-w89-first")]
    [InlineData("mad-w89-last")]
    [InlineData("sorting-w8")]
    [InlineData("moments")]
    [InlineData("rest")]
    public void FullLengthKernelsAreNotSlowerThanTheLift(string slice)
    {
        var (forms, widths, classes) = Slices[slice];
        RunMatrix("long-" + slice, forms, LongLength, widths, classes);
    }

    /// <summary>Verifies the full-length slices cover each form of the run, at both widths and in every class.</summary>
    [Fact]
    public void FullLengthSlicesCoverTheWholeMatrix()
    {
        var cells = new HashSet<string>(StringComparer.Ordinal);
        foreach (var (forms, widths, classes) in Slices.Values)
            foreach (var form in forms)
                foreach (var width in widths)
                    foreach (var name in classes)
                        Assert.True(cells.Add($"{form}/{width}/{name}"), $"{form}/{width}/{name} is in two slices.");
        Assert.Equal(AllForms.Length * LongWidths.Length * AllClasses.Length, cells.Count);
    }

    private void RunMatrix(string scope, string[] forms, int length, int[] widths, string[] classes)
    {
        var selected = SelectClasses(classes);
        var path = TsvPath(scope);
        var series = CreateClassSeries(length);
        var lines = new List<string>
        {
            "form\tclass\tlength\twidth\tkernel_median_ns\tlift_median_ns\tpair_ratio_median\tpair_ratio_min\tvalid_rows"
        };
        var failures = new List<string>();
        var clock = Stopwatch.StartNew();
        foreach (var form in forms)
        {
            foreach (var name in selected)
            {
                foreach (var width in widths)
                    lines.Add(MeasureCell(form, name, length, width, series, failures));
            }
            File.WriteAllLines(path, lines);
            output.WriteLine(string.Create(
                CultureInfo.InvariantCulture,
                $"{form}: done, {clock.Elapsed.TotalMinutes:F1} min elapsed."));
        }
        output.WriteLine(string.Create(
            CultureInfo.InvariantCulture,
            $"Rows written: {lines.Count - 1} to {path} in {clock.Elapsed.TotalMinutes:F1} min."));
        Assert.True(
            failures.Count == 0,
            string.Create(
                CultureInfo.InvariantCulture,
                $"{failures.Count} cell(s) failed (median lift/kernel pair ratio below {MinimumPairRatio:F2}, i.e. the kernel is slower than the lift beyond the 5% measurement band, or the kernel and the lift disagree):")
            + Environment.NewLine + string.Join(Environment.NewLine, failures));
    }

    private static string[] SelectClasses(string[] classes)
    {
        var filter = Environment.GetEnvironmentVariable(ClassesVariable);
        if (string.IsNullOrWhiteSpace(filter))
            return classes;
        var wanted = filter.Split(',', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries);
        return [.. classes.Where(name => wanted.Contains(name, StringComparer.Ordinal))];
    }

    // The TSV of one scope: the variable's path (or the default name) with the scope before the extension.
    private static string TsvPath(string scope)
    {
        var basePath = Environment.GetEnvironmentVariable(TsvVariable);
        if (string.IsNullOrWhiteSpace(basePath))
            basePath = DefaultTsv;
        var directory = Path.GetDirectoryName(basePath) ?? string.Empty;
        return Path.Combine(
            directory,
            Path.GetFileNameWithoutExtension(basePath) + "-" + scope + Path.GetExtension(basePath));
    }

    private static string MeasureCell(
        string source,
        string name,
        int length,
        int width,
        Dictionary<string, float[]> series,
        List<string> failures)
    {
        var cell = $"{source} {name} length={length} width={width}";
        try
        {
            var inputs = BuildInputs(source, name, length, width, series);
            var unit = Form(source).ResolveOutputType(
                [.. inputs.Select(input => input.Type), MathBlockType.Scalar(), MathBlockType.Scalar()]).Unit;
            var formInputs = FormInputs(inputs, width, MathBlockValue.Scalar(Sentinel, unit));
            var kernelForm = Form(source);
            var liftForm = DirectForm(source);
            GC.Collect();

            // The warm-up pair is also the bit check: the same bits and the same valid rows on both routes.
            var kernelResult = Evaluate(kernelForm, formInputs);
            var liftResult = Evaluate(liftForm, formInputs);
            var difference = Difference(liftResult, kernelResult);
            if (difference is not null)
                failures.Add($"{cell}: kernel bits differ from the lift: {difference}");
            var validInputs = ValidityInputs(inputs, width);
            var kernelValid = CountValid(Validity(source), validInputs);
            var liftValid = CountValid(DirectValidity(source), validInputs);
            if (kernelValid != liftValid)
                failures.Add($"{cell}: valid rows differ, kernel {kernelValid}, lift {liftValid}");

            var (kernelTimes, liftTimes, ratios) = TimePairs(kernelForm, liftForm, formInputs);
            var ratioMedian = Median(ratios);
            if (ratioMedian < MinimumPairRatio)
            {
                failures.Add(string.Create(
                    CultureInfo.InvariantCulture,
                    $"{cell}: median lift/kernel {ratioMedian:F3}, kernel {Median(kernelTimes):F0} ns, lift {Median(liftTimes):F0} ns"));
            }
            return string.Create(
                CultureInfo.InvariantCulture,
                $"{source}\t{name}\t{length}\t{width}\t{Median(kernelTimes):F0}\t{Median(liftTimes):F0}\t{ratioMedian:F4}\t{ratios.Min():F4}\t{kernelValid}");
        }
        catch (Exception exception) when (exception is InvalidOperationException or ArgumentException)
        {
            failures.Add($"{cell}: {exception.GetType().Name}: {exception.Message}");
            return string.Create(CultureInfo.InvariantCulture, $"{source}\t{name}\t{length}\t{width}\tERROR\tERROR\tERROR\tERROR\tERROR");
        }
    }

    private static (double[] Kernel, double[] Lift, double[] Ratios) TimePairs(
        MathBlockOperation kernelForm,
        MathBlockOperation liftForm,
        MathBlockValue[] inputs)
    {
        var kernelTimes = new double[TimedPairs];
        var liftTimes = new double[TimedPairs];
        var ratios = new double[TimedPairs];
        for (var pair = 0; pair < TimedPairs; pair++)
        {
            if (pair % 2 == 0)
            {
                kernelTimes[pair] = Time(kernelForm, inputs);
                liftTimes[pair] = Time(liftForm, inputs);
            }
            else
            {
                liftTimes[pair] = Time(liftForm, inputs);
                kernelTimes[pair] = Time(kernelForm, inputs);
            }
            ratios[pair] = liftTimes[pair] / kernelTimes[pair];
        }
        return (kernelTimes, liftTimes, ratios);
    }

    private static MathBlockValue Evaluate(MathBlockOperation form, MathBlockValue[] inputs)
    {
        var result = form.Evaluate(inputs);
        if (!result.IsValid)
            throw new InvalidOperationException("Whole output invalid: " + result.InvalidReason);
        return result;
    }

    private static double Time(MathBlockOperation form, MathBlockValue[] inputs)
    {
        var started = Stopwatch.GetTimestamp();
        Evaluate(form, inputs);
        return Stopwatch.GetElapsedTime(started).TotalNanoseconds;
    }

    private static int CountValid(MathBlockOperation validity, MathBlockValue[] inputs)
    {
        var result = Evaluate(validity, inputs);
        var count = 0;
        foreach (var flag in result.AsBooleanVector())
        {
            if (flag)
                count++;
        }
        return count;
    }

    private static double Median(double[] values)
    {
        var sorted = (double[])values.Clone();
        Array.Sort(sorted);
        var middle = sorted.Length / 2;
        return sorted.Length % 2 == 1 ? sorted[middle] : (sorted[middle - 1] + sorted[middle]) / 2;
    }

    // typical is the proof matrix's own source inputs (probability rows for the information forms). The other classes
    // keep that template's parameters and units and replace the series.
    private static MathBlockValue[] BuildInputs(
        string source,
        string name,
        int length,
        int width,
        Dictionary<string, float[]> series)
    {
        if (string.Equals(name, "typical", StringComparison.Ordinal))
            return CreateSourceInputs(source, length, width, Seed + width);
        var inputs = CreateSourceInputs(source, 8, width, Seed + width);
        for (var index = 0; index < inputs.Length; index++)
        {
            if (inputs[index].Type.Kind == MathBlockValueKind.Vector)
            {
                inputs[index] = MathBlockValue.Vector(series[name], inputs[index].Type.Unit);
                break;
            }
        }
        return inputs;
    }

    private static Dictionary<string, float[]> CreateClassSeries(int length)
    {
        var result = new Dictionary<string, float[]>(StringComparer.Ordinal)
        {
            ["random-walk"] = RandomWalk(length, Seed)
        };
        foreach (var (name, values) in MathBlockWindowKernelTestSupport.CreateSeries(length, Seed + length))
        {
            if (GeneratedClasses.Contains(name, StringComparer.Ordinal))
                result[name] = values;
            if (result.Count == GeneratedClasses.Length + 1)
                break;
        }
        return result;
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
}
