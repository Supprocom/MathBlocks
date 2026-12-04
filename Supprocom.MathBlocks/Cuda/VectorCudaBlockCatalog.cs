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
    internal static bool IsRowParallel(int opcode) => opcode switch
    {
        0 or 1 or 2 or 3 or 6 or 9 or 11 or 12 or 13 or 15 or 20 or 21 or 26 or 27 or 28 or 29 or 31 or 32 or 33 or 36
            or 37 or 38 or 39 or 40 or 41 or 42 or 44 or 45 or 47 or 50 or 51 or 52 or 53 or 54 or 55 or 57 => true,
        _ => false
    };

    // The count of true rows is an integer sum in the counter of the output; its conversion to the float result needs
    // every row done, so it runs as a third node.
    internal static bool HasTail(int opcode) => opcode == 55;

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
