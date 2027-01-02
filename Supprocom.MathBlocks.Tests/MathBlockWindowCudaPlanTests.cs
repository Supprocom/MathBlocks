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
        Assert.Equal(675, MathBlockCudaDeviceModule.Operations.Count);
        Assert.Equal(
            210,
            MathBlockCatalog.Standard.Operations.Count(operation =>
                operation.Identifier.StartsWith("window", StringComparison.Ordinal)));
    }

    /// <summary>
    /// Verifies the plan is one block of 128 threads, each with the scratch of the planned width: distance correlation
    /// none, Spearman 2 ceil(w / 32), geometric mean a share of the terms of a tile, Kendall tau-b 12, recurrence rate 4, the order
    /// statistics a share of the block's sorted group, every other source none.
    /// <para>
    /// The order statistics (IQR, MAD, median, pseudomedian, quantile), for n rows at width w and blocks of 128 threads. A block sorts a
    /// group of max(8 x 128, 4w) rows up to width 32 or max(16 x 128, 4w) above it, and the w - 1 before them, at most n:
    /// the capacity c. Its scratch is the larger of two arrays of 64-bit sort keys, 16c bytes, and the ranks and sorted
    /// values, 8c bytes, with one state per thread: ceil(c/64) + ceil(c/4096) + ceil(c/262144) words of 8 bytes, then
    /// ceil(c/16384) coarse counts, ceil(c/512) block counts and 6 cursor ints of 4 bytes, rounded up to 8 bytes. A thread's
    /// share is that divided by 4 x 128, rounded up to an even number of floats, and the block takes 128 shares.
    /// </para>
    /// <para>
    /// n 1,000, w 17: c = 1,000; state 18 words and 1 + 2 + 6 ints, 180, so 184 bytes; max(16,000, 8,000 + 128 x 184 =
    /// 31,552); 62 floats: 62 x 4 x 128 = 31,744 bytes.
    /// n 302,893, w 96: c = 2,048 + 95 = 2,143; state 36 words and 1 + 5 + 6 ints, 336 bytes; max(34,288, 17,144 +
    /// 43,008 = 60,152); 118 floats: 60,416 bytes.
    /// n 1,000,000, w 256: c = 2,303; state 38 words and 1 + 5 + 6 ints, 352 bytes; max(36,848, 63,480); 124 floats: 63,488 bytes.
    /// n 1,000,000, w 1,024: c = 5,119; state 83 words and 1 + 10 + 6 ints, 732, so 736 bytes; max(81,904,
    /// 135,160); 264 floats: 135,168 bytes.
    /// </para>
    /// </summary>
    [Theory]
    [InlineData("statistics.theil-sen-slope", 302_893, 96, 0)]
    [InlineData("statistics.pseudomedian@2", 302_893, 96, 60_416)]
    [InlineData("statistics.distance-correlation", 302_893, 96, 0)]
    [InlineData("statistics.distance-correlation", 65_536, 256, 0)]
    [InlineData("statistics.interquartile-range", 1_000, 17, 31_744)]
    [InlineData("statistics.median-absolute-deviation", 1_000, 17, 31_744)]
    [InlineData("statistics.spearman-correlation", 1_000, 17, 1_024)]
    [InlineData("statistics.spearman-correlation", 5_000, 1_984, 63_488)]
    [InlineData("statistics.spearman-correlation", 5_000, 2_500, 80_896)]
    [InlineData("vector.quantile", 1_000, 17, 31_744)]
    [InlineData("vector.median", 302_893, 96, 60_416)]
    [InlineData("vector.median", 65_536, 256, 63_488)]
    [InlineData("vector.median", 1_000_000, 256, 63_488)]
    [InlineData("vector.median", 1_000_000, 1_024, 135_168)]
    [InlineData("vector.geometric-mean", 1_000, 17, 1_024)]
    [InlineData("statistics.theil-sen-slope", 6, 3, 0)]
    [InlineData("vector.median", 6, 3, 8_192)]
    [InlineData("statistics.theil-sen-slope", 6, 1, 0)]
    [InlineData("statistics.pseudomedian@2", 6, 1, 8_192)]
    [InlineData("vector.sum", 302_893, 96, 0)]
    [InlineData("statistics.kendall-tau-b", 302_893, 96, 6_144)]
    [InlineData("path.recurrence-rate", 302_893, 96, 2_048)]
    public void WindowCUDAPlanSizesEachThreadsScratchFromThePlannedWidth(
        string source,
        int count,
        int width,
        int expectedScratchBytes)
    {
        ArgumentNullException.ThrowIfNull(source);
        var at = source.IndexOf('@', StringComparison.Ordinal);
        var identifier = at >= 0 ? source[..at] : source;
        var series = CreateSourceInputs(identifier, count, width, 11);
        var formPlan = MathBlockCudaDeviceModule.GetOperation($"window.{identifier}@{WindowFormVersion(identifier)}")
            .PlanCUDA(FormInputs(series, width, FillFor(identifier, series)));
        var siblingPlan = MathBlockCudaDeviceModule.GetOperation($"window-valid.{identifier}@{WindowFormVersion(identifier)}")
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
    [InlineData("statistics.kendall-tau-b", 48)]
    [InlineData("path.recurrence-rate", 16)]
    public void ThePairCountPlanAndKernelGiveEachThreadTheSameScratch(string source, int bytesPerThread)
    {
        // 128 rows at width 17 are one block of 128 threads.
        var series = CreateSourceInputs(source, 128, 17, 11);
        var plan = MathBlockCudaDeviceModule.GetOperation($"window.{source}@1")
            .PlanCUDA(FormInputs(series, 17, FillFor(source, series)));
        var rule = typeof(MathBlockCudaDeviceModule).Assembly.GetType("Supprocom.MathBlocks.MathBlockWindowScratchSize", throwOnError: true)!;
        var number = MathBlockCudaDeviceModule.GetOperation($"window.{source}@1").Opcode / 2;
        var values = (long)rule.GetMethod("Values", BindingFlags.Static | BindingFlags.NonPublic)!
            .Invoke(null, [number, 17L, 128L, 128])!;

        Assert.Equal(128 * bytesPerThread, plan.ScratchBytes);
        Assert.Equal(bytesPerThread, values * sizeof(float));
    }

    /// <summary>
    /// Verifies the plan and the kernel give the order statistics the same scratch per thread: both call
    /// MathBlockWindowScratchSize.Values, which for them is MathBlockOrderStatistic.ScratchValues, the kernel with the series
    /// length, the width and its block size, and the plan's bytes are its value for every thread of the block of 128.
    /// </summary>
    [Theory]
    [InlineData(1, 1)]
    [InlineData(1_000, 17)]
    [InlineData(8_192, 89)]
    [InlineData(5_000, 5_000)]
    public void TheOrderStatisticPlanAndKernelUseOneScratchFormula(int count, int width)
    {
        var core = typeof(MathBlockCudaDeviceModule).Assembly.GetType("Supprocom.MathBlocks.MathBlockOrderStatistic", throwOnError: true)!;
        var values = (long)core.GetMethod("ScratchValues", BindingFlags.Static | BindingFlags.NonPublic)!
            .Invoke(null, [(long)count, (long)width, 128])!;
        var series = CreateSourceInputs("vector.median", count, width, 11);
        var plan = MathBlockCudaDeviceModule.GetOperation("window.vector.median@1")
            .PlanCUDA(FormInputs(series, width, FillFor("vector.median", series)));
        var kernel = File.ReadAllText(Path.Combine(
            Path.GetDirectoryName(ThisFile())!, "..", "MathBlocks.CudaSourceGenerator", "TranslationUnits", "WindowModule.cs"));

        Assert.Equal(128 * values * sizeof(float), plan.ScratchBytes);
        Assert.Contains("int lanes = (int)Cuda.BlockDim.X;", kernel, StringComparison.Ordinal);
        Assert.Contains("MathBlockWindowScratchSize.Values(opcode / 2, width, count, lanes)", kernel, StringComparison.Ordinal);
    }

    private static string ThisFile([System.Runtime.CompilerServices.CallerFilePath] string path = "") => path;

    /// <summary>
    /// Verifies the window-accurate plans need no scratch.
    /// </summary>
    [Theory]
    [InlineData("sum", 65_536, 12)]
    [InlineData("mean", 1_000_000, 89)]
    [InlineData("population-variance", 65_536, 2_016)]
    [InlineData("sample-standard-deviation", 1_000_000, 2_016)]
    [InlineData("sample-variance", 6, 3)]
    public void WindowAccurateCUDAPlanNeedsNoScratch(string name, int count, int width)
    {
        var x = MathBlockValue.Vector(Enumerable.Range(0, count).Select(row => (row % 7) * 0.5f).ToArray());
        var form = MathBlockWindowM2TestSupport.AccurateForm(name);
        var unit = form.ResolveOutputType([x.Type, MathBlockType.Scalar(), MathBlockType.Scalar()]).Unit;
        MathBlockValue[] formInputs = [x, MathBlockValue.Scalar(width), MathBlockValue.Scalar(Fill, unit)];
        MathBlockValue[] siblingInputs = [x, MathBlockValue.Scalar(width)];
        var formPlan = MathBlockCudaDeviceModule.GetOperation($"window-accurate.{name}@1").PlanCUDA(formInputs);
        var siblingPlan = MathBlockCudaDeviceModule.GetOperation($"window-accurate-valid.{name}@1").PlanCUDA(siblingInputs);
        Assert.Equal(0, formPlan.ScratchBytes);
        Assert.Equal(0, siblingPlan.ScratchBytes);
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
