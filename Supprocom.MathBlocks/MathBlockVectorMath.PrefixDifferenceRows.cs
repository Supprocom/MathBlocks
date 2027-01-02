using System.Runtime.CompilerServices;
using System.Runtime.InteropServices;
using System.Runtime.Intrinsics;
using System.Runtime.Intrinsics.X86;

namespace Supprocom.MathBlocks;

// The rows of sequence.prefix-difference-over-offsets@1 and its -valid sibling, with the arithmetic of the design in PrefixDifferenceCompute: inside a segment (it starts at row 0 and at
// every row whose count is 0) the prefix after row i is the running sum of the available values, left to right, an unavailable row adding nothing; row t is the prefix after row t + end
// less the prefix before row t + start, and is valid when both rows lie in t's segment, no row from t + start to t + end is unavailable, and the difference is finite.
//
// One sequential pass writes everything the rows need: the prefix after each row (one array, shifted by one so that the prefix before row i is the entry of row i - 1, and the
// entry in front of row 0 is zero), the segment number of each row (it grows by one at every start) and the last unavailable row up to each row. Row t is then a lookup in these three
// arrays at t + start and t + end, which the main pass does eight rows at a time:
//   in a segment    the rows from min(t, t + start) to max(t, t + end) have one segment number (no start after the first of them);
//   no gap          the last unavailable row up to t + end is before t + start;
//   the prefix      before row t + start is the entry of row t + start - 1 unless row t + start starts its segment (their segment numbers differ), when it is +0.
// The sum is never -0 (it starts at +0 and +0 absorbs -0), so adding +0 for an unavailable row leaves it unchanged, bit for bit.
//
// Values and running sums below MathBlockSimd.TinyLimit in magnitude are handled inline per row and per vector lane via scaled 2^149 representation and MathBlockSimd helpers,
// avoiding hardware subnormal and non-finite assists without any whole-series switch while producing exact IEEE-754 binary32 bits.
internal static partial class MathBlockVectorMath
{
    private static readonly uint[] PrefixValidityPatterns = BuildPrefixValidityPatterns();

    private const uint
        AllFourScaled = 0x0101_0101u,
        ExpOneBits = 1u << 23,
        EighthTinyBits = (124u - 100u) << 23,
        TinyBits = (127u - 100u) << 23,
        ScaleExp = 149u << 23,
        MantissaMask = 0x007F_FFFFu;
    private const ulong AllEightScaled = 0x0101_0101_0101_0101ul;
    // Sliding L1-resident scratch capacity of 1024 entries (13 KB total across all 4 arrays) and 512-row tile step.
    private static readonly int
        PrefixTileRows = Vector256<byte>.Count * Vector256<byte>.Count,
        SlidingTileRows = PrefixTileRows / MathBlockSampleSizes.Pair,
        MaxSlidingReach = SlidingTileRows - Vector256<float>.Count;
    private static readonly float
        ScaledTinyLimit = MathBlockSimd.ScaleUp(MathBlockSimd.TinyLimit),
        HalfScaledTinyLimit = ScaledTinyLimit / MathBlockSampleSizes.Pair,
        TwoToThe23 = MathBlockBounds.UnitMaximum / (float.BitIncrement(MathBlockBounds.UnitMaximum) - MathBlockBounds.UnitMaximum);
    private static readonly uint
        SignMaskBits = BitConverter.SingleToUInt32Bits(-MathBlockBounds.UnitMaximum) ^ BitConverter.SingleToUInt32Bits(MathBlockBounds.UnitMaximum),
        TinyLimitBits = BitConverter.SingleToUInt32Bits(MathBlockSimd.TinyLimit),
        TinyLimitMinusOne = TinyLimitBits - 1u,
        ExponentOneBits = BitConverter.SingleToUInt32Bits(MathBlockBounds.UnitMaximum) - BitConverter.SingleToUInt32Bits(MathBlockBounds.UnitMaximum / MathBlockSampleSizes.Pair),
        ExponentMaskBits = BitConverter.SingleToUInt32Bits(float.PositiveInfinity);

    [ThreadStatic]
    private static float[]? prefixDiffScratch;

    [ThreadStatic]
    private static byte[]? prefixScaledScratch;

    [ThreadStatic]
    private static int[]? prefixSegmentScratch;

    [ThreadStatic]
    private static int[]? prefixLastGapScratch;

    // Which outputs the block loop writes. Each is a struct, so the loop is compiled once for each and has no branch for it.
    private interface IPrefixOutput
    {
        static abstract bool WritesValues { get; }
        static abstract bool WritesValid { get; }
    }

    private readonly struct ValuesOnly : IPrefixOutput
    {
        public static bool WritesValues => true;
        public static bool WritesValid => false;
    }

    private readonly struct ValidOnly : IPrefixOutput
    {
        public static bool WritesValues => false;
        public static bool WritesValid => true;
    }

    private readonly struct ValuesAndValid : IPrefixOutput
    {
        public static bool WritesValues => true;
        public static bool WritesValid => true;
    }

    // The mask of four rows, as four bool bytes.
    private static uint[] BuildPrefixValidityPatterns()
    {
        var patterns = new uint[1 << sizeof(uint)];
        for (var mask = 0; mask < patterns.Length; mask++)
        {
            for (var lane = 0; lane < sizeof(uint); lane++)
            {
                if ((mask & (1 << lane)) != 0)
                    patterns[mask] |= 1u << (8 * lane);
            }
        }

        return patterns;
    }

    // The counts are valid, the offsets are integers with start not above end, and the three series have equal length.
    internal static PrefixDifferenceRows PrefixDifferenceRowsOf(
        ReadOnlySpan<float> values,
        ReadOnlySpan<bool> available,
        ReadOnlySpan<float> counts,
        float start,
        float end,
        float fill,
        bool wantValues,
        bool wantValid)
    {
        var count = values.Length;
        if (available.Length != count || counts.Length != count)
            throw new ArgumentException("The three series must have equal length.", nameof(counts));
        if (count == 0)
            return new PrefixDifferenceRows([], [], null);

        var result = wantValues ? GC.AllocateUninitializedArray<float>(count) : [];
        var valid = wantValid ? GC.AllocateUninitializedArray<bool>(count) : [];
        PrefixDifferenceRowsInto(values, available, counts, start, end, fill, wantValues ? result.AsSpan(0, count) : Span<float>.Empty, wantValid ? valid.AsSpan(0, count) : Span<bool>.Empty);
        return new PrefixDifferenceRows(result, valid, null);
    }

    // Writes the values and/or validity flags of sequence.prefix-difference-over-offsets@1 directly into caller spans without allocating,
    // advancing the prefix scan in L1-resident sliding tiles when the offset reach fits, and full-length tiles otherwise.
    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    internal static void PrefixDifferenceRowsInto(
        ReadOnlySpan<float> values,
        ReadOnlySpan<bool> available,
        ReadOnlySpan<float> counts,
        float start,
        float end,
        float fill,
        Span<float> result,
        Span<bool> valid)
    {
        var count = values.Length;
        if (available.Length != count || counts.Length != count)
            throw new ArgumentException("The three series must have equal length.", nameof(counts));
        if (count == 0)
            return;

        var outValues = result.IsEmpty ? Span<float>.Empty : result[..count];
        var outValid = valid.IsEmpty ? Span<bool>.Empty : valid[..count];
        if (start < -(float)count || end >= count)
        {
            if (!outValues.IsEmpty)
                outValues.Fill(fill);
            if (!outValid.IsEmpty)
                outValid.Clear();
            MathBlockTrace.RecordSkip(16);
            return;
        }

        var startInt = (int)start;
        var endInt = (int)end;
        var first = Math.Max(0, -startInt);
        var last = Math.Min(count - 1, count - 1 - endInt);
        if (first > last)
        {
            if (!outValues.IsEmpty)
                outValues.Fill(fill);
            if (!outValid.IsEmpty)
                outValid.Clear();
            return;
        }

        if (!outValues.IsEmpty)
        {
            outValues[..first].Fill(fill);
            outValues[(last + 1)..count].Fill(fill);
        }

        if (!outValid.IsEmpty)
        {
            outValid[..first].Clear();
            outValid[(last + 1)..count].Clear();
        }

        var lowReach = Math.Min(startInt, 0);
        var highReach = Math.Max(endInt, 0);
        var useSliding = (long)highReach - lowReach <= MaxSlidingReach;
        var scratchLength = useSliding ? PrefixTileRows : count + 1;
        var gapLength = useSliding ? PrefixTileRows : count;
        var prefix = GrowFloatScratch(ref prefixDiffScratch, scratchLength);
        var isScaled = GrowByteScratch(ref prefixScaledScratch, scratchLength);
        var segment = GrowIntScratch(ref prefixSegmentScratch, scratchLength);
        var lastGap = GrowIntScratch(ref prefixLastGapScratch, gapLength);
        RunPrefixDifferenceTiled(
            values, available, counts, prefix, isScaled, segment, lastGap, outValues, outValid,
            first, last, startInt, endInt, lowReach, highReach, fill, useSliding);
    }

    private static float[] GrowFloatScratch(ref float[]? slot, int length)
    {
        if (slot is null || slot.Length < length)
            slot = new float[length];
        return slot;
    }

    private static byte[] GrowByteScratch(ref byte[]? slot, int length)
    {
        if (slot is null || slot.Length < length)
            slot = new byte[length];
        return slot;
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static void RunPrefixDifferenceTiled(
        ReadOnlySpan<float> values,
        ReadOnlySpan<bool> available,
        ReadOnlySpan<float> counts,
        float[] prefix,
        byte[] prefixScaled,
        int[] segment,
        int[] lastGap,
        Span<float> outValues,
        Span<bool> outValid,
        int first,
        int last,
        int start,
        int end,
        int lowReach,
        int highReach,
        float fill,
        bool useSliding)
    {
        prefix[0] = 0f;
        prefixScaled[0] = 0;
        segment[0] = -1;
        var acc = 0f;
        var scaledMode = false;
        var number = 0;
        var gap = -1;
        var lastScaledIndex = -1;
        var computed = 0;
        var bufOrigin = 0;
        var tileStep = useSliding ? SlidingTileRows : PrefixTileRows;

        // A 64-bit counter: the step past the last row can exceed int.MaxValue.
        for (long nextTile = first; nextTile <= last; nextTile += tileStep)
        {
            var tileFirst = (int)nextTile;
            var tileLast = (int)Math.Min(last, nextTile + tileStep - 1);
            if (useSliding)
            {
                var newOrigin = tileFirst + lowReach;
                if (newOrigin > bufOrigin)
                {
                    SlidePrefixBuffers(prefix, prefixScaled, segment, lastGap, newOrigin - bufOrigin, computed - newOrigin);
                    bufOrigin = newOrigin;
                }
            }

            var needed = tileLast + highReach + 1;
            if (computed < needed)
            {
                AdvancePrefixPass(
                    values, available, counts, prefix, prefixScaled, segment, lastGap,
                    bufOrigin, computed, needed, ref acc, ref scaledMode, ref number, ref gap, ref lastScaledIndex);
                computed = needed;
            }

            var allSameSegment = segment[tileFirst + lowReach - bufOrigin] == segment[tileLast + highReach + 1 - bufOrigin];
            var tileHasNoGap = lastGap[tileLast + end - bufOrigin] < tileFirst + start;
            var tileHasNoScaled = lastScaledIndex < tileFirst + start;
            PrefixRowsTile(
                prefix, prefixScaled, segment, lastGap, outValues, outValid,
                bufOrigin, tileFirst, tileLast, start, end, lowReach, highReach, fill,
                allSameSegment, tileHasNoGap, tileHasNoScaled);
        }
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void SlidePrefixBuffers(float[] prefix, byte[] prefixScaled, int[] segment, int[] lastGap, int shift, int keepGap)
    {
        var keepPrefix = keepGap + 1;
        prefix.AsSpan(shift, keepPrefix).CopyTo(prefix);
        prefixScaled.AsSpan(shift, keepPrefix).CopyTo(prefixScaled);
        segment.AsSpan(shift, keepPrefix).CopyTo(segment);
        if (keepGap > 0)
            lastGap.AsSpan(shift, keepGap).CopyTo(lastGap);
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static void AdvancePrefixPass(
        ReadOnlySpan<float> values,
        ReadOnlySpan<bool> available,
        ReadOnlySpan<float> counts,
        float[] prefix,
        byte[] prefixScaled,
        int[] segment,
        int[] lastGap,
        int bufOrigin,
        int fromRow,
        int toRow,
        ref float acc,
        ref bool scaledMode,
        ref int number,
        ref int gap,
        ref int lastScaledIndex)
    {
        ref var flags = ref MathBlockFlagBytes.Of(ref MemoryMarshal.GetReference(available));
        ref var inputValues = ref MemoryMarshal.GetReference(values);
        ref var rowCounts = ref MemoryMarshal.GetReference(counts);
        ref var prefixRef = ref MemoryMarshal.GetArrayDataReference(prefix);
        ref var scaledRef = ref MemoryMarshal.GetArrayDataReference(prefixScaled);
        ref var segmentRef = ref MemoryMarshal.GetArrayDataReference(segment);
        ref var gapRef = ref MemoryMarshal.GetArrayDataReference(lastGap);
        var row = fromRow;
        if (MathBlockSimd.UseBlocks && toRow - row >= MathBlockSimd.BlockWidth)
        {
            AdvancePrefixPassSimd(
                ref inputValues, ref flags, ref rowCounts, ref prefixRef, ref scaledRef, ref segmentRef, ref gapRef,
                bufOrigin, ref row, toRow, ref acc, ref scaledMode, ref number, ref gap, ref lastScaledIndex);
        }

        for (; row < toRow; row++)
        {
            StepPrefixRowScalar(
                ref inputValues, ref flags, ref rowCounts, ref prefixRef, ref scaledRef, ref segmentRef, ref gapRef,
                row - bufOrigin, row, ref acc, ref scaledMode, ref number, ref gap, ref lastScaledIndex);
        }
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static void AdvancePrefixPassSimd(
        ref float inputValues,
        ref byte flags,
        ref float rowCounts,
        ref float prefixRef,
        ref byte scaledRef,
        ref int segmentRef,
        ref int gapRef,
        int bufOrigin,
        ref int row,
        int toRow,
        ref float acc,
        ref bool scaledMode,
        ref int number,
        ref int gap,
        ref int lastScaledIndex)
    {
        var signMask = Vector128.Create(0x7fff_ffff);
        var maxInt = Vector128.Create(int.MaxValue);
        var shiftedExpOne = Vector128.Create(int.MinValue + (int)ExpOneBits - 1);
        var shiftedTiny = Vector128.Create(int.MinValue + (int)TinyBits - 1);
        var eighthTinyVec = Vector128.Create((int)EighthTinyBits);
        var tinyVec = Vector128.Create((int)TinyBits);
        var scaledLimitVec = Vector128.Create(ScaledTinyLimit);
        var lanes = Vector128.Create(0, 1, 2, 3);
        while (row <= toRow - MathBlockSimd.BlockWidth)
        {
            var localRow = row - bufOrigin;
            var c4 = Vector128.LoadUnsafe(ref rowCounts, (nuint)row);
            var zeroCounts = Vector128.Equals(c4, Vector128<float>.Zero).AsInt32();
            var flagWord = MathBlockFlagBytes.Read<uint>(ref Unsafe.Add(ref flags, row));
            var flagBytes = Vector128.CreateScalarUnsafe(flagWord).AsByte();
            var flagInts = Sse41.IsSupported
                ? Sse41.ConvertToVector128Int32(flagBytes)
                : Vector128.WidenLower(Vector128.WidenLower(flagBytes)).AsInt32();
            var unavailable = Vector128.Equals(flagInts, Vector128<int>.Zero);
            var v4 = Vector128.LoadUnsafe(ref inputValues, (nuint)row);
            var vMasked = (v4.AsInt32() & ~unavailable).AsSingle();
            var vAbs = vMasked.AsInt32() & signMask;

            if (!scaledMode && (BitConverter.SingleToUInt32Bits(acc) & ~SignMaskBits) == ExponentMaskBits
                && TryStepInfiniteAcc4(
                    vMasked, vAbs, zeroCounts, unavailable, signMask, maxInt, shiftedExpOne, shiftedTiny, tinyVec, lanes,
                    ref prefixRef, ref scaledRef, ref segmentRef, ref gapRef, localRow, row, ref acc, ref scaledMode, ref number, ref gap, ref lastScaledIndex))
            {
                row += MathBlockSimd.BlockWidth;
                continue;
            }

            if ((!scaledMode || Math.Abs(acc) >= TwoToThe23)
                && TryStepUnscaled4(
                    vMasked, vAbs, zeroCounts, unavailable, signMask, maxInt, shiftedExpOne, shiftedTiny, tinyVec, lanes,
                    ref prefixRef, ref scaledRef, ref segmentRef, ref gapRef, localRow, row, ref acc, ref scaledMode, ref number, ref gap, ref lastScaledIndex))
            {
                row += MathBlockSimd.BlockWidth;
                continue;
            }

            if (scaledMode && Math.Abs(acc) < TwoToThe23
                && Vector128.LessThan(vAbs + maxInt, shiftedTiny) == Vector128<int>.Zero
                && TryStepLeadingSubnormalAcc4(
                    vMasked, zeroCounts, unavailable, signMask, maxInt, shiftedTiny, lanes,
                    ref prefixRef, ref scaledRef, ref segmentRef, ref gapRef, localRow, row, ref acc, ref scaledMode, ref number, ref gap, ref lastScaledIndex))
            {
                row += MathBlockSimd.BlockWidth;
                continue;
            }

            if (TryStepScaled4(
                vMasked, vAbs, zeroCounts, eighthTinyVec, tinyVec, scaledLimitVec,
                ref prefixRef, ref scaledRef, localRow, row, ref acc, ref scaledMode, ref lastScaledIndex))
            {
                StoreSegmentAndGapFast4(ref segmentRef, ref gapRef, localRow, row, zeroCounts == Vector128<int>.Zero, zeroCounts, ref number, unavailable, lanes, ref gap);
                row += MathBlockSimd.BlockWidth;
                continue;
            }

            var resetMask = zeroCounts.AsSingle().ExtractMostSignificantBits();
            StepMaskedValuesWithResets4(vMasked, resetMask, ref prefixRef, ref scaledRef, localRow, row, ref acc, ref scaledMode, ref lastScaledIndex);
            StoreSegmentAndGapWithResets4(ref segmentRef, ref gapRef, localRow, row, zeroCounts, ref number, unavailable, lanes, ref gap);
            row += MathBlockSimd.BlockWidth;
        }
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static bool TryStepUnscaled4(
        Vector128<float> vMasked,
        Vector128<int> vAbs,
        Vector128<int> zeroCounts,
        Vector128<int> unavailable,
        Vector128<int> signMask,
        Vector128<int> maxInt,
        Vector128<int> shiftedExpOne,
        Vector128<int> shiftedTiny,
        Vector128<int> tinyVec,
        Vector128<int> lanes,
        ref float prefixRef,
        ref byte scaledRef,
        ref int segmentRef,
        ref int gapRef,
        int localRow,
        int row,
        ref float acc,
        ref bool scaledMode,
        ref int number,
        ref int gap,
        ref int lastScaledIndex)
    {
        var subnormalLanes = Vector128.LessThan(vAbs + maxInt, shiftedExpOne);
        var vClean = (vMasked.AsInt32() & ~subnormalLanes).AsSingle();
        var unscaledAcc = scaledMode ? BitConverter.UInt32BitsToSingle(BitConverter.SingleToUInt32Bits(acc) - ScaleExp) : acc;
        var noReset = zeroCounts == Vector128<int>.Zero;
        var (sVec, s3) = noReset
            ? ComputeUnscaledPrefix4NoReset(unscaledAcc, vClean)
            : ComputeUnscaledPrefix4(unscaledAcc, vClean, (~zeroCounts).AsSingle());
        var sAbs = sVec.AsInt32() & signMask;
        if ((subnormalLanes & Vector128.LessThan(sAbs, tinyVec)) == Vector128<int>.Zero)
        {
            var sShift = sAbs + maxInt;
            var tinyLanes = Vector128.LessThan(sShift, shiftedTiny);
            if (tinyLanes == Vector128<int>.Zero)
            {
                sVec.StoreUnsafe(ref prefixRef, (nuint)(localRow + 1));
                Unsafe.WriteUnaligned(ref Unsafe.Add(ref scaledRef, localRow + 1), 0u);
                acc = s3;
                scaledMode = false;
                StoreSegmentAndGapFast4(ref segmentRef, ref gapRef, localRow, row, noReset, zeroCounts, ref number, unavailable, lanes, ref gap);
                return true;
            }

            if (Vector128.LessThan(sShift, shiftedExpOne) == Vector128<int>.Zero)
            {
                StoreTinyPrefix4(sVec, tinyLanes, ref prefixRef, ref scaledRef, localRow, ref acc, ref scaledMode);
                lastScaledIndex = row + MathBlockSimd.BlockWidth;
                StoreSegmentAndGapFast4(ref segmentRef, ref gapRef, localRow, row, noReset, zeroCounts, ref number, unavailable, lanes, ref gap);
                return true;
            }
        }

        return false;
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static bool TryStepInfiniteAcc4(
        Vector128<float> vMasked,
        Vector128<int> vAbs,
        Vector128<int> zeroCounts,
        Vector128<int> unavailable,
        Vector128<int> signMask,
        Vector128<int> maxInt,
        Vector128<int> shiftedExpOne,
        Vector128<int> shiftedTiny,
        Vector128<int> tinyVec,
        Vector128<int> lanes,
        ref float prefixRef,
        ref byte scaledRef,
        ref int segmentRef,
        ref int gapRef,
        int localRow,
        int row,
        ref float acc,
        ref bool scaledMode,
        ref int number,
        ref int gap,
        ref int lastScaledIndex)
    {
        if (zeroCounts == Vector128<int>.Zero)
        {
            Vector128.Create(acc).StoreUnsafe(ref prefixRef, (nuint)(localRow + 1));
            Unsafe.WriteUnaligned(ref Unsafe.Add(ref scaledRef, localRow + 1), 0u);
            StoreSegmentAndGap4(ref segmentRef, ref gapRef, localRow, row, number, unavailable, lanes, ref gap);
            return true;
        }

        var subnormalLanes = Vector128.LessThan(vAbs + maxInt, shiftedExpOne);
        var vClean = (vMasked.AsInt32() & ~subnormalLanes).AsSingle();
        var (sVec, s3) = ComputeUnscaledPrefix4(0f, vClean, (~zeroCounts).AsSingle());
        var afterReset = zeroCounts;
        afterReset |= Vector128.Shuffle(afterReset, Vector128.Create(0, 0, 1, 2)) & Vector128.Create(0, -1, -1, -1);
        afterReset |= Vector128.Shuffle(afterReset, Vector128.Create(0, 0, 0, 1)) & Vector128.Create(0, 0, -1, -1);
        sVec = Vector128.ConditionalSelect(afterReset.AsSingle(), sVec, Vector128.Create(acc));
        var sAbs = sVec.AsInt32() & signMask;
        if ((subnormalLanes & Vector128.LessThan(sAbs, tinyVec)) == Vector128<int>.Zero)
        {
            var sShift = sAbs + maxInt;
            var tinyLanes = Vector128.LessThan(sShift, shiftedTiny);
            if (tinyLanes == Vector128<int>.Zero)
            {
                sVec.StoreUnsafe(ref prefixRef, (nuint)(localRow + 1));
                Unsafe.WriteUnaligned(ref Unsafe.Add(ref scaledRef, localRow + 1), 0u);
                acc = s3;
                scaledMode = false;
                StoreSegmentAndGapWithResets4(ref segmentRef, ref gapRef, localRow, row, zeroCounts, ref number, unavailable, lanes, ref gap);
                return true;
            }

            if (Vector128.LessThan(sShift, shiftedExpOne) == Vector128<int>.Zero)
            {
                StoreTinyPrefix4(sVec, tinyLanes, ref prefixRef, ref scaledRef, localRow, ref acc, ref scaledMode);
                lastScaledIndex = row + MathBlockSimd.BlockWidth;
                StoreSegmentAndGapWithResets4(ref segmentRef, ref gapRef, localRow, row, zeroCounts, ref number, unavailable, lanes, ref gap);
                return true;
            }
        }

        return false;
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static bool TryStepLeadingSubnormalAcc4(
        Vector128<float> vMasked,
        Vector128<int> zeroCounts,
        Vector128<int> unavailable,
        Vector128<int> signMask,
        Vector128<int> maxInt,
        Vector128<int> shiftedTiny,
        Vector128<int> lanes,
        ref float prefixRef,
        ref byte scaledRef,
        ref int segmentRef,
        ref int gapRef,
        int localRow,
        int row,
        ref float acc,
        ref bool scaledMode,
        ref int number,
        ref int gap,
        ref int lastScaledIndex)
    {
        var noReset = zeroCounts == Vector128<int>.Zero;
        var (sVec, _) = noReset
            ? ComputeUnscaledPrefix4NoReset(0f, vMasked)
            : ComputeUnscaledPrefix4(0f, vMasked, (~zeroCounts).AsSingle());
        var breaks = ~Vector128.Equals(vMasked, Vector128<float>.Zero).AsInt32() | zeroCounts;
        breaks |= Vector128.Shuffle(breaks, Vector128.Create(0, 0, 1, 2)) & Vector128.Create(0, -1, -1, -1);
        breaks |= Vector128.Shuffle(breaks, Vector128.Create(0, 0, 0, 1)) & Vector128.Create(0, 0, -1, -1);
        var sShift = (sVec.AsInt32() & signMask) + maxInt;
        if ((Vector128.LessThan(sShift, shiftedTiny) & breaks) == Vector128<int>.Zero)
        {
            var keepAcc = ~breaks;
            var stored = Vector128.ConditionalSelect(keepAcc.AsSingle(), Vector128.Create(acc), sVec);
            stored.StoreUnsafe(ref prefixRef, (nuint)(localRow + 1));
            var scaledMask = keepAcc.AsSingle().ExtractMostSignificantBits();
            Unsafe.WriteUnaligned(ref Unsafe.Add(ref scaledRef, localRow + 1), (scaledMask * 0x0020_4081u) & AllFourScaled);
            if (scaledMask != 0u)
                lastScaledIndex = row + MathBlockSimd.BlockWidth;
            acc = stored.GetElement(3);
            scaledMode = keepAcc.GetElement(3) != 0;
            StoreSegmentAndGapFast4(ref segmentRef, ref gapRef, localRow, row, noReset, zeroCounts, ref number, unavailable, lanes, ref gap);
            return true;
        }

        return false;
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static bool TryStepScaled4(
        Vector128<float> vMasked,
        Vector128<int> vAbs,
        Vector128<int> zeroCounts,
        Vector128<int> eighthTinyVec,
        Vector128<int> tinyVec,
        Vector128<float> scaledLimitVec,
        ref float prefixRef,
        ref byte scaledRef,
        int localRow,
        int row,
        ref float acc,
        ref bool scaledMode,
        ref int lastScaledIndex)
    {
        var noReset = zeroCounts == Vector128<int>.Zero;
        var startAcc = scaledMode ? acc : 0f;
        var canAddSafely = scaledMode
            ? Vector128.Abs(Vector128.CreateScalarUnsafe(acc)).ToScalar() < HalfScaledTinyLimit
            : acc == 0f;
        if (canAddSafely && Vector128.LessThan(vAbs, eighthTinyVec) == Vector128<int>.AllBitsSet)
        {
            var sv4 = MathBlockSimd.ScaleUp(vMasked);
            var (scVec, sc3) = noReset
                ? ComputeUnscaledPrefix4NoReset(startAcc, sv4)
                : ComputeUnscaledPrefix4(startAcc, sv4, (~zeroCounts).AsSingle());
            StoreScaledPrefix4(scVec, sc3, ref prefixRef, ref scaledRef, localRow, row, ref acc, ref scaledMode, ref lastScaledIndex);
            return true;
        }

        if (scaledMode && noReset && Vector128.LessThan(vAbs, tinyVec) == Vector128<int>.AllBitsSet)
        {
            var sv4 = MathBlockSimd.ScaleUp(vMasked);
            var (scVec, sc3) = ComputeUnscaledPrefix4NoReset(acc, sv4);
            if (Vector128.LessThan(Vector128.Abs(scVec), scaledLimitVec) == Vector128<float>.AllBitsSet)
            {
                StoreScaledPrefix4(scVec, sc3, ref prefixRef, ref scaledRef, localRow, row, ref acc, ref scaledMode, ref lastScaledIndex);
                return true;
            }
        }

        return false;
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void StoreScaledPrefix4(
        Vector128<float> scVec,
        float sc3,
        ref float prefixRef,
        ref byte scaledRef,
        int localRow,
        int row,
        ref float acc,
        ref bool scaledMode,
        ref int lastScaledIndex)
    {
        var nonZero = ~Vector128.Equals(scVec, Vector128<float>.Zero).AsInt32();
        scVec.StoreUnsafe(ref prefixRef, (nuint)(localRow + 1));
        var scMask = nonZero.AsSingle().ExtractMostSignificantBits();
        Unsafe.WriteUnaligned(ref Unsafe.Add(ref scaledRef, localRow + 1), (scMask * 0x0020_4081u) & AllFourScaled);
        if (scMask != 0u)
            lastScaledIndex = row + MathBlockSimd.BlockWidth;
        acc = sc3;
        scaledMode = nonZero.GetElement(3) != 0;
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void StoreTinyPrefix4(
        Vector128<float> sVec,
        Vector128<int> tinyLanes,
        ref float prefixRef,
        ref byte scaledRef,
        int localRow,
        ref float acc,
        ref bool scaledMode)
    {
        var stored = Vector128.ConditionalSelect(tinyLanes.AsSingle(), (sVec.AsUInt32() + Vector128.Create(ScaleExp)).AsSingle(), sVec);
        stored.StoreUnsafe(ref prefixRef, (nuint)(localRow + 1));
        Unsafe.WriteUnaligned(ref Unsafe.Add(ref scaledRef, localRow + 1), (tinyLanes.AsSingle().ExtractMostSignificantBits() * 0x0020_4081u) & AllFourScaled);
        acc = stored.GetElement(3);
        scaledMode = tinyLanes.GetElement(3) != 0;
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void StepMaskedValuesWithResets4(
        Vector128<float> vMasked,
        uint resetMask,
        ref float prefixRef,
        ref byte scaledRef,
        int localRow,
        int row,
        ref float acc,
        ref bool scaledMode,
        ref int lastScaledIndex)
    {
        StepLaneWithOptionalReset(vMasked.GetElement(0), (resetMask & 1u) != 0u, ref prefixRef, ref scaledRef, localRow + 1, row + 1, ref acc, ref scaledMode, ref lastScaledIndex);
        StepLaneWithOptionalReset(vMasked.GetElement(1), (resetMask & 2u) != 0u, ref prefixRef, ref scaledRef, localRow + 2, row + 2, ref acc, ref scaledMode, ref lastScaledIndex);
        StepLaneWithOptionalReset(vMasked.GetElement(2), (resetMask & 4u) != 0u, ref prefixRef, ref scaledRef, localRow + 3, row + 3, ref acc, ref scaledMode, ref lastScaledIndex);
        StepLaneWithOptionalReset(vMasked.GetElement(3), (resetMask & 8u) != 0u, ref prefixRef, ref scaledRef, localRow + 4, row + 4, ref acc, ref scaledMode, ref lastScaledIndex);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void StepLaneWithOptionalReset(
        float val,
        bool reset,
        ref float prefixRef,
        ref byte scaledRef,
        int destLocal,
        int destGlobal,
        ref float acc,
        ref bool scaledMode,
        ref int lastScaledIndex)
    {
        if (reset)
        {
            acc = 0f;
            scaledMode = false;
        }

        StepAvailableValueScalar(val, ref prefixRef, ref scaledRef, destLocal, destGlobal, ref acc, ref scaledMode, ref lastScaledIndex);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static (Vector128<float> Vec, float Last) ComputeUnscaledPrefix4NoReset(float acc, Vector128<float> vMasked)
    {
        if (Sse.IsSupported)
        {
            var r0 = Sse.AddScalar(Vector128.CreateScalarUnsafe(acc), vMasked);
            var r1 = Sse.AddScalar(r0, Sse.Shuffle(vMasked, vMasked, 0x55));
            var r2 = Sse.AddScalar(r1, Sse.MoveHighToLow(vMasked, vMasked));
            var r3 = Sse.AddScalar(r2, Sse.Shuffle(vMasked, vMasked, 0xFF));
            return (Sse.MoveLowToHigh(Sse.UnpackLow(r0, r1), Sse.UnpackLow(r2, r3)), r3.ToScalar());
        }

        var s0 = acc + vMasked.GetElement(0);
        var s1 = s0 + vMasked.GetElement(1);
        var s2 = s1 + vMasked.GetElement(2);
        var s3 = s2 + vMasked.GetElement(3);
        return (Vector128.Create(s0, s1, s2, s3), s3);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static (Vector128<float> Vec, float Last) ComputeUnscaledPrefix4(float acc, Vector128<float> vMasked, Vector128<float> keepPrev)
    {
        if (Sse.IsSupported)
        {
            var r0 = Sse.AddScalar(Sse.And(Vector128.CreateScalarUnsafe(acc), keepPrev), vMasked);
            var r1 = Sse.AddScalar(Sse.And(r0, Sse.Shuffle(keepPrev, keepPrev, 0x55)), Sse.Shuffle(vMasked, vMasked, 0x55));
            var r2 = Sse.AddScalar(Sse.And(r1, Sse.MoveHighToLow(keepPrev, keepPrev)), Sse.MoveHighToLow(vMasked, vMasked));
            var r3 = Sse.AddScalar(Sse.And(r2, Sse.Shuffle(keepPrev, keepPrev, 0xFF)), Sse.Shuffle(vMasked, vMasked, 0xFF));
            return (Sse.MoveLowToHigh(Sse.UnpackLow(r0, r1), Sse.UnpackLow(r2, r3)), r3.ToScalar());
        }

        var k = keepPrev.AsInt32();
        var s0 = BitConverter.Int32BitsToSingle(BitConverter.SingleToInt32Bits(acc) & k.GetElement(0)) + vMasked.GetElement(0);
        var s1 = BitConverter.Int32BitsToSingle(BitConverter.SingleToInt32Bits(s0) & k.GetElement(1)) + vMasked.GetElement(1);
        var s2 = BitConverter.Int32BitsToSingle(BitConverter.SingleToInt32Bits(s1) & k.GetElement(2)) + vMasked.GetElement(2);
        var s3 = BitConverter.Int32BitsToSingle(BitConverter.SingleToInt32Bits(s2) & k.GetElement(3)) + vMasked.GetElement(3);
        return (Vector128.Create(s0, s1, s2, s3), s3);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void StoreSegmentAndGapFast4(
        ref int segmentRef,
        ref int gapRef,
        int localRow,
        int row,
        bool noReset,
        Vector128<int> zeroCounts,
        ref int number,
        Vector128<int> unavailable,
        Vector128<int> lanes,
        ref int gap)
    {
        if (noReset)
            StoreSegmentAndGap4(ref segmentRef, ref gapRef, localRow, row, number, unavailable, lanes, ref gap);
        else
            StoreSegmentAndGapWithResets4(ref segmentRef, ref gapRef, localRow, row, zeroCounts, ref number, unavailable, lanes, ref gap);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void StoreSegmentAndGapWithResets4(
        ref int segmentRef,
        ref int gapRef,
        int localRow,
        int row,
        Vector128<int> zeroCounts,
        ref int number,
        Vector128<int> unavailable,
        Vector128<int> lanes,
        ref int gap)
    {
        var segStep = -zeroCounts;
        segStep += Vector128.Shuffle(segStep, Vector128.Create(0, 0, 1, 2)) & Vector128.Create(0, -1, -1, -1);
        segStep += Vector128.Shuffle(segStep, Vector128.Create(0, 0, 0, 1)) & Vector128.Create(0, 0, -1, -1);
        var segVec = Vector128.Create(number) + segStep;
        segVec.StoreUnsafe(ref segmentRef, (nuint)(localRow + 1));
        number = segVec.GetElement(3);
        StoreGap4Branchless(ref gapRef, localRow, row, unavailable, lanes, ref gap);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void StoreSegmentAndGap4(
        ref int segmentRef,
        ref int gapRef,
        int localRow,
        int row,
        int number,
        Vector128<int> unavailable,
        Vector128<int> lanes,
        ref int gap)
    {
        Vector128.Create(number).StoreUnsafe(ref segmentRef, (nuint)(localRow + 1));
        StoreGap4Branchless(ref gapRef, localRow, row, unavailable, lanes, ref gap);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void StoreGap4Branchless(ref int gapRef, int localRow, int row, Vector128<int> unavailable, Vector128<int> lanes, ref int gap)
    {
        var tag = Vector128.ConditionalSelect(unavailable, Vector128.Create(row) + lanes, Vector128.Create(gap));
        tag = Vector128.Max(tag, Vector128.Shuffle(tag, Vector128.Create(0, 0, 1, 2)));
        tag = Vector128.Max(tag, Vector128.Shuffle(tag, Vector128.Create(0, 0, 0, 1)));
        tag.StoreUnsafe(ref gapRef, (nuint)localRow);
        gap = tag.GetElement(3);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void StepPrefixRowScalar(
        ref float inputValues,
        ref byte flags,
        ref float rowCounts,
        ref float prefixRef,
        ref byte scaledRef,
        ref int segmentRef,
        ref int gapRef,
        int localRow,
        int row,
        ref float acc,
        ref bool scaledMode,
        ref int number,
        ref int gap,
        ref int lastScaledIndex)
    {
        if (Unsafe.Add(ref rowCounts, row) == 0f)
        {
            acc = 0f;
            scaledMode = false;
            number++;
        }

        if (Unsafe.Add(ref flags, row) == 0)
        {
            gap = row;
            Unsafe.Add(ref prefixRef, localRow + 1) = acc;
            Unsafe.Add(ref scaledRef, localRow + 1) = scaledMode ? (byte)1 : (byte)0;
            if (scaledMode)
                lastScaledIndex = row + 1;
        }
        else
        {
            StepAvailableValueScalar(Unsafe.Add(ref inputValues, row), ref prefixRef, ref scaledRef, localRow + 1, row + 1, ref acc, ref scaledMode, ref lastScaledIndex);
        }

        Unsafe.Add(ref segmentRef, localRow + 1) = number;
        Unsafe.Add(ref gapRef, localRow) = gap;
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void StepAvailableValueScalar(
        float val,
        ref float prefixRef,
        ref byte scaledRef,
        int destLocal,
        int destGlobal,
        ref float acc,
        ref bool scaledMode,
        ref int lastScaledIndex)
    {
        var valAbs = BitConverter.SingleToUInt32Bits(val) & ~SignMaskBits;
        if (valAbs >= TinyLimitBits)
        {
            if (scaledMode)
            {
                if (Math.Abs(acc) < TwoToThe23)
                {
                    acc = val;
                    scaledMode = false;
                }
                else
                {
                    var unscaled = BitConverter.UInt32BitsToSingle(BitConverter.SingleToUInt32Bits(acc) - ScaleExp);
                    var next = unscaled + val;
                    var nextAbs = BitConverter.SingleToUInt32Bits(next) & ~SignMaskBits;
                    if (nextAbs - 1u < TinyLimitMinusOne)
                    {
                        acc = BitConverter.UInt32BitsToSingle(BitConverter.SingleToUInt32Bits(next) + ScaleExp);
                        scaledMode = true;
                    }
                    else
                    {
                        acc = next;
                        scaledMode = false;
                    }
                }
            }
            else
            {
                var next = acc + val;
                var nextAbs = BitConverter.SingleToUInt32Bits(next) & ~SignMaskBits;
                if (nextAbs - 1u < TinyLimitMinusOne)
                {
                    acc = BitConverter.UInt32BitsToSingle(BitConverter.SingleToUInt32Bits(next) + ScaleExp);
                    scaledMode = true;
                }
                else
                {
                    acc = next;
                }
            }
        }
        else if (valAbs != 0u)
        {
            StepTinyValueScalar(val, valAbs, ref acc, ref scaledMode);
        }

        Unsafe.Add(ref prefixRef, destLocal) = acc;
        Unsafe.Add(ref scaledRef, destLocal) = scaledMode ? (byte)1 : (byte)0;
        if (scaledMode)
            lastScaledIndex = destGlobal;
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void StepTinyValueScalar(float val, uint valAbs, ref float acc, ref bool scaledMode)
    {
        if (!scaledMode)
        {
            if (acc == 0f)
            {
                acc = MathBlockSimd.ScaleUp(val);
                scaledMode = true;
            }
            else if (valAbs >= ExponentOneBits)
            {
                var next = acc + val;
                var nextAbs = BitConverter.SingleToUInt32Bits(next) & ~SignMaskBits;
                if (nextAbs - 1u < TinyLimitMinusOne)
                {
                    acc = MathBlockSimd.ScaleUp(next);
                    scaledMode = true;
                }
                else
                {
                    acc = next;
                }
            }
        }
        else
        {
            var nextScaled = acc + MathBlockSimd.ScaleUp(val);
            if (nextScaled == 0f)
            {
                acc = 0f;
                scaledMode = false;
            }
            else if (Math.Abs(nextScaled) >= ScaledTinyLimit)
            {
                acc = MathBlockSimd.ScaleDown(nextScaled);
                scaledMode = false;
            }
            else
            {
                acc = nextScaled;
            }
        }
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static void PrefixRowsTile(
        float[] prefix,
        byte[] prefixScaled,
        int[] segment,
        int[] lastGap,
        Span<float> outValues,
        Span<bool> outValid,
        int bufOrigin,
        int tileFirst,
        int tileLast,
        int start,
        int end,
        int lowReach,
        int highReach,
        float fill,
        bool allSameSegment,
        bool tileHasNoGap,
        bool tileHasNoScaled)
    {
        var row = tileFirst;
        if (MathBlockSimd.UseBlocks && tileLast - tileFirst + 1 >= MathBlockSimd.BlockWidth)
        {
            if (outValid.IsEmpty)
            {
                row = PrefixRowsBlocks<ValuesOnly>(
                    prefix, prefixScaled, segment, lastGap, outValues, default,
                    bufOrigin, row, tileLast, start, end, lowReach, highReach, fill,
                    allSameSegment, tileHasNoGap, tileHasNoScaled);
            }
            else if (outValues.IsEmpty)
            {
                row = PrefixRowsBlocks<ValidOnly>(
                    prefix, prefixScaled, segment, lastGap, default, outValid,
                    bufOrigin, row, tileLast, start, end, lowReach, highReach, fill,
                    allSameSegment, tileHasNoGap, tileHasNoScaled);
            }
            else
            {
                row = PrefixRowsBlocks<ValuesAndValid>(
                    prefix, prefixScaled, segment, lastGap, outValues, outValid,
                    bufOrigin, row, tileLast, start, end, lowReach, highReach, fill,
                    allSameSegment, tileHasNoGap, tileHasNoScaled);
            }
        }

        if (row <= tileLast)
            PrefixRowsPassScalar(prefix, prefixScaled, segment, lastGap, outValues, outValid, bufOrigin, row, tileLast, start, end, lowReach, highReach, fill);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static Vector256<float> ScaleDown256(Vector256<float> value)
    {
        var bits = value.AsUInt32();
        var sign = bits & Vector256.Create(SignMaskBits);
        var magnitude = (bits ^ sign).AsSingle();
        var two23 = Vector256.Create(TwoToThe23);
        var large = Vector256.GreaterThanOrEqual(magnitude, two23).AsUInt32();
        var fromInteger = (magnitude + two23).AsUInt32() & Vector256.Create(MantissaMask);
        var fromLarge = magnitude.AsUInt32() - Vector256.Create(ScaleExp);
        return (Vector256.ConditionalSelect(large, fromLarge, fromInteger) | sign).AsSingle();
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static (Vector256<float> Difference, Vector256<uint> OperandNonFinite) ComputePrefixDiff8(
        Vector256<float> afterRaw,
        Vector256<float> beforeRaw,
        Vector256<int> continues,
        ulong afterScWord,
        ulong beforeScWord,
        Vector256<uint> exponent)
    {
        var beforeMasked = (beforeRaw.AsInt32() & continues).AsSingle();
        if ((afterScWord | beforeScWord) == 0ul)
        {
            var nonFin = Vector256.Equals(afterRaw.AsUInt32() & exponent, exponent)
                | Vector256.Equals(beforeMasked.AsUInt32() & exponent, exponent);
            var safeA = (afterRaw.AsUInt32() & ~nonFin).AsSingle();
            var safeB = (beforeMasked.AsUInt32() & ~nonFin).AsSingle();
            return (safeA - safeB, nonFin);
        }

        if (afterScWord == AllEightScaled && beforeScWord == AllEightScaled)
            return (ScaleDown256(afterRaw - beforeMasked), Vector256<uint>.Zero);

        var aBytes = Vector64.Create(afterScWord).AsByte().ToVector128Unsafe();
        var bBytes = Vector64.Create(beforeScWord).AsByte().ToVector128Unsafe();
        var aFlags = Avx2.IsSupported
            ? Avx2.ConvertToVector256Int32(aBytes)
            : Vector256.WidenLower(Vector128.WidenLower(aBytes).ToVector256Unsafe()).AsInt32();
        var bFlags = Avx2.IsSupported
            ? Avx2.ConvertToVector256Int32(bBytes)
            : Vector256.WidenLower(Vector128.WidenLower(bBytes).ToVector256Unsafe()).AsInt32();
        var aIsSc = ~Vector256.Equals(aFlags, Vector256<int>.Zero);
        var bIsSc = ~Vector256.Equals(bFlags, Vector256<int>.Zero) & continues;
        var aTiny = aIsSc | Vector256.Equals(afterRaw, Vector256<float>.Zero).AsInt32();
        var bTiny = bIsSc | Vector256.Equals(beforeMasked, Vector256<float>.Zero).AsInt32();
        var bothTiny = (aTiny & bTiny).AsSingle();

        var scaleExpVec = Vector256.Create(ScaleExp);
        var two23Vec = Vector256.Create(TwoToThe23);
        var aFlushed = (afterRaw.AsUInt32() - scaleExpVec).AsSingle() & Vector256.GreaterThanOrEqual(Vector256.Abs(afterRaw), two23Vec);
        var bFlushed = (beforeMasked.AsUInt32() - scaleExpVec).AsSingle() & Vector256.GreaterThanOrEqual(Vector256.Abs(beforeMasked), two23Vec);
        var aUnsc = Vector256.ConditionalSelect(aIsSc.AsSingle(), aFlushed, afterRaw);
        var bUnsc = Vector256.ConditionalSelect(bIsSc.AsSingle(), bFlushed, beforeMasked);
        var operandNonFin = Vector256.Equals(aUnsc.AsUInt32() & exponent, exponent)
            | Vector256.Equals(bUnsc.AsUInt32() & exponent, exponent);
        var maskOut = operandNonFin | bothTiny.AsUInt32();
        var unscDiff = (aUnsc.AsUInt32() & ~maskOut).AsSingle()
            - (bUnsc.AsUInt32() & ~maskOut).AsSingle();
        var scaledDiff = ScaleDown256((afterRaw & bothTiny) - (beforeMasked & bothTiny));
        return (Vector256.ConditionalSelect(bothTiny, scaledDiff, unscDiff), operandNonFin);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static (Vector128<float> Difference, Vector128<uint> OperandNonFinite) ComputePrefixDiff4(
        Vector128<float> afterRaw,
        Vector128<float> beforeRaw,
        Vector128<int> continues,
        uint afterScWord,
        uint beforeScWord,
        Vector128<uint> exponent)
    {
        var beforeMasked = (beforeRaw.AsInt32() & continues).AsSingle();
        if ((afterScWord | beforeScWord) == 0u)
        {
            var nonFin = Vector128.Equals(afterRaw.AsUInt32() & exponent, exponent)
                | Vector128.Equals(beforeMasked.AsUInt32() & exponent, exponent);
            var safeA = (afterRaw.AsUInt32() & ~nonFin).AsSingle();
            var safeB = (beforeMasked.AsUInt32() & ~nonFin).AsSingle();
            return (safeA - safeB, nonFin);
        }

        if (afterScWord == AllFourScaled && beforeScWord == AllFourScaled)
            return (MathBlockSimd.ScaleDown(afterRaw - beforeMasked), Vector128<uint>.Zero);

        var aBytes = Vector128.CreateScalarUnsafe(afterScWord).AsByte();
        var bBytes = Vector128.CreateScalarUnsafe(beforeScWord).AsByte();
        var aFlags = Sse41.IsSupported
            ? Sse41.ConvertToVector128Int32(aBytes)
            : Vector128.WidenLower(Vector128.WidenLower(aBytes)).AsInt32();
        var bFlags = Sse41.IsSupported
            ? Sse41.ConvertToVector128Int32(bBytes)
            : Vector128.WidenLower(Vector128.WidenLower(bBytes)).AsInt32();
        var aIsSc = ~Vector128.Equals(aFlags, Vector128<int>.Zero);
        var bIsSc = ~Vector128.Equals(bFlags, Vector128<int>.Zero) & continues;
        var aTiny = aIsSc | Vector128.Equals(afterRaw, Vector128<float>.Zero).AsInt32();
        var bTiny = bIsSc | Vector128.Equals(beforeMasked, Vector128<float>.Zero).AsInt32();
        var bothTiny = (aTiny & bTiny).AsSingle();

        var scaleExpVec = Vector128.Create(ScaleExp);
        var two23Vec = Vector128.Create(TwoToThe23);
        var aFlushed = (afterRaw.AsUInt32() - scaleExpVec).AsSingle() & Vector128.GreaterThanOrEqual(Vector128.Abs(afterRaw), two23Vec);
        var bFlushed = (beforeMasked.AsUInt32() - scaleExpVec).AsSingle() & Vector128.GreaterThanOrEqual(Vector128.Abs(beforeMasked), two23Vec);
        var aUnsc = Vector128.ConditionalSelect(aIsSc.AsSingle(), aFlushed, afterRaw);
        var bUnsc = Vector128.ConditionalSelect(bIsSc.AsSingle(), bFlushed, beforeMasked);
        var operandNonFin = Vector128.Equals(aUnsc.AsUInt32() & exponent, exponent)
            | Vector128.Equals(bUnsc.AsUInt32() & exponent, exponent);
        var maskOut = operandNonFin | bothTiny.AsUInt32();
        var unscDiff = (aUnsc.AsUInt32() & ~maskOut).AsSingle()
            - (bUnsc.AsUInt32() & ~maskOut).AsSingle();
        var scaledDiff = MathBlockSimd.ScaleDown((afterRaw & bothTiny) - (beforeMasked & bothTiny));
        return (Vector128.ConditionalSelect(bothTiny, scaledDiff, unscDiff), operandNonFin);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void WriteValidityMask8(ref byte validRef, ref uint patterns, int row, Vector256<float> ok)
    {
        var mask = ok.ExtractMostSignificantBits();
        var packed = ((ulong)Unsafe.Add(ref patterns, (int)(mask >> 4)) << 32) | Unsafe.Add(ref patterns, (int)(mask & 0xFu));
        Unsafe.WriteUnaligned(ref Unsafe.Add(ref validRef, row), packed);
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static int PrefixRowsBlocks256Fast<TOutput>(
        float[] prefix,
        Span<float> result,
        Span<bool> valid,
        int bufOrigin,
        int row,
        int lastBlock,
        int start,
        int end,
        float fill)
        where TOutput : struct, IPrefixOutput
    {
        ref var prefixRef = ref MemoryMarshal.GetArrayDataReference(prefix);
        ref var resultRef = ref MemoryMarshal.GetReference(result);
        ref var validRef = ref MathBlockFlagBytes.Of(ref MemoryMarshal.GetReference(valid));
        ref var patterns = ref MemoryMarshal.GetArrayDataReference(PrefixValidityPatterns);
        var fillBlock = Vector256.Create(fill);
        var exponent = Vector256.Create(ExponentMaskBits);
        for (; row <= lastBlock; row += Vector256<float>.Count)
        {
            var localRow = row - bufOrigin;
            var after = Vector256.LoadUnsafe(ref prefixRef, (nuint)(localRow + end + 1));
            var before = Vector256.LoadUnsafe(ref prefixRef, (nuint)(localRow + start));
            var operandNonFin = Vector256.Equals(after.AsUInt32() & exponent, exponent)
                | Vector256.Equals(before.AsUInt32() & exponent, exponent);
            var safeAfter = (after.AsUInt32() & ~operandNonFin).AsSingle();
            var safeBefore = (before.AsUInt32() & ~operandNonFin).AsSingle();
            var difference = safeAfter - safeBefore;
            var ok = (~(operandNonFin | Vector256.Equals(difference.AsUInt32() & exponent, exponent))).AsSingle();
            if (TOutput.WritesValues)
                Vector256.ConditionalSelect(ok, difference, fillBlock).StoreUnsafe(ref resultRef, (nuint)row);
            if (TOutput.WritesValid)
                WriteValidityMask8(ref validRef, ref patterns, row, ok);
        }

        return row;
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static int PrefixRowsBlocks256NoGapUnscaled<TOutput>(
        float[] prefix,
        int[] segment,
        Span<float> result,
        Span<bool> valid,
        int bufOrigin,
        int row,
        int lastBlock,
        int start,
        int end,
        int lowReach,
        int highReach,
        float fill)
        where TOutput : struct, IPrefixOutput
    {
        ref var prefixRef = ref MemoryMarshal.GetArrayDataReference(prefix);
        ref var segmentRef = ref MemoryMarshal.GetArrayDataReference(segment);
        ref var resultRef = ref MemoryMarshal.GetReference(result);
        ref var validRef = ref MathBlockFlagBytes.Of(ref MemoryMarshal.GetReference(valid));
        ref var patterns = ref MemoryMarshal.GetArrayDataReference(PrefixValidityPatterns);
        var fillBlock = Vector256.Create(fill);
        var exponent = Vector256.Create(ExponentMaskBits);
        var startIsLowReach = start == lowReach;
        for (; row <= lastBlock; row += Vector256<float>.Count)
        {
            var localRow = row - bufOrigin;
            var low = localRow + start;
            var high1 = localRow + end + 1;
            var after = Vector256.LoadUnsafe(ref prefixRef, (nuint)high1);
            var beforeRaw = Vector256.LoadUnsafe(ref prefixRef, (nuint)low);
            var segLow1 = Vector256.LoadUnsafe(ref segmentRef, (nuint)(low + 1));
            var continues = Vector256.Equals(Vector256.LoadUnsafe(ref segmentRef, (nuint)low), segLow1);
            var segLowReach1 = startIsLowReach ? segLow1 : Vector256.LoadUnsafe(ref segmentRef, (nuint)(localRow + lowReach + 1));
            var inRange = Vector256.Equals(segLowReach1, Vector256.LoadUnsafe(ref segmentRef, (nuint)(localRow + highReach + 1)));
            var before = (beforeRaw.AsInt32() & continues).AsSingle();
            var operandNonFin = Vector256.Equals(after.AsUInt32() & exponent, exponent)
                | Vector256.Equals(before.AsUInt32() & exponent, exponent);
            var difference = (after.AsUInt32() & ~operandNonFin).AsSingle()
                - (before.AsUInt32() & ~operandNonFin).AsSingle();
            var finite = ~(operandNonFin | Vector256.Equals(difference.AsUInt32() & exponent, exponent));
            var ok = (inRange.AsUInt32() & finite).AsSingle();
            if (TOutput.WritesValues)
                Vector256.ConditionalSelect(ok, difference, fillBlock).StoreUnsafe(ref resultRef, (nuint)row);
            if (TOutput.WritesValid)
                WriteValidityMask8(ref validRef, ref patterns, row, ok);
        }

        return row;
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static int PrefixRowsBlocks256SameSegmentUnscaled<TOutput>(
        float[] prefix,
        int[] lastGap,
        Span<float> result,
        Span<bool> valid,
        int bufOrigin,
        int row,
        int lastBlock,
        int start,
        int end,
        float fill)
        where TOutput : struct, IPrefixOutput
    {
        ref var prefixRef = ref MemoryMarshal.GetArrayDataReference(prefix);
        ref var gapRef = ref MemoryMarshal.GetArrayDataReference(lastGap);
        ref var resultRef = ref MemoryMarshal.GetReference(result);
        ref var validRef = ref MathBlockFlagBytes.Of(ref MemoryMarshal.GetReference(valid));
        ref var patterns = ref MemoryMarshal.GetArrayDataReference(PrefixValidityPatterns);
        var fillBlock = Vector256.Create(fill);
        var exponent = Vector256.Create(ExponentMaskBits);
        var lanes = Vector256.Create(0, 1, 2, 3, 4, 5, 6, 7);
        for (; row <= lastBlock; row += Vector256<float>.Count)
        {
            var localRow = row - bufOrigin;
            var after = Vector256.LoadUnsafe(ref prefixRef, (nuint)(localRow + end + 1));
            var before = Vector256.LoadUnsafe(ref prefixRef, (nuint)(localRow + start));
            var inRange = Vector256.LessThan(Vector256.LoadUnsafe(ref gapRef, (nuint)(localRow + end)), Vector256.Create(row + start) + lanes);
            var operandNonFin = Vector256.Equals(after.AsUInt32() & exponent, exponent)
                | Vector256.Equals(before.AsUInt32() & exponent, exponent);
            var difference = (after.AsUInt32() & ~operandNonFin).AsSingle()
                - (before.AsUInt32() & ~operandNonFin).AsSingle();
            var finite = ~(operandNonFin | Vector256.Equals(difference.AsUInt32() & exponent, exponent));
            var ok = (inRange.AsUInt32() & finite).AsSingle();
            if (TOutput.WritesValues)
                Vector256.ConditionalSelect(ok, difference, fillBlock).StoreUnsafe(ref resultRef, (nuint)row);
            if (TOutput.WritesValid)
                WriteValidityMask8(ref validRef, ref patterns, row, ok);
        }

        return row;
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static int PrefixRowsBlocks256General<TOutput>(
        float[] prefix,
        byte[] prefixScaled,
        int[] segment,
        int[] lastGap,
        Span<float> result,
        Span<bool> valid,
        int bufOrigin,
        int row,
        int lastBlock,
        int start,
        int end,
        int lowReach,
        int highReach,
        float fill)
        where TOutput : struct, IPrefixOutput
    {
        ref var prefixRef = ref MemoryMarshal.GetArrayDataReference(prefix);
        ref var scaledRef = ref MemoryMarshal.GetArrayDataReference(prefixScaled);
        ref var segmentRef = ref MemoryMarshal.GetArrayDataReference(segment);
        ref var gapRef = ref MemoryMarshal.GetArrayDataReference(lastGap);
        ref var resultRef = ref MemoryMarshal.GetReference(result);
        ref var validRef = ref MathBlockFlagBytes.Of(ref MemoryMarshal.GetReference(valid));
        ref var patterns = ref MemoryMarshal.GetArrayDataReference(PrefixValidityPatterns);
        var fillBlock = Vector256.Create(fill);
        var exponent = Vector256.Create(ExponentMaskBits);
        var lanes = Vector256.Create(0, 1, 2, 3, 4, 5, 6, 7);
        var startIsLowReach = start == lowReach;
        for (; row <= lastBlock; row += Vector256<float>.Count)
        {
            var localRow = row - bufOrigin;
            var low = localRow + start;
            var high1 = localRow + end + 1;
            var after = Vector256.LoadUnsafe(ref prefixRef, (nuint)high1);
            var beforeRaw = Vector256.LoadUnsafe(ref prefixRef, (nuint)low);
            var segLow1 = Vector256.LoadUnsafe(ref segmentRef, (nuint)(low + 1));
            var continues = Vector256.Equals(Vector256.LoadUnsafe(ref segmentRef, (nuint)low), segLow1);
            var segLowReach1 = startIsLowReach ? segLow1 : Vector256.LoadUnsafe(ref segmentRef, (nuint)(localRow + lowReach + 1));
            var inRange = Vector256.Equals(segLowReach1, Vector256.LoadUnsafe(ref segmentRef, (nuint)(localRow + highReach + 1)))
                & Vector256.LessThan(Vector256.LoadUnsafe(ref gapRef, (nuint)(localRow + end)), Vector256.Create(row + start) + lanes);
            var afterSc = MathBlockFlagBytes.Read<ulong>(ref Unsafe.Add(ref scaledRef, high1));
            var beforeSc = MathBlockFlagBytes.Read<ulong>(ref Unsafe.Add(ref scaledRef, low));
            var (difference, operandNonFin) = ComputePrefixDiff8(after, beforeRaw, continues, afterSc, beforeSc, exponent);
            var finite = ~(operandNonFin | Vector256.Equals(difference.AsUInt32() & exponent, exponent));
            var ok = (inRange.AsUInt32() & finite).AsSingle();
            if (TOutput.WritesValues)
                Vector256.ConditionalSelect(ok, difference, fillBlock).StoreUnsafe(ref resultRef, (nuint)row);
            if (TOutput.WritesValid)
                WriteValidityMask8(ref validRef, ref patterns, row, ok);
        }

        return row;
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static int PrefixRowsBlocks<TOutput>(
        float[] prefix,
        byte[] prefixScaled,
        int[] segment,
        int[] lastGap,
        Span<float> result,
        Span<bool> valid,
        int bufOrigin,
        int row,
        int tileLast,
        int start,
        int end,
        int lowReach,
        int highReach,
        float fill,
        bool allSameSegment,
        bool tileHasNoGap,
        bool tileHasNoScaled)
        where TOutput : struct, IPrefixOutput
    {
        if (Vector256.IsHardwareAccelerated && BitConverter.IsLittleEndian && tileLast - row + 1 >= Vector256<float>.Count)
        {
            var lastBlock256 = tileLast - Vector256<float>.Count + 1;
            if (tileHasNoScaled)
            {
                if (allSameSegment && tileHasNoGap)
                    row = PrefixRowsBlocks256Fast<TOutput>(prefix, result, valid, bufOrigin, row, lastBlock256, start, end, fill);
                else if (tileHasNoGap)
                    row = PrefixRowsBlocks256NoGapUnscaled<TOutput>(prefix, segment, result, valid, bufOrigin, row, lastBlock256, start, end, lowReach, highReach, fill);
                else if (allSameSegment)
                    row = PrefixRowsBlocks256SameSegmentUnscaled<TOutput>(prefix, lastGap, result, valid, bufOrigin, row, lastBlock256, start, end, fill);
                else
                    row = PrefixRowsBlocks256General<TOutput>(prefix, prefixScaled, segment, lastGap, result, valid, bufOrigin, row, lastBlock256, start, end, lowReach, highReach, fill);
            }
            else
            {
                row = PrefixRowsBlocks256General<TOutput>(prefix, prefixScaled, segment, lastGap, result, valid, bufOrigin, row, lastBlock256, start, end, lowReach, highReach, fill);
            }
        }

        var lastBlock = tileLast - MathBlockSimd.BlockWidth + 1;
        if (row <= lastBlock)
        {
            ref var prefixRef = ref MemoryMarshal.GetArrayDataReference(prefix);
            ref var scaledRef = ref MemoryMarshal.GetArrayDataReference(prefixScaled);
            ref var segmentRef = ref MemoryMarshal.GetArrayDataReference(segment);
            ref var gapRef = ref MemoryMarshal.GetArrayDataReference(lastGap);
            ref var resultRef = ref MemoryMarshal.GetReference(result);
            ref var validRef = ref MathBlockFlagBytes.Of(ref MemoryMarshal.GetReference(valid));
            ref var patterns = ref MemoryMarshal.GetArrayDataReference(PrefixValidityPatterns);
            var fillBlock = Vector128.Create(fill);
            var exponent = Vector128.Create(ExponentMaskBits);
            var lanes = Vector128.Create(0, 1, 2, 3);
            for (; row <= lastBlock; row += MathBlockSimd.BlockWidth)
            {
                var localRow = row - bufOrigin;
                var low = localRow + start;
                var high1 = localRow + end + 1;
                var after = Vector128.LoadUnsafe(ref prefixRef, (nuint)high1);
                var beforeRaw = Vector128.LoadUnsafe(ref prefixRef, (nuint)low);
                var continues = Vector128.Equals(Vector128.LoadUnsafe(ref segmentRef, (nuint)low), Vector128.LoadUnsafe(ref segmentRef, (nuint)(low + 1)));
                var inRange = Vector128.Equals(Vector128.LoadUnsafe(ref segmentRef, (nuint)(localRow + lowReach + 1)), Vector128.LoadUnsafe(ref segmentRef, (nuint)(localRow + highReach + 1)))
                    & Vector128.LessThan(Vector128.LoadUnsafe(ref gapRef, (nuint)(localRow + end)), Vector128.Create(row + start) + lanes);
                var afterSc = MathBlockFlagBytes.Read<uint>(ref Unsafe.Add(ref scaledRef, high1));
                var beforeSc = MathBlockFlagBytes.Read<uint>(ref Unsafe.Add(ref scaledRef, low));
                var (difference, operandNonFin) = ComputePrefixDiff4(after, beforeRaw, continues, afterSc, beforeSc, exponent);
                var finite = ~(operandNonFin | Vector128.Equals(difference.AsUInt32() & exponent, exponent));
                var ok = (inRange.AsUInt32() & finite).AsSingle();
                if (TOutput.WritesValues)
                    Vector128.ConditionalSelect(ok, difference, fillBlock).StoreUnsafe(ref resultRef, (nuint)row);
                if (TOutput.WritesValid)
                    Unsafe.WriteUnaligned(ref Unsafe.Add(ref validRef, row), Unsafe.Add(ref patterns, (int)ok.ExtractMostSignificantBits()));
            }
        }

        return row;
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static void PrefixRowsPassScalar(
        float[] prefix,
        byte[] prefixScaled,
        int[] segment,
        int[] lastGap,
        Span<float> result,
        Span<bool> valid,
        int bufOrigin,
        int firstRow,
        int last,
        int start,
        int end,
        int lowReach,
        int highReach,
        float fill)
    {
        var writeValues = !result.IsEmpty;
        var writeValid = !valid.IsEmpty;
        for (var row = firstRow; row <= last; row++)
        {
            var localRow = row - bufOrigin;
            var low = localRow + start;
            var high = localRow + end;
            var inRange = segment[localRow + lowReach + 1] == segment[localRow + highReach + 1] && lastGap[high] < row + start;
            var afterVal = prefixScaled[high + 1] != 0 ? MathBlockSimd.ScaleDown(prefix[high + 1]) : prefix[high + 1];
            var beforeVal = 0f;
            if (segment[low] == segment[low + 1])
                beforeVal = prefixScaled[low] != 0 ? MathBlockSimd.ScaleDown(prefix[low]) : prefix[low];
            var difference = MathBlockSimd.SubtractTinySafe(afterVal, beforeVal);
            var ok = inRange && float.IsFinite(difference);
            if (writeValues)
                result[row] = ok ? difference : fill;
            if (writeValid)
                valid[row] = ok;
        }
    }
}
