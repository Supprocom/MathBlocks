using System.Runtime.InteropServices;

namespace Supprocom.MathBlocks.Cuda;

internal static class MathBlocksCudaKernelModule
{
    // One module per device ordinal and domain option set: the domain limits are in the device source.
    private static readonly System.Collections.Concurrent.ConcurrentDictionary<string, Lazy<ModuleState>> states = new(StringComparer.Ordinal);

    public static IReadOnlyCollection<string> SupportedBlockIdentities { get; } =
        MathBlockCudaFeatureIndex.SupportedIdentities;

    public static KernelBinding Resolve(string identity) => Resolve(identity, (int)VectorCudaBlockCatalog.BlockSize);

    public static KernelBinding Resolve(string identity, int blockSize) =>
        Resolve(identity, blockSize, 0, MathBlockDomainOptions.Default);

    // The module of a device and precision route, loaded once; domain limits live in constant memory and update before launch.
    public static ModuleState GetState(int ordinal, MathBlockDomainOptions domainOptions)
    {
        ArgumentNullException.ThrowIfNull(domainOptions);
        domainOptions.Validate();
        var route = domainOptions.Precision == MathBlockPrecision.Double ? (int)domainOptions.DoubleRoute : 0;
        var key = string.Create(
            System.Globalization.CultureInfo.InvariantCulture,
            $"{ordinal}\n{(int)domainOptions.Precision}\n{route}");
        return states.GetOrAdd(
            key,
            static (_, device) => new Lazy<ModuleState>(() => Load(device.Ordinal, device.Domain), LazyThreadSafetyMode.ExecutionAndPublication),
            (Ordinal: ordinal, Domain: domainOptions)).Value;
    }

    // The binding of an operation for a launch of blockSize threads per block; the scalar family always runs one thread.
    public static KernelBinding Resolve(string identity, int blockSize, int ordinal, MathBlockDomainOptions domainOptions)
    {
        var state = GetState(ordinal, domainOptions);
        var block = (uint)blockSize;
        var feature = MathBlockCudaFeatureIndex.Resolve(identity);
        return feature.Family switch
        {
            MathBlockCudaFamily.Scalar => new KernelBinding(state.ScalarFunction, feature.Opcode, 1),
            MathBlockCudaFamily.Vector => new KernelBinding(
                state.VectorFunction, feature.Opcode, block,
                SplitFunction: VectorCudaBlockCatalog.IsRowParallel(feature.Opcode) ? state.VectorSplitFunction : IntPtr.Zero),
            MathBlockCudaFamily.Complex => new KernelBinding(
                state.ComplexFunction, feature.Opcode, block),
            MathBlockCudaFamily.Matrix => new KernelBinding(
                state.MatrixFunction, feature.Opcode, block),
            MathBlockCudaFamily.Probability => new KernelBinding(
                state.ProbabilityFunction, feature.Opcode, block),
            MathBlockCudaFamily.SequencePath => new KernelBinding(
                state.SequencePathFunction, feature.Opcode, block),
            MathBlockCudaFamily.Statistics => new KernelBinding(
                state.StatisticsFunction, feature.Opcode, block),
            MathBlockCudaFamily.Geometry => new KernelBinding(
                state.GeometryFunction, feature.Opcode, block),
            MathBlockCudaFamily.Graph => new KernelBinding(
                state.GraphFunction, feature.Opcode, block),
            MathBlockCudaFamily.Advanced => new KernelBinding(
                state.AdvancedFunction, feature.Opcode, block),
            MathBlockCudaFamily.Transport => new KernelBinding(
                state.TransportFunction, feature.Opcode, block),
            MathBlockCudaFamily.Window => new KernelBinding(
                state.WindowFunction, feature.Opcode, block, RowStriped: true,
                ScratchCapacityArgument: true, HeadFunction: state.WindowHeadFunction),
            MathBlockCudaFamily.Elementwise => new KernelBinding(
                state.ElementwiseFunction, feature.Opcode, block, RowStriped: true),
            _ => throw new InvalidOperationException($"CUDA family '{feature.Family}' is not supported.")
        };
    }

    private static ModuleState Load(int ordinal, MathBlockDomainOptions domainOptions)
    {
        var source = MathBlockCudaDevicePrelude.CreateRuntime(domainOptions, MathBlockCudaDeviceModule.OperationIdentities) +
                     MathBlockCudaDeviceModule.GeneratedSource;
        var ptx = MathBlocksCudaNative.CompilePtx(source, "mathblocks.cu", ordinal);
        MathBlocksCudaNative.ThrowIfFailed(
            MathBlocksCudaNative.cuModuleLoadData(out var module, ptx),
            "cuModuleLoadData(mathblocks)");
        var scalarFunction = GetFunction(module, ScalarCudaBlockCatalog.KernelEntryPoint, "cuModuleGetFunction(mathblocks_scalar)");
        var vectorFunction = GetFunction(module, VectorCudaBlockCatalog.KernelEntryPoint, "cuModuleGetFunction(mathblocks_vector)");
        var vectorSplitFunction = GetFunction(module, VectorCudaBlockCatalog.SplitKernelEntryPoint, "cuModuleGetFunction(mathblocks_vector_split)");
        var complexFunction = GetFunction(module, ComplexCudaBlockCatalog.KernelEntryPoint, "cuModuleGetFunction(mathblocks_complex)");
        var matrixFunction = GetFunction(module, MatrixCudaBlockCatalog.KernelEntryPoint, "cuModuleGetFunction(mathblocks_matrix)");
        var probabilityFunction = GetFunction(module, ProbabilityCudaBlockCatalog.KernelEntryPoint, "cuModuleGetFunction(mathblocks_probability)");
        var sequencePathFunction = GetFunction(module, SequencePathCudaBlockCatalog.KernelEntryPoint, "cuModuleGetFunction(mathblocks_sequence_path)");
        var statisticsFunction = GetFunction(module, StatisticsCudaBlockCatalog.KernelEntryPoint, "cuModuleGetFunction(mathblocks_statistics)");
        var geometryFunction = GetFunction(module, GeometryCudaBlockCatalog.KernelEntryPoint, "cuModuleGetFunction(mathblocks_geometry)");
        var graphFunction = GetFunction(module, GraphCudaBlockCatalog.KernelEntryPoint, "cuModuleGetFunction(mathblocks_graph)");
        var advancedFunction = GetFunction(module, AdvancedCudaBlockCatalog.KernelEntryPoint, "cuModuleGetFunction(mathblocks_advanced)");
        var transportFunction = GetFunction(module, TransportCudaBlockCatalog.KernelEntryPoint, "cuModuleGetFunction(mathblocks_transport)");
        var windowFunction = GetFunction(module, WindowCudaBlockCatalog.KernelEntryPoint, "cuModuleGetFunction(mathblocks_window)");
        var windowHeadFunction = GetFunction(module, WindowCudaBlockCatalog.HeadKernelEntryPoint, "cuModuleGetFunction(mathblocks_window_head)");
        var elementwiseFunction = GetFunction(module, ElementwiseCudaBlockCatalog.KernelEntryPoint, "cuModuleGetFunction(mathblocks_elementwise)");
        MathBlocksCudaNative.ThrowIfFailed(
            MathBlocksCudaNative.cuModuleGetGlobal(
                out var countsPointer,
                out var countsBytes,
                module,
                MathBlockCudaDeviceModule.NonConvergenceCountsSymbol),
            "cuModuleGetGlobal(mathblocks_nonconvergence_counts)");
        MathBlocksCudaNative.ThrowIfFailed(
            MathBlocksCudaNative.cuModuleGetGlobal(
                out var limitsPointer,
                out var limitsBytes,
                module,
                MathBlockCudaDevicePrelude.RuntimeLimitsSymbol),
            "cuModuleGetGlobal(mathblocks_runtime_limits)");
        var state = new ModuleState(
            module,
            scalarFunction,
            vectorFunction,
            vectorSplitFunction,
            complexFunction,
            matrixFunction,
            probabilityFunction,
            sequencePathFunction,
            statisticsFunction,
            geometryFunction,
            graphFunction,
            advancedFunction,
            transportFunction,
            windowFunction,
            windowHeadFunction,
            elementwiseFunction,
            countsPointer,
            checked((int)countsBytes),
            limitsPointer,
            checked((int)limitsBytes));
        state.EnsureLimits(ordinal, RuntimeLimits.From(domainOptions));
        return state;
    }

    private static IntPtr GetFunction(IntPtr module, string entryPoint, string operation)
    {
        MathBlocksCudaNative.ThrowIfFailed(
            MathBlocksCudaNative.cuModuleGetFunction(out var function, module, entryPoint),
            operation);
        return function;
    }

    // A row-striped kernel (the window and elementwise families) takes its grid from the plan; the window kernel
    // also takes a fifth argument, the scratch values per thread. Every other kernel runs one block with four
    // arguments. SplitFunction, when set (the row-independent vector operations), is the kernel of the head, rows
    // and tail nodes of an operation too long for one block: it takes the phase as a fifth argument. HeadFunction, when
    // set (the window family), is the kernel of the one-block head node that writes the header before the rows node.
    [StructLayout(LayoutKind.Sequential)]
    public readonly record struct KernelBinding(
        IntPtr Function,
        int Opcode,
        uint BlockX,
        bool RowStriped = false,
        bool ScratchCapacityArgument = false,
        // UGG override: UGG7002
        // Why: the zero handle means that the binding has no such second kernel.
        IntPtr SplitFunction = default,
        // UGG override: UGG7002
        // Why: the zero handle means that the binding has no such second kernel.
        IntPtr HeadFunction = default);
    [StructLayout(LayoutKind.Sequential)]
    internal readonly record struct RuntimeLimits(
        int ExplicitSubsetSize,
        int StateCount,
        int GeneratedVectorLength,
        int SubmodularSetFunctionValues,
        int ShapleyCoalitionValues,
        int ChoquetPlayerCount,
        int MaximalMinorColumns,
        int TotallyNonnegativeSize,
        int MatrixSize,
        int IterationCount,
        int IncompleteBetaMaximumIterations,
        int IncompleteBetaToleranceBits,
        int IncompleteBetaPolicy,
        int MatrixExponentialTaylorTerms,
        int CubeRootNewtonSteps,
        int JacobiPolicy,
        int JacobiRotationMultiplier)
    {
        public static RuntimeLimits From(MathBlockDomainOptions domain) => new(
            domain.MaximumExplicitSubsetSize,
            domain.MaximumStateCount,
            domain.MaximumGeneratedVectorLength,
            domain.MaximumSubmodularSetFunctionValues,
            domain.MaximumShapleyCoalitionValues,
            domain.MaximumChoquetPlayerCount,
            domain.MaximumMaximalMinorColumns,
            domain.MaximumTotallyNonnegativeSize,
            domain.MaximumMatrixSize,
            domain.MaximumIterationCount,
            domain.IncompleteBetaMaximumIterations,
            BitConverter.SingleToInt32Bits(domain.IncompleteBetaTolerance),
            (int)domain.IncompleteBetaNonConvergence,
            domain.MatrixExponentialTaylorTerms,
            domain.CubeRootNewtonSteps,
            (int)domain.JacobiNonConvergence,
            domain.JacobiRotationMultiplier);
    }

    // CountsPointer and CountsBytes are the non-convergence counters (MathBlockCudaDeviceModule.NonConvergenceCountsSymbol) of the
    // module. CountsLock orders the zeroing, the launch and the read of one execution against another program's on this module.
    internal sealed record ModuleState(
        IntPtr Module,
        IntPtr ScalarFunction,
        IntPtr VectorFunction,
        IntPtr VectorSplitFunction,
        IntPtr ComplexFunction,
        IntPtr MatrixFunction,
        IntPtr ProbabilityFunction,
        IntPtr SequencePathFunction,
        IntPtr StatisticsFunction,
        IntPtr GeometryFunction,
        IntPtr GraphFunction,
        IntPtr AdvancedFunction,
        IntPtr TransportFunction,
        IntPtr WindowFunction,
        IntPtr WindowHeadFunction,
        IntPtr ElementwiseFunction,
        ulong CountsPointer,
        int CountsBytes,
        ulong LimitsPointer,
        int LimitsBytes)
    {
        private readonly Lock limitsLock = new();
        private RuntimeLimits currentLimits;
        private bool hasLimits;

        public Lock CountsLock { get; } = new();

        public unsafe void EnsureLimits(int ordinal, RuntimeLimits limits)
        {
            lock (limitsLock)
            {
                if (hasLimits && currentLimits.Equals(limits))
                    return;
                if (LimitsBytes != sizeof(RuntimeLimits))
                    throw new InvalidOperationException("CUDA runtime limits symbol size is inconsistent.");
                MathBlocksCudaNative.EnsureContext(ordinal);
                if (hasLimits)
                    MathBlocksCudaNative.ThrowIfFailed(MathBlocksCudaNative.cuCtxSynchronize(), "cuCtxSynchronize(mathblocks runtime limits)");
                var copy = limits;
                MathBlocksCudaNative.ThrowIfFailed(
                    MathBlocksCudaNative.cuMemcpyHtoD(LimitsPointer, (IntPtr)(&copy), new UIntPtr((uint)sizeof(RuntimeLimits))),
                    "cuMemcpyHtoD(mathblocks_runtime_limits)");
                currentLimits = limits;
                hasLimits = true;
            }
        }
    }
}
