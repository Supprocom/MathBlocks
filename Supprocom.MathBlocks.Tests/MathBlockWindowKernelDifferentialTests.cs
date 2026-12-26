using static Supprocom.MathBlocks.Tests.MathBlockWindowKernelTestSupport;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Verifies every 0.7.2 window slice kernel (the sources in NewKernelSources) equals the direct lift, the form without
/// its kernel, bit for bit: on every row, at full scale, and through the contract's overloads. The cases specific to
/// one group's kernels are in that group's test class.
/// </summary>
public sealed class MathBlockWindowKernelDifferentialTests
{
    private const float Sentinel = 4_321.75f;

    private static readonly int[] FullScaleWidths = [2, 89];

    private static readonly Lazy<(string Name, float[] Series)[]> CachedFullScaleSeries =
        new(() => CreateSeries(FullScaleLength, 20_261_204).ToArray());

    /// <summary>Gets the sources of every new kernel.</summary>
    public static TheoryData<string> Sources => [.. NewKernelSourcesOrPlaceholder];

    /// <summary>
    /// Verifies each kernel form and its validity sibling equal the direct lift on every series, width, fill and length
    /// of the proof matrix.
    /// </summary>
    [Theory]
    [MemberData(nameof(Sources))]
    public void KernelRowsEqualTheDirectLiftBitForBit(string source)
    {
        if (IsPlaceholder(source))
            return;

        var failures = DifferentialMatrix(source, []);

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures.Take(40)));
    }

    /// <summary>
    /// Verifies each kernel source equals the direct lift bit for bit at 864,000 rows and widths 2 and 89 on two
    /// domain-matched series covering active values, ties/flat blocks, zero-maxima paths and valid probability windows.
    /// </summary>
    [Theory]
    [MemberData(nameof(Sources))]
    [Trait("Category", "WindowFullScale")]
    public void KernelRowsEqualTheDirectLiftAtFullScale(string source)
    {
        ArgumentNullException.ThrowIfNull(source);
        if (IsPlaceholder(source))
            return;

        string[] targetNames = source.StartsWith("information.", StringComparison.Ordinal)
            ? ["probabilities", "constant-blocks"]
            : source.StartsWith("path.", StringComparison.Ordinal)
                ? ["random", "zero-maxima"]
                : ["random", "constant-blocks"];

        var selected = CachedFullScaleSeries.Value
            .Where(item => Array.IndexOf(targetNames, item.Name) >= 0)
            .ToArray();
        var pairs = new (string Name, float[] Series, int Width)[selected.Length * FullScaleWidths.Length];
        var write = 0;
        for (var seriesIndex = 0; seriesIndex < selected.Length; seriesIndex++)
        {
            var item = selected[seriesIndex];
            for (var widthIndex = 0; widthIndex < FullScaleWidths.Length; widthIndex++)
                pairs[write++] = (item.Name, item.Series, FullScaleWidths[widthIndex]);
        }

        // Each full-scale pair runs EvaluateDirectTriple with up to 4 threads; bound outer concurrency so peak threads stay within ProcessorCount.
        var outerDegree = Math.Clamp(Environment.ProcessorCount / 4, 1, pairs.Length);
        List<string> failures;
        if (outerDegree == 1)
        {
            failures = DifferentialFailures(source, selected, FullScaleWidths, []);
        }
        else
        {
            var perPair = new List<string>[pairs.Length];
            _ = Parallel.For(0, pairs.Length, new ParallelOptions { MaxDegreeOfParallelism = outerDegree }, index =>
            {
                var pair = pairs[index];
                perPair[index] = DifferentialFailures(source, [(pair.Name, pair.Series)], [pair.Width], []);
            });
            failures = [];
            for (var index = 0; index < perPair.Length; index++)
                failures.AddRange(perPair[index]);
        }

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures.Take(40)));
    }

    /// <summary>
    /// Verifies the contract's params, list, list-with-options and span overloads give the kernel form the same outcome
    /// as the same contract over the form without its kernel, on every proof series, on widths 1, 3, 5, 8, 21 and the
    /// series length and one more, with a sentinel fill and a series value as fill, and on an invalid series (the only
    /// way a non-finite value arrives).
    /// </summary>
    [Theory]
    [MemberData(nameof(Sources))]
    public void ContractOverloadsEqualTheDirectLift(string source)
    {
        if (IsPlaceholder(source))
            return;

        var failures = new List<string>();
        var invalid = MathBlockValue.Invalid(MathBlockType.Vector(), "upstream");
        foreach (var width in new[] { 1, 3, 5, 21 })
        {
            var difference = ContractDifference(source, invalid, width, Sentinel, 12);
            if (difference is not null)
                failures.Add($"{source} invalid-input w={width}: {difference}");
        }

        foreach (var (name, series) in GetCachedSeries(300, 20_261_205))
        {
            var x = MathBlockValue.Vector(series);
            foreach (var width in new[] { 1, 3, 5, 8, 21, series.Length, series.Length + 1 })
            {
                foreach (var fill in new[] { Sentinel, series[^1] })
                {
                    var difference = ContractDifference(source, x, width, fill, series.Length);
                    if (difference is not null)
                        failures.Add($"{source} {name} w={width} fill={fill}: {difference}");
                }
            }
        }

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures.Take(40)));
    }
}
