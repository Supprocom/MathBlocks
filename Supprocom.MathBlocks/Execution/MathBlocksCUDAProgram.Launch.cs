using System.Runtime.InteropServices;

namespace Supprocom.MathBlocks.Cuda;

// Launch: the grid, the kernel binding and the window launch geometry of every operation node.
public sealed partial class MathBlocksCUDAProgram
{
    // UGG override: UGG7001
    // Why: a launch has at least one block (1), even when the budget holds less than one.
    private const int FewestBlocks = 1;

    // A row-striped kernel: the window launch below, or one thread per elementwise row in blocks of the block size, with the
    // rows striped over at most MaximumGridX blocks and no scratch.

    // UGG override: UGG7002
    // Why: 0 means no device multiprocessor count was supplied, so order-statistic launches fall back to row-based block sizing.
    private static RowStripedPlan ResolveRowStripedLaunch(
        MathBlockProgramNode node,
        MathBlockCudaPayloadLayout payloadLayout,
        MathBlocksCudaOptions options,
        bool enforceWindowBudget,
        MathBlockPrecision precision,
        int multiprocessorCount = 0)
    {
        if (!ElementwiseCudaBlockCatalog.IsElementwiseIdentity(node.OperationIdentity))
            return ResolveWindowLaunch(node, payloadLayout, options, enforceWindowBudget, precision, multiprocessorCount);
        var gridX = ElementwiseCudaBlockCatalog.GridXFor(
            payloadLayout.Capacities[node.Index], options.BlockSize, options.MaximumGridX, out var wanted);
        return new RowStripedPlan(
            new WindowLaunch(gridX, 0, 0),
            wanted,
            0L,
            gridX < wanted ? ClampedByMaximumGridX : null);
    }

    // The rows of a split vector operation, or 0 when the operation stays one node: the row-independent vector
    // operations (VectorCudaBlockCatalog.IsRowParallel) with more rows than one block. The rows are the planned
    // capacities, so the grid depends on the plan and never on the data.
    private static int ResolveSplitRows(
        MathBlockProgramNode node,
        MathBlocksCudaKernelModule.KernelBinding kernel,
        MathBlockCudaPayloadLayout payloadLayout,
        MathBlocksCudaOptions options)
    {
        if (kernel.SplitFunction == IntPtr.Zero)
            return 0;
        return ResolveVectorRows(node, kernel.Opcode, payloadLayout, options.BlockSize);
    }

    private static int ResolveVectorRows(
        MathBlockProgramNode node,
        int opcode,
        MathBlockCudaPayloadLayout payloadLayout,
        int blockSize)
    {
        var inputCapacities = new int[node.Inputs.Count];
        for (var index = 0; index < inputCapacities.Length; index++)
            inputCapacities[index] = payloadLayout.Capacities[node.Inputs[index]];
        var rows = VectorCudaBlockCatalog.Rows(payloadLayout.Capacities[node.Index], inputCapacities);
        return VectorCudaBlockCatalog.IsSplit(opcode, rows, blockSize) ? rows : 0;
    }

    // One kernel node of the program graph; its arguments are kept alive with the program. The fifth argument (the
    // scratch values of a window kernel, the phase of a split vector kernel) is passed when it is not null.
    private static IntPtr AddKernelNode(
        IntPtr graph,
        IntPtr function,
        uint gridX,
        uint blockX,
        int opcode,
        ulong inputPointers,
        int inputCount,
        ulong output,
        int? fifthArgument,
        IntPtr[] dependencies,
        List<KernelArgumentStorage> arguments,
        string? identity)
    {
        var storage = new KernelArgumentStorage(opcode, inputPointers, inputCount, output, fifthArgument);
        arguments.Add(storage);
        var parameters = new MathBlocksCudaNative.KernelNodeParameters
        {
            Function = function,
            GridX = gridX,
            GridY = 1,
            GridZ = 1,
            BlockX = blockX,
            BlockY = 1,
            BlockZ = 1,
            KernelParameters = storage.PointerArray
        };
        MathBlocksCudaNative.ThrowIfFailed(
            MathBlocksCudaNative.cuGraphAddKernelNode(
                out var node,
                graph,
                dependencies.Length == 0 ? null : dependencies,
                new UIntPtr((uint)dependencies.Length),
                ref parameters),
            $"cuGraphAddKernelNode({identity})");
        return node;
    }

    // A window kernel runs GridX blocks of the block size over the rows, one row or one block of rows per thread
    // (WindowCudaBlockCatalog.PlannedRowsPerThread). Each thread owns ScratchCapacity values for the planned width, so
    // ScratchBytes = ScratchCapacity * ElementBytes * threads (4 in Single, 8 in Double). The width is the exact width input (a constant or prototype);
    // without one, the series length bounds the width of the O(w) sources. The grid is the smaller of the blocks
    // the rows need (WantedBlocks), MaximumGridX, and the blocks whose slices fit the scratch budget, and at least one
    // block. With enforceWindowBudget a budget below one block is an error. A masked launch that packs its present values
    // (WindowCudaBlockCatalog.PackedScratchValues) has one scratch whatever its grid, and ScratchCapacity counts all of it.

    // UGG override: UGG7002
    // Why: 0 means no device multiprocessor count was supplied, so order-statistic launches fall back to row-based block sizing.
    internal static RowStripedPlan ResolveWindowLaunch(
        MathBlockProgramNode node,
        MathBlockCudaPayloadLayout payloadLayout,
        MathBlocksCudaOptions options,
        bool enforceWindowBudget,
        MathBlockPrecision precision = MathBlockPrecision.Single,
        int multiprocessorCount = 0)
    {
        var identity = node.RequiredOperationIdentity;
        // One window scratch element is one number of the precision.
        var elementBytes = MathBlockElementLayout.For(precision).ElementBytes;
        var source = WindowCudaBlockCatalog.Resolve(identity).Opcode / 2;
        var rows = (long)payloadLayout.Capacities[node.Index];
        long width;
        long? plannedWidth = null;
        if (payloadLayout.ExactValues[node.Inputs[ResolveWindowWidthInput(node)]] is { } widthValue &&
            widthValue.Type.Kind == MathBlockValueKind.Scalar)
        {
            var exact = widthValue.AsScalar();
            width = exact >= MathBlockBounds.UnitMinimum && exact <= int.MaxValue && exact == Math.Truncate(exact) ? (long)exact : 0L;
            plannedWidth = width;
        }
        else
        {
            width = rows;
        }
        var blockSize = (long)options.BlockSize;
        var rowsPerThread = WindowCudaBlockCatalog.PlannedRowsPerThread(source, plannedWidth, rows, options.BlockSize);
        var threads = (rows + rowsPerThread - 1L) / rowsPerThread;
        var wantedBlocks = multiprocessorCount > 0 && WindowCudaBlockCatalog.IsOrderStatisticSource(source)
            ? WindowCudaBlockCatalog.OrderStatisticDeviceBlocks(rows, plannedWidth, blockSize, multiprocessorCount)
            : threads <= blockSize ? 1L : (threads + blockSize - 1L) / blockSize;
        var rowBlocks = wantedBlocks;
        if (rowBlocks > options.MaximumGridX)
            rowBlocks = options.MaximumGridX;
        var perThread = WindowCudaBlockCatalog.BlockScratchDoubles(source, width, options.BlockSize, rows);
        // A masked launch that packs its present values has one scratch for all its blocks, planned as that of one block.
        var packed = WindowCudaBlockCatalog.PackedScratchValues(source, rows);
        if (packed != 0L)
            perThread = (packed + blockSize - 1L) / blockSize;
        if (perThread == 0L)
            return new RowStripedPlan(
                new WindowLaunch((int)rowBlocks, 0, 0),
                wantedBlocks,
                0L,
                rowBlocks < wantedBlocks ? ClampedByMaximumGridX : null);
        if (perThread > int.MaxValue / (elementBytes * blockSize))
        {
            throw new InvalidOperationException(string.Create(
                System.Globalization.CultureInfo.InvariantCulture,
                $"{identity}: CUDA supports widths of at most {WindowCudaBlockCatalog.MaximumWidth(source, options.BlockSize, precision):N0} for this operation (scratch byte count); got {width:N0}."));
        }
        var blockBytes = perThread * elementBytes * blockSize;
        if (enforceWindowBudget)
            MathBlocksCudaOptionsValidator.ValidateWindowBudget(options, identity, perThread, blockBytes);
        if (packed != 0L)
        {
            return new RowStripedPlan(
                new WindowLaunch((int)rowBlocks, (int)(perThread * blockSize), (int)blockBytes),
                wantedBlocks,
                blockBytes,
                rowBlocks < wantedBlocks ? ClampedByMaximumGridX : null);
        }
        var budgetBlocks = options.WindowScratchBudgetBytes / blockBytes;
        var gridX = budgetBlocks < FewestBlocks ? FewestBlocks : budgetBlocks < rowBlocks ? budgetBlocks : rowBlocks;
        var bytes = blockBytes * gridX;
        var clampedBy = gridX >= wantedBlocks
            ? null
            : budgetBlocks < rowBlocks ? ClampedByWindowScratchBudgetBytes : ClampedByMaximumGridX;
        return new RowStripedPlan(
            new WindowLaunch((int)gridX, (int)perThread, (int)bytes),
            wantedBlocks,
            blockBytes,
            clampedBy);
    }

    private const string ClampedByMaximumGridX = nameof(MathBlocksCudaOptions.MaximumGridX);
    private const string ClampedByWindowScratchBudgetBytes = nameof(MathBlocksCudaOptions.WindowScratchBudgetBytes);

    // One row-striped launch with what the CompileWithOptions launch geometry reports: the blocks the rows call for before any
    // clamp, the scratch bytes of one block, and the option that reduced the grid.
    internal readonly record struct RowStripedPlan(WindowLaunch Launch, long WantedBlocks, long ScratchBytesPerBlock, string? ClampedBy);

    // The launch geometry of every operation node that runs: one block of the block size for a family kernel (one thread for the
    // scalar family), the row-striped plan for the window and elementwise kernels.

    // UGG override: UGG7002
    // Why: 0 means no device multiprocessor count was supplied, so row-striped launches fall back to row-based block sizing.
    private static List<MathBlockCudaLaunch> ResolveLaunches(
        MathBlockProgram program,
        MathBlockCudaPayloadLayout payloadLayout,
        int[] scratchSizes,
        MathBlocksCudaOptions options,
        bool enforceWindowBudget,
        MathBlockPrecision precision,
        int multiprocessorCount = 0)
    {
        var result = new List<MathBlockCudaLaunch>();
        foreach (var node in program.PlanNodes)
        {
            if (node.Kind != MathBlockProgramNodeKind.Operation || payloadLayout.AlwaysInvalid[node.Index])
                continue;
            var identity = node.RequiredOperationIdentity;
            var family = MathBlockCudaFeatureIndex.Resolve(identity).Family;
            if (family is MathBlockCudaFamily.Window or MathBlockCudaFamily.Elementwise)
            {
                var plan = ResolveRowStripedLaunch(node, payloadLayout, options, enforceWindowBudget, precision, multiprocessorCount);
                result.Add(new MathBlockCudaLaunch(
                    identity,
                    node.Index,
                    plan.Launch.GridX,
                    options.BlockSize,
                    plan.ScratchBytesPerBlock,
                    plan.WantedBlocks,
                    plan.ClampedBy));
            }
            else
            {
                // A split vector operation reports the grid of its rows node.
                var splitRows = family == MathBlockCudaFamily.Vector
                    ? ResolveVectorRows(node, MathBlockCudaFeatureIndex.Resolve(identity).Opcode, payloadLayout, options.BlockSize)
                    : 0;
                // No split rows ask for one block, which nothing clamps.
                var blocks = ElementwiseCudaBlockCatalog.GridXFor(splitRows, options.BlockSize, options.MaximumGridX, out var wanted);
                var clampedBy = blocks < wanted ? ClampedByMaximumGridX : null;
                result.Add(new MathBlockCudaLaunch(
                    identity,
                    node.Index,
                    blocks,
                    family == MathBlockCudaFamily.Scalar ? 1 : options.BlockSize,
                    scratchSizes[node.Index],
                    wanted,
                    clampedBy));
            }
        }
        return result;
    }

    // The kernel of every operation node that runs, for the block size, each checked against its own thread limit.
    private static MathBlocksCudaKernelModule.KernelBinding[] ResolveKernels(
        MathBlockProgram program,
        MathBlockCudaPayloadLayout payloadLayout,
        MathBlocksCudaOptions options,
        MathBlockDomainOptions domainOptions)
    {
        var kernels = new MathBlocksCudaKernelModule.KernelBinding[program.PlanNodes.Count];
        var maximums = new Dictionary<IntPtr, int>();
        foreach (var node in program.PlanNodes)
        {
            if (node.Kind != MathBlockProgramNodeKind.Operation || payloadLayout.AlwaysInvalid[node.Index])
                continue;
            var kernel = MathBlocksCudaKernelModule.Resolve(node.RequiredOperationIdentity, options.BlockSize, options.DeviceOrdinal, domainOptions);
            kernels[node.Index] = kernel;
            if (kernel.BlockX == MathBlockCudaOperationContract.SingleThreadBlockSize && options.BlockSize != MathBlockCudaOperationContract.SingleThreadBlockSize)
                continue;
            foreach (var function in kernel.SplitFunction != IntPtr.Zero
                ? new[] { kernel.Function, kernel.SplitFunction }
                : kernel.HeadFunction != IntPtr.Zero
                    ? new[] { kernel.Function, kernel.HeadFunction }
                    : new[] { kernel.Function })
            {
                if (!maximums.TryGetValue(function, out var maximum))
                {
                    maximum = MathBlocksCudaNative.GetKernelMaximumThreadsPerBlock(function);
                    maximums.Add(function, maximum);
                }
                MathBlocksCudaOptionsValidator.ValidateKernel(
                    options.BlockSize,
                    maximum,
                    nameof(MathBlocksCudaOptions.BlockSize),
                    MathBlockCudaFeatureIndex.Resolve(node.RequiredOperationIdentity).Family.ToString(),
                    node.RequiredOperationIdentity);
            }
        }
        return kernels;
    }

    // The width follows the source inputs: second to last for a form (fill is last), last for a sibling. A masked form has the
    // maximum missing between the width and the fill, so its width is third to last (a masked sibling: second to last).
    private static int ResolveWindowWidthInput(MathBlockProgramNode node)
    {
        var opcode = WindowCudaBlockCatalog.Resolve(node.RequiredOperationIdentity).Opcode;
        var sibling = opcode % 2 != 0;
        if (opcode >= WindowCudaBlockCatalog.MaskedFirstOpcode)
            return node.Inputs.Count - (sibling ? 2 : 3);
        return node.Inputs.Count - (sibling ? 1 : 2);
    }

    private static bool WindowSeriesLengthsDiffer(
        MathBlockType[] inputTypes,
        int[] inputShapeRows)
    {
        var rows = -1;
        for (var index = 0; index < inputTypes.Length; index++)
        {
            if (inputTypes[index].Kind is not (MathBlockValueKind.Vector or MathBlockValueKind.BooleanVector))
                continue;
            if (rows < 0)
                rows = inputShapeRows[index];
            else if (rows != inputShapeRows[index])
                return true;
        }
        return false;
    }

    [StructLayout(LayoutKind.Sequential)]
    internal readonly record struct WindowLaunch(int GridX, int ScratchCapacity, int ScratchBytes);

    // The scratch of sequence.rolling-median and rolling-quantile: that of one block of 128 threads of the order-statistic
    // windows (MathBlockOrderStatistic.PoolBytes), whose groups are at most the input's rows.
    internal static int ResolveRollingOrderStatisticScratchBytes(int inputCount, int windowWidth)
    {
        if (inputCount <= 0 || windowWidth <= 0)
            return 0;
        if (windowWidth > inputCount)
        {
            throw new InvalidOperationException(
                "CUDA rolling window shape exceeds its input.");
        }
        var bytes = MathBlockOrderStatistic.PoolBytes(inputCount, windowWidth, MathBlockCudaDeviceModule.VirtualLaneCount);
        if (bytes > int.MaxValue)
        {
            throw new InvalidOperationException(
                "CUDA rolling order-statistic scratch exceeds the supported resource range.");
        }
        return (int)bytes;
    }
}
