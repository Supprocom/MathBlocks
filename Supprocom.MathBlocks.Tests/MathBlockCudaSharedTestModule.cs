using System.Collections.Concurrent;
using System.Globalization;
using System.Text;
using Supprocom.MathBlocks.Cuda;
using Driver = Supprocom.MathBlocks.Tests.MathBlockCudaWorkerTestsBaseOpcodeDispatch.CudaDriver;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Compiles the default-domain device test kernels and default-contraction fused expressions as small independent modules in parallel across CPU cores
/// (specializing dispatcher consumers per operation family and demoting unused runner entry points so NVRTC eliminates uncalled families), then loads each
/// compiled <c>CUmodule</c> once per process and routes function and module lookups to the owning module.
/// </summary>
internal static class MathBlockCudaSharedTestModule
{
    private const int FusedShardCount = 4;

    // Ordered heaviest-first by measured per-family compile time so NoBuffering scheduling starts the longest units immediately on all cores.
    private static readonly int[] FamiliesHeaviestFirst =
    [
        (int)MathBlockCudaOperationFamily.Window,
        (int)MathBlockCudaOperationFamily.Probability,
        (int)MathBlockCudaOperationFamily.Matrix,
        (int)MathBlockCudaOperationFamily.Elementwise,
        (int)MathBlockCudaOperationFamily.Statistics,
        (int)MathBlockCudaOperationFamily.SequencePath,
        (int)MathBlockCudaOperationFamily.Vector,
        (int)MathBlockCudaOperationFamily.Graph,
        (int)MathBlockCudaOperationFamily.Transport,
        (int)MathBlockCudaOperationFamily.Geometry,
        (int)MathBlockCudaOperationFamily.Advanced,
        (int)MathBlockCudaOperationFamily.Scalar,
        (int)MathBlockCudaOperationFamily.Complex
    ];

    private static readonly string[] FamilyKernelNames =
    [
        "consumer_operation",
        "base_opcode_dispatch",
        "proof_vector_dispatch",
        "proof_vector_lanes"
    ];

    private static readonly HashSet<string> VectorSplitEntryPoint = new(["mathblocks_vector_split"], StringComparer.Ordinal);

    private static readonly Lazy<LoadedState> Loaded = new(Load, LazyThreadSafetyMode.ExecutionAndPublication);

    internal static IntPtr AbiModule => Loaded.Value.AbiModule;

    internal static IntPtr TypeRulesModule => Loaded.Value.TypeRulesModule;

    internal static IntPtr RowFunctionsModule => Loaded.Value.RowFunctionsModule;

    internal static IntPtr GetFamilyModule(int family) =>
        Loaded.Value.ModulesByFamily.TryGetValue(family, out var module)
            ? module
            : throw new KeyNotFoundException($"Family '{family}' is not registered in {nameof(MathBlockCudaSharedTestModule)}.");

    internal static IntPtr GetFamilyFunction(int family, string name)
    {
        ArgumentException.ThrowIfNullOrEmpty(name);
        return Loaded.Value.FamilyFunctions.TryGetValue((family, name), out var function)
            ? function
            : throw new KeyNotFoundException($"Kernel '{name}' for family '{family}' is not registered in {nameof(MathBlockCudaSharedTestModule)}.");
    }

    internal static IntPtr[] AllFamilyFunctions(string name)
    {
        ArgumentException.ThrowIfNullOrEmpty(name);
        var functions = new IntPtr[FamiliesHeaviestFirst.Length];
        for (var index = 0; index < FamiliesHeaviestFirst.Length; index++)
            functions[index] = GetFamilyFunction(FamiliesHeaviestFirst[index], name);
        return functions;
    }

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
            group => images[group.Index] = MathBlockCudaTestPtx.Compile(
                group.Source,
                group.SourceName,
                MathBlockDomainOptions.Default,
                fusedMultiplyAdd: false,
                group.KeepGlobalKernels,
                group.NoinlineFamilyDispatch));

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
        var modulesByFamily = new Dictionary<int, IntPtr>(FamiliesHeaviestFirst.Length);
        var familyFunctions = new Dictionary<(int Family, string Name), IntPtr>(FamiliesHeaviestFirst.Length * FamilyKernelNames.Length);
        var modulesById = new Dictionary<string, IntPtr>(StringComparer.Ordinal);
        for (var index = 0; index < groups.Length; index++)
        {
            var group = groups[index];
            var module = modules[index];
            modulesById.Add(group.Id, module);
            if (group.Family is { } family)
            {
                modulesByFamily.Add(family, module);
                foreach (var kernelName in group.KernelNames)
                {
                    Driver.Require(Driver.cuModuleGetFunction(out var function, module, kernelName), $"cuModuleGetFunction({group.Id}:{kernelName})");
                    familyFunctions.Add((family, kernelName), function);
                }

                continue;
            }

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
            modulesByFamily,
            familyFunctions,
            modulesByFunction);
    }

    private static ModuleGroup[] BuildGroups()
    {
        var list = new List<ModuleGroup>();

        void Add(
            string id,
            string sourceName,
            string source,
            string[] kernelNames,
            int? family = null,
            IReadOnlySet<string>? keepGlobalKernels = null,
            bool noinlineFamilyDispatch = false) =>
            list.Add(new ModuleGroup(list.Count, id, sourceName, source, kernelNames, family, keepGlobalKernels, noinlineFamilyDispatch));

        // Schedule the 13 per-family dispatch modules heaviest-first so NoBuffering keeps every core busy from the start.
        foreach (var family in FamiliesHeaviestFirst)
        {
            Add(
                $"family-{family}",
                $"mathblocks-shared-family-{family}.cu",
                BuildFamilyDispatchSource(family),
                FamilyKernelNames,
                family: family,
                keepGlobalKernels: null,
                noinlineFamilyDispatch: true);
        }

        // Remaining lightweight standalone modules ordered roughly heaviest-first.
        Add("elementwise-row", "mathblocks-shared-elementwise-row.cu", WrapScoped(0, MathBlockElementwiseRowDeviceTests.Kernel), ["elementwise_row_vs_dispatch"]);

        var lightweightSource = new StringBuilder(65_536)
            .Append(WrapScoped(1, MathBlockAbiVersionSymbolTests.Kernel))
            .Append(WrapScoped(2, MathBlockBinomialLoopEndTests.Kernel))
            .Append(WrapScoped(3, Proof.RowFunctionKernels.Source()))
            .ToString();
        Add(
            "lightweight-and-row-proof",
            "mathblocks-shared-lightweight-and-row-proof.cu",
            lightweightSource,
            ["unrelated_kernel", "binomial_loop_end", "mathblocks_vector_split"],
            keepGlobalKernels: VectorSplitEntryPoint);

        Add("row-function", "mathblocks-shared-row-function.cu", WrapScoped(4, MathBlockRowFunctionDeviceTests.Kernel()), ["row_vs_dispatch"]);

        var fusedShards = BuildFusedShards();
        for (var shard = 0; shard < fusedShards.Length; shard++)
            Add($"fused-{shard}", $"mathblocks-shared-fused-{shard}.cu", fusedShards[shard].Source, fusedShards[shard].KernelNames);

        Add("scratchless", "mathblocks-shared-scratchless.cu", WrapScoped(5, MathBlockScratchlessKernelTests.Kernel), ["scratchless_probe"]);

        var typeRulesSource = MathBlockCudaTypeRuleModule.Source + "\n" + MathBlockCudaWorkerTests.TypeRuleGridKernel + "\n";
        Add("type-rules", "mathblocks-shared-type-rules.cu", typeRulesSource, ["mathblocks_type_resolve_grid"]);

        return [.. list];
    }

#pragma warning disable MA0136
    private static string BuildFamilyDispatchSource(int family) => string.Create(
        CultureInfo.InvariantCulture,
        $$"""
        namespace mathblocks_test_family_{{family}} {
        static __device__ __noinline__ void mathblocks_family_dispatch(
            int opcode,
            const MathBlockSlot* const* inputs,
            int input_count,
            MathBlockSlot* output)
        {
            mathblocks_operation_dispatch({{family}}, opcode, inputs, input_count, output);
        }

        struct ConsumerOperationDescriptor { int family; int opcode; int first_input_slot; int input_count; int output_slot; };

        extern "C" __global__ void consumer_operation(const ConsumerOperationDescriptor* operations, int operation_count, MathBlockSlot* slots)
        {
            int ordinal = (int)blockIdx.x;
            if (ordinal >= operation_count)
                return;
            ConsumerOperationDescriptor operation = operations[ordinal];
            if (operation.family != {{family}})
                return;
            const MathBlockSlot* inputs[8];
            for (int index = 0; index < operation.input_count; ++index)
                inputs[index] = &slots[operation.first_input_slot + index];
            mathblocks_family_dispatch(operation.opcode, inputs, operation.input_count, &slots[operation.output_slot]);
        }

        extern "C" __global__ void base_opcode_dispatch(MathBlockSlot* slots, int family, int opcode, int input_count, int output_slot)
        {
            if (family != {{family}})
                return;
            const MathBlockSlot* inputs[8];
            for (int index = 0; index < input_count; ++index)
                inputs[index] = &slots[index];
            mathblocks_family_dispatch(opcode, inputs, input_count, &slots[output_slot]);
        }

        struct VectorBlockStep
        {
            int family;
            int opcode;
            int first_input_slot;
            int input_count;
            int output_slot;
        };

        extern "C" __global__ void proof_vector_dispatch(const VectorBlockStep* steps, int step_count, MathBlockSlot* slots)
        {
            for (int step = 0; step < step_count; ++step)
            {
                VectorBlockStep current = steps[step];
                if (current.family != {{family}})
                    return;
                if (threadIdx.x == 0)
                {
                    slots[current.output_slot].valid = 1;
                    slots[current.output_slot].count = 0;
                }

                __syncthreads();
                const MathBlockSlot* inputs[4];
                for (int index = 0; index < current.input_count; ++index)
                    inputs[index] = &slots[current.first_input_slot + index];
                mathblocks_family_dispatch(current.opcode, inputs, current.input_count, &slots[current.output_slot]);
                __syncthreads();
            }
        }

        extern "C" __global__ void proof_vector_lanes(const VectorBlockStep* const* lane_steps, int step_count, MathBlockSlot* const* lane_slots)
        {
            const VectorBlockStep* steps = lane_steps[blockIdx.x];
            MathBlockSlot* slots = lane_slots[blockIdx.x];
            for (int step = 0; step < step_count; ++step)
            {
                VectorBlockStep current = steps[step];
                if (current.family != {{family}})
                    return;
                if (threadIdx.x == 0)
                {
                    slots[current.output_slot].valid = 1;
                    slots[current.output_slot].count = 0;
                }

                __syncthreads();
                const MathBlockSlot* inputs[4];
                for (int index = 0; index < current.input_count; ++index)
                    inputs[index] = &slots[current.first_input_slot + index];
                mathblocks_family_dispatch(current.opcode, inputs, current.input_count, &slots[current.output_slot]);
                __syncthreads();
            }
        }
        }
        """);
#pragma warning restore MA0136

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

    private sealed record ModuleGroup(
        int Index,
        string Id,
        string SourceName,
        string Source,
        string[] KernelNames,
        int? Family,
        IReadOnlySet<string>? KeepGlobalKernels,
        bool NoinlineFamilyDispatch);

    private sealed record LoadedState(
        IntPtr AbiModule,
        IntPtr TypeRulesModule,
        IntPtr RowFunctionsModule,
        Dictionary<int, IntPtr> ModulesByFamily,
        Dictionary<(int Family, string Name), IntPtr> FamilyFunctions,
        Dictionary<string, IntPtr> ModulesByFunction);
}
