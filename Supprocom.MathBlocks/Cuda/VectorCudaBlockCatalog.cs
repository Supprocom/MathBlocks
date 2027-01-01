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
        VectorMathBlocks.VectorAbsoluteV1.Opcode,
        VectorMathBlocks.VectorAddScalarV1.Opcode,
        VectorMathBlocks.VectorAddV1.Opcode,
        StructuralMathBlocks.VectorAppendV1.Opcode,
        VectorMathBlocks.VectorConcatenateV1.Opcode,
        VectorMathBlocks.VectorDivideV1.Opcode,
        VectorMathBlocks.VectorEqualV1.Opcode,
        VectorMathBlocks.VectorExponentialV1.Opcode,
        StructuralMathBlocks.VectorGatherV1.Opcode,
        VectorMathBlocks.VectorGreaterThanV1.Opcode,
        VectorMathBlocks.VectorLessThanV1.Opcode,
        VectorMathBlocks.VectorLinspaceV1.Opcode,
        VectorMathBlocks.VectorMultiplyV1.Opcode,
        VectorMathBlocks.VectorNaturalLogarithmV1.Opcode,
        VectorMathBlocks.VectorNormalizeL1V1.Opcode,
        VectorMathBlocks.VectorNormalizeL2V1.Opcode,
        VectorMathBlocks.VectorPositivePartV1.Opcode,
        VectorMathBlocks.VectorPowerV1.Opcode,
        StructuralMathBlocks.VectorPrependV1.Opcode,
        VectorMathBlocks.VectorRankV1.Opcode,
        VectorMathBlocks.VectorRepeatV1.Opcode,
        VectorMathBlocks.VectorReverseV1.Opcode,
        VectorMathBlocks.VectorScaleV1.Opcode,
        VectorMathBlocks.VectorSelectV1.Opcode,
        VectorMathBlocks.VectorSignV1.Opcode,
        VectorMathBlocks.VectorSliceV1.Opcode,
        VectorMathBlocks.VectorSquareRootV1.Opcode,
        VectorMathBlocks.VectorSquareV1.Opcode,
        VectorMathBlocks.VectorSubtractV1.Opcode,
        StructuralMathBlocks.BooleanVectorAllV1.Opcode,
        VectorMathBlocks.BooleanVectorAndV1.Opcode,
        StructuralMathBlocks.BooleanVectorAnyV1.Opcode,
        VectorMathBlocks.BooleanVectorNotV1.Opcode,
        VectorMathBlocks.BooleanVectorOrV1.Opcode,
        StructuralMathBlocks.BooleanVectorTrueCountV1.Opcode,
        VectorMathBlocks.BooleanVectorXorV1.Opcode,
    ];

    internal static bool IsRowParallel(int opcode) => rowParallelOpcodes.Contains(opcode);

    // The count of true rows is an integer sum in the counter of the output; its conversion to the float result needs
    // every row done, so it runs as a third node.
    internal static bool HasTail(int opcode) => opcode == StructuralMathBlocks.BooleanVectorTrueCountV1.Opcode;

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
