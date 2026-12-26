using System.Collections.Concurrent;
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
        // window kernels: standardize (WK-STD)
        "vector.standardize",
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
        "information.shannon-entropy", "information.gini-impurity", "information.binary-shannon-entropy"
    ];

    // All kernel sources, old and new, for tests that cover every kernel.
    internal static IEnumerable<string> AllKernelSources => KernelSources.Concat(NewKernelSources);

    // A Theory cannot take empty data, so while no kernel has landed the data holds one placeholder the test skips.
    internal const string NoKernelPlaceholder = "(none)";

    internal static IEnumerable<string> NewKernelSourcesOrPlaceholder =>
        NewKernelSources.Count == 0 ? [NoKernelPlaceholder] : NewKernelSources;

    internal static bool IsPlaceholder(string source) => string.Equals(source, NoKernelPlaceholder, StringComparison.Ordinal);

    private static readonly ConcurrentDictionary<(int Count, int Seed), (string Name, float[] Series)[]> CachedSeries = new();

    internal static (string Name, float[] Series)[] GetCachedSeries(int count, int seed) =>
        CachedSeries.GetOrAdd((count, seed), static key => CreateSeries(key.Count, key.Seed).ToArray());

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
        var widthList = widths.ToArray();
        var pairs = new List<(string Name, float[] Values, int Width)>();
        foreach (var (name, values) in series)
        {
            foreach (var width in widthList)
                pairs.Add((name, values, width));
        }

        // EvaluateCapturingParallel already splits long series (>= 16,384) across cores; avoid nested oversubscription
        // and run the three kernel evaluations (first fill, second fill, validity) concurrently inside each pair.
        if (pairs.Count <= 1 || pairs.Exists(pair => pair.Values.Length >= 16_384))
        {
            var sequential = new List<string>();
            foreach (var (name, values, width) in pairs)
            {
                sequential.AddRange(CompareKernelParallel(source, name, values, width, parameters));
                if (sequential.Count >= limit)
                    return sequential.GetRange(0, limit);
            }
            return sequential;
        }

        var bag = new System.Collections.Concurrent.ConcurrentBag<string>();
        var count = 0;
        _ = Parallel.ForEach(
            pairs,
            new ParallelOptions { MaxDegreeOfParallelism = Math.Clamp(Environment.ProcessorCount, 1, 4) },
            (pair, state) =>
            {
                if (Volatile.Read(ref count) >= limit)
                {
                    state.Stop();
                    return;
                }

                var local = MathBlockWindowFastPathTests.Compare(source, pair.Name, pair.Values, pair.Width, parameters);
                for (var idx = 0; idx < local.Count; idx++)
                {
                    bag.Add(local[idx]);
                    if (Interlocked.Increment(ref count) >= limit)
                    {
                        state.Stop();
                        break;
                    }
                }
            });
        var failures = bag.ToList();
        failures.Sort(StringComparer.Ordinal);
        return failures.Count > limit ? failures.GetRange(0, limit) : failures;
    }

    // Same bit-for-bit check as MathBlockWindowFastPathTests.Compare, except the three independent kernel evaluations
    // (sentinel fill, series-value fill, validity sibling) run concurrently across cores after the parallel direct lift.
    private static List<string> CompareKernelParallel(string source, string name, float[] series, int width, float[] parameters)
    {
        const float sentinel = 4_321.75f;
        var failures = new List<string>();
        var x = MathBlockValue.Vector(series);
        MathBlockValue[] sourceInputs = [x, .. parameters.Select(parameter => MathBlockValue.Scalar(parameter))];
        var secondFill = series[^1];
        var firstInputs = MathBlockWindowTestSupport.FormInputs(sourceInputs, width, MathBlockValue.Scalar(sentinel));
        var secondInputs = MathBlockWindowTestSupport.FormInputs(sourceInputs, width, MathBlockValue.Scalar(secondFill));
        var validityInputs = MathBlockWindowTestSupport.ValidityInputs(sourceInputs, width);
        var (expectedFirst, expectedSecond, expectedValidity) = EvaluateDirectTriple(
            source,
            firstInputs,
            secondInputs,
            validityInputs,
            secondFill);

        var formOp = MathBlockWindowTestSupport.Form(source);
        var validityOp = MathBlockWindowTestSupport.Validity(source);
        MathBlockValue actualFirst = default;
        MathBlockValue actualSecond = default;
        MathBlockValue actualValidity = default;
        Parallel.Invoke(
            new ParallelOptions { MaxDegreeOfParallelism = Math.Clamp(Environment.ProcessorCount, 1, 3) },
            () => actualFirst = formOp.Evaluate(firstInputs),
            () => actualSecond = formOp.Evaluate(secondInputs),
            () => actualValidity = validityOp.Evaluate(validityInputs));

        var firstDiff = Difference(expectedFirst, actualFirst);
        if (firstDiff is not null)
            failures.Add($"{source} {name} w={width} p=[{string.Join(',', parameters)}] fill={sentinel}: form {firstDiff}");
        var secondDiff = Difference(expectedSecond, actualSecond);
        if (secondDiff is not null)
            failures.Add($"{source} {name} w={width} p=[{string.Join(',', parameters)}] fill={secondFill}: form {secondDiff}");
        var validity = Difference(expectedValidity, actualValidity);
        if (validity is not null)
            failures.Add($"{source} {name} w={width}: sibling {validity}");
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
        var list = (IReadOnlyList<MathBlockValue>)inputs.ToList();

        Exception? directException = null;
        MathBlockValue directValue = default;
        try
        {
            directValue = direct.Evaluate(inputs);
        }
        catch (ArgumentException exception)
        {
            directException = exception;
        }

        string? CheckValueOverload(string name, Func<MathBlockValue> evaluate)
        {
            try
            {
                var actual = evaluate();
                if (directException is not null)
                    return $"{name} overload returned {actual.Type}, expected {directException.GetType().Name}: {directException.Message}";
                var diff = Difference(directValue, actual);
                return diff is null ? null : $"{name} overload {diff}";
            }
            catch (ArgumentException exception)
            {
                if (directException is null ||
                    exception.GetType() != directException.GetType() ||
                    !string.Equals(exception.Message, directException.Message, StringComparison.Ordinal))
                {
                    return $"{name} overload {exception.GetType().Name}: {exception.Message}, expected {(directException is null ? directValue.Type.ToString() : $"{directException.GetType().Name}: {directException.Message}")}";
                }
                return null;
            }
        }

        if (CheckValueOverload("params", () => kernel.EvaluateCoreCLR(inputs)) is { } paramsDiff)
            return paramsDiff;
        if (CheckValueOverload("list", () => kernel.EvaluateCoreCLR(list)) is { } listDiff)
            return listDiff;
        if (CheckValueOverload("options", () => kernel.EvaluateCoreCLR(list, MathBlockDomainOptions.Default)) is { } optionsDiff)
            return optionsDiff;

        try
        {
            var output = new float[rows];
            var evaluation = kernel.EvaluateCoreCLR(inputs.AsSpan(), output, MathBlockDomainOptions.Default);
            if (directException is not null)
                return $"span overload {evaluation}, expected {directException.GetType().Name}: {directException.Message}";
            if (!directValue.IsValid)
            {
                var expectedInvalid = new MathBlockEvaluation(false, directValue.Type.Rows, 0);
                return evaluation == expectedInvalid ? null : $"span overload {evaluation}, expected {expectedInvalid}";
            }

            var expectedVector = directValue.AsVector();
            if (rows < expectedVector.Count)
                return $"span overload {evaluation}, expected ArgumentException for output span {rows} < {expectedVector.Count}";
            var expectedValid = new MathBlockEvaluation(true, expectedVector.Count, 0);
            if (evaluation != expectedValid)
                return $"span overload {evaluation}, expected {expectedValid}";
            for (var row = 0; row < expectedVector.Count; row++)
            {
                if (BitConverter.SingleToInt32Bits(output[row]) != BitConverter.SingleToInt32Bits(expectedVector[row]))
                    return $"span overload row {row}: {output[row]:R}, expected {expectedVector[row]:R}";
            }
            return null;
        }
        catch (ArgumentException exception)
        {
            if (directException is not null)
            {
                return exception.GetType() == directException.GetType() &&
                       string.Equals(exception.Message, directException.Message, StringComparison.Ordinal)
                    ? null
                    : $"span overload {exception.GetType().Name}: {exception.Message}, expected {directException.GetType().Name}: {directException.Message}";
            }

            if (directValue.IsValid && rows < directValue.AsVector().Count)
            {
                var expectedMessage = string.Create(CultureInfo.InvariantCulture, $"The output span needs {directValue.AsVector().Count} elements; it has {rows}.");
#pragma warning disable CA2208 // Constructing the expected ArgumentException message thrown by the span overload's 'output' parameter
                var expectedExceptionMessage = new ArgumentException(expectedMessage, "output").Message;
#pragma warning restore CA2208
                return exception.GetType() == typeof(ArgumentException) &&
                       string.Equals(exception.Message, expectedExceptionMessage, StringComparison.Ordinal)
                    ? null
                    : $"span overload {exception.GetType().Name}: {exception.Message}";
            }

            return $"span overload threw {exception.GetType().Name}: {exception.Message}";
        }
    }

    // The full matrix for one source: every length, the plan's widths plus count and count + 1, every series.
    internal static List<string> DifferentialMatrix(string source, float[] parameters, int seed = 20_261_203)
    {
        var failures = new List<string>();
        foreach (var length in Lengths)
        {
            failures.AddRange(DifferentialFailures(source, GetCachedSeries(length, seed + length), WidthsFor(length), parameters));
            if (failures.Count >= 40)
                break;
        }
        return failures;
    }
}
