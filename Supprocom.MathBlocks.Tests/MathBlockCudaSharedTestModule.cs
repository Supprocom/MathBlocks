using System.Collections.Concurrent;
using System.Text;
using Supprocom.MathBlocks.Cuda;
using Driver = Supprocom.MathBlocks.Tests.MathBlockCudaWorkerTestsBaseOpcodeDispatch.CudaDriver;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Compiles the default-domain device test kernels and default-contraction fused expressions as small independent modules in parallel across CPU cores,
/// then loads each compiled <c>CUmodule</c> once per process and routes function and module lookups to the owning module.
/// </summary>
internal static class MathBlockCudaSharedTestModule
{
    private const int FusedShardCount = 4;

    private static readonly Lazy<LoadedState> Loaded = new(Load, LazyThreadSafetyMode.ExecutionAndPublication);

    internal static IntPtr AbiModule => Loaded.Value.AbiModule;

    internal static IntPtr TypeRulesModule => Loaded.Value.TypeRulesModule;

    internal static IntPtr RowFunctionsModule => Loaded.Value.RowFunctionsModule;

    internal static IntPtr VectorBlockModule => Loaded.Value.VectorBlockModule;

    internal static IntPtr GetModuleForFunction(string name)
    {
        ArgumentException.ThrowIfNullOrEmpty(name);
        return Loaded.Value.ModulesByFunction.TryGetValue(name, out var module)
            ? module
            : throw new KeyNotFoundException($"Kernel '{name}' is not registered in {nameof(MathBlockCudaSharedTestModule)}.");
    }

    internal static IntPtr GetFunction(string name)
    {
        var module = GetModuleForFunction(name);
        Driver.Require(Driver.cuModuleGetFunction(out var function, module, name), "cuModuleGetFunction(" + name + ")");
        return function;
    }

    private static LoadedState Load()
    {
        Driver.Initialize();
        MathBlockCudaTestPtx.PrepareTarget();

        var groups = BuildGroups();
        var images = new byte[groups.Length][];
        Parallel.ForEach(
            Partitioner.Create(groups, EnumerablePartitionerOptions.NoBuffering),
            new ParallelOptions { MaxDegreeOfParallelism = Math.Max(1, Environment.ProcessorCount) },
            group => images[group.Index] = MathBlockCudaTestPtx.Compile(group.Source, group.SourceName));

        var modules = new IntPtr[groups.Length];
        var loadedCount = 0;
        try
        {
            for (var index = 0; index < groups.Length; index++)
            {
                Driver.Require(Driver.cuModuleLoadData(out modules[index], images[index]), $"cuModuleLoadData({groups[index].SourceName})");
                loadedCount++;
            }
        }
        catch
        {
            for (var index = 0; index < loadedCount; index++)
                _ = Driver.cuModuleUnload(modules[index]);
            throw;
        }

        var modulesByFunction = new Dictionary<string, IntPtr>(StringComparer.Ordinal);
        var modulesById = new Dictionary<string, IntPtr>(StringComparer.Ordinal);
        for (var index = 0; index < groups.Length; index++)
        {
            var group = groups[index];
            var module = modules[index];
            modulesById.Add(group.Id, module);
            foreach (var kernelName in group.KernelNames)
            {
                if (!modulesByFunction.TryAdd(kernelName, module))
                    throw new InvalidOperationException($"Duplicate kernel '{kernelName}' registered in {nameof(MathBlockCudaSharedTestModule)}.");
            }
        }

        return new LoadedState(
            modulesById["lightweight-and-row-proof"],
            modulesById["type-rules"],
            modulesById["lightweight-and-row-proof"],
            modulesById["vector-block"],
            modulesByFunction);
    }

    private static ModuleGroup[] BuildGroups()
    {
        var list = new List<ModuleGroup>();

        void Add(string id, string sourceName, string source, string[] kernelNames) =>
            list.Add(new ModuleGroup(list.Count, id, sourceName, source, kernelNames));

        // Heavy mathblocks_operation_dispatch callers first so NoBuffering scheduling starts them on all cores immediately.
        Add("consumer-dispatch", "mathblocks-shared-consumer-dispatch.cu", WrapScoped(0, MathBlockConsumerDispatchTests.Kernel), ["consumer_operation"]);
        Add("base-opcode-dispatch", "mathblocks-shared-base-opcode-dispatch.cu", WrapScoped(1, MathBlockCudaWorkerTestsBaseOpcodeDispatch.KernelSource), ["base_opcode_dispatch"]);
        Add("vector-block", "mathblocks-shared-vector-block.cu", WrapScoped(2, Proof.VectorBlockDevice.KernelSource), ["proof_vector_dispatch", "proof_vector_lanes"]);
        Add("elementwise-row", "mathblocks-shared-elementwise-row.cu", WrapScoped(3, MathBlockElementwiseRowDeviceTests.Kernel), ["elementwise_row_vs_dispatch"]);
        Add("row-function", "mathblocks-shared-row-function.cu", WrapScoped(4, MathBlockRowFunctionDeviceTests.Kernel()), ["row_vs_dispatch"]);
        Add("scratchless", "mathblocks-shared-scratchless.cu", WrapScoped(5, MathBlockScratchlessKernelTests.Kernel), ["scratchless_probe"]);

        var fusedShards = BuildFusedShards();
        for (var shard = 0; shard < fusedShards.Length; shard++)
            Add($"fused-{shard}", $"mathblocks-shared-fused-{shard}.cu", fusedShards[shard].Source, fusedShards[shard].KernelNames);

        var typeRulesSource = MathBlockCudaTypeRuleModule.Source + "\n" + MathBlockCudaWorkerTests.TypeRuleGridKernel + "\n";
        Add("type-rules", "mathblocks-shared-type-rules.cu", typeRulesSource, ["mathblocks_type_resolve_grid"]);

        var lightweightSource = new StringBuilder(65_536)
            .Append(WrapScoped(6, MathBlockAbiVersionSymbolTests.Kernel))
            .Append(WrapScoped(7, MathBlockBinomialLoopEndTests.Kernel))
            .Append(WrapScoped(8, Proof.RowFunctionKernels.Source()))
            .ToString();
        Add("lightweight-and-row-proof", "mathblocks-shared-lightweight-and-row-proof.cu", lightweightSource, ["unrelated_kernel", "binomial_loop_end", "mathblocks_vector_split"]);

        return [.. list];
    }

    private static (string Source, string[] KernelNames)[] BuildFusedShards()
    {
        var seenFingerprints = new HashSet<string>(StringComparer.Ordinal);
        var seenKernels = new HashSet<string>(StringComparer.Ordinal);
        var expressions = new List<MathBlockFusedExpression>();

        void AddExpression(MathBlockFusedExpression expression)
        {
            if (!seenFingerprints.Add(expression.Fingerprint))
                return;
            if (!seenKernels.Add(expression.CudaKernelName))
                throw new InvalidOperationException($"Duplicate fused kernel symbol '{expression.CudaKernelName}' across distinct fingerprints.");
            expressions.Add(expression);
        }

        foreach (var item in MathBlockFusedExpressionCudaTests.CreateCases())
            AddExpression(item.Expression);
        foreach (var item in MathBlockFusedExpressionCudaTests.CreateElementwiseCases(out _))
            AddExpression(item.Expression);
        foreach (var expression in MathBlockFusedExpressionCudaTests.NonFiniteScalarExpressions())
            AddExpression(expression);
        foreach (var expression in MathBlockDeviceInvalidMaskTests.SharedExpressions())
            AddExpression(expression);
        foreach (var expression in MathBlockScalarDeviceParityProofTests.SharedExpressions())
            AddExpression(expression);

        if (expressions.Count == 0)
            return [];

        var sorted = expressions
            .OrderByDescending(expression => expression.CudaSource.Length)
            .ThenBy(expression => expression.Fingerprint, StringComparer.Ordinal)
            .ToArray();
        var shardCount = Math.Min(FusedShardCount, sorted.Length);
        var builders = new StringBuilder[shardCount];
        var names = new List<string>[shardCount];
        var lengths = new int[shardCount];
        for (var shard = 0; shard < shardCount; shard++)
        {
            builders[shard] = new StringBuilder(32_768);
            names[shard] = [];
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
            names[target].Add(expression.CudaKernelName);
        }

        var result = new (string Source, string[] KernelNames)[shardCount];
        for (var shard = 0; shard < shardCount; shard++)
            result[shard] = (builders[shard].ToString(), [.. names[shard]]);
        return result;
    }

    private static string WrapScoped(int scopeIndex, string source) =>
        $"namespace mathblocks_test_scope_{scopeIndex} {{\n{source}\n}}\n";

    private sealed record ModuleGroup(int Index, string Id, string SourceName, string Source, string[] KernelNames);

    private sealed record LoadedState(
        IntPtr AbiModule,
        IntPtr TypeRulesModule,
        IntPtr RowFunctionsModule,
        IntPtr VectorBlockModule,
        Dictionary<string, IntPtr> ModulesByFunction);
}
