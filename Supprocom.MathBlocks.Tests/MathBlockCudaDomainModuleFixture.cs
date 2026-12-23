using System.Collections.Concurrent;
using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Compiles the device modules of the domain device tests before the first case needs them: one per distinct option set, at most three at a
/// time. The product keeps each loaded module for the cases that follow.
/// </summary>
public sealed class MathBlockCudaDomainModuleFixture
{
    private readonly ConcurrentQueue<string> failures = new();

    /// <summary>Compiles the module of each distinct option set, where a CUDA device is available.</summary>
    public MathBlockCudaDomainModuleFixture()
    {
        if (!CudaTestDevice.Available)
            return;
        var distinct = MathBlockCudaDomainDeviceTests.OptionSets()
            .DistinctBy(options => MathBlockCudaDeviceModule.ComposeSource("// option set key", options), StringComparer.Ordinal)
            .ToArray();
        Parallel.ForEach(distinct, new ParallelOptions { MaxDegreeOfParallelism = 3 }, Load);
        OptionSets = distinct.Length;
    }

    internal int OptionSets { get; }

    internal IReadOnlyCollection<string> Failures => failures;

    // A small program loads the module of the option set. A failure is left to the case that uses the set, which compiles it and reports it.
    private void Load(MathBlockDomainOptions options)
    {
        var (program, inputs) = MathBlockCudaDomainDeviceTests.Build("vector.add@1", [MathBlockValue.Vector([1f]), MathBlockValue.Vector([2f])]);
#pragma warning disable CA1031
        try
        {
            using var compiled = new MathBlocksCUDAWorker().CompileWithOptions(program, MathBlocksCudaOptions.Default, inputs, options);
        }
        catch (Exception exception)
        {
            failures.Enqueue(exception.Message);
        }
#pragma warning restore CA1031
    }
}
