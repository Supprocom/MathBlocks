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
    private const int FusedShardCount = 6;
    private const string FamilyDispatchKernelName = "family_dispatch";

    // Ordered heaviest-first by measured compile cost so NoBuffering scheduling starts the longest units immediately on all cores.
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

    private static readonly (string Id, int[] Families)[] FamilyGroups =
    [
        ("family-window", [(int)MathBlockCudaOperationFamily.Window]),
        (
            "family-group-0",
            [
                (int)MathBlockCudaOperationFamily.Probability,
                (int)MathBlockCudaOperationFamily.Matrix,
                (int)MathBlockCudaOperationFamily.Elementwise,
                (int)MathBlockCudaOperationFamily.Statistics
            ]),
        (
            "family-group-1",
            [
                (int)MathBlockCudaOperationFamily.SequencePath,
                (int)MathBlockCudaOperationFamily.Vector,
                (int)MathBlockCudaOperationFamily.Graph,
                (int)MathBlockCudaOperationFamily.Transport
            ]),
        (
            "family-group-2",
            [
                (int)MathBlockCudaOperationFamily.Geometry,
                (int)MathBlockCudaOperationFamily.Advanced,
                (int)MathBlockCudaOperationFamily.Scalar,
                (int)MathBlockCudaOperationFamily.Complex
            ])
    ];

    private static readonly HashSet<string> VectorSplitEntryPoint = new(["mathblocks_vector_split"], StringComparer.Ordinal);

    private static readonly Lazy<LoadedState> Loaded = new(Load, LazyThreadSafetyMode.ExecutionAndPublication);

    internal static IntPtr AbiModule => Loaded.Value.AbiModule;

    internal static IntPtr TypeRulesModule => Loaded.Value.TypeRulesModule;

    internal static IntPtr RowFunctionsModule => Loaded.Value.RowFunctionsModule;

    internal static IntPtr GetFamilyDispatchFunction(int family) =>
        Loaded.Value.FamilyDispatchFunctions.TryGetValue(family, out var function)
            ? function
            : throw new KeyNotFoundException($"Family '{family}' is not registered in {nameof(MathBlockCudaSharedTestModule)}.");

    internal static IntPtr[] AllFamilyDispatchFunctions()
    {
        var functions = new IntPtr[FamiliesHeaviestFirst.Length];
        for (var index = 0; index < FamiliesHeaviestFirst.Length; index++)
            functions[index] = GetFamilyDispatchFunction(FamiliesHeaviestFirst[index]);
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
                group.PruneToElementwiseFused));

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
        var familyDispatchFunctions = new Dictionary<int, IntPtr>(FamiliesHeaviestFirst.Length);
        var modulesById = new Dictionary<string, IntPtr>(StringComparer.Ordinal);
        for (var index = 0; index < groups.Length; index++)
        {
            var group = groups[index];
            var module = modules[index];
            modulesById.Add(group.Id, module);
            if (group.Families is { } families)
            {
                Driver.Require(Driver.cuModuleGetFunction(out var function, module, FamilyDispatchKernelName), $"cuModuleGetFunction({group.Id}:{FamilyDispatchKernelName})");
                foreach (var family in families)
                    familyDispatchFunctions.Add(family, function);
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
            familyDispatchFunctions,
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
            int[]? families = null,
            IReadOnlySet<string>? keepGlobalKernels = null,
            bool pruneToElementwiseFused = false) =>
            list.Add(new ModuleGroup(list.Count, id, sourceName, source, kernelNames, families, keepGlobalKernels, pruneToElementwiseFused));

        void AddFamilyGroup(string id, int[] families) =>
            Add(
                id,
                $"mathblocks-shared-{id}.cu",
                BuildFamilyDispatchSource(id, families),
                [FamilyDispatchKernelName],
                families: families);

        var fusedShards = BuildFusedShards();

        // Schedule the heaviest units first so NoBuffering starts Window, fused shards, packed family groups, and elementwise-row immediately.
        AddFamilyGroup(FamilyGroups[0].Id, FamilyGroups[0].Families);

        for (var shard = 0; shard < fusedShards.Length; shard++)
            Add($"fused-{shard}", $"mathblocks-shared-fused-{shard}.cu", fusedShards[shard].Source, fusedShards[shard].KernelNames, pruneToElementwiseFused: true);

        AddFamilyGroup(FamilyGroups[1].Id, FamilyGroups[1].Families);

        // elementwise_row_vs_dispatch calls mathblocks_operation_dispatch (in the Dispatch unit), so it must keep all units.
        Add(
            "elementwise-row",
            "mathblocks-shared-elementwise-row.cu",
            WrapScoped(0, MathBlockElementwiseRowDeviceTests.Kernel),
            ["elementwise_row_vs_dispatch"]);

        AddFamilyGroup(FamilyGroups[2].Id, FamilyGroups[2].Families);
        AddFamilyGroup(FamilyGroups[3].Id, FamilyGroups[3].Families);

        var lightweightSource = new StringBuilder(65_536)
            .Append(WrapScoped(1, MathBlockAbiVersionSymbolTests.Kernel))
            .Append(WrapScoped(2, MathBlockBinomialLoopEndTests.Kernel))
            .Append(WrapScoped(3, Proof.RowFunctionKernels.Source()))
            .Append(WrapScoped(4, MathBlockRowFunctionDeviceTests.Kernel()))
            .Append(WrapScoped(5, MathBlockScratchlessKernelTests.Kernel))
            .ToString();
        Add(
            "lightweight-and-row-proof",
            "mathblocks-shared-lightweight-and-row-proof.cu",
            lightweightSource,
            ["unrelated_kernel", "binomial_loop_end", "mathblocks_vector_split", "row_vs_dispatch", "scratchless_probe"],
            keepGlobalKernels: VectorSplitEntryPoint);

        var typeRulesSource = MathBlockCudaTypeRuleModule.Source + "\n" + MathBlockCudaWorkerTests.TypeRuleGridKernel + "\n";
        Add("type-rules", "mathblocks-shared-type-rules.cu", typeRulesSource, ["mathblocks_type_resolve_grid"]);

        return [.. list];
    }

#pragma warning disable MA0136
    private static string BuildFamilyDispatchSource(string groupId, int[] families)
    {
        var ns = groupId.Replace('-', '_');
        var familyCheck = string.Join(" || ", families.Select(family => string.Create(CultureInfo.InvariantCulture, $"family == {family}")));
        var switchCases = new StringBuilder();
        foreach (var family in families)
        {
            _ = switchCases.Append(CultureInfo.InvariantCulture,
                $"                case {family}: mathblocks_operation_dispatch({family}, current.opcode, inputs, current.input_count, &slots[current.output_slot]); break;\n");
        }

        return $$"""
            namespace mathblocks_test_{{ns}} {
            struct FamilyDispatchStep
            {
                int family;
                int opcode;
                int first_input_slot;
                int input_count;
                int output_slot;
            };

            static __device__ __forceinline__ bool matches_group_family(int family)
            {
                return {{familyCheck}};
            }

            extern "C" __global__ void family_dispatch(
                int mode,
                const void* first_ptr,
                const void* second_ptr,
                int count,
                int family,
                int opcode,
                int input_count,
                int output_slot)
            {
                const FamilyDispatchStep* steps = nullptr;
                MathBlockSlot* slots = nullptr;
                int step_count = 1;
                bool reset_output = false;
                FamilyDispatchStep single = {};
                if (mode == 0)
                {
                    int ordinal = (int)blockIdx.x;
                    if (ordinal >= count)
                        return;
                    single = ((const FamilyDispatchStep*)first_ptr)[ordinal];
                    if (!matches_group_family(single.family))
                        return;
                    slots = (MathBlockSlot*)second_ptr;
                }
                else if (mode == 1)
                {
                    if (!matches_group_family(family))
                        return;
                    single.family = family;
                    single.opcode = opcode;
                    single.first_input_slot = 0;
                    single.input_count = input_count;
                    single.output_slot = output_slot;
                    slots = (MathBlockSlot*)first_ptr;
                }
                else if (mode == 2)
                {
                    steps = (const FamilyDispatchStep*)first_ptr;
                    slots = (MathBlockSlot*)second_ptr;
                    step_count = count;
                    reset_output = true;
                }
                else
                {
                    steps = ((const FamilyDispatchStep* const*)first_ptr)[blockIdx.x];
                    slots = ((MathBlockSlot* const*)second_ptr)[blockIdx.x];
                    step_count = count;
                    reset_output = true;
                }

                for (int step = 0; step < step_count; ++step)
                {
                    FamilyDispatchStep current = reset_output ? steps[step] : single;
                    if (reset_output)
                    {
                        if (!matches_group_family(current.family))
                            return;
                        if (threadIdx.x == 0)
                        {
                            slots[current.output_slot].valid = 1;
                            slots[current.output_slot].count = 0;
                        }

                        __syncthreads();
                    }

                    const MathBlockSlot* inputs[8];
                    for (int index = 0; index < current.input_count; ++index)
                        inputs[index] = &slots[current.first_input_slot + index];
                    switch (current.family)
                    {
            {{switchCases}}                default:
                        break;
                    }
                    if (reset_output)
                        __syncthreads();
                }
            }
            }
            """;
    }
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
        int[]? Families,
        IReadOnlySet<string>? KeepGlobalKernels,
        bool PruneToElementwiseFused);

    private sealed record LoadedState(
        IntPtr AbiModule,
        IntPtr TypeRulesModule,
        IntPtr RowFunctionsModule,
        Dictionary<int, IntPtr> FamilyDispatchFunctions,
        Dictionary<string, IntPtr> ModulesByFunction);
}
