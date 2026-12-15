using System.Globalization;
using Supprocom.MathBlocks.Cuda;
using static Supprocom.MathBlocks.Tests.MathBlockWindowM2TestSupport;

namespace Supprocom.MathBlocks.Tests;

// Shared helpers for the 0.7.2 window-kernel tests: the list of the sources whose form gets a kernel, the series
// and widths of the proof matrix, and a differential check of a form against the same form without its kernel.
internal static class MathBlockWindowKernelTestSupport
{
    // The window-kernel plan's widths; the width equal to the series length and one longer are added per series.
    internal static readonly int[] Widths = [1, 2, 3, 5, 8, 13, 21, 34, 55, 89, 96];

    // The lengths run in the normal suite; the full-scale 864,000 belongs to the WindowFullScale category.
    internal static readonly int[] Lengths = [40, 1_200, 35_040];

    internal const int FullScaleLength = 864_000;

    // The M1 sources that gain a CPU slice kernel, appended to by each kernel's commit. Empty until a kernel lands.
    internal static readonly List<string> NewKernelSources =
    [
        // window kernels: moments and norms (WK-MOM)
        "statistics.root-mean-square",
        "vector.l2-norm",
        "statistics.population-standard-deviation",
        "statistics.sample-standard-deviation",
        "statistics.population-skewness",
        "statistics.population-excess-kurtosis",
        // window kernels: reductions and order statistics (WK-RED)
        "vector.sum", "vector.mean", "vector.l1-norm", "vector.geometric-mean", "statistics.interquartile-range",
        "statistics.median-absolute-deviation",
        // window kernels: path and information (WK-PI)
        "path.maximum-decline", "path.maximum-relative-decline", "path.turning-point-count", "path.zero-crossing-count",
        "information.shannon-entropy", "information.gini-impurity", "information.binary-shannon-entropy",
        // window kernels: standardize (WK-STD)
        "vector.standardize"
    ];

    // All kernel sources, old and new, for tests that cover every kernel.
    internal static IEnumerable<string> AllKernelSources => KernelSources.Concat(NewKernelSources);

    // A Theory cannot take empty data, so while no kernel has landed the data holds one placeholder the test skips.
    internal const string NoKernelPlaceholder = "(none)";

    internal static IEnumerable<string> NewKernelSourcesOrPlaceholder =>
        NewKernelSources.Count == 0 ? [NoKernelPlaceholder] : NewKernelSources;

    internal static bool IsPlaceholder(string source) => string.Equals(source, NoKernelPlaceholder, StringComparison.Ordinal);

    // The proof matrix's series: the existing five (ties, signed zeros, constant, runs, random) plus overflow-scale
    // values, subnormals, negatives and zeros, constant and all-zero windows, zero and negative maxima, and
    // probability rows.
    internal static IEnumerable<(string Name, float[] Series)> CreateSeries(int count, int seed)
    {
        foreach (var item in MathBlockWindowFastPathTests.CreateSeries(count, seed))
            yield return item;

        var random = new Random(seed + 1);
        var overflow = new float[count];
        for (var row = 0; row < count; row++)
            overflow[row] = (random.Next(2) == 0 ? -3e38f : 3e38f) * (row % 5 == 0 ? random.NextSingle() : 1f);
        yield return ("overflow-scale", overflow);

        var subnormal = new float[count];
        for (var row = 0; row < count; row++)
            subnormal[row] = BitConverter.Int32BitsToSingle(random.Next(1, 0x0080_0000)) * (random.Next(2) == 0 ? -1f : 1f);
        yield return ("subnormals", subnormal);

        float[] signs = [-3f, -1f, -0.5f, -0f, 0f, 0f, 0.5f, 1f, 4f];
        var negatives = new float[count];
        for (var row = 0; row < count; row++)
            negatives[row] = signs[random.Next(signs.Length)];
        yield return ("negatives-and-zeros", negatives);

        // Windows of a constant run have zero variance, so the standardized and moment forms are not finite.
        var blocks = new float[count];
        for (var row = 0; row < count; row++)
            blocks[row] = row / 7 % 3 == 0 ? 2.5f : row / 7 % 3 == 1 ? -4f : 0f;
        yield return ("constant-blocks", blocks);

        var zeros = new float[count];
        yield return ("all-zero", zeros);

        // A zero and a negative maximum for the relative-decline forms.
        var negativePath = new float[count];
        for (var row = 0; row < count; row++)
            negativePath[row] = -1f - random.NextSingle() * 10f - row % 13;
        yield return ("negative-maxima", negativePath);

        var zeroPath = new float[count];
        for (var row = 0; row < count; row++)
            zeroPath[row] = row % 9 < 4 ? 0f : -random.NextSingle() * 3f;
        yield return ("zero-maxima", zeroPath);

        // Non-negative values, many windows of which sum to 1 (width 8: 1/8 each) or nearly so, and some do not.
        var probabilities = new float[count];
        for (var row = 0; row < count; row++)
            probabilities[row] = (row / 64 % 3) switch
            {
                0 => 0.125f,
                1 => random.NextSingle() * 0.25f,
                _ => row % 5 == 0 ? -0.125f : 0.5f
            };
        yield return ("probabilities", probabilities);
    }

    // Widths for one series length: the plan's widths, then count and count + 1.
    internal static IEnumerable<int> WidthsFor(int count) => Widths.Append(count).Append(count + 1).Distinct();

    // Compares source's form and validity sibling, run with the kernel (the public registry), with the direct lift
    // (the WithoutKernel registry), bit for bit on values and validity, for each width and with a sentinel fill and
    // with a series value as fill. Returns the first failures, or an empty list.
    internal static List<string> DifferentialFailures(
        string source,
        IEnumerable<(string Name, float[] Series)> series,
        IEnumerable<int> widths,
        float[] parameters,
        int limit = 40)
    {
        var failures = new List<string>();
        var widthList = widths.ToArray();
        foreach (var (name, values) in series)
        {
            foreach (var width in widthList)
            {
                failures.AddRange(MathBlockWindowFastPathTests.Compare(source, name, values, width, parameters));
                if (failures.Count >= limit)
                    return failures;
            }
        }
        return failures;
    }

    // Runs the contract's params, list, list-with-options and span overloads of source's form with the kernel and of the
    // same contract over the form without its kernel, and returns the first overload whose outcome differs (value
    // bits, validity and reason, or the exception type and message), or null. rows is the span overload's output size.
    internal static string? ContractDifference(string source, MathBlockValue series, int width, float fill, int rows)
    {
        var kernel = MathBlockCudaDeviceModule.GetOperation($"window.{source}@1");
        var direct = DirectForm(source);
        MathBlockValue[] inputs = [series, MathBlockValue.Scalar(width), MathBlockValue.Scalar(fill)];
        string[] names = ["params", "list", "options", "span"];
        var expected = DirectOutcomes(direct, inputs, rows);
        var actual = ContractOutcomes(kernel, inputs, rows);
        for (var index = 0; index < names.Length; index++)
        {
            if (!string.Equals(expected[index], actual[index], StringComparison.Ordinal))
                return $"{names[index]} overload {actual[index]}, expected {expected[index]}";
        }

        return null;
    }

    private static string[] DirectOutcomes(MathBlockOperation direct, MathBlockValue[] inputs, int rows) =>
    [
        Describe(() => Dump(direct.Evaluate(inputs))),
        Describe(() => Dump(direct.Evaluate((IReadOnlyList<MathBlockValue>)inputs.ToList()))),
        Describe(() => Dump(direct.Evaluate(inputs.ToList(), MathBlockDomainOptions.Default))),
        Describe(() =>
        {
            var value = direct.Evaluate(inputs.ToList(), MathBlockDomainOptions.Default);
            if (!value.IsValid)
                return $"{new MathBlockEvaluation(false, value.Type.Rows, 0)}|";
            var vector = value.AsVector().ToArray();
            if (rows < vector.Length)
            {
#pragma warning disable CA2208
                throw new ArgumentException(
                    string.Create(CultureInfo.InvariantCulture, $"The output span needs {vector.Length} elements; it has {rows}."),
                    "output");
#pragma warning restore CA2208
            }

            return $"{new MathBlockEvaluation(true, vector.Length, 0)}|{Bits(vector)}";
        })
    ];

    private static string[] ContractOutcomes(MathBlockCudaOperationContract contract, MathBlockValue[] inputs, int rows) =>
    [
        Describe(() => Dump(contract.EvaluateCoreCLR(inputs))),
        Describe(() => Dump(contract.EvaluateCoreCLR((IReadOnlyList<MathBlockValue>)inputs.ToList()))),
        Describe(() => Dump(contract.EvaluateCoreCLR(inputs.ToList(), MathBlockDomainOptions.Default))),
        Describe(() =>
        {
            var output = new float[rows];
            var evaluation = contract.EvaluateCoreCLR(inputs.AsSpan(), output, MathBlockDomainOptions.Default);
            return $"{evaluation}|{(evaluation.IsValid ? Bits(output.Take(evaluation.Rows)) : string.Empty)}";
        })
    ];

    private static string Describe(Func<string> evaluate)
    {
        try
        {
            return evaluate();
        }
        catch (ArgumentException exception)
        {
            return $"{exception.GetType().Name}: {exception.Message}";
        }
    }

    private static string Dump(MathBlockValue value) =>
        value.IsValid ? $"{value.Type}|{Bits(value.AsVector().ToArray())}" : $"invalid|{value.InvalidReason}";

    private static string Bits(IEnumerable<float> values) =>
        string.Join(',', values.Select(value => BitConverter.SingleToInt32Bits(value).ToString("x8", CultureInfo.InvariantCulture)));

    // The full matrix for one source: every length, the plan's widths plus count and count + 1, every series.
    internal static List<string> DifferentialMatrix(string source, float[] parameters, int seed = 20_261_203)
    {
        var failures = new List<string>();
        foreach (var length in Lengths)
        {
            failures.AddRange(DifferentialFailures(source, CreateSeries(length, seed + length), WidthsFor(length), parameters));
            if (failures.Count >= 40)
                break;
        }
        return failures;
    }
}
