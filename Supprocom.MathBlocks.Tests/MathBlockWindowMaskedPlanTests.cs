using System.Reflection;
using System.Runtime.CompilerServices;
using Supprocom.MathBlocks.Cuda;
using static Supprocom.MathBlocks.Tests.MathBlockWindowMaskedTestSupport;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies without a device the masked window forms' opcodes, source map, scratch and launch rules, and that those of the unmasked forms are unchanged.</summary>
public sealed class MathBlockWindowMaskedPlanTests
{
    // The window source (0 .. 52) that each masked index evaluates, frozen here: a reorder of WindowMaskedMathBlocks.Sources, or of the
    // window sources, changes the opcodes of the masked forms and fails this pin.
    private static readonly int[] FrozenSourceMap =
    [
        42, 41, 17, 50, 52, 19, 13, 31, 26, 43, 40, 27, 45, 11, 38, 32, 35, 39, 12, 46, 49, 33, 47, 48, 44, 0, 1, 16, 3, 8, 7, 5, 6, 9, 10,
        18, 14, 20, 23, 24, 29, 28, 25, 36, 37, 51
    ];

    private static readonly Type Catalog = typeof(MathBlockCudaDeviceModule).Assembly
        .GetType("Supprocom.MathBlocks.Cuda.WindowCudaBlockCatalog", throwOnError: true)!;

    /// <summary>Verifies the masked source order is the frozen one, and each masked form and sibling has opcode 118 + 2 * index + sibling in the window family.</summary>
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
            Assert.Equal(118 + (2 * index), form.Opcode);
            Assert.Equal(119 + (2 * index), sibling.Opcode);
            Assert.Equal(MaskedForm(sources[index]).Arity, form.Arity);
            Assert.Equal(MaskedValidity(sources[index]).Arity, sibling.Arity);
            Assert.Equal(128u, form.NativeBlockSize);
        }
    }

    /// <summary>Verifies the opcode to window source map is the frozen one in the library, in the device table and in the unmasked forms' opcodes.</summary>
    [Fact]
    public void MaskedSourceMapMatchesTheLibraryAndTheDeviceTable()
    {
        var library = (int[])Catalog.GetField("MaskedSources", BindingFlags.Static | BindingFlags.NonPublic)!.GetValue(null)!;
        Assert.Equal(FrozenSourceMap, library);
        for (var index = 0; index < Sources.Length; index++)
            Assert.Equal(MathBlockCudaDeviceModule.GetOperation($"window.{Sources[index]}@1").Opcode / 2, FrozenSourceMap[index]);

        var text = File.ReadAllText(Path.Combine(
            FindRepositoryRoot(), "MathBlocks.CudaSourceGenerator", "TranslationUnits", "WindowModule.cs"));
        var start = text.IndexOf("mathblocks_window_masked_source(int index)", StringComparison.Ordinal);
        Assert.True(start > 0, "The device source table was not found.");
        var end = text.IndexOf("[CudaDevice]", start, StringComparison.Ordinal);
        var device = ParseTable(text[start..end]);
        Assert.Equal(FrozenSourceMap.Length, device.Length);
        for (var index = 0; index < device.Length; index++)
        {
            Assert.Equal(index, device[index].Index);
            Assert.Equal(FrozenSourceMap[index], device[index].Source);
        }
    }

    /// <summary>
    /// Verifies the masked scratch: a term per row for the term sources, none for the sources that walk their window, the unmasked form's share of
    /// the sorted group for the order statistics, and for every other source the unmasked source's scratch plus the gathered series, the offsets and
    /// for the Boolean series the flags.
    /// </summary>
    [Fact]
    public void MaskedScratchHoldsTheSourceScratchAndTheGather()
    {
        var perWindow = Catalog.GetMethod("SourceScratch", BindingFlags.Static | BindingFlags.NonPublic)!;
        var scratch = Catalog.GetMethod("ScratchDoubles", BindingFlags.Static | BindingFlags.NonPublic)!;
        for (var index = 0; index < Sources.Length; index++)
        {
            var source = FrozenSourceMap[index];
            if (IsOrderStatistic(source))
            {
                foreach (var width in new long[] { 1, 3, 13, 89, 1_000 })
                    Assert.Equal((long)scratch.Invoke(null, [source, width])!, (long)scratch.Invoke(null, [59 + index, width])!);
                continue;
            }

            var flags = string.Equals(Sources[index], "path.longest-true-run", StringComparison.Ordinal);
            var series = flags ? 0 : SeriesCount(Sources[index]);
            foreach (var width in new long[] { 1, 3, 13, 89, 1_000 })
            {
                // Term sources: raw moment, power variation, the entropies, gini impurity and the geometric mean.
                if (source is 16 or 28 or 35 or 36 or 37 or 38 or 39 or 44)
                {
                    Assert.Equal(width, (long)scratch.Invoke(null, [59 + index, width])!);
                    continue;
                }

                // Central moment and maximum relative decline walk their window.
                if (source is 1 or 27)
                {
                    Assert.Equal(0L, (long)scratch.Invoke(null, [59 + index, width])!);
                    continue;
                }

                var expected = (long)perWindow.Invoke(null, [source, width])! + ((series + 1 + (flags ? 1 : 0)) * width);
                Assert.Equal(expected, (long)scratch.Invoke(null, [59 + index, width])!);
                Assert.True(expected >= 2 * width, $"{Sources[index]} w={width}");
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
            // The order-statistic sources share a block's group of rows (MathBlockWindowOrderStatisticCudaTests).
            if (source == 2 || IsOrderStatistic(source))
                continue;
            Assert.Equal(EarlierRowsPerThread(source, null), (long)rows.Invoke(null, [source, null])!);
            Assert.Equal(EarlierRowsPerThread(source, 13L), (long)rows.Invoke(null, [source, 13L])!);
            Assert.Equal(EarlierRowsPerThread(source, 40L), (long)rows.Invoke(null, [source, 40L])!);
            foreach (var width in new long[] { 1, 5, 34, 89 })
                Assert.Equal(EarlierScratch(source, width), (long)scratch.Invoke(null, [source, width])!);
        }

        for (var index = 0; index < Sources.Length; index++)
        {
            foreach (var width in new long?[] { null, 13L, 10_000L })
            {
                var expected = IsOrderStatistic(FrozenSourceMap[index]) ? (long)rows.Invoke(null, [FrozenSourceMap[index], width])! : 1L;
                Assert.Equal(expected, (long)rows.Invoke(null, [59 + index, width])!);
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
            var width = (long)maximum.Invoke(null, [59 + index, 128])!;
            Assert.InRange(width, 1L, int.MaxValue);
            Assert.True((long)scratch.Invoke(null, [59 + index, width])! <= limit, Sources[index]);
            if (width < int.MaxValue)
                Assert.True((long)scratch.Invoke(null, [59 + index, width + 1])! > limit, Sources[index]);
        }
    }

    // The window sources of the interquartile range, the median absolute deviation, the median and the quantile.
    private static bool IsOrderStatistic(int source) => source is 3 or 8 or 47 or 48;

    // The (case, return) pairs of the switch in text, ordered by case.
    private static (int Index, int Source)[] ParseTable(string text)
    {
        var pairs = new List<(int Index, int Source)>();
        var position = 0;
        while ((position = text.IndexOf("case ", position, StringComparison.Ordinal)) >= 0)
        {
            var colon = text.IndexOf(':', position);
            var returned = text.IndexOf("return ", colon, StringComparison.Ordinal);
            var semicolon = text.IndexOf(';', returned);
            pairs.Add((
                int.Parse(text[(position + 5)..colon], System.Globalization.CultureInfo.InvariantCulture),
                int.Parse(text[(returned + 7)..semicolon], System.Globalization.CultureInfo.InvariantCulture)));
            position = semicolon;
        }
        return [.. pairs.OrderBy(pair => pair.Index)];
    }

    // The scratch and rows per thread rules of the sources 0 to 58 as they were before the masked forms.
    private static long EarlierScratch(int source, long width) => source switch
    {
        16 or 28 or 35 or 36 or 37 or 38 or 39 or 44 or 47 or 48 => width,
        2 or 3 or 8 or 15 or 21 => width * 2,
        // The pair counts of Kendall tau-b and the recurrence rate: a block's scan over 64-bit count changes, whatever the width.
        4 => 12,
        30 => 4,
        22 => width * (width - 1),
        // The accurate forms' held suffix states: 2 ceil(sqrt(w)) of 11 words, or of 7 floats.
        53 or 54 => 22 * (long)Math.Ceiling(Math.Sqrt(width)),
        55 or 56 or 57 or 58 => 14 * (long)Math.Ceiling(Math.Sqrt(width)),
        _ => 0
    };

    private static long EarlierRowsPerThread(int source, long? width)
    {
        // The pair counts take one run of rows per block; Spearman one run per thread.
        if (source is 4 or 30)
            return width is not { } pairWidth ? 16 : pairWidth < 128 ? 4 : pairWidth / 32;
        if (source is 21)
            return width is not { } rankWidth ? 256 : rankWidth < 32 ? 32 : rankWidth;
        // The accurate sources take one segment of the width per thread.
        if (source >= 53)
            return width ?? 256;
        // The pseudomedian slides a sorted copy of the window over one run of rows per thread, as distance correlation does.
        if (source is not (2 or 15))
            return 1;
        if (width is not { } planned)
            return 256;
        return planned * 2 < 32 ? 32 : planned * 2;
    }

    private static string FindRepositoryRoot([CallerFilePath] string sourceFile = "")
    {
        foreach (var start in new[] { Path.GetDirectoryName(sourceFile)!, Directory.GetCurrentDirectory(), AppContext.BaseDirectory })
        {
            var directory = new DirectoryInfo(start);
            while (directory is not null)
            {
                if (Path.Exists(Path.Combine(directory.FullName, ".git")) &&
                    Directory.Exists(Path.Combine(directory.FullName, "MathBlocks.CudaSourceGenerator")))
                    return directory.FullName;
                directory = directory.Parent;
            }
        }
        throw new DirectoryNotFoundException("The repository root was not found.");
    }
}
