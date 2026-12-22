namespace Supprocom.MathBlocks.Cuda;

internal static class VectorCudaBlockCatalog
{
    public static string KernelEntryPoint => "mathblocks_vector";
    public static uint BlockSize => 128;

    // The kernel of the three phases of a split operation: head (1), rows (2) and tail (3), after
    // mathblocks_vector_phase in the device source.
    public static string SplitKernelEntryPoint => "mathblocks_vector_split";

    public const int HeadPhase = 1;
    public const int RowsPhase = 2;
    public const int TailPhase = 3;

    // The operations whose rows are independent of each other: each output row is a function of the inputs and of the
    // header (shape, counts, scalar arguments) alone, in the same arithmetic whichever thread computes it, so the rows
    // run on a grid sized from the row count. The validity of the result is only ever cleared by a row, and the
    // boolean reductions combine with exact integer atomics. Every other vector operation combines rows in an order
    // (sums, products, scans, norms, sorts, extremes, compaction) or writes one value, and stays on one block with its
    // order unchanged. The cases are those of mathblocks_vector_phase with a row loop.
    private static readonly HashSet<int> rowParallelOpcodes =
    [
        VectorAbsoluteV1BlockCuda.Feature.Opcode,
        VectorAddScalarV1BlockCuda.Feature.Opcode,
        VectorAddV1BlockCuda.Feature.Opcode,
        VectorAppendV1BlockCuda.Feature.Opcode,
        VectorConcatenateV1BlockCuda.Feature.Opcode,
        VectorDivideV1BlockCuda.Feature.Opcode,
        VectorEqualV1BlockCuda.Feature.Opcode,
        VectorExponentialV1BlockCuda.Feature.Opcode,
        VectorGatherV1BlockCuda.Feature.Opcode,
        VectorGreaterThanV1BlockCuda.Feature.Opcode,
        VectorLessThanV1BlockCuda.Feature.Opcode,
        VectorLinspaceV1BlockCuda.Feature.Opcode,
        VectorMultiplyV1BlockCuda.Feature.Opcode,
        VectorNaturalLogarithmV1BlockCuda.Feature.Opcode,
        VectorNormalizeL1V1BlockCuda.Feature.Opcode,
        VectorNormalizeL2V1BlockCuda.Feature.Opcode,
        VectorPositivePartV1BlockCuda.Feature.Opcode,
        VectorPowerV1BlockCuda.Feature.Opcode,
        VectorPrependV1BlockCuda.Feature.Opcode,
        VectorRankV1BlockCuda.Feature.Opcode,
        VectorRepeatV1BlockCuda.Feature.Opcode,
        VectorReverseV1BlockCuda.Feature.Opcode,
        VectorScaleV1BlockCuda.Feature.Opcode,
        VectorSelectV1BlockCuda.Feature.Opcode,
        VectorSignV1BlockCuda.Feature.Opcode,
        VectorSliceV1BlockCuda.Feature.Opcode,
        VectorSquareRootV1BlockCuda.Feature.Opcode,
        VectorSquareV1BlockCuda.Feature.Opcode,
        VectorSubtractV1BlockCuda.Feature.Opcode,
        BooleanVectorAllV1BlockCuda.Feature.Opcode,
        BooleanVectorAndV1BlockCuda.Feature.Opcode,
        BooleanVectorAnyV1BlockCuda.Feature.Opcode,
        BooleanVectorNotV1BlockCuda.Feature.Opcode,
        BooleanVectorOrV1BlockCuda.Feature.Opcode,
        BooleanVectorTrueCountV1BlockCuda.Feature.Opcode,
        BooleanVectorXorV1BlockCuda.Feature.Opcode,
    ];

    internal static bool IsRowParallel(int opcode) => rowParallelOpcodes.Contains(opcode);

    // The count of true rows is an integer sum in the counter of the output; its conversion to the float result needs
    // every row done, so it runs as a third node.
    internal static bool HasTail(int opcode) => opcode == BooleanVectorTrueCountV1BlockCuda.Feature.Opcode;

    // The rows a split operation strides over: the largest planned capacity of its output and its inputs, which no
    // count of any of its row loops exceeds. It depends on the plan only, never on the data.
    internal static int Rows(int outputCapacity, ReadOnlySpan<int> inputCapacities)
    {
        var rows = outputCapacity;
        foreach (ref readonly var capacity in inputCapacities)
            if (capacity > rows)
                rows = capacity;
        return rows;
    }

    // A split operation needs more than one block of rows; below that the single node is what runs today.
    internal static bool IsSplit(int opcode, int rows, int blockSize) => IsRowParallel(opcode) && rows > blockSize;

    // One thread per row in blocks of blockSize, at most maximumGridX blocks; the rows stripe over the grid beyond that.
    internal static int GridX(int rows, int blockSize, int maximumGridX) =>
        ElementwiseCudaBlockCatalog.GridXFor(rows, blockSize, maximumGridX);
}
