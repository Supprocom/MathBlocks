using System.Collections;
using System.Collections.Concurrent;
using System.Diagnostics;
using System.Globalization;
using System.Reflection;
using System.Runtime.InteropServices;
using Supprocom.MathBlocks.Tests.Proof;
using Xunit.Abstractions;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// The window cost bar: no window operation costs more than 10 times window.vector.mean of the same width, at 12, 89 and
/// 256, on every input class, and at 16,385 on the class "two-levels", whose median jumps over a long empty stretch from row to row
/// (the operations on the lists of slow ones only at the three narrow widths),
/// in processor time on CoreCLR and in kernel time on the device, there on a short and a long
/// series, since they keep different numbers of threads busy. Each ratio is measured in
/// turns (mean, operation, mean) and each cost is the median of several runs after a warm-up, so that the load of the
/// machine hits both alike. The operations are every window form of the catalog, the validity forms included. An
/// operation that is not yet fast enough stands in the list of its route with the release it is due in; the test fails
/// on an operation above the bar that is not listed, on a listed one that is within it, and on an entry due in the
/// version being built or an earlier one. MATHBLOCKS_BAR_FILTER restricts a run: "k/n" takes the k-th of n parts, and
/// anything else is a comma-separated list of substrings of operation identifiers.
/// </summary>
[Collection("CudaCard")]
public sealed class MathBlockWindowCostBarTests(ITestOutputHelper output)
{
    private const double Bar = 10.0;

    private const string Mean = "window.vector.mean";

    private const string CoreCLR = "CoreCLR";

    private const string FilterVariable = "MATHBLOCKS_BAR_FILTER";

    // Stands for the row count that the CoreCLR route chooses for itself.
    private const int Adaptive = 0;

    private const int TierPromotionCalls = 40;

    private const int TierPromotionRounds = 2;

    private const int TierPromotionMilliseconds = 250;

    private static readonly ConcurrentDictionary<string, byte> Compiled = new(StringComparer.Ordinal);

    // Operation identifier to the release it is due in.
    private static readonly Dictionary<string, string> SlowOnCoreCLR = new(StringComparer.Ordinal)
    {
        ["window-masked-valid.path.maximum-decline"] = "0.7.7",
        ["window-masked-valid.path.zero-crossing-count"] = "0.7.7",
        ["window-masked-valid.statistics.autocorrelation"] = "0.7.7",
        ["window-masked-valid.statistics.linear-slope"] = "0.7.7",
        ["window-masked-valid.statistics.median-absolute-deviation"] = "0.7.7",
        ["window-masked-valid.statistics.pearson-correlation"] = "0.7.7",
        ["window-masked-valid.statistics.population-covariance"] = "0.7.7",
        ["window-masked-valid.statistics.population-skewness"] = "0.7.7",
        ["window-masked-valid.statistics.population-standard-deviation"] = "0.7.7",
        ["window-masked-valid.statistics.population-variance"] = "0.7.7",
        ["window-masked-valid.statistics.root-mean-square"] = "0.7.7",
        ["window-masked-valid.statistics.sample-standard-deviation"] = "0.7.7",
        ["window-masked-valid.statistics.sample-variance"] = "0.7.7",
        ["window-masked-valid.statistics.weighted-mean"] = "0.7.7",
        ["window-masked-valid.statistics.weighted-population-variance"] = "0.7.7",
        ["window-masked-valid.vector.l1-norm"] = "0.7.7",
        ["window-masked-valid.vector.l2-norm"] = "0.7.7",
        ["window-masked-valid.vector.rank"] = "0.7.7",
        ["window-masked-valid.vector.standardize"] = "0.7.7",
        ["window-masked-valid.vector.sum"] = "0.7.7",
        ["window-masked.path.longest-true-run"] = "0.7.7",
        ["window-masked.path.quadratic-variation"] = "0.7.7",
        ["window-masked.path.total-variation"] = "0.7.7",
        ["window-masked.path.turning-point-count"] = "0.7.7",
        ["window-masked.statistics.autocorrelation"] = "0.7.7",
        ["window-masked.statistics.linear-intercept"] = "0.7.7",
        ["window-masked.statistics.linear-r-squared"] = "0.7.7",
        ["window-masked.statistics.median-absolute-deviation"] = "0.7.7",
        ["window-masked.statistics.pearson-correlation"] = "0.7.7",
        ["window-masked.statistics.population-covariance"] = "0.7.7",
        ["window-masked.statistics.population-excess-kurtosis"] = "0.7.7",
        ["window-masked.statistics.population-skewness"] = "0.7.7",
        ["window-masked.statistics.population-standard-deviation"] = "0.7.7",
        ["window-masked.statistics.population-variance"] = "0.7.7",
        ["window-masked.statistics.root-mean-square"] = "0.7.7",
        ["window-masked.statistics.sample-covariance"] = "0.7.7",
        ["window-masked.statistics.sample-standard-deviation"] = "0.7.7",
        ["window-masked.statistics.sample-variance"] = "0.7.7",
        ["window-masked.statistics.weighted-mean"] = "0.7.7",
        ["window-masked.statistics.weighted-population-variance"] = "0.7.7",
        ["window-masked.vector.l1-norm"] = "0.7.7",
        ["window-masked.vector.l2-norm"] = "0.7.7",
        ["window-masked.vector.mean"] = "0.7.7",
        ["window-masked.vector.rank"] = "0.7.7",
        ["window-masked.vector.standardize"] = "0.7.7",
        ["window-masked.vector.sum"] = "0.7.7",
        ["window-valid.information.gini-impurity"] = "0.7.7",
        ["window-valid.path.maximum-decline"] = "0.7.7",
        ["window-valid.path.turning-point-count"] = "0.7.7",
        ["window-valid.statistics.autocorrelation"] = "0.7.7",
        ["window-valid.statistics.distance-correlation"] = "0.7.7",
        ["window-valid.statistics.linear-r-squared"] = "0.7.7",
        ["window-valid.statistics.median-absolute-deviation"] = "0.7.7",
        ["window-valid.statistics.pearson-correlation"] = "0.7.7",
        ["window-valid.statistics.population-covariance"] = "0.7.7",
        ["window-valid.statistics.pseudomedian"] = "0.7.7",
        ["window-valid.statistics.root-mean-square"] = "0.7.7",
        ["window-valid.statistics.sample-covariance"] = "0.7.7",
        ["window-valid.statistics.theil-sen-slope"] = "0.7.7",
        ["window-valid.statistics.weighted-mean"] = "0.7.7",
        ["window-valid.statistics.weighted-population-variance"] = "0.7.7",
        ["window-valid.vector.l1-norm"] = "0.7.7",
        ["window.information.gini-impurity"] = "0.7.7",
        ["window.path.maximum-decline"] = "0.7.7",
        ["window.path.quadratic-variation"] = "0.7.7",
        ["window.path.turning-point-count"] = "0.7.7",
        ["window.statistics.distance-correlation"] = "0.7.7",
        ["window.statistics.linear-intercept"] = "0.7.7",
        ["window.statistics.linear-slope"] = "0.7.7",
        ["window.statistics.median-absolute-deviation"] = "0.7.7",
        ["window.statistics.pearson-correlation"] = "0.7.7",
        ["window.statistics.population-covariance"] = "0.7.7",
        ["window.statistics.population-excess-kurtosis"] = "0.7.7",
        ["window.statistics.population-skewness"] = "0.7.7",
        ["window.statistics.pseudomedian"] = "0.7.7",
        ["window.statistics.sample-covariance"] = "0.7.7",
        ["window.statistics.theil-sen-slope"] = "0.7.7",
        ["window.statistics.weighted-mean"] = "0.7.7",
        ["window.statistics.weighted-population-variance"] = "0.7.7",
        ["window.vector.l1-norm"] = "0.7.7",
    };

    private static readonly Dictionary<string, string> SlowOnTheDevice = new(StringComparer.Ordinal)
    {
        ["window-accurate-valid.mean"] = "0.7.7",
        ["window-accurate-valid.population-standard-deviation"] = "0.7.7",
        ["window-accurate-valid.population-variance"] = "0.7.7",
        ["window-accurate-valid.sample-standard-deviation"] = "0.7.7",
        ["window-accurate-valid.sample-variance"] = "0.7.7",
        ["window-accurate-valid.sum"] = "0.7.7",
        ["window-accurate.mean"] = "0.7.7",
        ["window-accurate.population-standard-deviation"] = "0.7.7",
        ["window-accurate.population-variance"] = "0.7.7",
        ["window-accurate.sample-standard-deviation"] = "0.7.7",
        ["window-accurate.sample-variance"] = "0.7.7",
        ["window-accurate.sum"] = "0.7.7",
        ["window-masked-valid.path.longest-true-run"] = "0.7.7",
        ["window-masked-valid.path.maximum-decline"] = "0.7.7",
        ["window-masked-valid.path.quadratic-variation"] = "0.7.7",
        ["window-masked-valid.path.total-variation"] = "0.7.7",
        ["window-masked-valid.path.turning-point-count"] = "0.7.7",
        ["window-masked-valid.path.zero-crossing-count"] = "0.7.7",
        ["window-masked-valid.statistics.autocorrelation"] = "0.7.7",
        ["window-masked-valid.statistics.linear-intercept"] = "0.7.7",
        ["window-masked-valid.statistics.linear-r-squared"] = "0.7.7",
        ["window-masked-valid.statistics.linear-slope"] = "0.7.7",
        ["window-masked-valid.statistics.median-absolute-deviation"] = "0.7.7",
        ["window-masked-valid.statistics.pearson-correlation"] = "0.7.7",
        ["window-masked-valid.statistics.population-covariance"] = "0.7.7",
        ["window-masked-valid.statistics.population-excess-kurtosis"] = "0.7.7",
        ["window-masked-valid.statistics.population-skewness"] = "0.7.7",
        ["window-masked-valid.statistics.population-standard-deviation"] = "0.7.7",
        ["window-masked-valid.statistics.population-variance"] = "0.7.7",
        ["window-masked-valid.statistics.root-mean-square"] = "0.7.7",
        ["window-masked-valid.statistics.sample-covariance"] = "0.7.7",
        ["window-masked-valid.statistics.sample-standard-deviation"] = "0.7.7",
        ["window-masked-valid.statistics.sample-variance"] = "0.7.7",
        ["window-masked-valid.statistics.weighted-mean"] = "0.7.7",
        ["window-masked-valid.statistics.weighted-population-variance"] = "0.7.7",
        ["window-masked-valid.vector.arg-maximum"] = "0.7.7",
        ["window-masked-valid.vector.arg-minimum"] = "0.7.7",
        ["window-masked-valid.vector.l1-norm"] = "0.7.7",
        ["window-masked-valid.vector.l2-norm"] = "0.7.7",
        ["window-masked-valid.vector.maximum"] = "0.7.7",
        ["window-masked-valid.vector.mean"] = "0.7.7",
        ["window-masked-valid.vector.minimum"] = "0.7.7",
        ["window-masked-valid.vector.rank"] = "0.7.7",
        ["window-masked-valid.vector.standardize"] = "0.7.7",
        ["window-masked-valid.vector.sum"] = "0.7.7",
        ["window-masked.path.longest-true-run"] = "0.7.7",
        ["window-masked.path.maximum-decline"] = "0.7.7",
        ["window-masked.path.quadratic-variation"] = "0.7.7",
        ["window-masked.path.total-variation"] = "0.7.7",
        ["window-masked.path.turning-point-count"] = "0.7.7",
        ["window-masked.path.zero-crossing-count"] = "0.7.7",
        ["window-masked.statistics.autocorrelation"] = "0.7.7",
        ["window-masked.statistics.linear-intercept"] = "0.7.7",
        ["window-masked.statistics.linear-r-squared"] = "0.7.7",
        ["window-masked.statistics.linear-slope"] = "0.7.7",
        ["window-masked.statistics.median-absolute-deviation"] = "0.7.7",
        ["window-masked.statistics.pearson-correlation"] = "0.7.7",
        ["window-masked.statistics.population-covariance"] = "0.7.7",
        ["window-masked.statistics.population-excess-kurtosis"] = "0.7.7",
        ["window-masked.statistics.population-skewness"] = "0.7.7",
        ["window-masked.statistics.population-standard-deviation"] = "0.7.7",
        ["window-masked.statistics.population-variance"] = "0.7.7",
        ["window-masked.statistics.root-mean-square"] = "0.7.7",
        ["window-masked.statistics.sample-covariance"] = "0.7.7",
        ["window-masked.statistics.sample-standard-deviation"] = "0.7.7",
        ["window-masked.statistics.sample-variance"] = "0.7.7",
        ["window-masked.statistics.weighted-mean"] = "0.7.7",
        ["window-masked.statistics.weighted-population-variance"] = "0.7.7",
        ["window-masked.vector.arg-maximum"] = "0.7.7",
        ["window-masked.vector.arg-minimum"] = "0.7.7",
        ["window-masked.vector.l1-norm"] = "0.7.7",
        ["window-masked.vector.l2-norm"] = "0.7.7",
        ["window-masked.vector.maximum"] = "0.7.7",
        ["window-masked.vector.mean"] = "0.7.7",
        ["window-masked.vector.minimum"] = "0.7.7",
        ["window-masked.vector.rank"] = "0.7.7",
        ["window-masked.vector.standardize"] = "0.7.7",
        ["window-masked.vector.sum"] = "0.7.7",
        ["window-valid.statistics.distance-correlation"] = "0.7.7",
        ["window-valid.statistics.median-absolute-deviation"] = "0.7.7",
        ["window-valid.statistics.pseudomedian"] = "0.7.7",
        ["window-valid.statistics.spearman-correlation"] = "0.7.7",
        ["window-valid.statistics.theil-sen-slope"] = "0.7.7",
        ["window.statistics.distance-correlation"] = "0.7.7",
        ["window.statistics.median-absolute-deviation"] = "0.7.7",
        ["window.statistics.pseudomedian"] = "0.7.7",
        ["window.statistics.spearman-correlation"] = "0.7.7",
        ["window.statistics.theil-sen-slope"] = "0.7.7",
    };

    private static readonly int[] DeviceRows = [1 << 16, 1_000_000];

    // The last three are pairs: the row number with a random walk and with exponential growth, and noise with a sawtooth. An
    // operation on one series gets the second of the pair.
    private static readonly string[] Classes = ["noise", "trend", "ties", "constant", "heavy-tailed", "mixed", "subnormal", "extreme", "alternating", "two-levels", "money",
        "time-walk", "time-growth", "noise-sawtooth"];

    // Each width with the input classes measured at it.
    internal static readonly (int Width, string[] Classes)[] Widths =
        [(12, Classes), (89, Classes), (256, Classes), (16_385, ["two-levels"])];

    /// <summary>Verifies every listed name is an operation of the catalog.</summary>
    [Fact]
    public void EveryListedNameIsAnOperationOfTheCatalog() => Assert.Empty(
        SlowOnCoreCLR.Keys.Concat(SlowOnTheDevice.Keys).Except(MathBlockCatalog.Standard.Operations.Select(operation => operation.Identifier), StringComparer.Ordinal));

    /// <summary>Measures the processor time per row of every window operation against the window mean.</summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void EveryWindowOperationIsWithinTheBarOnCoreCLR() =>
        Report(CoreCLR, SlowOnCoreCLR, [Adaptive], (operation, width, label, _) => CoreCLRCost(operation, width, label));

    /// <summary>Measures the kernel time per row of every window operation against the window mean.</summary>
    [Fact]
    [Trait("Category", "Performance")]
    [Trait("Category", "CudaDevice")]
    public void EveryWindowOperationIsWithinTheBarOnTheDevice()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        VectorBlockDriver.Initialize();
        using var device = new DeviceTimer();
        Report("device", SlowOnTheDevice, DeviceRows, device.Cost);
    }

    private static MathBlockOperation[] Operations(string? filter)
    {
        var all = MathBlockCatalog.Standard.Operations
            .Where(operation => operation.Identifier.StartsWith("window", StringComparison.Ordinal))
            .OrderBy(operation => operation.Identifier, StringComparer.Ordinal)
            .ToArray();
        return Restrict(all, operation => operation.Identifier, filter);
    }

    // The part of a run that MATHBLOCKS_BAR_FILTER names.
    internal static T[] Restrict<T>(T[] all, Func<T, string> identifier, string? filter)
    {
        if (string.IsNullOrEmpty(filter))
            return all;
        var parts = filter.Split('/');
        if (parts.Length == 2)
        {
            var part = int.Parse(parts[0], CultureInfo.InvariantCulture);
            var count = int.Parse(parts[1], CultureInfo.InvariantCulture);
            return [.. all.Where((_, index) => index % count == part - 1)];
        }

        return [.. all.Where(operation => filter.Split(',')
            .Any(text => identifier(operation).Contains(text, StringComparison.Ordinal)))];
    }

    private void Report(
        string route,
        Dictionary<string, string> listed,
        int[] lengths,
        Func<MathBlockOperation, int, string, int, double> cost)
    {
        var clock = Stopwatch.StartNew();
        var filter = Environment.GetEnvironmentVariable(FilterVariable);
        var operations = Operations(filter);
        Assert.NotEmpty(operations);
        var name = string.IsNullOrEmpty(filter) ? "all" : filter.Replace('/', '-').Replace(',', '-');
        var file = Path.Combine(AppContext.BaseDirectory, $"window-cost-bar-{route}-{name}.tsv");
        File.WriteAllText(file, "operation\twidth\trows\tdata\tns_per_row\tmean_ns_per_row\tratio" + Environment.NewLine);
        var mean = MathBlockCatalog.Standard.Get(Mean);
        var rows = new List<(double Ratio, string Text)>();
        var above = new List<string>();
        var fastAgain = new List<string>();
        foreach (var operation in operations)
        {
            var worst = 0.0;
            var cases = new List<string>();
            foreach (var (width, classes) in Widths)
            {
                // An operation on the list is slow already at the narrow widths, and a wide window of it could take minutes.
                if (classes != Classes && listed.ContainsKey(operation.Identifier))
                    continue;
                // The wide window runs the code that the narrower ones compiled, and 80 calls of it would take long.
                if (string.Equals(route, CoreCLR, StringComparison.Ordinal) && classes == Classes)
                    Compile(mean, operation, width);
                foreach (var length in lengths)
                {
                    var widest = 0.0;
                    var widestData = classes[0];
                    var widestCost = 0.0;
                    var shown = length == Adaptive ? "adaptive" : length.ToString(CultureInfo.InvariantCulture);
                    foreach (var label in classes)
                    {
                        var before = cost(mean, width, label, length);
                        var measured = cost(operation, width, label, length);
                        var reference = (before + cost(mean, width, label, length)) / 2.0;
                        var ratio = measured / reference;
                        cases.Add(string.Create(CultureInfo.InvariantCulture,
                            $"{operation.Identifier}\t{width}\t{shown}\t{label}\t{measured:F3}\t{reference:F3}\t{ratio:F2}"));
                        if (ratio > widest)
                        {
                            widest = ratio;
                            widestData = label;
                            widestCost = measured;
                        }
                    }

                    rows.Add((widest, string.Create(CultureInfo.InvariantCulture,
                        $"{route} {widest,9:F1} {widestCost,12:F3} ns/row  w={width,-3} rows={shown,-8} {widestData,-12} {operation.Identifier}")));
                    worst = Math.Max(worst, widest);
                }
            }

            // Written operation by operation, so that a run that is stopped keeps what it measured.
            File.AppendAllLines(file, cases);
            var due = listed.GetValueOrDefault(operation.Identifier);
            if (worst > Bar && due is null)
                above.Add(string.Create(CultureInfo.InvariantCulture, $"{operation.Identifier}: {worst:F1} times the mean"));
            else if (worst <= Bar && due is not null)
                fastAgain.Add(string.Create(CultureInfo.InvariantCulture, $"{operation.Identifier}: {worst:F1} times the mean, listed for {due}"));
        }

        var built = typeof(MathBlockCatalog).Assembly.GetName().Version!;
        var overdue = listed.Where(entry => Version.Parse(entry.Value) <= built)
            .Select(entry => $"{entry.Key}: due in {entry.Value}")
            .Order(StringComparer.Ordinal)
            .ToArray();
        foreach (var line in rows.OrderByDescending(row => row.Ratio).Select(row => row.Text))
            output.WriteLine(line);
        var took = string.Create(CultureInfo.InvariantCulture,
            $"{route} part {name}: {operations.Length} operations in {clock.Elapsed.TotalSeconds:F0} s; table {file}");
        output.WriteLine(took);
        Console.WriteLine(took);
        Assert.True(above.Count == 0 && fastAgain.Count == 0 && overdue.Length == 0,
            string.Join(Environment.NewLine,
            [
                $"Above {Bar} times the mean and not listed ({above.Count}):", .. above,
                $"Listed and now within the bar, to be taken off the list ({fastAgain.Count}):", .. fastAgain,
                $"Listed for the version being built ({built}) or an earlier one ({overdue.Length}):", .. overdue
            ]));
    }

    // The runtime compiles a method with optimisation once it was called 30 times and no new method was compiled for
    // 100 ms. Without this the first input classes of a width measure unoptimised code. The second round is for the
    // methods that only the optimised code of the first calls.
    private static void Compile(MathBlockOperation mean, MathBlockOperation operation, int width)
    {
        var meanKey = WarmUpKey(CoreCLR, mean, width);
        var operationKey = WarmUpKey(CoreCLR, operation, width);
        var warmMean = !Compiled.ContainsKey(meanKey);
        var warmOperation = !string.Equals(operation.Identifier, mean.Identifier, StringComparison.Ordinal) &&
            !Compiled.ContainsKey(operationKey);
        if (!warmMean && !warmOperation)
            return;
        var warmCount = Math.Max(256, 2 * width);
        var meanInputs = warmMean ? WarmUpInputs(mean, width, warmCount) : [];
        var operationInputs = warmOperation ? WarmUpInputs(operation, width, warmCount) : [];
        for (var round = 0; round < TierPromotionRounds; round++)
        {
            for (var call = 0; call < TierPromotionCalls; call++)
            {
                if (warmMean)
                    _ = mean.Evaluate(meanInputs[call % meanInputs.Length]);
                if (warmOperation)
                    _ = operation.Evaluate(operationInputs[call % operationInputs.Length]);
            }

            Thread.Sleep(TierPromotionMilliseconds);
        }

        _ = Compiled.TryAdd(meanKey, 0);
        _ = Compiled.TryAdd(OperationKey(CoreCLR, mean), 0);
        _ = Compiled.TryAdd(operationKey, 0);
        _ = Compiled.TryAdd(OperationKey(CoreCLR, operation), 0);
    }

    private static MathBlockValue[][] WarmUpInputs(MathBlockOperation operation, int width, int count)
    {
        var inputs = new MathBlockValue[Classes.Length][];
        for (var index = 0; index < Classes.Length; index++)
            inputs[index] = Inputs(operation, width, count, Classes[index]);
        return inputs;
    }

    private static void EnsureCompiled(
        MathBlockOperation operation, int width, string label, Func<MathBlockValue[], Action> prepare, string scope)
    {
        var widthKey = WarmUpKey(scope, operation, width);
        var operationKey = OperationKey(scope, operation);
        if (Compiled.ContainsKey(widthKey) || (width > 256 && Compiled.ContainsKey(operationKey)))
            return;
        var warmCount = Math.Max(256, width + Math.Min(width, 64));
        var warm = prepare(Inputs(operation, width, warmCount, label));
        for (var round = 0; round < TierPromotionRounds; round++)
        {
            for (var call = 0; call < TierPromotionCalls; call++)
                warm();
            Thread.Sleep(TierPromotionMilliseconds);
        }

        _ = Compiled.TryAdd(widthKey, 0);
        _ = Compiled.TryAdd(operationKey, 0);
    }

    private static string WarmUpKey(string scope, MathBlockOperation operation, int width) =>
        string.Create(CultureInfo.InvariantCulture, $"{scope}|{operation.Identifier}|{width}");

    private static string OperationKey(string scope, MathBlockOperation operation) =>
        $"{scope}|{operation.Identifier}";

    // Nanoseconds of processor time of this thread per row with a full window: the median of several runs after a warm-up.
    private static double CoreCLRCost(MathBlockOperation operation, int width, string label) =>
        CostPerRow(operation, width, label, inputs => () => _ = operation.Evaluate(inputs), CoreCLR);

    // The same cost for any evaluation of the operation's inputs; prepare is called outside the measured time.
    internal static double CostPerRow(
        MathBlockOperation operation, int width, string label, Func<MathBlockValue[], Action> prepare) =>
        CostPerRow(
            operation,
            width,
            label,
            prepare,
            prepare.Method.MethodHandle.Value.ToInt64().ToString(CultureInfo.InvariantCulture));

    private static double CostPerRow(
        MathBlockOperation operation, int width, string label, Func<MathBlockValue[], Action> prepare, string scope)
    {
        EnsureCompiled(operation, width, label, prepare, scope);
        for (var rows = Math.Max(256, 2 * width); ; rows *= 2)
        {
            var call = prepare(Inputs(operation, width, rows + width - 1, label));
            call();
            var first = Time(call);
            if (first < 1_000_000L && rows < 1 << 16)
                continue;
            if (first < 10_000_000L)
                call();
            var times = new long[first < 100_000_000L ? 5 : 3];
            for (var run = 0; run < times.Length; run++)
                times[run] = Time(call);
            Array.Sort(times);
            return (double)times[times.Length / 2] / rows;
        }

        static long Time(Action call)
        {
            var started = ThreadNanoseconds();
            call();
            return ThreadNanoseconds() - started;
        }
    }

    [StructLayout(LayoutKind.Sequential)]
    private struct TimeSpecification
    {
        public long Seconds;
        public long Nanoseconds;
    }

    [DllImport("libc", EntryPoint = "clock_gettime")]
    private static extern int ClockGetTime(int clock, out TimeSpecification time);

    internal static long ThreadNanoseconds()
    {
        const int threadProcessorClock = 3;
        if (OperatingSystem.IsLinux() && ClockGetTime(threadProcessorClock, out var time) == 0)
            return (time.Seconds * 1_000_000_000L) + time.Nanoseconds;
        return Process.GetCurrentProcess().TotalProcessorTime.Ticks * 100L;
    }

    // Kernel time per row on the device via MathBlockCudaHarness. The released cost test takes one launch at a time
    // between two events, of a program the harness keeps loaded and of one a released version compiled.
    internal sealed class DeviceTimer : IDisposable
    {
        private readonly IntPtr started;
        private readonly IntPtr finished;

        internal DeviceTimer()
        {
            VectorBlockDriver.Initialize();
            VectorBlockDriver.Require(VectorBlockDriver.cuEventCreate(out started, 0), "cuEventCreate");
            VectorBlockDriver.Require(VectorBlockDriver.cuEventCreate(out finished, 0), "cuEventCreate");
        }

        internal double Cost(MathBlockOperation operation, int width, string label, int rows)
        {
            var named = Named(operation, width, label, rows);
            var program = Build(operation, named);
            var warmUp = MathBlockCudaHarness.Run(program, named, launches: 1).KernelTime.TotalMilliseconds;
            var launches = warmUp < 200.0 ? 5 : 1;
            return MathBlockCudaHarness.Run(program, named, launches: launches).KernelTime.TotalNanoseconds / rows;
        }

        internal static Dictionary<string, MathBlockValue> Named(MathBlockOperation operation, int width, string label, int rows) =>
            Inputs(operation, width, rows + width - 1, label)
                .Select((input, index) => (Name: $"input-{index}", Value: input))
                .ToDictionary(item => item.Name, item => item.Value, StringComparer.Ordinal);

        internal static MathBlockProgram Build(MathBlockOperation operation, Dictionary<string, MathBlockValue> inputs)
        {
            var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
            var nodes = Enumerable.Range(0, inputs.Count)
                .Select(index => builder.Input($"input-{index}", inputs[$"input-{index}"].Type))
                .ToArray();
            return builder.Output("result", builder.Apply(operation.Identifier, operation.Version, nodes)).Build();
        }

        // The time of one launch between two events, in milliseconds.
        internal Func<double> Timed(Action launch) => () =>
        {
            VectorBlockDriver.Require(VectorBlockDriver.cuEventRecord(started, IntPtr.Zero), "cuEventRecord");
            launch();
            VectorBlockDriver.Require(VectorBlockDriver.cuEventRecord(finished, IntPtr.Zero), "cuEventRecord");
            VectorBlockDriver.Require(VectorBlockDriver.cuEventSynchronize(finished), "cuEventSynchronize");
            VectorBlockDriver.Require(VectorBlockDriver.cuEventElapsedTime(out var milliseconds, started, finished), "cuEventElapsedTime");
            return milliseconds;
        };

        // One launch of the kernels of a program that a released version of the library compiled. That version has its own
        // runner, so its kernels and their arguments are taken from it by reflection.
        internal Func<double> Launcher(Assembly library, string identity, object compiled)
        {
            var module = library.GetType("Supprocom.MathBlocks.Cuda.MathBlocksCudaKernelModule", throwOnError: true)!;
            var resolve = module.GetMethod("Resolve", BindingFlags.Static | BindingFlags.Public, [typeof(string)])!;
            var binding = resolve.Invoke(null, [identity])!;
            var rowFunction = (IntPtr)binding.GetType().GetProperty("Function")!.GetValue(binding)!;
            // A version without head kernels has no such property.
            var headFunction = binding.GetType().GetProperty("HeadFunction")?.GetValue(binding) is IntPtr head ? head : IntPtr.Zero;
            var arguments = ((IEnumerable)compiled.GetType()
                .GetField("kernelArguments", BindingFlags.Instance | BindingFlags.NonPublic)!.GetValue(compiled)!).Cast<object>()
                .Select(storage => (IntPtr)storage.GetType().GetProperty("PointerArray")!.GetValue(storage)!)
                .ToArray();
            Assert.Equal(headFunction == IntPtr.Zero ? 1 : 2, arguments.Length);
            var launch = Assert.Single(((IEnumerable)compiled.GetType().GetProperty("Launches")!.GetValue(compiled)!).Cast<object>());
            var blocks = (uint)(int)launch.GetType().GetProperty("Blocks")!.GetValue(launch)!;
            var threads = (uint)(int)launch.GetType().GetProperty("ThreadsPerBlock")!.GetValue(launch)!;
            return Timed(() =>
            {
                if (headFunction != IntPtr.Zero)
                {
                    VectorBlockDriver.Require(
                        VectorBlockDriver.cuLaunchKernel(headFunction, 1, 1, 1, threads, 1, 1, 0, IntPtr.Zero, arguments[0], IntPtr.Zero),
                        "cuLaunchKernel");
                }

                VectorBlockDriver.Require(
                    VectorBlockDriver.cuLaunchKernel(rowFunction, blocks, 1, 1, threads, 1, 1, 0, IntPtr.Zero, arguments[^1], IntPtr.Zero),
                    "cuLaunchKernel");
            });
        }

        public void Dispose()
        {
            VectorBlockDriver.Require(VectorBlockDriver.cuEventDestroy(started), "cuEventDestroy");
            VectorBlockDriver.Require(VectorBlockDriver.cuEventDestroy(finished), "cuEventDestroy");
        }
    }

    // The inputs of a window operation in the shape of its regression sample: series of the input class, the masked forms'
    // presence with a few rows absent, the sample's scalar parameters, and the given width.
    internal static MathBlockValue[] Inputs(MathBlockOperation operation, int width, int count, string label)
    {
        var sample = operation.RegressionCases[0].Inputs;
        var masked = operation.Identifier.StartsWith("window-masked", StringComparison.Ordinal);
        var validity = operation.Identifier[..operation.Identifier.IndexOf('.', StringComparison.Ordinal)].EndsWith("-valid", StringComparison.Ordinal);
        // The trailing inputs are the width, the masked forms' maximum missing count and, except for validity, the fill.
        var widthIndex = sample.Count - (masked ? 2 : 1) - (validity ? 0 : 1);
        var distribution = TakesDistributions(operation);
        var random = new Random(20_261_223);
        var result = new MathBlockValue[sample.Count];
        var last = sample.Count - 1;
        while (last >= 0 && sample[last].Type.Kind != MathBlockValueKind.Vector)
            last--;
        for (var index = 0; index < sample.Count; index++)
        {
            var value = sample[index];
            if (value.Type.Kind == MathBlockValueKind.Vector)
                result[index] = MathBlockValue.Vector(
                    distribution ? Distribution(label, width, count, masked, random)
                        : index == last ? Series(label, count, random)
                        : First(label, count, random),
                    value.Type.Unit);
            else if (value.Type.Kind == MathBlockValueKind.BooleanVector)
                // Flags and, in the masked forms, the presence: a third of the rows are false, the absent ones. A distribution
                // series holds its zeros there, so that the present values of a window still sum to one.
                result[index] = MathBlockValue.BooleanVector(
                    Enumerable.Range(0, count)
                        .Select(row => distribution && masked ? !IsAbsentCell(row % width) : random.Next(3) != 0)
                        .ToArray());
            else
                result[index] = value;
        }

        result[widthIndex] = MathBlockValue.Scalar(width);
        // Every row with a present last slot is computed.
        if (masked)
            result[widthIndex + 1] = MathBlockValue.Scalar(width - 1);
        return result;
    }

    // The operations whose lists add up to 1: the information operations. Their elementwise forms take one probability a
    // row.
    internal static bool TakesDistributions(MathBlockOperation operation) =>
        operation.Identifier.Contains("information.", StringComparison.Ordinal) &&
        !operation.Identifier.StartsWith("elementwise", StringComparison.Ordinal);

    private static float Draw(string label, int row, Random random) => label switch
    {
        "noise" => 0.5f + (random.NextSingle() * 1.5f),
        "trend" => 1f + (row * 0.001f) + (random.NextSingle() * 0.01f),
        "ties" => 0.5f * (1 + random.Next(4)),
        "constant" => 1.25f,
        "zeros-ones" => random.Next(2),
        // Two values by turns: the sorted group is two blocks, and the median of an odd window jumps from one to the other.
        "two-levels" => row % 2 == 0 ? 101.25f : 101.5f,
        // Signs alternate, so the median of an odd window jumps between two levels from row to row.
        "alternating" => (row % 2 == 0 ? 1f : -1f) * (1f + (random.NextSingle() * 0.01f)),
        "heavy-tailed" => MathF.Pow(1f - random.NextSingle(), -1.5f),
        "mixed" => random.Next(8) == 0
            ? 0f
            : (random.Next(2) == 0 ? -1f : 1f) * MathF.Pow(10f, (random.NextSingle() * 12f) - 6f),
        "subnormal" => BitConverter.Int32BitsToSingle(random.Next(1, 0x0080_0000)),
        "money" => 1e15f * (0.5f + random.NextSingle()),
        _ => random.Next(6) switch
        {
            0 => float.MaxValue,
            1 => -float.MaxValue,
            2 => 1e38f,
            3 => 1e-38f,
            4 => float.Epsilon,
            _ => 1f
        }
    };

    // A series of an operation on several that is not the last of them.
    private static float[] First(string label, int count, Random random) => label switch
    {
        "time-walk" or "time-growth" => [.. Enumerable.Range(0, count).Select(row => (float)row)],
        "noise-sawtooth" => Series("noise", count, random),
        _ => Series(label, count, random)
    };

    internal static float[] Series(string label, int count, Random random)
    {
        var values = new float[count];
        var walk = 0f;
        var ticks = 10_000;
        for (var row = 0; row < count; row++)
        {
            values[row] = label switch
            {
                "time-walk" => walk += random.NextSingle() - 0.5f,
                // A price that walks from 100 in steps of 0.01.
                "price-walk" => (ticks += random.Next(-1, 2)) / 100f,
                // It starts again before it leaves the range of a single.
                "time-growth" => MathF.Exp(0.03f * (row % 2_667)),
                "noise-sawtooth" => (row % 97) + random.NextSingle(),
                _ => Draw(label, row, random)
            };
        }

        return values;
    }

    private static bool IsAbsentCell(int cell) => cell % 3 == 2;

    // A series with the period of the width whose every window is a distribution; for a masked form the absent cells are 0.
    internal static float[] Distribution(string label, int width, int count, bool masked, Random random)
    {
        var cell = new float[width];
        var total = 0.0;
        for (var index = 0; index < width; index++)
        {
            cell[index] = label switch
            {
                "noise" or "money" => 0.1f + random.NextSingle(),
                "trend" => index + 1f,
                "ties" => 1 + random.Next(4),
                "constant" => 1f,
                "zeros-ones" => index == 0 ? 1f : random.Next(2),
                "price-walk" => 1f + (0.01f * random.Next(100)),
                "alternating" or "two-levels" => index % 2 == 0 ? 2f : 1f,
                "heavy-tailed" => MathF.Pow(1f - random.NextSingle(), -1.5f),
                "mixed" => random.Next(4) == 0 ? 0f : MathF.Pow(10f, (random.NextSingle() * 6f) - 3f),
                "subnormal" => index % 2 == 0 ? 1f : 0f,
                _ => index == 0 ? 1f : 0f
            };
            if (masked && IsAbsentCell(index))
                cell[index] = 0f;
            total += cell[index];
        }

        for (var index = 0; index < width; index++)
            cell[index] = (float)(cell[index] / total);
        if (string.Equals(label, "subnormal", StringComparison.Ordinal))
            for (var index = 1; index < width; index += 2)
                cell[index] = BitConverter.Int32BitsToSingle(random.Next(1, 0x0080_0000));
        var values = new float[count];
        for (var row = 0; row < count; row++)
            values[row] = cell[row % width];
        return values;
    }
}
