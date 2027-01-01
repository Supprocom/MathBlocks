using System.Reflection;
using Supprocom.MathBlocks.Cuda;
using static Supprocom.MathBlocks.Tests.MathBlockWindowTestSupport;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies the CUDA contracts and plans of the window forms without a CUDA device.</summary>
public sealed class MathBlockWindowCudaPlanTests
{
    private const float Fill = -1f;

    /// <summary>
    /// Verifies each window form and sibling has a family 11 contract with opcode 2 * source + sibling, the six
    /// window-accurate forms following the 53 window sources.
    /// </summary>
    [Fact]
    public void WindowCUDAContractsUseFamilyElevenWithOpcodeTwiceTheSourcePlusSibling()
    {
        Assert.Equal(11, (int)MathBlockCudaOperationFamily.Window);
        for (var index = 0; index < SourceIdentifiers.Length; index++)
        {
            var form = MathBlockCudaDeviceModule.GetOperation($"window.{SourceIdentifiers[index]}@{WindowFormVersion(SourceIdentifiers[index])}");
            var sibling = MathBlockCudaDeviceModule.GetOperation($"window-valid.{SourceIdentifiers[index]}@{WindowFormVersion(SourceIdentifiers[index])}");
            Assert.Equal(MathBlockCudaOperationFamily.Window, form.Family);
            Assert.Equal(MathBlockCudaOperationFamily.Window, sibling.Family);
            Assert.Equal(2 * index, form.Opcode);
            Assert.Equal(2 * index + 1, sibling.Opcode);
            Assert.Equal(128u, form.NativeBlockSize);
            Assert.Equal(Form(SourceIdentifiers[index]).Arity, form.Arity);
            Assert.Equal(Validity(SourceIdentifiers[index]).Arity, sibling.Arity);
        }

        for (var index = 0; index < MathBlockWindowM2TestSupport.AccurateNames.Length; index++)
        {
            var name = MathBlockWindowM2TestSupport.AccurateNames[index];
            var form = MathBlockCudaDeviceModule.GetOperation($"window-accurate.{name}@1");
            var sibling = MathBlockCudaDeviceModule.GetOperation($"window-accurate-valid.{name}@1");
            Assert.Equal(MathBlockCudaOperationFamily.Window, form.Family);
            Assert.Equal(MathBlockCudaOperationFamily.Window, sibling.Family);
            Assert.Equal(2 * (SourceIdentifiers.Length + index), form.Opcode);
            Assert.Equal(2 * (SourceIdentifiers.Length + index) + 1, sibling.Opcode);
            Assert.Equal(MathBlockWindowM2TestSupport.AccurateForm(name).Arity, form.Arity);
            Assert.Equal(MathBlockWindowM2TestSupport.AccurateValidity(name).Arity, sibling.Arity);
        }

        Assert.Equal(
            210,
            MathBlockCudaDeviceModule.Operations.Count(contract => contract.Family == MathBlockCudaOperationFamily.Window));
        Assert.Equal(675, MathBlocksCUDAWorker.SupportedBlockIdentities.Count);
        Assert.Equal(
            210,
            MathBlockCatalog.Standard.Operations.Count(operation =>
                operation.Identifier.StartsWith("window", StringComparison.Ordinal)));
    }

    /// <summary>
    /// Verifies the plan gives each thread the scratch of the planned width and fits all slices of the grid in the
    /// 256 MiB budget: Theil-Sen w(w - 1)/2 up to width 9 and 5w above it, distance correlation 4 ceil(w / 32) + 26, geometric mean w, Kendall
    /// tau-b a constant 12, every other source none (except the order statistics and Spearman, which share a block's
    /// group). Distance correlation, the order statistics and Kendall threads take more than one row, so their grid is smaller.
    /// <para>
    /// The order statistics (IQR, MAD, median, pseudomedian, quantile), for n rows at width w and blocks of 128 threads. A block sorts a
    /// group of max(8 x 128, 4w) rows up to width 32 or max(16 x 128, 4w) above it, and the w - 1 before them, at most n:
    /// the capacity c. Its scratch is the larger of two arrays of 64-bit sort keys, 16c bytes, and the ranks and sorted
    /// values, 8c bytes, with one state per thread: ceil(c/64) words of 8 bytes, then ceil(c/16384) coarse counts,
    /// ceil(c/512) block counts and 4 cursors of 4 bytes, rounded up to 8 bytes. A thread's share is that divided by 4 x 128,
    /// rounded up to an even number of floats. Without a device's multiprocessor count, a thread takes GroupRows(w, 128) / 128
    /// rows and a block 128 threads.
    /// </para>
    /// <para>
    /// n 1,000, w 17: c = 1,000; state 16 words and 1 + 2 + 4 counts, 156, so 160 bytes; max(16,000, 8,000 + 128 x 160 =
    /// 28,480); 56 floats; 125 threads, 1 block: 56 x 4 x 128 = 28,672 bytes.
    /// n 302,893, w 96: c = 2,048 + 95 = 2,143; state 34 words and 1 + 5 + 4 counts, 312 bytes; max(34,288, 17,144 +
    /// 39,936 = 57,080); 112 floats; 18,931 threads, 148 blocks: 57,344 x 148 = 8,486,912 bytes.
    /// n 1,000,000, w 256: c = 2,303; state 36 words and 10 counts, 328 bytes; max(36,848, 60,408); 118 floats;
    /// 62,500 threads, 489 blocks: 60,416 x 489 = 29,543,424 bytes.
    /// n 1,000,000, w 1,024: c = 5,119; state 80 words and 1 + 11 + 4 counts, 704 bytes; max(81,904,
    /// 131,064); 256 floats; 245 blocks: 131,072 x 245 = 32,112,640 bytes.
    /// </para>
    /// <para>
    /// Distance correlation: the 32 threads of a warp share a run of n / 512 rows, at least max(32, w/2) and at most
    /// 4 max(32, w), rounded up to a multiple of 32. n 302,893, w 96: 384 rows, 12 a thread, 25,242 threads, 198 blocks of
    /// 128 x 152 bytes = 3,852,288 bytes. n 65,536, w 256: 128 rows, 4 a thread, 16,384 threads, 128 blocks of
    /// 128 x 232 bytes = 3,801,088 bytes. For the order statistics, n 65,536,
    /// w 256: 16 rows, 32 blocks of 60,416 bytes = 1,933,312 bytes.
    /// </para>
    /// <para>
    /// Spearman: a block of 128 threads takes 128 window ends, a group of 144 values at w 17. 1,152 words for the sort and the
    /// ranks, 50 for the stored sets and 4,320 for the tables of all 144 members are 44 4-byte values a thread, 22,528 bytes a
    /// block; 1,000 rows take 8 blocks.
    /// </para>
    /// </summary>
    [Theory]
    [InlineData("statistics.theil-sen-slope", 302_893, 96, 268_369_920)]
    [InlineData("statistics.pseudomedian", 302_893, 96, 8_486_912)]
    [InlineData("statistics.distance-correlation", 302_893, 96, 3_852_288)]
    [InlineData("statistics.distance-correlation", 65_536, 256, 3_801_088)]
    [InlineData("statistics.interquartile-range", 1_000, 17, 28_672)]
    [InlineData("statistics.median-absolute-deviation", 1_000, 17, 28_672)]
    [InlineData("statistics.spearman-correlation", 1_000, 17, 180_224)]
    [InlineData("vector.quantile", 1_000, 17, 28_672)]
    [InlineData("vector.median", 302_893, 96, 8_486_912)]
    [InlineData("vector.median", 65_536, 256, 1_933_312)]
    [InlineData("vector.median", 1_000_000, 256, 29_543_424)]
    [InlineData("vector.median", 1_000_000, 1_024, 32_112_640)]
    [InlineData("vector.geometric-mean", 1_000, 17, 69_632)]
    [InlineData("statistics.theil-sen-slope", 6, 3, 1_536)]
    [InlineData("statistics.theil-sen-slope", 6, 1, 0)]
    [InlineData("statistics.pseudomedian", 6, 1, 5_120)]
    [InlineData("vector.sum", 302_893, 96, 0)]
    [InlineData("statistics.kendall-tau-b", 302_893, 96, 3_637_248)]
    [InlineData("path.recurrence-rate", 302_893, 96, 1_212_416)]
    public void WindowCUDAPlanSizesEachThreadsScratchFromThePlannedWidth(
        string source,
        int count,
        int width,
        int expectedScratchBytes)
    {
        var series = CreateSourceInputs(source, count, width, 11);
        var formPlan = MathBlockCudaDeviceModule.GetOperation($"window.{source}@{WindowFormVersion(source)}")
            .PlanCUDA(FormInputs(series, width, FillFor(source, series)));
        var siblingPlan = MathBlockCudaDeviceModule.GetOperation($"window-valid.{source}@{WindowFormVersion(source)}")
            .PlanCUDA(ValidityInputs(series, width));

        Assert.Equal(expectedScratchBytes, formPlan.ScratchBytes);
        Assert.Equal(expectedScratchBytes, siblingPlan.ScratchBytes);
        Assert.Equal(count, formPlan.OutputCapacity);
        Assert.Equal(count, formPlan.OutputRows);
        Assert.Equal(MathBlockValueKind.Vector, formPlan.OutputType.Kind);
        Assert.Equal(MathBlockValueKind.BooleanVector, siblingPlan.OutputType.Kind);
        Assert.Equal(count, siblingPlan.OutputRows);
    }

    /// <summary>
    /// Verifies the plan and the kernel give the pair counts the same scratch per thread: two buffers of 64-bit numbers, three
    /// counts for Kendall tau-b (48 bytes) and one for the recurrence rate (16 bytes).
    /// </summary>
    [Theory]
    [InlineData("statistics.kendall-tau-b", 4, 48)]
    [InlineData("path.recurrence-rate", 30, 16)]
    public void ThePairCountPlanAndKernelGiveEachThreadTheSameScratch(string source, int number, int bytesPerThread)
    {
        // 128 rows at width 17 are one block of 128 threads.
        var series = CreateSourceInputs(source, 128, 17, 11);
        var plan = MathBlockCudaDeviceModule.GetOperation($"window.{source}@1")
            .PlanCUDA(FormInputs(series, 17, FillFor(source, series)));
        var kernel = File.ReadAllText(Path.Combine(
            Path.GetDirectoryName(ThisFile())!, "..", "MathBlocks.CudaSourceGenerator", "TranslationUnits", "WindowModule.cs"))
            .ReplaceLineEndings("\n");
        var rule = kernel.IndexOf("static long mathblocks_window_scratch_count(", StringComparison.Ordinal);
        var label = $"case {number}:\n                return ";
        var start = kernel.IndexOf(label, rule, StringComparison.Ordinal) + label.Length;
        var values = int.Parse(kernel[start..kernel.IndexOf(';', start)], System.Globalization.CultureInfo.InvariantCulture);

        Assert.Equal(128 * bytesPerThread, plan.ScratchBytes);
        Assert.Equal(bytesPerThread, values * sizeof(float));
    }

    /// <summary>
    /// Verifies the plan and the kernel give the order statistics the same scratch per thread: both call
    /// MathBlockOrderStatistic.ScratchValues, the kernel with the series length, the width and its block size, and the plan's
    /// bytes are its value for every thread of the planned blocks of 128. At 8,192 rows and width 89 a thread has 16 rows,
    /// which is four blocks; the other cases are one block.
    /// </summary>
    [Theory]
    [InlineData(1, 1, 1)]
    [InlineData(1_000, 17, 1)]
    [InlineData(8_192, 89, 4)]
    [InlineData(5_000, 5_000, 1)]
    public void TheOrderStatisticPlanAndKernelUseOneScratchFormula(int count, int width, int blocks)
    {
        var core = typeof(MathBlockCudaDeviceModule).Assembly.GetType("Supprocom.MathBlocks.MathBlockOrderStatistic", throwOnError: true)!;
        var values = (long)core.GetMethod("ScratchValues", BindingFlags.Static | BindingFlags.NonPublic)!
            .Invoke(null, [(long)count, (long)width, 128])!;
        var series = CreateSourceInputs("vector.median", count, width, 11);
        var plan = MathBlockCudaDeviceModule.GetOperation("window.vector.median@1")
            .PlanCUDA(FormInputs(series, width, FillFor("vector.median", series)));
        var kernel = File.ReadAllText(Path.Combine(
            Path.GetDirectoryName(ThisFile())!, "..", "MathBlocks.CudaSourceGenerator", "TranslationUnits", "WindowModule.cs"));

        Assert.Equal(blocks * 128 * values * sizeof(float), plan.ScratchBytes);
        Assert.Contains("MathBlockOrderStatistic.ScratchValues(count, width, (int)Cuda.BlockDim.X)", kernel, StringComparison.Ordinal);
    }

    /// <summary>
    /// Verifies the plan and the kernel give Spearman the same scratch per thread (MathBlockRankCounts.ScratchValues), and
    /// that each block's pool covers its fixed arrays and at least one member table even at the 66-set peak (group size 2,111).
    /// </summary>
    [Theory]
    [InlineData(1, 1, 1)]
    [InlineData(1_000, 17, 8)]
    [InlineData(5_000, 1_984, 40)]
    [InlineData(5_000, 2_500, 40)]
    public void TheSpearmanPlanAndKernelUseOneScratchFormula(int count, int width, int blocks)
    {
        var core = typeof(MathBlockCudaDeviceModule).Assembly.GetType("Supprocom.MathBlocks.MathBlockRankCounts", throwOnError: true)!;
        var values = (long)core.GetMethod("ScratchValues", BindingFlags.Static | BindingFlags.NonPublic)!
            .Invoke(null, [(long)count, (long)width, 128])!;
        var size = Math.Min(count, 128 + width - 1);
        var fixedWords = (long)core.GetMethod("FixedWords", BindingFlags.Static | BindingFlags.NonPublic)!.Invoke(null, [size])!;
        var memberWords = (long)core.GetMethod("MemberWords", BindingFlags.Static | BindingFlags.NonPublic)!.Invoke(null, [size])!;
        var series = CreateSourceInputs("statistics.spearman-correlation", count, width, 11);
        var plan = MathBlockCudaDeviceModule.GetOperation("window.statistics.spearman-correlation@1")
            .PlanCUDA(FormInputs(series, width, FillFor("statistics.spearman-correlation", series)));
        var kernel = File.ReadAllText(Path.Combine(
            Path.GetDirectoryName(ThisFile())!, "..", "MathBlocks.CudaSourceGenerator", "TranslationUnits", "WindowModule.cs"));

        Assert.True(128L * values >= fixedWords + memberWords);
        Assert.Equal(blocks * 128 * values * sizeof(float), plan.ScratchBytes);
        Assert.Contains("MathBlockRankCounts.ScratchValues(count, width, (int)Cuda.BlockDim.X)", kernel, StringComparison.Ordinal);
    }

    private static string ThisFile([System.Runtime.CompilerServices.CallerFilePath] string path = "") => path;

    /// <summary>
    /// Verifies the window-accurate plans give each thread the held suffix states of one segment, 2 ceil(sqrt(n))
    /// states of 11 words for the sum and mean and of 7 floats for the variances and deviations (n the series length, so any
    /// width fits), with one or more threads per segment of w rows, blocks of 128 threads and the 256 MiB scratch budget.
    /// </summary>
    [Theory]
    [InlineData("sum", 302_893, 96, 30 * 128 * 12_122 * 4)]
    [InlineData("mean", 302_893, 2, 43 * 128 * 12_122 * 4)]
    [InlineData("population-variance", 302_893, 96, 30 * 128 * 7_714 * 4)]
    [InlineData("sample-standard-deviation", 302_893, 17, 67 * 128 * 7_714 * 4)]
    [InlineData("sample-variance", 6, 3, 128 * 42 * 4)]
    public void WindowAccurateCUDAPlanGivesEachThreadItsSuffixStates(
        string name,
        int count,
        int width,
        int expectedScratchBytes)
    {
        var x = MathBlockValue.Vector(Enumerable.Range(0, count).Select(row => (row % 7) * 0.5f).ToArray());
        var form = MathBlockWindowM2TestSupport.AccurateForm(name);
        var unit = form.ResolveOutputType([x.Type, MathBlockType.Scalar(), MathBlockType.Scalar()]).Unit;
        MathBlockValue[] formInputs = [x, MathBlockValue.Scalar(width), MathBlockValue.Scalar(Fill, unit)];
        MathBlockValue[] siblingInputs = [x, MathBlockValue.Scalar(width)];
        var formPlan = MathBlockCudaDeviceModule.GetOperation($"window-accurate.{name}@1").PlanCUDA(formInputs);
        var siblingPlan = MathBlockCudaDeviceModule.GetOperation($"window-accurate-valid.{name}@1").PlanCUDA(siblingInputs);

        Assert.Equal(expectedScratchBytes, formPlan.ScratchBytes);
        Assert.Equal(expectedScratchBytes, siblingPlan.ScratchBytes);
        Assert.Equal(count, formPlan.OutputCapacity);
        Assert.Equal(MathBlockValueKind.Vector, formPlan.OutputType.Kind);
        Assert.Equal(MathBlockValueKind.BooleanVector, siblingPlan.OutputType.Kind);
    }

    /// <summary>
    /// Verifies an exact width outside 1 .. n plans an always-invalid output (no payload, no scratch, the planned
    /// type), as CoreCLR returns an invalid value of that type.
    /// </summary>
    [Theory]
    [InlineData(0)]
    [InlineData(-3)]
    [InlineData(301)]
    public void WindowCUDAPlanMakesAnExactWidthOutsideTheSeriesAlwaysInvalid(int width)
    {
        var series = CreateSourceInputs("statistics.pearson-correlation", 300, 2, 12);
        var contract = MathBlockCudaDeviceModule.GetOperation("window.statistics.pearson-correlation@1");
        var inputs = FormInputs(series, width, FillFor("statistics.pearson-correlation", series));

        var plan = contract.PlanCUDA(inputs);
        var coreclr = Form("statistics.pearson-correlation").Evaluate(inputs);

        Assert.Equal(0, plan.OutputCapacity);
        Assert.Equal(0, plan.ScratchBytes);
        Assert.False(coreclr.IsValid);
        Assert.Equal(coreclr.Type, plan.OutputType);
    }

    /// <summary>Verifies unequal series lengths give the shapeless type that the CoreCLR lift's invalid result has.</summary>
    [Fact]
    public void WindowCUDAPlanGivesNoRowAuthorityForUnequalSeriesLengths()
    {
        const string source = "statistics.pearson-correlation";
        var series = CreateSourceInputs(source, 300, 17, 13);
        series[1] = MathBlockValue.Vector(series[1].AsVector().ToArray()[..299], series[1].Type.Unit);
        var inputs = FormInputs(series, 17, FillFor(source, series));

        var plan = MathBlockCudaDeviceModule.GetOperation($"window.{source}@1").PlanCUDA(inputs);
        var coreclr = Form(source).Evaluate(inputs);

        Assert.False(coreclr.IsValid);
        Assert.Equal(0, plan.OutputRows);
        Assert.Equal(300, plan.OutputCapacity);
        Assert.Equal(coreclr.Type, new MathBlockType(plan.OutputType.Kind, plan.OutputType.Unit, plan.OutputRows, 0));
    }

    private static MathBlockValue FillFor(string source, MathBlockValue[] series) =>
        MathBlockValue.Scalar(
            Fill,
            Form(source).ResolveOutputType(
                [.. series.Select(input => input.Type), MathBlockType.Scalar(), MathBlockType.Scalar()]).Unit);
}
