using System.Reflection;
using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Contains the test of the largest window width of the scratch-limited forms, which the plan message and the limit catalog both state.</summary>
public sealed class MathBlockWindowMaximumWidthTests
{
    /// <summary>Verifies distance-correlation, whose scratch grows with the width, has the width limit its scratch formula gives and the catalog record agrees.</summary>
    [Fact]
    public void ADistanceCorrelationWidthLimitComesFromItsScratchFormula()
    {
        var catalog = typeof(MathBlockCudaDeviceModule).Assembly.GetType("Supprocom.MathBlocks.Cuda.WindowCudaBlockCatalog", throwOnError: true)!;
        var maximumWidth = catalog.GetMethod("MaximumWidth", BindingFlags.Static | BindingFlags.NonPublic, [typeof(int), typeof(int)])!;
        var scratch = catalog.GetMethod("ScratchDoubles", BindingFlags.Static | BindingFlags.NonPublic)!;

        var width = (long)maximumWidth.Invoke(null, [2, 128])!;

        var limit = int.MaxValue / (4L * 128L);
        Assert.True((long)scratch.Invoke(null, [2, width])! <= limit);
        Assert.True((long)scratch.Invoke(null, [2, width + 1])! > limit);
        var record = MathBlockLimits.Resolve().Single(candidate =>
            string.Equals(candidate.Name, "cuda.window.maximum-width", StringComparison.Ordinal) &&
            string.Equals(candidate.Operation, "window.statistics.distance-correlation@1", StringComparison.Ordinal));
        Assert.Equal(width, record.Value);
        Assert.Equal(MathBlockLimitKind.Derived, record.Kind);
        Assert.Equal((long)int.MaxValue, (long)maximumWidth.Invoke(null, [0, 128])!);
    }
}
