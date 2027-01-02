using System.Reflection;
using Supprocom.MathBlocks.Cuda;
using static Supprocom.MathBlocks.Tests.MathBlockWindowTestSupport;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Contains the tests of the largest window widths, confirming only real CUDA scratch limits apply and no arbitrary exact-arithmetic cutoff remains.</summary>
public sealed class MathBlockWindowMaximumWidthTests
{
    /// <summary>Verifies the window median, whose scratch grows with the width, has the width limit its scratch formula gives and the catalog record agrees.</summary>
    [Fact]
    public void AMedianWidthLimitComesFromItsScratchFormula()
    {
        var catalog = typeof(MathBlockCudaDeviceModule).Assembly.GetType("Supprocom.MathBlocks.Cuda.WindowCudaBlockCatalog", throwOnError: true)!;
        var maximumWidth = catalog.GetMethod("MaximumWidth", BindingFlags.Static | BindingFlags.NonPublic, [typeof(int), typeof(int)])!;
        var scratch = catalog.GetMethod("ScratchDoubles", BindingFlags.Static | BindingFlags.NonPublic)!;

        var width = (long)maximumWidth.Invoke(null, [47, 128])!;

        var limit = int.MaxValue / (4L * 128L);
        Assert.True((long)scratch.Invoke(null, [47, width])! <= limit);
        Assert.True((long)scratch.Invoke(null, [47, width + 1])! > limit);
        var record = MathBlockLimits.Resolve().Single(candidate =>
            string.Equals(candidate.Name, "cuda.window.maximum-width", StringComparison.Ordinal) &&
            string.Equals(candidate.Operation, "window.vector.median@1", StringComparison.Ordinal));
        Assert.Equal(width, record.Value);
        Assert.Equal(MathBlockLimitKind.Derived, record.Kind);
        Assert.Equal((long)int.MaxValue, (long)maximumWidth.Invoke(null, [0, 128])!);
    }

    /// <summary>Verifies no window source has an artificial exact-arithmetic width cutoff; Spearman and Theil-Sen are bounded only by real CUDA scratch limits.</summary>
    [Fact]
    public void NoWindowSourceHasAnArithmeticWidthCap()
    {
        var assembly = typeof(MathBlockCudaDeviceModule).Assembly;
        var widths = assembly.GetType("Supprocom.MathBlocks.MathBlockWindowWidth", throwOnError: true)!;
        Assert.Null(widths.GetField("SpearmanCorrelation", BindingFlags.Static | BindingFlags.NonPublic | BindingFlags.Public));
        Assert.Null(widths.GetField("TheilSenSlope", BindingFlags.Static | BindingFlags.NonPublic | BindingFlags.Public));
        var largest = widths.GetMethod("Largest", BindingFlags.Static | BindingFlags.Public)!;
        for (var source = 0; source < 64; source++)
            Assert.Equal(int.MaxValue, (int)largest.Invoke(null, [source])!);

        var catalog = assembly.GetType("Supprocom.MathBlocks.Cuda.WindowCudaBlockCatalog", throwOnError: true)!;
        var maximumWidth = catalog.GetMethod("MaximumWidth", BindingFlags.Static | BindingFlags.NonPublic, [typeof(int), typeof(int)])!;
        var scratch = catalog.GetMethod("ScratchDoubles", BindingFlags.Static | BindingFlags.NonPublic)!;

        // Spearman (source 21) is limited only by its warp-shared scratch buffer on CUDA (not 3,024,616).
        var spearmanWidth = (long)maximumWidth.Invoke(null, [21, 128])!;
        var limit = int.MaxValue / (4L * 128L);
        Assert.Equal(67_108_832L, spearmanWidth);
        Assert.True((long)scratch.Invoke(null, [21, spearmanWidth])! <= limit);
        Assert.True((long)scratch.Invoke(null, [21, spearmanWidth + 1])! > limit);

        // Theil-Sen (source 22) uses no scratch buffer, so it has no width cap up to int.MaxValue (not 453,500,362).
        Assert.Equal((long)int.MaxValue, (long)maximumWidth.Invoke(null, [22, 128])!);

        var records = MathBlockLimits.Resolve()
            .Where(candidate => string.Equals(candidate.Name, "cuda.window.maximum-width", StringComparison.Ordinal))
            .ToList();
        Assert.DoesNotContain(records, candidate => candidate.Device == MathBlockLimitDevice.All);
        Assert.DoesNotContain(records, candidate => candidate.Rule.Contains("exact arithmetic", StringComparison.OrdinalIgnoreCase));

        var spearmanRecord = records.Single(candidate => string.Equals(candidate.Operation, "window.statistics.spearman-correlation@1", StringComparison.Ordinal));
        Assert.Equal(spearmanWidth, spearmanRecord.Value);
        Assert.Equal(MathBlockLimitKind.Derived, spearmanRecord.Kind);
        Assert.Equal(MathBlockLimitDevice.Cuda, spearmanRecord.Device);

        var theilSenRecord = records.Single(candidate => string.Equals(candidate.Operation, "window.statistics.theil-sen-slope@2", StringComparison.Ordinal));
        Assert.Equal((long)int.MaxValue, theilSenRecord.Value);
        Assert.Equal(MathBlockLimitKind.Fixed, theilSenRecord.Kind);
        Assert.Equal(MathBlockLimitDevice.Cuda, theilSenRecord.Device);
    }

    /// <summary>Verifies CUDA planning accepts a Spearman window wider than the removed 3,024,616 cutoff because its scratch fits.</summary>
    [Fact]
    public void CudaPlanAcceptsSpearmanWidthPastOldArithmeticCap()
    {
        const int width = 3_024_617;
        var series = MathBlockValue.Vector(new float[width]);
        var contract = MathBlockCudaDeviceModule.GetOperation("window.statistics.spearman-correlation@1");

        var plan = contract.PlanCUDA(FormInputs([series, series], width, MathBlockValue.Scalar(0f)));

        var expectedPerThread = 2L * ((width + 31L) / 32L);
        Assert.Equal((int)(expectedPerThread * 4L * 128L), plan.ScratchBytes);
    }
}
