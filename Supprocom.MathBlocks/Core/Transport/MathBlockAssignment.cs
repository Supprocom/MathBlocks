namespace Supprocom.MathBlocks;

// The cheapest assignment of a different column to every row, by shortest augmenting paths with potentials (the Hungarian method), one source for
// CoreCLR and the card: rows^3 steps, and beside the costs six arrays of rows + 1 values. Every row is added by the cheapest path that ends at a free
// column, in the costs less the potentials of their row and column; among equal distances a free column comes first, then the lower one.
internal static unsafe class MathBlockAssignment
{
    private enum AssignmentScale
    {
        // A square matrix has fewer than 2^16 rows, and potentials and path lengths stay within a few times rows times the largest cost, so costs
        // below 2^64 keep them far below 2^128.
        HighExponent = 64
    }

    private enum FloatWorkArray
    {
        RowPotential = 0,
        ColumnPotential = 1,
        Distance = 2,
        Count = 3
    }

    private enum IntWorkArray
    {
        Matched = 0,
        Previous = 1,
        Taken = 2,
        Count = 3
    }

    public const int HighExponent = (int)AssignmentScale.HighExponent;

    // Six arrays of four-byte values per row are three units of eight bytes.
    public const int ScratchUnitsPerRow = (int)FloatWorkArray.Count;
    public const int ArraysPerRow = (int)FloatWorkArray.Count + (int)IntWorkArray.Count;

    private const int InfinityBits = 0x7f800000;

    // result[row] is the column of the row. The costs are the leading rows x rows values of a matrix with stride values in a row, taken times scale, a
    // power of two; floatWork holds 3 * (rows + 1) floats and intWork holds 3 * (rows + 1) ints. Row and column 0 stand for none, so rows and columns count from 1.
    public static void Assign([CudaReadOnly] float* cost, int rows, int stride, float scale, float* floatWork, int* intWork, float* result)
    {
        int length = rows + 1;
        float* rowPotential = floatWork;
        float* columnPotential = rowPotential + length;
        float* distance = columnPotential + length;
        // The row of each column, the column before each one on its path, and whether the path search has taken it.
        int* matched = intWork;
        int* previous = matched + length;
        int* taken = previous + length;
        for (int index = 0; index < length; index++)
        {
            rowPotential[index] = 0.0f;
            columnPotential[index] = 0.0f;
            matched[index] = 0;
        }

        for (int row = 1; row <= rows; row++)
        {
            matched[0] = row;
            int column = 0;
            for (int index = 0; index < length; index++)
            {
                distance[index] = System.BitConverter.Int32BitsToSingle(InfinityBits);
                previous[index] = 0;
                taken[index] = 0;
            }

            while (matched[column] != 0)
            {
                taken[column] = 1;
                int from = matched[column];
                float step = System.BitConverter.Int32BitsToSingle(InfinityBits);
                int next = 0;
                for (int other = 1; other < length; other++)
                {
                    if (taken[other] != 0)
                        continue;
                    float reduced = cost[(from - 1) * stride + other - 1] * scale - rowPotential[from] - columnPotential[other];
                    if (reduced < distance[other])
                    {
                        distance[other] = reduced;
                        previous[other] = column;
                    }

                    if (next == 0 || distance[other] < step || (distance[other] == step && matched[other] == 0 && matched[next] != 0))
                    {
                        step = distance[other];
                        next = other;
                    }
                }

                for (int other = 0; other < length; other++)
                {
                    if (taken[other] != 0)
                    {
                        rowPotential[matched[other]] += step;
                        columnPotential[other] -= step;
                    }
                    else
                    {
                        distance[other] -= step;
                    }
                }

                column = next;
            }

            while (column != 0)
            {
                int before = previous[column];
                matched[column] = matched[before];
                column = before;
            }
        }

        for (int column = 1; column < length; column++)
            result[matched[column] - 1] = column - 1;
    }
}
