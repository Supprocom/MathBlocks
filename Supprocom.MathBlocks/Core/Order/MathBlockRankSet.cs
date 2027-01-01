namespace Supprocom.MathBlocks;

// A set of the ranks 0 .. capacity - 1: one bit per rank, the number of members per block of 8 words (512 ranks) and per
// 32 such blocks (16,384 ranks), so that the k-th smallest member is found by walking counts and at most 8 words.
// Plain static methods over pointers, one source for CoreCLR and the device. The ranks are those of the values of a group
// sorted by (value, position), so a window over the group is a set of ranks and its order statistics are members by index.
//
// The caller owns two arrays: words, WordCount(capacity) 64-bit words, and counts, CountLength(capacity) ints (the
// coarse counts, then the block counts). Build: Clear, then Add each rank. Slide: Remove the leaving rank, Add the
// entering one. Kth takes 0 <= k < the number of members. A rank is in the set at most once.
internal static unsafe class MathBlockRankSet
{
    internal static int WordCount(int capacity) => (capacity + 63) >> 6;

    internal static int CoarseLength(int capacity) => (capacity + 16383) >> 14;

    internal static int CountLength(int capacity) => CoarseLength(capacity) + ((capacity + 511) >> 9);

    internal static void Clear(ulong* words, int* counts, int capacity)
    {
        var wordCount = WordCount(capacity);
        for (var index = 0; index < wordCount; index++)
            words[index] = 0UL;
        if (counts == null)
            return;
        var countLength = CountLength(capacity);
        for (var index = 0; index < countLength; index++)
            counts[index] = 0;
    }

    internal static void Add(ulong* words, int* counts, int capacity, int rank)
    {
        words[rank >> 6] |= 1UL << (rank & 63);
        if (counts == null)
            return;
        counts[rank >> 14]++;
        counts[CoarseLength(capacity) + (rank >> 9)]++;
    }

    internal static void Remove(ulong* words, int* counts, int capacity, int rank)
    {
        words[rank >> 6] &= ~(1UL << (rank & 63));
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
        // UGG override: UGG7001
        // Why: binary search halves the remaining bit width by one shift per step (16, 8, 4, 2, 1) across the 32-bit word half.
        for (var size = 16; size > 0; size >>= 1)
        {
            below = MathBlockBitCount.Of(part & ((1u << size) - 1u));
            if (k >= below)
            {
                k -= below;
                position += size;
                part >>= size;
            }
        }
        return (word << 6) + position;
    }

    // The smallest member above rank, which must exist.
    internal static int Next(ulong* words, int rank)
    {
        var word = rank >> 6;
        var bits = words[word] & (~1UL << (rank & 63));
        while (bits == 0UL)
        {
            word++;
            bits = words[word];
        }
        return (word << 6) + MathBlockBitCount.Of(~bits & (bits - 1UL));
    }

    // The largest member below rank, which must exist.
    internal static int Previous(ulong* words, int rank)
    {
        var word = rank >> 6;
        var bits = words[word] & ((1UL << (rank & 63)) - 1UL);
        while (bits == 0UL)
        {
            word--;
            bits = words[word];
        }
        bits |= bits >> 1;
        bits |= bits >> 2;
        bits |= bits >> 4;
        bits |= bits >> 8;
        bits |= bits >> 16;
        bits |= bits >> 32;
        return (word << 6) + MathBlockBitCount.Of(bits) - 1;
    }

    // The count-th member above rank, which must exist; rank itself for count 0. Whole words are passed by their bit counts.
    internal static int Advance(ulong* words, int rank, int count)
    {
        if (count == 0)
            return rank;
        var word = rank >> 6;
        var bits = words[word] & (~1UL << (rank & 63));
        var members = MathBlockBitCount.Of(bits);
        while (count > members)
        {
            count -= members;
            word++;
            bits = words[word];
            members = MathBlockBitCount.Of(bits);
        }
        return (word << 6) + Kth(&bits, null, 0, count - 1);
    }

    // The count-th member below rank, which must exist; rank itself for count 0.
    internal static int Retreat(ulong* words, int rank, int count)
    {
        if (count == 0)
            return rank;
        var word = rank >> 6;
        var bits = words[word] & ((1UL << (rank & 63)) - 1UL);
        var members = MathBlockBitCount.Of(bits);
        while (count > members)
        {
            count -= members;
            word--;
            bits = words[word];
            members = MathBlockBitCount.Of(bits);
        }
        return (word << 6) + Kth(&bits, null, 0, members - count);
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
