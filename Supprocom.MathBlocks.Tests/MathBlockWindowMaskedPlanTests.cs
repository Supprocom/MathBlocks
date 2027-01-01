using System.Reflection;
using Supprocom.MathBlocks.Cuda;
using static Supprocom.MathBlocks.Tests.MathBlockWindowMaskedTestSupport;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies without a device the masked window forms' opcodes, scratch and launch rules, and that those of the unmasked forms are unchanged.</summary>
public sealed class MathBlockWindowMaskedPlanTests
{
    // The window source (0 .. 52) that each masked form evaluates, frozen here: a reorder of the
    // window sources changes the opcodes of the masked forms and fails this pin.
    private static readonly int[] FrozenSourceMap =
    [
        42, 41, 17, 50, 52, 19, 13, 31, 26, 43, 40, 27, 45, 11, 38, 32, 35, 39, 12, 46, 49, 33, 47, 48, 44, 0, 1, 16, 3, 8, 7, 5, 6, 9, 10,
        18, 14, 20, 23, 24, 29, 28, 25, 36, 37, 51
    ];

    private static readonly Type Catalog = typeof(MathBlockCudaDeviceModule).Assembly
        .GetType("Supprocom.MathBlocks.Cuda.WindowCudaBlockCatalog", throwOnError: true)!;

    /// <summary>Verifies the masked source order is the frozen one, and each masked form and sibling has opcode 118 + 2 * source + sibling in the window family.</summary>
    [Fact]
    public void MaskedOpcodesFollowTheFrozenSourceOrder()
    {
        var library = typeof(MathBlockCatalog).Assembly.GetType("Supprocom.MathBlocks.WindowMaskedMathBlocks", throwOnError: true)!;
        var sources = (string[])library.GetField("Sources", BindingFlags.Static | BindingFlags.NonPublic)!.GetValue(null)!;
        Assert.Equal(Sources, sources);
        Assert.Equal(FrozenSourceMap.Length, sources.Length);
        for (var index = 0; index < sources.Length; index++)
        {
            var form = MathBlockCudaDeviceModule.GetOperation($"window-masked.{sources[index]}@1");
            var sibling = MathBlockCudaDeviceModule.GetOperation($"window-masked-valid.{sources[index]}@1");
            Assert.Equal(MathBlockCudaOperationFamily.Window, form.Family);
            Assert.Equal(MathBlockCudaOperationFamily.Window, sibling.Family);
            Assert.Equal(118 + (2 * FrozenSourceMap[index]), form.Opcode);
            Assert.Equal(119 + (2 * FrozenSourceMap[index]), sibling.Opcode);
            Assert.Equal(MaskedForm(sources[index]).Arity, form.Arity);
            Assert.Equal(MaskedValidity(sources[index]).Arity, sibling.Arity);
            Assert.Equal(128u, form.NativeBlockSize);
        }
    }

    /// <summary>
    /// Verifies the masked scratch: the unmasked form's share of the sorted group for the order statistics, and for every other source a
    /// thread's share of a block of 128 threads' tile: 127 + width terms for the term sources, and for the others the packed values of each
    /// series with their counts.
    /// </summary>
    [Fact]
    public void MaskedScratchHoldsOneTile()
    {
        var scratch = Catalog.GetMethod("ScratchDoubles", BindingFlags.Static | BindingFlags.NonPublic)!;
        for (var index = 0; index < Sources.Length; index++)
        {
            var source = FrozenSourceMap[index];
            foreach (var width in new long[] { 1, 3, 13, 89, 1_000 })
            {
                var actual = (long)scratch.Invoke(null, [59 + source, width])!;
                var span = 127 + width;
                var series = source is 5 or 6 or 7 or 9 or 10 or 18 or 23 or 24 ? 2 : 1;
                if (IsOrderStatistic(source))
                    Assert.Equal((long)scratch.Invoke(null, [source, width])!, actual);
                else if (IsTermSource(source))
                    Assert.Equal((span + 127) / 128, actual);
                else
                    Assert.Equal(((series * span) + span + 129 + 127) / 128, actual);
            }
        }
    }

    /// <summary>
    /// Verifies one row per thread for every masked form other than the order statistics, which run as their unmasked forms do, and the rows per
    /// thread and scratch of the sources 0 to 58 other than the order statistics.
    /// </summary>
    [Fact]
    public void LaunchRulesOfTheUnmaskedFormsAreUnchanged()
    {
        var rows = Catalog.GetMethod("RowsPerThread", BindingFlags.Static | BindingFlags.NonPublic)!;
        var scratch = Catalog.GetMethod("ScratchDoubles", BindingFlags.Static | BindingFlags.NonPublic)!;
        for (var source = 0; source < 59; source++)
        {
            // The order-statistic sources share a block's group of rows, and distance and Spearman correlation and the Theil-Sen
            // slope give a thread a run of rows (MathBlockWindowOrderStatisticCudaTests, MathBlockWindowCudaPlanTests).
            if (source == 2 || source == 21 || source == 22 || IsOrderStatistic(source))
                continue;
            Assert.Equal(EarlierRowsPerThread(source, null), (long)rows.Invoke(null, [source, null, 128])!);
            Assert.Equal(EarlierRowsPerThread(source, 13L), (long)rows.Invoke(null, [source, 13L, 128])!);
            Assert.Equal(EarlierRowsPerThread(source, 40L), (long)rows.Invoke(null, [source, 40L, 128])!);
            foreach (var width in new long[] { 1, 5, 34, 89 })
                Assert.Equal(EarlierScratch(source, width), (long)scratch.Invoke(null, [source, width])!);
        }

        for (var index = 0; index < Sources.Length; index++)
        {
            foreach (var width in new long?[] { null, 13L, 10_000L })
            {
                var expected = IsOrderStatistic(FrozenSourceMap[index]) ? (long)rows.Invoke(null, [FrozenSourceMap[index], width, 128])! : 1L;
                Assert.Equal(expected, (long)rows.Invoke(null, [59 + FrozenSourceMap[index], width, 128])!);
            }
        }
    }

    /// <summary>Verifies the largest masked width follows the scratch rule: the plan (ResolveWindowLaunch) takes the same limit and throws the window scratch error above it, so the device never overruns its slice.</summary>
    [Fact]
    public void AMaskedWidthBeyondTheScratchLimitHasALimit()
    {
        var maximum = Catalog.GetMethod("MaximumWidth", BindingFlags.Static | BindingFlags.NonPublic, [typeof(int), typeof(int)])!;
        var scratch = Catalog.GetMethod("ScratchDoubles", BindingFlags.Static | BindingFlags.NonPublic)!;
        var limit = int.MaxValue / (4L * 128L);
        for (var index = 0; index < Sources.Length; index++)
        {
            var width = (long)maximum.Invoke(null, [59 + FrozenSourceMap[index], 128])!;
            Assert.InRange(width, 1L, int.MaxValue);
            Assert.True((long)scratch.Invoke(null, [59 + FrozenSourceMap[index], width])! <= limit, Sources[index]);
            if (width < int.MaxValue)
                Assert.True((long)scratch.Invoke(null, [59 + FrozenSourceMap[index], width + 1])! > limit, Sources[index]);
        }
    }

    /// <summary>
    /// Verifies the blocks of a tiled launch: one for each tile of 128 rows, or of one row per thread in a larger block, and no more than
    /// 16 for each multiprocessor where a count is given.
    /// </summary>
    [Theory]
    [InlineData(1, 128, 0, 1)]
    [InlineData(128, 128, 0, 1)]
    [InlineData(129, 128, 0, 2)]
    [InlineData(1_000_000, 128, 0, 7_813)]
    [InlineData(1, 128, 38, 1)]
    [InlineData(128, 128, 38, 1)]
    [InlineData(129, 128, 38, 2)]
    [InlineData(1_000_000, 128, 38, 608)]
    [InlineData(1, 1_024, 0, 1)]
    [InlineData(128, 1_024, 0, 1)]
    [InlineData(129, 1_024, 0, 1)]
    [InlineData(1_000_000, 1_024, 0, 977)]
    [InlineData(1, 1_024, 38, 1)]
    [InlineData(128, 1_024, 38, 1)]
    [InlineData(129, 1_024, 38, 1)]
    [InlineData(1_000_000, 1_024, 38, 608)]
    public void ATiledLaunchRunsNoMoreBlocksThanItHasTiles(long rows, int blockSize, int multiprocessorCount, long blocks)
    {
        var tiled = Catalog.GetMethod("TiledDeviceBlocks", BindingFlags.Static | BindingFlags.NonPublic)!;

        Assert.Equal(blocks, (long)tiled.Invoke(null, [rows, blockSize, multiprocessorCount])!);
    }

    // The window sources of the interquartile range, the median absolute deviation, the median, the quantile, the pseudomedian and the rank.
    private static bool IsOrderStatistic(int source) => source is 3 or 8 or 15 or 47 or 48 or 51;

    // The sources whose rows add stored per-value terms.
    private static bool IsTermSource(int source) => source is 16 or 28 or 35 or 36 or 37 or 38 or 39 or 44;

    // The scratch and rows per thread rules of the sources 0 to 58.
    private static long EarlierScratch(int source, long width) => source switch
    {
        // A thread's share of the terms of a block of 128 threads' tile.
        16 or 28 or 35 or 36 or 37 or 38 or 39 or 44 => (127 + width + 127) / 128,
        47 or 48 => width,
        2 or 3 or 8 or 21 => width * 2,
        // The pair counts of Kendall tau-b and the recurrence rate: a block's scan over 64-bit count changes, whatever the width.
        4 => 12,
        30 => 4,
        // The accurate forms' held suffix states: 2 ceil(sqrt(w)) of 11 words, or of 7 floats.
        53 or 54 => 22 * (long)Math.Ceiling(Math.Sqrt(width)),
        55 or 56 or 57 or 58 => 14 * (long)Math.Ceiling(Math.Sqrt(width)),
        _ => 0
    };

    private static long EarlierRowsPerThread(int source, long? width)
    {
        // The pair counts take one run of rows per block.
        if (source is 4 or 30)
            return width is not { } pairWidth ? 16 : pairWidth < 128 ? 4 : pairWidth / 32;
        // The accurate sources take at most one segment of the width per thread.
        if (source >= 53)
            return width ?? 256;
        return 1;
    }
}
