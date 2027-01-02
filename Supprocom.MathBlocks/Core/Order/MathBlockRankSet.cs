namespace Supprocom.MathBlocks;

// A set of the ranks 0 .. capacity - 1: one bit per rank, the number of members per block of 8 words (512 ranks) and per
// 32 such blocks (16,384 ranks), so that the k-th smallest member is found by walking counts and at most 8 words. Two levels
// of bits above the words (one bit for each word that holds a member, and one for each word of that level that is not 0) lead
// from a member to the next one over an empty stretch without reading it.
// Plain static methods over pointers, one source for CoreCLR and the device. The ranks are those of the values of a group
// sorted by (value, position), so a window over the group is a set of ranks and its order statistics are members by index.
//
// The caller owns two arrays: words, WordCount(capacity) 64-bit words (the PlainWordCount words of the ranks, then the two
// levels), and counts, CountLength(capacity) ints (the coarse counts, then the block counts). Every call on a set takes the
// capacity it was cleared with. Build: Clear, then Add each rank. Slide: Remove the leaving rank, Add the
// entering one. Kth takes 0 <= k < the number of members. A rank is in the set at most once.
internal static unsafe class MathBlockRankSet
{
    internal static int PlainWordCount(int capacity) => (capacity + 63) >> 6;

    // The words of the first level, one bit per plain word.
    private static int SummaryCount(int capacity) => (capacity + 4095) >> 12;

    internal static long WordCount(long capacity) =>
        ((capacity + 63L) >> 6) + ((capacity + 4095L) >> 12) + ((capacity + 262143L) >> 18);

    internal static int CoarseLength(int capacity) => (capacity + 16383) >> 14;

    internal static long CountLength(long capacity) => ((capacity + 16383L) >> 14) + ((capacity + 511L) >> 9);

    internal static void Clear(ulong* words, int* counts, int capacity)
    {
        var wordCount = (int)WordCount(capacity);
        for (var index = 0; index < wordCount; index++)
            words[index] = 0UL;
        if (counts == null)
            return;
        var countLength = (int)CountLength(capacity);
        for (var index = 0; index < countLength; index++)
            counts[index] = 0;
    }

    internal static void Add(ulong* words, int* counts, int capacity, int rank)
    {
        var word = rank >> 6;
        if (words[word] == 0UL)
        {
            var summary = PlainWordCount(capacity);
            words[summary + (word >> 6)] |= 1UL << (word & 63);
            words[summary + SummaryCount(capacity) + (word >> 12)] |= 1UL << ((word >> 6) & 63);
        }
        words[word] |= 1UL << (rank & 63);
        if (counts == null)
            return;
        counts[rank >> 14]++;
        counts[CoarseLength(capacity) + (rank >> 9)]++;
    }

    internal static void Remove(ulong* words, int* counts, int capacity, int rank)
    {
        var word = rank >> 6;
        words[word] &= ~(1UL << (rank & 63));
        if (words[word] == 0UL)
        {
            var summary = PlainWordCount(capacity);
            var at = summary + (word >> 6);
            words[at] &= ~(1UL << (word & 63));
            if (words[at] == 0UL)
                words[summary + SummaryCount(capacity) + (word >> 12)] &= ~(1UL << ((word >> 6) & 63));
        }
        if (counts == null)
            return;
        counts[rank >> 14]--;
        counts[CoarseLength(capacity) + (rank >> 9)]--;
    }

    // The rank of the k-th smallest member, k from 0. When counts is null, walks words from 0.
    internal static int Kth(ulong* words, int* counts, int capacity, int k)
    {
        var word = 0;
        if (counts != null)
        {
            var coarse = 0;
            while (k >= counts[coarse])
            {
                k -= counts[coarse];
                coarse++;
            }
            var blocks = counts + CoarseLength(capacity);
            var block = coarse << 5;
            while (k >= blocks[block])
            {
                k -= blocks[block];
                block++;
            }
            word = block << 3;
        }
        var members = MathBlockBitCount.Of(words[word]);
        while (k >= members)
        {
            k -= members;
            word++;
            members = MathBlockBitCount.Of(words[word]);
        }
        var bits = words[word];
        var position = 0;
        var part = (uint)bits;
        var below = MathBlockBitCount.Of(part);
        if (k >= below)
        {
            k -= below;
            position = 32;
            part = (uint)(bits >> 32);
        }
        return (word << 6) + position + SelectBit32(part, k);
    }

    // The bit position (0 .. 31) of the k-th set bit in part, which must exist.
    private static int SelectBit32(uint part, int k)
    {
        var position = 0;
        var below = MathBlockBitCount.Of(part & 0xffffu);
        if (k >= below)
        {
            k -= below;
            position += 16;
            part >>= 16;
        }
        below = MathBlockBitCount.Of(part & 0xffu);
        if (k >= below)
        {
            k -= below;
            position += 8;
            part >>= 8;
        }
        below = MathBlockBitCount.Of(part & 0xfu);
        if (k >= below)
        {
            k -= below;
            position += 4;
            part >>= 4;
        }
        below = MathBlockBitCount.Of(part & 0x3u);
        if (k >= below)
        {
            k -= below;
            position += 2;
            part >>= 2;
        }
        below = (int)(part & 1u);
        if (k >= below)
            position += 1;
        return position;
    }

    // The smallest member above rank, which must exist.
    internal static int Next(ulong* words, int capacity, int rank)
    {
        var word = rank >> 6;
        var bits = words[word] & (~1UL << (rank & 63));
        if (bits == 0UL)
        {
            word = NextWord(words, capacity, word);
            bits = words[word];
        }
        return (word << 6) + Lowest(bits);
    }

    // The largest member below rank, which must exist.
    internal static int Previous(ulong* words, int capacity, int rank)
    {
        var word = rank >> 6;
        var bits = words[word] & ((1UL << (rank & 63)) - 1UL);
        if (bits == 0UL)
        {
            word = PreviousWord(words, capacity, word);
            bits = words[word];
        }
        return (word << 6) + Highest(bits);
    }

    // The count-th member above rank, which must exist; rank itself for count 0. Whole words are passed by their bit counts,
    // empty ones by the levels.
    internal static int Advance(ulong* words, int capacity, int rank, int count)
    {
        if (count == 0)
            return rank;
        var word = rank >> 6;
        var bits = words[word] & (~1UL << (rank & 63));
        var members = MathBlockBitCount.Of(bits);
        while (count > members)
        {
            count -= members;
            word = NextWord(words, capacity, word);
            bits = words[word];
            members = MathBlockBitCount.Of(bits);
        }
        return (word << 6) + Kth(&bits, null, 0, count - 1);
    }

    // The count-th member below rank, which must exist; rank itself for count 0.
    internal static int Retreat(ulong* words, int capacity, int rank, int count)
    {
        if (count == 0)
            return rank;
        var word = rank >> 6;
        var bits = words[word] & ((1UL << (rank & 63)) - 1UL);
        var members = MathBlockBitCount.Of(bits);
        while (count > members)
        {
            count -= members;
            word = PreviousWord(words, capacity, word);
            bits = words[word];
            members = MathBlockBitCount.Of(bits);
        }
        return (word << 6) + Kth(&bits, null, 0, members - count);
    }

    // The first word above word that holds a member, which must exist: by the first level's word, else by the second level
    // from its word on.
    private static int NextWord(ulong* words, int capacity, int word)
    {
        var summary = PlainWordCount(capacity);
        var at = word >> 6;
        var bits = words[summary + at] & (~1UL << (word & 63));
        if (bits == 0UL)
        {
            var top = summary + SummaryCount(capacity);
            var high = at >> 6;
            var above = words[top + high] & (~1UL << (at & 63));
            while (above == 0UL)
            {
                high++;
                above = words[top + high];
            }
            at = (high << 6) + Lowest(above);
            bits = words[summary + at];
        }
        return (at << 6) + Lowest(bits);
    }

    // The last word below word that holds a member, which must exist.
    private static int PreviousWord(ulong* words, int capacity, int word)
    {
        var summary = PlainWordCount(capacity);
        var at = word >> 6;
        var bits = words[summary + at] & ((1UL << (word & 63)) - 1UL);
        if (bits == 0UL)
        {
            var top = summary + SummaryCount(capacity);
            var high = at >> 6;
            var below = words[top + high] & ((1UL << (at & 63)) - 1UL);
            while (below == 0UL)
            {
                high--;
                below = words[top + high];
            }
            at = (high << 6) + Highest(below);
            bits = words[summary + at];
        }
        return (at << 6) + Highest(bits);
    }

    // The place of the lowest and of the highest set bit of a word that is not 0.
    private static int Lowest(ulong bits) => MathBlockBitCount.Of(~bits & (bits - 1UL));

    private static int Highest(ulong bits)
    {
        bits |= bits >> 1;
        bits |= bits >> 2;
        bits |= bits >> 4;
        bits |= bits >> 8;
        bits |= bits >> 16;
        bits |= bits >> 32;
        return MathBlockBitCount.Of(bits) - 1;
    }

    // The number of members below rank, 0 <= rank <= capacity.
    internal static int CountBelow(ulong* words, int* counts, int capacity, int rank)
    {
        var total = 0;
        var coarse = rank >> 14;
        for (var index = 0; index < coarse; index++)
            total += counts[index];
        var blocks = counts + CoarseLength(capacity);
        var block = rank >> 9;
        for (var index = coarse << 5; index < block; index++)
            total += blocks[index];
        var word = rank >> 6;
        for (var index = block << 3; index < word; index++)
            total += MathBlockBitCount.Of(words[index]);
        if ((rank & 63) != 0)
            total += MathBlockBitCount.Of(words[word] & ((1UL << (rank & 63)) - 1UL));
        return total;
    }
}
