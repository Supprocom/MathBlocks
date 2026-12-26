using System.Collections.Concurrent;
using System.Reflection;
using System.Runtime.InteropServices;
using System.Text;
using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Owns what the fused-expression device tests share: the cases, and the loaded modules per contraction setting that hold the fused source
/// of all of them. Each case runs through the case runner of MathBlockFusedCudaRunner, and owned modules are unloaded when the class ends.
/// </summary>
public sealed class MathBlockFusedCudaModuleFixture : IDisposable
{
    private const int FmadShardCount = 4;
    private const BindingFlags Statics = BindingFlags.Static | BindingFlags.Public | BindingFlags.NonPublic;

    private static readonly Assembly Product = typeof(MathBlocksCUDAWorker).Assembly;

    private static readonly Type Native = Product.GetType("Supprocom.MathBlocks.Cuda.MathBlocksCudaNative", throwOnError: true)!;

    private static readonly Type Validator = Product.GetType("Supprocom.MathBlocks.Cuda.MathBlocksCudaOptionsValidator", throwOnError: true)!;

    private static readonly Type Runner = Product.GetType("Supprocom.MathBlocks.Cuda.MathBlockFusedCudaRunner", throwOnError: true)!;

    private static readonly Type ElementLayout = Product.GetType("Supprocom.MathBlocks.MathBlockElementLayout", throwOnError: true)!;

    private static readonly object DefaultLayout = Call(ElementLayout, "For", [InternalPrecisionReflection.SinglePrecision])!;

    private readonly Lazy<(string Name, MathBlockFusedExpression Expression, Dictionary<string, MathBlockValue> Inputs,
        Dictionary<string, MathBlockValue>? Validity)[]> cases = new(MathBlockFusedExpressionCudaTests.CreateCases);

    private readonly Lazy<((string Name, MathBlockFusedExpression Expression, Dictionary<string, MathBlockValue> Inputs,
        Dictionary<string, MathBlockValue>? Validity)[] Cases, int Expected)> elementwise = new(static () =>
        {
            var created = MathBlockFusedExpressionCudaTests.CreateElementwiseCases(out var expected);
            return (created, expected);
        });

    private readonly Dictionary<IntPtr, (ulong Pointer, int Bytes)> countersByModule = [];
    private readonly Dictionary<string, (IntPtr Module, (ulong Pointer, int Bytes) Counters)> fmadByKernel = new(StringComparer.Ordinal);
    private readonly List<IntPtr> ownedModules = [];
    private bool fmadLoaded;

    internal (string Name, MathBlockFusedExpression Expression, Dictionary<string, MathBlockValue> Inputs,
        Dictionary<string, MathBlockValue>? Validity)[] Cases => cases.Value;

    internal ((string Name, MathBlockFusedExpression Expression, Dictionary<string, MathBlockValue> Inputs,
        Dictionary<string, MathBlockValue>? Validity)[] Cases, int Expected) Elementwise => elementwise.Value;

    // What MathBlockFusedCudaRunner.RunWithOptions does, resolving each expression's owning module and non-convergence counter table.
    internal MathBlockFusedResult[] Run(
        bool fusedMultiplyAdd,
        MathBlockFusedExpression[] expressions,
        IReadOnlyDictionary<string, MathBlockValue>[] inputs,
        IReadOnlyDictionary<string, MathBlockValue>?[] validity,
        MathBlocksCudaOptions options)
    {
        _ = Call(Validator, "ValidateRanges", [options]);
        var limits = Call(Native, "GetDeviceLimits", [options.DeviceOrdinal]);
        _ = Call(Validator, "ValidateDevice", [options, limits]);
        _ = Call(Native, "EnsureContext", [options.DeviceOrdinal]);
        if (fusedMultiplyAdd)
            EnsureFmadModulesLoaded();

        var run = Runner.GetMethod("RunCase", Statics)!;
        var results = new MathBlockFusedResult[expressions.Length];
        for (var index = 0; index < results.Length; index++)
        {
            var expression = expressions[index];
            var (module, counters) = Resolve(fusedMultiplyAdd, expression);
            object?[] arguments = [module, expression, inputs[index], validity[index], options, DefaultLayout, counters, 0f];
            results[index] = (MathBlockFusedResult)Invoke(run, arguments)!;
        }

        return results;
    }

    /// <inheritdoc />
    public void Dispose()
    {
        if (ownedModules.Count > 0)
        {
            _ = Call(Native, "EnsureContext", [0]);
            foreach (ref var module in CollectionsMarshal.AsSpan(ownedModules))
                _ = Call(Native, "cuModuleUnload", [module]);
            ownedModules.Clear();
        }

        fmadByKernel.Clear();
        countersByModule.Clear();
        fmadLoaded = false;
    }

    private (IntPtr Module, (ulong Pointer, int Bytes) Counters) Resolve(bool fusedMultiplyAdd, MathBlockFusedExpression expression)
    {
        if (fusedMultiplyAdd)
        {
            return fmadByKernel.TryGetValue(expression.CudaKernelName, out var entry)
                ? entry
                : throw new KeyNotFoundException($"Fused --fmad=true kernel '{expression.CudaKernelName}' is not loaded in {nameof(MathBlockFusedCudaModuleFixture)}.");
        }

        var module = MathBlockCudaSharedTestModule.GetModuleForFunction(expression.CudaKernelName);
        return (module, GetCounters(module));
    }

    private void EnsureFmadModulesLoaded()
    {
        if (fmadLoaded)
            return;

        var seenFingerprints = new HashSet<string>(StringComparer.Ordinal);
        var seenKernels = new HashSet<string>(StringComparer.Ordinal);
        var distinct = new List<MathBlockFusedExpression>();
        foreach (var item in Cases.Concat(Elementwise.Cases))
        {
            if (!seenFingerprints.Add(item.Expression.Fingerprint))
                continue;
            if (!seenKernels.Add(item.Expression.CudaKernelName))
                throw new InvalidOperationException($"Duplicate fused kernel symbol '{item.Expression.CudaKernelName}' across distinct fingerprints.");
            distinct.Add(item.Expression);
        }

        var sorted = distinct
            .OrderByDescending(expression => expression.CudaSource.Length)
            .ThenBy(expression => expression.Fingerprint, StringComparer.Ordinal)
            .ToArray();
        var shardCount = Math.Min(FmadShardCount, sorted.Length);
        var builders = new StringBuilder[shardCount];
        var shardKernels = new List<string>[shardCount];
        var lengths = new int[shardCount];
        for (var shard = 0; shard < shardCount; shard++)
        {
            builders[shard] = new StringBuilder(32_768);
            shardKernels[shard] = [];
        }

        foreach (var expression in sorted)
        {
            var target = 0;
            for (var shard = 1; shard < shardCount; shard++)
            {
                if (lengths[shard] < lengths[target])
                    target = shard;
            }

            builders[target].Append(expression.CudaSource).Append('\n');
            lengths[target] += expression.CudaSource.Length;
            shardKernels[target].Add(expression.CudaKernelName);
        }

        var shards = Enumerable.Range(0, shardCount)
            .Select(index => (Index: index, Source: builders[index].ToString(), Name: $"mathblocks-fused-fmad-{index}.cu"))
            .ToArray();
        MathBlockCudaTestPtx.PrepareTarget();
        var binaries = new byte[shardCount][];
        Parallel.ForEach(
            Partitioner.Create(shards, EnumerablePartitionerOptions.NoBuffering),
            new ParallelOptions { MaxDegreeOfParallelism = Math.Max(1, Environment.ProcessorCount) },
            shard => binaries[shard.Index] = MathBlockCudaTestPtx.Compile(shard.Source, shard.Name, MathBlockDomainOptions.Default, fusedMultiplyAdd: true, pruneToElementwiseFused: true));

        var loaded = new List<IntPtr>(shardCount);
        try
        {
            for (var index = 0; index < shardCount; index++)
            {
                object?[] load = [IntPtr.Zero, binaries[index]];
                Check(Call(Native, "cuModuleLoadData", load), $"cuModuleLoadData({shards[index].Name})");
                var module = (IntPtr)load[0]!;
                loaded.Add(module);
                var counters = GetCounters(module);
                foreach (ref var kernelName in CollectionsMarshal.AsSpan(shardKernels[index]))
                    fmadByKernel.Add(kernelName, (module, counters));
            }
        }
        catch
        {
            foreach (ref var module in CollectionsMarshal.AsSpan(loaded))
                _ = Call(Native, "cuModuleUnload", [module]);
            fmadByKernel.Clear();
            throw;
        }

        ownedModules.AddRange(loaded);
        fmadLoaded = true;
    }

    private (ulong Pointer, int Bytes) GetCounters(IntPtr module)
    {
        if (countersByModule.TryGetValue(module, out var counters))
            return counters;

        object?[] global = [0UL, UIntPtr.Zero, module, MathBlockCudaDeviceModule.NonConvergenceCountsSymbol];
        Check(Call(Native, "cuModuleGetGlobal", global), "cuModuleGetGlobal(mathblocks_nonconvergence_counts)");
        counters = ((ulong)global[0]!, checked((int)(UIntPtr)global[1]!));
        countersByModule.Add(module, counters);
        return counters;
    }

    private static void Check(object? result, string operation) =>
        Assert.True((int)result! == 0, $"{operation} failed with CUDA result {result}.");

    private static object? Call(Type type, string name, object?[] arguments) => Invoke(type.GetMethod(name, Statics)!, arguments);

    private static object? Invoke(MethodInfo method, object?[] arguments)
    {
        try
        {
            return method.Invoke(null, arguments);
        }
        catch (TargetInvocationException exception) when (exception.InnerException is not null)
        {
            throw exception.InnerException;
        }
    }
}
