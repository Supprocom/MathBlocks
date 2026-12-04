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

    private static readonly int[] FullScaleWidths = [2, 21, 89];

    // The series the moments, norms, reductions and order statistics run at full scale.
    private static readonly string[] FullScaleSeries =
    [
        "random", "runs", "ties", "overflow-scale", "constant-blocks", "negatives-and-zeros"
    ];

    // The kernels that run every series at full scale: path, information and standardize.
    private static readonly string[] AllSeriesPrefixes = ["path.", "information.", "vector.standardize"];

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
    /// Verifies the kernel rows equal the direct lift at 864,000 rows and widths 2, 21 and 89, on the random, runs,
    /// ties, overflow-scale, constant-blocks and negatives-and-zeros series, and on every series for the path,
    /// information and standardize kernels.
    /// </summary>
    [Fact]
    [Trait("Category", "WindowFullScale")]
    public void KernelRowsEqualTheDirectLiftAtFullScale()
    {
        var failures = new List<string>();
        var all = CreateSeries(FullScaleLength, 20_261_204).ToArray();
        var some = all.Where(item => FullScaleSeries.Contains(item.Name, StringComparer.Ordinal)).ToArray();
        foreach (var source in NewKernelSources.ToArray())
        {
            var series = AllSeriesPrefixes.Any(prefix => source.StartsWith(prefix, StringComparison.Ordinal)) ? all : some;
            failures.AddRange(DifferentialFailures(source, series, FullScaleWidths, []));
            if (failures.Count >= 40)
                break;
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

        foreach (var (name, series) in CreateSeries(300, 20_261_205))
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
