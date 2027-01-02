using System.Diagnostics;
using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests;

internal static class MathBlockFeatureContractAssertions
{
    public static void Verify(string identity)
    {
        var operation = Resolve(identity);

        Assert.Equal(identity, operation.Identity);
        Assert.NotEmpty(operation.RegressionCases);
        Assert.NotEmpty(operation.PerformanceCase.Inputs);
        Assert.InRange(operation.PerformanceCase.MaximumWarmLatencyMicroseconds, float.Epsilon, 1_000f);
        Assert.Equal(operation.Arity, operation.PerformanceCase.Inputs.Count);
        Assert.Contains(identity, MathBlockCudaDeviceModule.Operations.Select(contract => contract.Identity), StringComparer.Ordinal);

        foreach (var regression in operation.RegressionCases)
        {
            var actual = operation.Evaluate(regression.Inputs);
            Assert.True(
                actual.ApproximatelyEquals(regression.Expected, regression.Tolerance),
                $"{identity}/{regression.Name} did not match its regression result.");
        }
    }

    public static void VerifyWarmLatency(string identity)
    {
        var operation = Resolve(identity);
        for (var warmup = 0; warmup < 64; warmup++)
            _ = operation.Evaluate(operation.PerformanceCase.Inputs);

        const int batchCount = 101;
        var samples = new float[batchCount];
        for (var batch = 0; batch < batchCount; batch++)
        {
            var started = Stopwatch.GetTimestamp();
            for (var iteration = 0; iteration < operation.PerformanceCase.Iterations; iteration++)
                _ = operation.Evaluate(operation.PerformanceCase.Inputs);
            samples[batch] = (float)Stopwatch.GetElapsedTime(started).TotalMilliseconds * 1_000f /
                             operation.PerformanceCase.Iterations;
        }
        Array.Sort(samples);
        var warmP95 = samples[95];
        Assert.True(
            warmP95 < operation.PerformanceCase.MaximumWarmLatencyMicroseconds,
            $"{identity} warm p95 was {warmP95:F3} microseconds.");
    }

    private static MathBlockOperation Resolve(string identity)
    {
        var separator = identity.LastIndexOf('@');
        Assert.True(separator > 0, $"Identity '{identity}' has no version.");
        return MathBlockCatalog.Standard.Get(
            identity[..separator],
            int.Parse(identity[(separator + 1)..], System.Globalization.CultureInfo.InvariantCulture));
    }
}
