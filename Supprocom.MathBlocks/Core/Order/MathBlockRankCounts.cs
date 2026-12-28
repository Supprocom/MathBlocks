namespace Supprocom.MathBlocks;

// Average ranks in a window from bit rows shared over a group of positions. For a member of the group, the set Less holds the
// positions whose value is below its value and the set LessEqual those not above it, one bit per position. Twice its average rank
// among the positions of a window is |window and Less| + |window and LessEqual| + 1, a whole number. Each 32-bit word of the two
// sets carries the number of bits of both before it, so the count of a window takes the same few steps at every width. Plain
// static methods over pointers, one source for CoreCLR and the device.
internal static unsafe class MathBlockRankCounts
{
    // UGG override: UGG7001
    // Why: each word position of a member's rows stores three words: Less, LessEqual and the running count.
    internal const int Entry = 3;

    // UGG override: UGG7001
    // Why: fixed 512 KiB (2^17 words) scratch budget per block for member rank-count tables, unless fewer members would not fill the block.
    private const long TableWords = 1L << 17;

    // The words of one set over size positions, one past the last full word so that the end of the group has a word.
    internal static int Words(int size) => size / 32 + 1;

    // The positions of the sorted order between two stored sets. It grows with the group, which keeps the stored sets linear.
    internal static int Stride(int size)
    {
        int stride = (size / 64 + 31) / 32 * 32;
        // UGG override: UGG7001
        // Why: stored bit-set stride is aligned to whole 32-bit words, so the minimum positive stride is one word (32 positions).
        return stride < 32 ? 32 : stride;
    }

    // The words of one series' stored sets: the positions of sorted rank below 0, Stride, 2 * Stride, ...
    internal static long StoredWords(int size) => (long)(size / Stride(size) + 1) * Words(size);

    // The words before the tables: the sort of both series (which leaves ranks and sorted values), the position of every rank of
    // both, and the stored sets of both.
    internal static long FixedWords(int size) => 6L * size + 2L * size + 2L * StoredWords(size);

    // The words one member takes in the tables, both series.
    internal static long MemberWords(int size) => 2L * Entry * Words(size);

    // One thread's share of a block's scratch in 4-byte values, an even number, for a block of lanes threads and lanes window
    // ends of a series of rows values.
    internal static long ScratchValues(long rows, long width, int lanes)
    {
        long longest = (long)lanes + width - 1L;
        longest = rows < longest ? rows : longest;
        int size = longest > int.MaxValue / 64 ? int.MaxValue / 64 : (int)longest;
        // The stored sets counted at their most (StoredWords varies with the stride and peaks at 66 sets for size 2080..2111)
        // and the tables at TableWords, or one member for every thread when that is more, never more than the whole group:
        // the plan does not shrink as the width grows.
        long every = size * MemberWords(size);
        long least = (size < lanes ? size : lanes) * MemberWords(size);
        long tables = least > TableWords ? least : TableWords;
        tables = tables > every ? every : tables;
        long most = size / 32 + 1;
        // UGG override: UGG7001
        // Why: size / Stride(size) + 1 attains its exact maximum of 66 stored sets on size 2080..2111 (stride 32).
        most = most > 66L ? 66L : most;
        long words = 8L * size + 2L * most * Words(size) + tables;
        long values = (words + lanes - 1L) / lanes;
        return (values + 1L) / 2L * 2L;
    }

    // The word of the stored sets of the positions 32 * word .. 32 * word + 31 whose rank is below bound.
    internal static uint Below(int* rank, int size, int word, int bound)
    {
        uint bits = 0u;
        int first = 32 * word;
        // UGG override: UGG7001
        // Why: each packed uint bit-set entry holds 32 bits, one per position in the word.
        for (int bit = 0; bit < 32 && first + bit < size; bit++)
            bits |= rank[first + bit] < bound ? 1u << bit : 0u;
        return bits;
    }

    // The first rank whose sorted value is not below value, or (after) not equal to or below it.
    internal static int Bound(float* sorted, int size, float value, bool after)
    {
        int low = 0;
        int high = size;
        while (low < high)
        {
            int probe = low + (high - low) / 2;
            if (sorted[probe] < value || (after && sorted[probe] == value))
                low = probe + 1;
            else
                high = probe;
        }
        return low;
    }

    // Writes the set of the positions of rank below bound into table[Entry * word]: the stored set at or before bound, then one
    // bit for every rank from there on.
    private static void Set(uint* stored, int* order, int size, int bound, uint* table)
    {
        int words = Words(size);
        int stride = Stride(size);
        uint* from = stored + (bound / stride) * words;
        for (int word = 0; word < words; word++)
            table[Entry * word] = from[word];
        for (int rank = bound / stride * stride; rank < bound; rank++)
        {
            int position = order[rank];
            table[Entry * (position >> 5)] |= 1u << (position & 31);
        }
    }

    // The rows of one member, the position whose sorted rank is rank.
    internal static void Member(float* sorted, int* order, uint* stored, int size, int rank, uint* table)
    {
        float value = sorted[rank];
        Set(stored, order, size, Bound(sorted, size, value, false), table);
        Set(stored, order, size, Bound(sorted, size, value, true), table + 1);
        int words = Words(size);
        int running = 0;
        for (int word = 0; word < words; word++)
        {
            table[Entry * word + 2] = (uint)running;
            running += MathBlockBitCount.Of(table[Entry * word]) + MathBlockBitCount.Of(table[Entry * word + 1]);
        }
    }

    // |positions below end and Less| + |positions below end and LessEqual|.
    private static int Before(uint* table, int end)
    {
        uint* entry = table + Entry * (end >> 5);
        uint mask = (1u << (end & 31)) - 1u;
        return (int)entry[2] + MathBlockBitCount.Of(entry[0] & mask) + MathBlockBitCount.Of(entry[1] & mask);
    }

    // Twice the average rank of the member among the positions start .. start + width - 1.
    internal static int DoubledRank(uint* table, int start, int width) => Before(table, start + width) - Before(table, start) + 1;
}
