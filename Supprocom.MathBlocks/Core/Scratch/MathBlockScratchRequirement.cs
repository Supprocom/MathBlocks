namespace Supprocom.MathBlocks;

// The working memory an operation needs, written once for both sides: the planner sizes a slot's scratch with it and the device dispatcher
// compares it with the size the slot holds. Plain static methods over integers, with no allocation, no collections and no generics, so one
// source serves CoreCLR and the device (the generator translates this file with the dispatcher).
//
// The unit is eight bytes, whatever the precision: the kernels keep 64-bit keys, edge descriptors, integers and values in the scratch, and none
// of these is larger than the unit its count is written for. The result is monotone in every argument, so a plan made from capacities covers
// every run whose counts are within them.
//
// Family and opcode are those of MathBlockCudaDeviceModule.GetOperation. firstCount, secondCount and thirdCount are the element counts of the
// first three inputs; rows and columns are those of the first input. An operation that is not listed needs none.
internal static class MathBlockScratchRequirement
{
    // UGG override: UGG7001
    // Why: the cases are the device families and their opcodes, and the factors are the layouts of the kernels that use the memory.
    internal static long Units(int family, int opcode, long firstCount, long secondCount, long thirdCount, long rows, long columns)
    {
        // Advanced
        if (family == 0)
        {
            if (opcode == 0 || opcode == 7 || opcode == 13 || opcode == 14 || opcode == 16)
                return firstCount;
            if (opcode == 9)
                return rows;
            if (opcode == 10 || opcode == 11)
                return firstCount * 3L;
            return 0L;
        }

        // Geometry
        if (family == 2)
        {
            if (opcode == 4)
                return firstCount * 8L;
            if (opcode == 5)
                return firstCount * firstCount + firstCount;
            if (opcode == 7)
                return firstCount * secondCount;
            if (opcode == 21)
                return firstCount * (firstCount - 1L) * 2L + firstCount * 2L;
            return 0L;
        }

        // Graph: rows is the vertex count and firstCount the edge count.
        if (family == 3)
        {
            if (opcode == 0)
                return rows > 1L ? rows * rows * 2L + rows * 2L : 0L;
            if (opcode == 2 || opcode == 7 || opcode == 9)
                return rows * 2L;
            if (opcode == 5)
                return rows > 1L ? 2L * (rows - 1L) * (rows - 1L) + 2L * (rows - 1L) : 0L;
            if (opcode == 8)
                return firstCount * 4L + rows * 2L;
            if (opcode == 11)
                return firstCount * 3L + 1L;
            if (opcode == 14)
                return rows;
            return 0L;
        }

        // Matrix
        if (family == 4)
        {
            if (opcode == 26 || opcode == 30 || opcode == 38)
                return firstCount;
            if (opcode == 29 || opcode == 33 || opcode == 40 || opcode == 41 || opcode == 43)
                return firstCount + rows * 2L;
            if (opcode == 28 || opcode == 32 || opcode == 37)
                return firstCount * 2L;
            if (opcode == 27 || opcode == 34)
                return firstCount * 3L;
            if (opcode == 35 || opcode == 36)
                return rows * 3L;
            if (opcode == 39)
                return firstCount * 10L;
            if (opcode == 42)
                return columns * columns * 2L + columns * 2L;
            return 0L;
        }

        // Probability
        if (family == 5)
        {
            if (opcode == 6)
                return firstCount * 3L;
            if (opcode == 10)
                return firstCount;
            if (opcode == 12)
                return rows + columns;
            if (opcode == 20)
                return firstCount + 1L;
            return 0L;
        }

        // SequencePath
        if (family == 7)
        {
            if (opcode == 11)
                return firstCount;
            if (opcode == 14)
                return 2L * (secondCount + 1L);
            if (opcode == 27)
                return columns * columns + columns * 2L;
            if (opcode == 28)
                return columns * 2L;
            if (opcode == 45 || opcode == 46)
                return firstCount + 1L;
            return 0L;
        }

        // Statistics
        if (family == 8)
            return opcode == 2 ? columns : 0L;

        // Transport
        if (family == 9)
        {
            // Two units per subset of the rows; a shape beyond the shift cannot be allocated.
            if (opcode == 3)
                return rows < 62L ? 2L << (int)rows : 9223372036854775807L;
            if (opcode == 6)
                return firstCount + rows + columns;
            if (opcode == 7)
                return firstCount * 3L;
            if (opcode == 8)
                return firstCount + thirdCount;
            return 0L;
        }

        // Vector
        if (family == 10)
        {
            if (opcode == 14)
                return firstCount;
            if (opcode == 43)
                return firstCount * 2L;
        }

        return 0L;
    }
}
