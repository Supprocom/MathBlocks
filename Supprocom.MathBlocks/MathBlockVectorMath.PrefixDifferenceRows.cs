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
// entry in front of row 0 is zero), and lazily materializes the segment number of each row, the last unavailable row up to each row, and the scaled-value flags only while a tile
// actually contains resets, gaps, or tiny values. Row t is then a lookup at t + start and t + end, which the main pass does eight rows at a time:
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
        SixteenthTinyBits = (123u - 100u) << 23,
        EighthTinyBits = (124u - 100u) << 23,
        TinyBits = (127u - 100u) << 23,
        SafeNormalBits = (127u - 76u) << 23,
        ScaleExp = 149u << 23,
        TwoToThe23Bits = 0x4b00_0000u,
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

    // Mutable scan state carried across sliding tiles so clean tiles skip writing and sliding segment, gap, and scaled arrays.
    private struct PrefixScanState
    {
        public float Acc;
        public int Number;
        public int Gap;
        public int LastScaledIndex;
        public int LastSegChange;
        public int LastNonFiniteIndex;
        public bool ScaledMode;
        public bool SegmentMaterialized;
        public bool GapMaterialized;
        public bool ScaledMaterialized;
    }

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

    [MethodImpl(MethodImplOptions.NoInlining)]
    private static void FillIntScratch(ref int destination, int count, int value)
    {
        var index = 0;
        if (Vector256.IsHardwareAccelerated)
        {
            var block = Vector256.Create(value);
            for (; index <= count - Vector256<int>.Count; index += Vector256<int>.Count)
                block.StoreUnsafe(ref destination, (nuint)index);
        }

        for (; index < count; index++)
            Unsafe.Add(ref destination, index) = value;
    }

    [MethodImpl(MethodImplOptions.NoInlining)]
    private static void ZeroByteScratch(ref byte destination, int count)
    {
        var index = 0;
        if (Vector256.IsHardwareAccelerated)
        {
            var zero = Vector256<byte>.Zero;
            for (; index <= count - Vector256<byte>.Count; index += Vector256<byte>.Count)
                zero.StoreUnsafe(ref destination, (nuint)index);
        }

        for (; index < count; index++)
            Unsafe.Add(ref destination, index) = 0;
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
        var state = new PrefixScanState
        {
            Gap = -1,
            LastScaledIndex = -1,
            LastSegChange = 0,
            LastNonFiniteIndex = -1,
            SegmentMaterialized = true
        };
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
                    SlidePrefixBuffers(prefix, prefixScaled, segment, lastGap, newOrigin - bufOrigin, computed - newOrigin, newOrigin, ref state);
                    bufOrigin = newOrigin;
                }
            }

            var needed = tileLast + highReach + 1;
            if (computed < needed)
            {
                AdvancePrefixPass(
                    values, available, counts, prefix, prefixScaled, segment, lastGap,
                    bufOrigin, computed, needed, ref state);
                computed = needed;
            }

            var allSameSegment = !state.SegmentMaterialized
                || segment[tileFirst + lowReach - bufOrigin] == segment[tileLast + highReach + 1 - bufOrigin];
            var tileHasNoGap = !state.GapMaterialized
                ? state.Gap < tileFirst + start
                : lastGap[tileLast + end - bufOrigin] < tileFirst + start;
            var tileHasNoScaled = state.LastScaledIndex < tileFirst + start;
            var tileAllFinite = state.LastNonFiniteIndex < tileFirst + start;
            PrefixRowsTile(
                prefix, prefixScaled, segment, lastGap, outValues, outValid,
                bufOrigin, tileFirst, tileLast, start, end, lowReach, highReach, fill,
                allSameSegment, tileHasNoGap, tileHasNoScaled, tileAllFinite);
        }
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void SlidePrefixBuffers(
        float[] prefix,
        byte[] prefixScaled,
        int[] segment,
        int[] lastGap,
        int shift,
        int keepGap,
        int newOrigin,
        ref PrefixScanState state)
    {
        var keepPrefix = keepGap + 1;
        prefix.AsSpan(shift, keepPrefix).CopyTo(prefix);
        if (state.LastSegChange < newOrigin)
            state.SegmentMaterialized = false;
        else if (state.SegmentMaterialized)
            segment.AsSpan(shift, keepPrefix).CopyTo(segment);

        if (state.Gap < newOrigin)
            state.GapMaterialized = false;
        else if (state.GapMaterialized && keepGap > 0)
            lastGap.AsSpan(shift, keepGap).CopyTo(lastGap);

        if (state.LastScaledIndex < newOrigin)
            state.ScaledMaterialized = false;
        else if (state.ScaledMaterialized)
            prefixScaled.AsSpan(shift, keepPrefix).CopyTo(prefixScaled);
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
        ref PrefixScanState state)
    {
        ref var flags = ref MathBlockFlagBytes.Of(ref MemoryMarshal.GetReference(available));
        ref var inputValues = ref MemoryMarshal.GetReference(values);
        ref var rowCounts = ref MemoryMarshal.GetReference(counts);
        ref var prefixRef = ref MemoryMarshal.GetArrayDataReference(prefix);
        ref var scaledRef = ref MemoryMarshal.GetArrayDataReference(prefixScaled);
        ref var segmentRef = ref MemoryMarshal.GetArrayDataReference(segment);
        ref var gapRef = ref MemoryMarshal.GetArrayDataReference(lastGap);
        var row = fromRow;
        var canUse256 = Vector256.IsHardwareAccelerated && BitConverter.IsLittleEndian;

        while (row < toRow)
        {
            if (canUse256 && row <= toRow - Vector256<float>.Count)
            {
                var before = row;
                TryAdvancePrefix8(
                    ref inputValues, ref flags, ref rowCounts, ref prefixRef, ref scaledRef, ref segmentRef, ref gapRef,
                    bufOrigin, ref row, toRow, ref state);
                if (row > before)
                    continue;
            }

            if (MathBlockSimd.UseBlocks && row <= toRow - MathBlockSimd.BlockWidth)
            {
                AdvancePrefixPassSimd4(
                    ref inputValues, ref flags, ref rowCounts, ref prefixRef, ref scaledRef, ref segmentRef, ref gapRef,
                    bufOrigin, ref row, toRow, ref state);
                continue;
            }

            StepPrefixRowScalar(
                ref inputValues, ref flags, ref rowCounts, ref prefixRef, ref scaledRef, ref segmentRef, ref gapRef,
                row - bufOrigin, row, ref state);
            row++;
        }
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void TryAdvancePrefix8(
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
        ref PrefixScanState state)
    {
        var accAbs = BitConverter.SingleToUInt32Bits(state.Acc) & ~SignMaskBits;
        if (!state.ScaledMode)
        {
            if (accAbs == ExponentMaskBits)
            {
                var before = row;
                AdvanceInfiniteAcc8(
                    ref inputValues, ref flags, ref rowCounts, ref prefixRef, ref scaledRef, ref segmentRef, ref gapRef,
                    bufOrigin, ref row, toRow, ref state);
                if (row > before || row > toRow - Vector256<float>.Count)
                    return;
            }
            else if (!state.ScaledMaterialized && (accAbs == 0u || (accAbs >= SafeNormalBits && accAbs < ExponentMaskBits)))
            {
                var before = row;
                if (state.GapMaterialized)
                {
                    AdvanceGappedSafeNormal8(
                        ref inputValues, ref flags, ref rowCounts, ref prefixRef, ref segmentRef, ref gapRef,
                        bufOrigin, ref row, toRow, ref state);
                }
                else if (state.SegmentMaterialized)
                {
                    AdvanceSegmentedSafeNormal8(
                        ref inputValues, ref flags, ref rowCounts, ref prefixRef, ref segmentRef,
                        bufOrigin, ref row, toRow, ref state);
                }
                else
                {
                    AdvanceCleanSafeNormal8(
                        ref inputValues, ref flags, ref rowCounts, ref prefixRef,
                        bufOrigin, ref row, toRow, ref state);
                }

                if (row > before || row > toRow - Vector256<float>.Count)
                    return;
            }

            if (accAbs <= ExponentMaskBits)
            {
                AdvanceGeneralFinite8(
                    ref inputValues, ref flags, ref rowCounts, ref prefixRef, ref scaledRef, ref segmentRef, ref gapRef,
                    bufOrigin, ref row, toRow, ref state);
            }
        }
        else
        {
            if (!state.GapMaterialized && Math.Abs(state.Acc) < HalfScaledTinyLimit)
            {
                var before = row;
                AdvanceScaled8(
                    ref inputValues, ref flags, ref rowCounts, ref prefixRef, ref scaledRef, ref segmentRef,
                    bufOrigin, ref row, toRow, ref state);
                if (row > before || row > toRow - Vector256<float>.Count)
                    return;
            }

            AdvanceGeneralFinite8(
                ref inputValues, ref flags, ref rowCounts, ref prefixRef, ref scaledRef, ref segmentRef, ref gapRef,
                bufOrigin, ref row, toRow, ref state);
        }
    }

    // Fast 8-row scan for clean, all-available, reset-free safe-normal spans: every value is 0 or >= 2^-76 (an exact multiple of 2^-99),
    // so by induction every running sum is 0 or >= 2^-99 > TinyLimit without post-checks or metadata writes.
    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static void AdvanceCleanSafeNormal8(
        ref float inputValues,
        ref byte flags,
        ref float rowCounts,
        ref float prefixRef,
        int bufOrigin,
        ref int row,
        int toRow,
        ref PrefixScanState state)
    {
        var acc = state.Acc;
        var zero = Vector256<float>.Zero;
        var signMask = Vector256.Create(0x7fff_ffff);
        var maxInt = Vector256.Create(int.MaxValue);
        var shiftedSafe = Vector256.Create(int.MinValue + (int)SafeNormalBits - 1);
        var expMask = Vector256.Create((int)ExponentMaskBits);
        var limit = toRow - Vector256<float>.Count;
        var current = row;
        var dst = current - bufOrigin + 1;
        while (current <= limit)
        {
            if (MathBlockFlagBytes.Read<ulong>(ref Unsafe.Add(ref flags, current)) != AllEightScaled)
                break;
            var c8 = Vector256.LoadUnsafe(ref rowCounts, (nuint)current);
            if (Vector256.Equals(c8, zero).ExtractMostSignificantBits() != 0u)
                break;
            var v8 = Vector256.LoadUnsafe(ref inputValues, (nuint)current);
            var vAbs = v8.AsInt32() & signMask;
            if ((Vector256.LessThan(vAbs + maxInt, shiftedSafe) | Vector256.GreaterThanOrEqual(vAbs, expMask)) != Vector256<int>.Zero)
                break;

            acc += Unsafe.Add(ref inputValues, current);
            Unsafe.Add(ref prefixRef, dst) = acc;
            acc += Unsafe.Add(ref inputValues, current + 1);
            Unsafe.Add(ref prefixRef, dst + 1) = acc;
            acc += Unsafe.Add(ref inputValues, current + 2);
            Unsafe.Add(ref prefixRef, dst + 2) = acc;
            acc += Unsafe.Add(ref inputValues, current + 3);
            Unsafe.Add(ref prefixRef, dst + 3) = acc;
            acc += Unsafe.Add(ref inputValues, current + 4);
            Unsafe.Add(ref prefixRef, dst + 4) = acc;
            acc += Unsafe.Add(ref inputValues, current + 5);
            Unsafe.Add(ref prefixRef, dst + 5) = acc;
            acc += Unsafe.Add(ref inputValues, current + 6);
            Unsafe.Add(ref prefixRef, dst + 6) = acc;
            acc += Unsafe.Add(ref inputValues, current + 7);
            Unsafe.Add(ref prefixRef, dst + 7) = acc;
            current += Vector256<float>.Count;
            dst += Vector256<float>.Count;
        }

        if (current > row)
        {
            if (!float.IsFinite(acc))
                state.LastNonFiniteIndex = current;
            state.Acc = acc;
            row = current;
        }
    }

    // Fast 8-row scan for all-available, unscaled safe-normal spans when segment numbers are active (e.g. periodic resets).
    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static void AdvanceSegmentedSafeNormal8(
        ref float inputValues,
        ref byte flags,
        ref float rowCounts,
        ref float prefixRef,
        ref int segmentRef,
        int bufOrigin,
        ref int row,
        int toRow,
        ref PrefixScanState state)
    {
        var acc = state.Acc;
        var number = state.Number;
        var lastSegChange = state.LastSegChange;
        var lastNonFinite = state.LastNonFiniteIndex;
        var zero = Vector256<float>.Zero;
        var signMask = Vector256.Create(0x7fff_ffff);
        var maxInt = Vector256.Create(int.MaxValue);
        var shiftedSafe = Vector256.Create(int.MinValue + (int)SafeNormalBits - 1);
        var expMask = Vector256.Create((int)ExponentMaskBits);
        var limit = toRow - Vector256<float>.Count;
        var current = row;
        var dst = current - bufOrigin + 1;
        while (current <= limit)
        {
            if (MathBlockFlagBytes.Read<ulong>(ref Unsafe.Add(ref flags, current)) != AllEightScaled)
                break;
            var v8 = Vector256.LoadUnsafe(ref inputValues, (nuint)current);
            var vAbs = v8.AsInt32() & signMask;
            if ((Vector256.LessThan(vAbs + maxInt, shiftedSafe) | Vector256.GreaterThanOrEqual(vAbs, expMask)) != Vector256<int>.Zero)
                break;
            var c8 = Vector256.LoadUnsafe(ref rowCounts, (nuint)current);
            var zeroCounts = Vector256.Equals(c8, zero).AsInt32();
            if (zeroCounts == Vector256<int>.Zero)
            {
                acc += Unsafe.Add(ref inputValues, current);
                Unsafe.Add(ref prefixRef, dst) = acc;
                acc += Unsafe.Add(ref inputValues, current + 1);
                Unsafe.Add(ref prefixRef, dst + 1) = acc;
                acc += Unsafe.Add(ref inputValues, current + 2);
                Unsafe.Add(ref prefixRef, dst + 2) = acc;
                acc += Unsafe.Add(ref inputValues, current + 3);
                Unsafe.Add(ref prefixRef, dst + 3) = acc;
                acc += Unsafe.Add(ref inputValues, current + 4);
                Unsafe.Add(ref prefixRef, dst + 4) = acc;
                acc += Unsafe.Add(ref inputValues, current + 5);
                Unsafe.Add(ref prefixRef, dst + 5) = acc;
                acc += Unsafe.Add(ref inputValues, current + 6);
                Unsafe.Add(ref prefixRef, dst + 6) = acc;
                acc += Unsafe.Add(ref inputValues, current + 7);
                Unsafe.Add(ref prefixRef, dst + 7) = acc;
                Vector256.Create(number).StoreUnsafe(ref segmentRef, (nuint)dst);
            }
            else
            {
                StepSegmentedSafeNormalWithResets8(
                    v8, zeroCounts, signMask, expMask, ref prefixRef, ref segmentRef, current, dst,
                    ref acc, ref number, ref lastSegChange, ref lastNonFinite);
            }

            current += Vector256<float>.Count;
            dst += Vector256<float>.Count;
        }

        if (current > row)
        {
            if (!float.IsFinite(acc))
                lastNonFinite = current;
            state.Acc = acc;
            state.Number = number;
            state.LastSegChange = lastSegChange;
            state.LastNonFiniteIndex = lastNonFinite;
            row = current;
        }
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void StepSegmentedSafeNormalWithResets8(
        Vector256<float> v8,
        Vector256<int> zeroCounts,
        Vector256<int> signMask,
        Vector256<int> expMask,
        ref float prefixRef,
        ref int segmentRef,
        int current,
        int dst,
        ref float acc,
        ref int number,
        ref int lastSegChange,
        ref int lastNonFinite)
    {
        if (!float.IsFinite(acc))
            lastNonFinite = current;
        var (finalVec, nextAcc) = ComputeUnscaledPrefix8WithResets(acc, v8, zeroCounts);
        finalVec.StoreUnsafe(ref prefixRef, (nuint)dst);
        if (Vector256.GreaterThanOrEqual(finalVec.AsInt32() & signMask, expMask) != Vector256<int>.Zero)
            lastNonFinite = current + Vector256<float>.Count;
        acc = nextAcc;
        StoreSegmentWithResets8(ref segmentRef, dst, zeroCounts, ref number);
        lastSegChange = current + Vector256<float>.Count - 1;
    }

    // Fast 8-row branchless scan for safe-normal spans with unavailable rows (avoids branch mispredictions on sparse gaps).
    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static void AdvanceGappedSafeNormal8(
        ref float inputValues,
        ref byte flags,
        ref float rowCounts,
        ref float prefixRef,
        ref int segmentRef,
        ref int gapRef,
        int bufOrigin,
        ref int row,
        int toRow,
        ref PrefixScanState state)
    {
        var acc = state.Acc;
        var number = state.Number;
        var gap = state.Gap;
        var lastSegChange = state.LastSegChange;
        var lastNonFinite = state.LastNonFiniteIndex;
        var segMat = state.SegmentMaterialized;
        var zero = Vector256<float>.Zero;
        var signMask = Vector256.Create(0x7fff_ffff);
        var maxInt = Vector256.Create(int.MaxValue);
        var shiftedSafe = Vector256.Create(int.MinValue + (int)SafeNormalBits - 1);
        var expMask = Vector256.Create((int)ExponentMaskBits);
        var lanes8 = Vector256.Create(0, 1, 2, 3, 4, 5, 6, 7);
        var limit = toRow - Vector256<float>.Count;
        var current = row;
        var localRow = current - bufOrigin;
        while (current <= limit)
        {
            var flagWord = MathBlockFlagBytes.Read<ulong>(ref Unsafe.Add(ref flags, current));
            var unavailable = LoadUnavailableMask8(flagWord);
            var vMasked = (Vector256.LoadUnsafe(ref inputValues, (nuint)current).AsInt32() & ~unavailable).AsSingle();
            var vAbs = vMasked.AsInt32() & signMask;
            if ((Vector256.LessThan(vAbs + maxInt, shiftedSafe) | Vector256.GreaterThanOrEqual(vAbs, expMask)) != Vector256<int>.Zero)
                break;

            var c8 = Vector256.LoadUnsafe(ref rowCounts, (nuint)current);
            var zeroCounts = Vector256.Equals(c8, zero).AsInt32();
            if (zeroCounts == Vector256<int>.Zero)
            {
                var (loVec, lo3) = ComputeUnscaledPrefix4NoReset(acc, vMasked.GetLower());
                var (hiVec, hi3) = ComputeUnscaledPrefix4NoReset(lo3, vMasked.GetUpper());
                Vector256.Create(loVec, hiVec).StoreUnsafe(ref prefixRef, (nuint)(localRow + 1));
                acc = hi3;
                if (segMat)
                    Vector256.Create(number).StoreUnsafe(ref segmentRef, (nuint)(localRow + 1));
            }
            else
            {
                if (!segMat)
                    break;
                StepGappedSafeNormalWithResets8(
                    vMasked, zeroCounts, signMask, expMask, ref prefixRef, ref segmentRef,
                    localRow, current, ref acc, ref number, ref lastSegChange, ref lastNonFinite);
            }

            StoreGap8Branchless(ref gapRef, localRow, current, unavailable, lanes8, ref gap);
            current += Vector256<float>.Count;
            localRow += Vector256<float>.Count;
        }

        if (current > row)
        {
            if (!float.IsFinite(acc))
                lastNonFinite = current;
            state.Acc = acc;
            state.Number = number;
            state.Gap = gap;
            state.LastSegChange = lastSegChange;
            state.LastNonFiniteIndex = lastNonFinite;
            row = current;
        }
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void StepGappedSafeNormalWithResets8(
        Vector256<float> vMasked,
        Vector256<int> zeroCounts,
        Vector256<int> signMask,
        Vector256<int> expMask,
        ref float prefixRef,
        ref int segmentRef,
        int localRow,
        int current,
        ref float acc,
        ref int number,
        ref int lastSegChange,
        ref int lastNonFinite)
    {
        if (!float.IsFinite(acc))
            lastNonFinite = current;
        var (finalVec, nextAcc) = ComputeUnscaledPrefix8WithResets(acc, vMasked, zeroCounts);
        finalVec.StoreUnsafe(ref prefixRef, (nuint)(localRow + 1));
        if (Vector256.GreaterThanOrEqual(finalVec.AsInt32() & signMask, expMask) != Vector256<int>.Zero)
            lastNonFinite = current + Vector256<float>.Count;
        acc = nextAcc;
        StoreSegmentWithResets8(ref segmentRef, localRow + 1, zeroCounts, ref number);
        lastSegChange = current + Vector256<float>.Count - 1;
    }

    // Fast 8-row speculative scan for finite spans including tiny normals, isolated subnormals on zero, and mixed gaps/resets:
    // flushes subnormal inputs and commits all 8 lanes whenever every flushed subnormal is absorbed by |sum| >= TinyLimit.
    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static void AdvanceGeneralFinite8(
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
        ref PrefixScanState state)
    {
        ref var patterns = ref MemoryMarshal.GetArrayDataReference(PrefixValidityPatterns);
        var signMask = Vector256.Create(0x7fff_ffff);
        var maxInt = Vector256.Create(int.MaxValue);
        var shiftedExpOne = Vector256.Create(int.MinValue + (int)ExpOneBits - 1);
        var shiftedTiny = Vector256.Create(int.MinValue + (int)TinyBits - 1);
        var tinyVec = Vector256.Create((int)TinyBits);
        var expMask = Vector256.Create((int)ExponentMaskBits);
        var lanes8 = Vector256.Create(0, 1, 2, 3, 4, 5, 6, 7);
        var limit = toRow - Vector256<float>.Count;
        var current = row;
        var localRow = current - bufOrigin;
        while (current <= limit)
        {
            if (!StepGeneralFiniteBlock8(
                ref inputValues, ref flags, ref rowCounts, ref prefixRef, ref scaledRef, ref segmentRef, ref gapRef, ref patterns,
                localRow, current, signMask, maxInt, shiftedExpOne, shiftedTiny, tinyVec, expMask, lanes8, ref state))
            {
                break;
            }

            current += Vector256<float>.Count;
            localRow += Vector256<float>.Count;
            if (!state.ScaledMode && !state.SegmentMaterialized
                && (BitConverter.SingleToUInt32Bits(state.Acc) & ~SignMaskBits) == ExponentMaskBits)
            {
                break;
            }
        }

        row = current;
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static bool StepGeneralFiniteBlock8(
        ref float inputValues,
        ref byte flags,
        ref float rowCounts,
        ref float prefixRef,
        ref byte scaledRef,
        ref int segmentRef,
        ref int gapRef,
        ref uint patterns,
        int localRow,
        int current,
        Vector256<int> signMask,
        Vector256<int> maxInt,
        Vector256<int> shiftedExpOne,
        Vector256<int> shiftedTiny,
        Vector256<int> tinyVec,
        Vector256<int> expMask,
        Vector256<int> lanes8,
        ref PrefixScanState state)
    {
        var flagWord = MathBlockFlagBytes.Read<ulong>(ref Unsafe.Add(ref flags, current));
        var vMasked = Vector256.LoadUnsafe(ref inputValues, (nuint)current);
        var unavailable = Vector256<int>.Zero;
        if (flagWord != AllEightScaled)
        {
            unavailable = LoadUnavailableMask8(flagWord);
            vMasked = (vMasked.AsInt32() & ~unavailable).AsSingle();
            if (unavailable != Vector256<int>.Zero && !state.GapMaterialized)
            {
                FillIntScratch(ref gapRef, localRow, state.Gap);
                state.GapMaterialized = true;
            }
        }

        var vAbs = vMasked.AsInt32() & signMask;
        if (Vector256.GreaterThanOrEqual(vAbs, expMask) != Vector256<int>.Zero)
            return false;

        var zeroCounts = Vector256.Equals(Vector256.LoadUnsafe(ref rowCounts, (nuint)current), Vector256<float>.Zero).AsInt32();
        var noReset = zeroCounts == Vector256<int>.Zero;
        if (!noReset && !state.SegmentMaterialized)
        {
            FillIntScratch(ref segmentRef, localRow + 1, state.Number);
            state.SegmentMaterialized = true;
        }

        if (state.ScaledMode && Math.Abs(state.Acc) < TwoToThe23)
        {
            return TryStepLeadingSubnormalAcc8(
                vMasked, vAbs, noReset, zeroCounts, unavailable, signMask, maxInt, shiftedExpOne, shiftedTiny, tinyVec, expMask, lanes8,
                ref prefixRef, ref scaledRef, ref segmentRef, ref gapRef, ref patterns, localRow, current, ref state);
        }

        var subnormalLanes = Vector256.LessThan(vAbs + maxInt, shiftedExpOne);
        var vClean = (vMasked.AsInt32() & ~subnormalLanes).AsSingle();
        var unscaledAcc = state.ScaledMode
            ? BitConverter.UInt32BitsToSingle(BitConverter.SingleToUInt32Bits(state.Acc) - ScaleExp)
            : state.Acc;
        var (sVec, sLast) = ComputeGeneralPrefix8(unscaledAcc, vClean, noReset, zeroCounts);
        var sAbs = sVec.AsInt32() & signMask;
        var hitSub = subnormalLanes & Vector256.LessThan(sAbs, tinyVec);
        if (hitSub != Vector256<int>.Zero)
        {
            return TryStepSingleSubnormalOnZero8(
                vMasked, vAbs, sVec, sAbs, hitSub, noReset, zeroCounts, unavailable, maxInt, shiftedExpOne, shiftedTiny, tinyVec, expMask, lanes8,
                ref prefixRef, ref scaledRef, ref segmentRef, ref gapRef, ref patterns, localRow, current, ref state);
        }

        var sShift = sAbs + maxInt;
        var tinyLanes = Vector256.LessThan(sShift, shiftedTiny);
        if (tinyLanes != Vector256<int>.Zero)
        {
            return CommitTinyPrefix8(
                sVec, sAbs, sShift, tinyLanes, noReset, zeroCounts, unavailable, shiftedExpOne, expMask, lanes8,
                ref prefixRef, ref scaledRef, ref segmentRef, ref gapRef, ref patterns, localRow, current, unscaledAcc, ref state);
        }

        sVec.StoreUnsafe(ref prefixRef, (nuint)(localRow + 1));
        if (state.ScaledMaterialized)
            Unsafe.WriteUnaligned(ref Unsafe.Add(ref scaledRef, localRow + 1), 0ul);
        if ((!noReset && !float.IsFinite(unscaledAcc)) || Vector256.GreaterThanOrEqual(sAbs, expMask) != Vector256<int>.Zero)
            state.LastNonFiniteIndex = current + Vector256<float>.Count;
        state.Acc = sLast;
        state.ScaledMode = false;
        StoreMetadata8(ref segmentRef, ref gapRef, localRow, current, noReset, zeroCounts, unavailable, lanes8, ref state);
        return true;
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static (Vector256<float> Vec, float Last) ComputeGeneralPrefix8(
        float acc,
        Vector256<float> vClean,
        bool noReset,
        Vector256<int> zeroCounts)
    {
        if (noReset)
        {
            var (loVec, lo3) = ComputeUnscaledPrefix4NoReset(acc, vClean.GetLower());
            var (hiVec, hi3) = ComputeUnscaledPrefix4NoReset(lo3, vClean.GetUpper());
            return (Vector256.Create(loVec, hiVec), hi3);
        }

        return ComputeUnscaledPrefix8WithResets(acc, vClean, zeroCounts);
    }

    [MethodImpl(MethodImplOptions.NoInlining)]
    private static bool CommitTinyPrefix8(
        Vector256<float> sVec,
        Vector256<int> sAbs,
        Vector256<int> sShift,
        Vector256<int> tinyLanes,
        bool noReset,
        Vector256<int> zeroCounts,
        Vector256<int> unavailable,
        Vector256<int> shiftedExpOne,
        Vector256<int> expMask,
        Vector256<int> lanes8,
        ref float prefixRef,
        ref byte scaledRef,
        ref int segmentRef,
        ref int gapRef,
        ref uint patterns,
        int localRow,
        int current,
        float incomingAcc,
        ref PrefixScanState state)
    {
        if (Vector256.LessThan(sShift, shiftedExpOne) != Vector256<int>.Zero)
            return false;
        if (!state.ScaledMaterialized)
        {
            ZeroByteScratch(ref scaledRef, localRow + 1);
            state.ScaledMaterialized = true;
        }

        var stored = Vector256.ConditionalSelect(tinyLanes.AsSingle(), (sVec.AsUInt32() + Vector256.Create(ScaleExp)).AsSingle(), sVec);
        stored.StoreUnsafe(ref prefixRef, (nuint)(localRow + 1));
        WriteValidityMask8(ref scaledRef, ref patterns, localRow + 1, tinyLanes.AsSingle());
        state.LastScaledIndex = current + Vector256<float>.Count;
        if ((!noReset && !float.IsFinite(incomingAcc)) || Vector256.GreaterThanOrEqual(sAbs, expMask) != Vector256<int>.Zero)
            state.LastNonFiniteIndex = current + Vector256<float>.Count;
        state.Acc = stored.GetElement(7);
        state.ScaledMode = tinyLanes.GetElement(7) != 0;
        StoreMetadata8(ref segmentRef, ref gapRef, localRow, current, noReset, zeroCounts, unavailable, lanes8, ref state);
        return true;
    }

    // Handles an 8-row block where a single subnormal lands on exact +0 and is followed by zeros until a reset or a normal >= TinyLimit absorbs it.
    [MethodImpl(MethodImplOptions.NoInlining)]
    private static bool TryStepSingleSubnormalOnZero8(
        Vector256<float> vMasked,
        Vector256<int> vAbs,
        Vector256<float> sVec,
        Vector256<int> sAbs,
        Vector256<int> hitSub,
        bool noReset,
        Vector256<int> zeroCounts,
        Vector256<int> unavailable,
        Vector256<int> maxInt,
        Vector256<int> shiftedExpOne,
        Vector256<int> shiftedTiny,
        Vector256<int> tinyVec,
        Vector256<int> expMask,
        Vector256<int> lanes8,
        ref float prefixRef,
        ref byte scaledRef,
        ref int segmentRef,
        ref int gapRef,
        ref uint patterns,
        int localRow,
        int current,
        ref PrefixScanState state)
    {
        var hitMask = hitSub.AsSingle().ExtractMostSignificantBits();
        if ((hitMask & (hitMask - 1u)) != 0u)
            return false;
        if ((hitSub & ~Vector256.Equals(sVec, Vector256<float>.Zero).AsInt32()) != Vector256<int>.Zero)
            return false;
        var sShift = sAbs + maxInt;
        if (Vector256.LessThan(sShift, shiftedExpOne) != Vector256<int>.Zero)
            return false;

        var contMask = (Vector256.Equals(vMasked, Vector256<float>.Zero).AsInt32() & ~zeroCounts).AsSingle().ExtractMostSignificantBits();
        var stops = ~contMask & ~(hitMask | (hitMask - 1u));
        var termMask = stops & (0u - stops);
        var badTermMask = (~zeroCounts & Vector256.LessThan(vAbs, tinyVec)).AsSingle().ExtractMostSignificantBits();
        if ((termMask & badTermMask) != 0u)
            return false;

        var activeMask = (termMask - hitMask) & 0xFFu;
        var bitLanes = Vector256.Create(1, 2, 4, 8, 16, 32, 64, 128);
        var subActive = Vector256.Equals(Vector256.Create((int)activeMask) & bitLanes, bitLanes);
        var subBits = vMasked.AsInt32() & hitSub;
        var sub128 = subBits.GetLower() | subBits.GetUpper();
        sub128 |= Vector128.Shuffle(sub128, Vector128.Create(1, 0, 3, 2));
        sub128 |= Vector128.Shuffle(sub128, Vector128.Create(2, 3, 0, 1));
        var subScalarBits = sub128.AsUInt32().ToScalar();
        var subSign = subScalarBits & SignMaskBits;
        var subMag = subScalarBits ^ subSign;
        var subScaled = BitConverter.UInt32BitsToSingle(
            BitConverter.SingleToUInt32Bits(BitConverter.UInt32BitsToSingle(subMag | TwoToThe23Bits) - TwoToThe23) | subSign);

        if (!state.ScaledMaterialized)
        {
            ZeroByteScratch(ref scaledRef, localRow + 1);
            state.ScaledMaterialized = true;
        }

        var tinyLanes = Vector256.LessThan(sShift, shiftedTiny);
        var baseStored = Vector256.ConditionalSelect(tinyLanes.AsSingle(), (sVec.AsUInt32() + Vector256.Create(ScaleExp)).AsSingle(), sVec);
        var stored = Vector256.ConditionalSelect(subActive.AsSingle(), Vector256.Create(subScaled), baseStored);
        var scaledLanes = tinyLanes | subActive;
        stored.StoreUnsafe(ref prefixRef, (nuint)(localRow + 1));
        WriteValidityMask8(ref scaledRef, ref patterns, localRow + 1, scaledLanes.AsSingle());
        state.LastScaledIndex = current + Vector256<float>.Count;
        if ((!noReset && !float.IsFinite(state.Acc)) || Vector256.GreaterThanOrEqual(sAbs, expMask) != Vector256<int>.Zero)
            state.LastNonFiniteIndex = current + Vector256<float>.Count;
        state.Acc = stored.GetElement(7);
        state.ScaledMode = scaledLanes.GetElement(7) != 0;
        StoreMetadata8(ref segmentRef, ref gapRef, localRow, current, noReset, zeroCounts, unavailable, lanes8, ref state);
        return true;
    }

    // Handles an 8-row block entered with a scaled subnormal accumulator (|acc| < 2^23) followed by zeros until a reset or a normal >= TinyLimit absorbs it.
    [MethodImpl(MethodImplOptions.NoInlining)]
    private static bool TryStepLeadingSubnormalAcc8(
        Vector256<float> vMasked,
        Vector256<int> vAbs,
        bool noReset,
        Vector256<int> zeroCounts,
        Vector256<int> unavailable,
        Vector256<int> signMask,
        Vector256<int> maxInt,
        Vector256<int> shiftedExpOne,
        Vector256<int> shiftedTiny,
        Vector256<int> tinyVec,
        Vector256<int> expMask,
        Vector256<int> lanes8,
        ref float prefixRef,
        ref byte scaledRef,
        ref int segmentRef,
        ref int gapRef,
        ref uint patterns,
        int localRow,
        int current,
        ref PrefixScanState state)
    {
        if (Vector256.LessThan(vAbs + maxInt, shiftedExpOne) != Vector256<int>.Zero)
            return false;
        var breakSeeds = ~Vector256.Equals(vMasked, Vector256<float>.Zero).AsInt32() | zeroCounts;
        var breakMask = breakSeeds.AsSingle().ExtractMostSignificantBits();
        var firstBreakBit = breakMask & (0u - breakMask);
        var badBreakMask = (~zeroCounts & Vector256.LessThan(vAbs, tinyVec)).AsSingle().ExtractMostSignificantBits();
        if ((firstBreakBit & badBreakMask) != 0u)
            return false;

        var (sVec, _) = ComputeGeneralPrefix8(0f, vMasked, noReset, zeroCounts);
        var breaks = PrefixOr8(breakSeeds);
        var sAbs = sVec.AsInt32() & signMask;
        var sShift = sAbs + maxInt;
        if ((Vector256.LessThan(sShift, shiftedExpOne) & breaks) != Vector256<int>.Zero)
            return false;

        var keepAcc = ~breaks;
        var tinyLanes = Vector256.LessThan(sShift, shiftedTiny) & breaks;
        var baseStored = Vector256.ConditionalSelect(tinyLanes.AsSingle(), (sVec.AsUInt32() + Vector256.Create(ScaleExp)).AsSingle(), sVec);
        var stored = Vector256.ConditionalSelect(keepAcc.AsSingle(), Vector256.Create(state.Acc), baseStored);
        var scaledLanes = keepAcc | tinyLanes;
        stored.StoreUnsafe(ref prefixRef, (nuint)(localRow + 1));
        var scaledMask = scaledLanes.AsSingle().ExtractMostSignificantBits();
        if (scaledMask != 0u)
        {
            if (!state.ScaledMaterialized)
            {
                ZeroByteScratch(ref scaledRef, localRow + 1);
                state.ScaledMaterialized = true;
            }

            state.LastScaledIndex = current + Vector256<float>.Count;
        }

        if (state.ScaledMaterialized)
            WriteValidityMask8(ref scaledRef, ref patterns, localRow + 1, scaledLanes.AsSingle());
        if (Vector256.GreaterThanOrEqual(stored.AsInt32() & signMask, expMask) != Vector256<int>.Zero)
            state.LastNonFiniteIndex = current + Vector256<float>.Count;
        state.Acc = stored.GetElement(7);
        state.ScaledMode = scaledLanes.GetElement(7) != 0;
        StoreMetadata8(ref segmentRef, ref gapRef, localRow, current, noReset, zeroCounts, unavailable, lanes8, ref state);
        return true;
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static Vector256<int> LoadUnavailableMask8(ulong flagWord)
    {
        var flagBytes = Vector64.Create(flagWord).AsByte().ToVector128Unsafe();
        var flagInts = Avx2.IsSupported
            ? Avx2.ConvertToVector256Int32(flagBytes)
            : Vector256.WidenLower(Vector128.WidenLower(flagBytes).ToVector256Unsafe()).AsInt32();
        return Vector256.Equals(flagInts, Vector256<int>.Zero);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void StoreMetadata8(
        ref int segmentRef,
        ref int gapRef,
        int localRow,
        int current,
        bool noReset,
        Vector256<int> zeroCounts,
        Vector256<int> unavailable,
        Vector256<int> lanes8,
        ref PrefixScanState state)
    {
        if (state.SegmentMaterialized)
        {
            if (noReset)
            {
                Vector256.Create(state.Number).StoreUnsafe(ref segmentRef, (nuint)(localRow + 1));
            }
            else
            {
                StoreSegmentWithResets8(ref segmentRef, localRow + 1, zeroCounts, ref state.Number);
                state.LastSegChange = current + Vector256<float>.Count - 1;
            }
        }

        if (state.GapMaterialized)
            StoreGap8Branchless(ref gapRef, localRow, current, unavailable, lanes8, ref state.Gap);
    }

    // Fast 8-row fill once the running sum has overflowed to infinity and no segment reset occurs.
    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static void AdvanceInfiniteAcc8(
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
        ref PrefixScanState state)
    {
        var accVec = Vector256.Create(state.Acc);
        var zero = Vector256<float>.Zero;
        var signMask = Vector256.Create(0x7fff_ffff);
        var expMask = Vector256.Create((int)ExponentMaskBits);
        var segVec = Vector256.Create(state.Number);
        var segMat = state.SegmentMaterialized;
        var gapMat = state.GapMaterialized;
        var scaledMat = state.ScaledMaterialized;
        var gap = state.Gap;
        var lanes = Vector128.Create(0, 1, 2, 3);
        var limit = toRow - Vector256<float>.Count;
        var current = row;
        var localRow = current - bufOrigin;
        while (current <= limit)
        {
            var c8 = Vector256.LoadUnsafe(ref rowCounts, (nuint)current);
            if (Vector256.Equals(c8, zero).ExtractMostSignificantBits() != 0u)
                break;
            var flagWord = MathBlockFlagBytes.Read<ulong>(ref Unsafe.Add(ref flags, current));
            if (!gapMat && flagWord != AllEightScaled)
                break;
            var vAbs = Vector256.LoadUnsafe(ref inputValues, (nuint)current).AsInt32() & signMask;
            if (Vector256.GreaterThanOrEqual(vAbs, expMask) != Vector256<int>.Zero)
                break;

            accVec.StoreUnsafe(ref prefixRef, (nuint)(localRow + 1));
            if (scaledMat)
                Unsafe.WriteUnaligned(ref Unsafe.Add(ref scaledRef, localRow + 1), 0ul);
            if (segMat)
                segVec.StoreUnsafe(ref segmentRef, (nuint)(localRow + 1));
            if (gapMat)
            {
                if (flagWord == AllEightScaled)
                {
                    Vector256.Create(gap).StoreUnsafe(ref gapRef, (nuint)localRow);
                }
                else
                {
                    var flagBytes = Vector64.Create(flagWord).AsByte().ToVector128Unsafe();
                    var flagInts = Avx2.IsSupported
                        ? Avx2.ConvertToVector256Int32(flagBytes)
                        : Vector256.WidenLower(Vector128.WidenLower(flagBytes).ToVector256Unsafe()).AsInt32();
                    var unavailable = Vector256.Equals(flagInts, Vector256<int>.Zero);
                    StoreGap4Branchless(ref gapRef, localRow, current, unavailable.GetLower(), lanes, ref gap);
                    StoreGap4Branchless(ref gapRef, localRow + MathBlockSimd.BlockWidth, current + MathBlockSimd.BlockWidth, unavailable.GetUpper(), lanes, ref gap);
                }
            }

            current += Vector256<float>.Count;
            localRow += Vector256<float>.Count;
        }

        if (current > row)
        {
            state.Gap = gap;
            state.LastNonFiniteIndex = current;
            row = current;
        }
    }

    // Fast 8-row scan in the 2^149 scaled domain for all-available runs of values below 2^-104:
    // |acc| < 2^48 and 8 * 2^45 = 2^48 keeps every prefix strictly below ScaledTinyLimit (2^49).
    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static void AdvanceScaled8(
        ref float inputValues,
        ref byte flags,
        ref float rowCounts,
        ref float prefixRef,
        ref byte scaledRef,
        ref int segmentRef,
        int bufOrigin,
        ref int row,
        int toRow,
        ref PrefixScanState state)
    {
        var acc = state.Acc;
        var scaledMode = state.ScaledMode;
        var number = state.Number;
        var lastSegChange = state.LastSegChange;
        var lastScaled = state.LastScaledIndex;
        var segMat = state.SegmentMaterialized;
        var zero = Vector256<float>.Zero;
        var signMask = Vector256.Create(0x7fff_ffff);
        var sixteenthTiny = Vector256.Create((int)SixteenthTinyBits);
        var limit = toRow - Vector256<float>.Count;
        var current = row;
        var localRow = current - bufOrigin;
        while (current <= limit && Math.Abs(acc) < HalfScaledTinyLimit)
        {
            if (MathBlockFlagBytes.Read<ulong>(ref Unsafe.Add(ref flags, current)) != AllEightScaled)
                break;
            var v8 = Vector256.LoadUnsafe(ref inputValues, (nuint)current);
            if (Vector256.LessThan(v8.AsInt32() & signMask, sixteenthTiny) != Vector256<int>.AllBitsSet)
                break;
            var c8 = Vector256.LoadUnsafe(ref rowCounts, (nuint)current);
            var zeroCounts = Vector256.Equals(c8, zero).AsInt32();
            if (zeroCounts != Vector256<int>.Zero && !segMat)
                break;

            var sv8 = ScaleUp256(v8);
            if (zeroCounts == Vector256<int>.Zero)
            {
                var (loVec, lo3) = ComputeUnscaledPrefix4NoReset(acc, sv8.GetLower());
                var (hiVec, hi3) = ComputeUnscaledPrefix4NoReset(lo3, sv8.GetUpper());
                StoreScaledPrefix4(loVec, lo3, ref prefixRef, ref scaledRef, localRow, current, ref acc, ref scaledMode, ref lastScaled);
                StoreScaledPrefix4(hiVec, hi3, ref prefixRef, ref scaledRef, localRow + MathBlockSimd.BlockWidth, current + MathBlockSimd.BlockWidth, ref acc, ref scaledMode, ref lastScaled);
                if (segMat)
                    Vector256.Create(number).StoreUnsafe(ref segmentRef, (nuint)(localRow + 1));
            }
            else
            {
                var zLo = zeroCounts.GetLower();
                var zHi = zeroCounts.GetUpper();
                var (loVec, lo3) = ComputeUnscaledPrefix4(acc, sv8.GetLower(), (~zLo).AsSingle());
                var (hiVec, hi3) = ComputeUnscaledPrefix4(lo3, sv8.GetUpper(), (~zHi).AsSingle());
                StoreScaledPrefix4(loVec, lo3, ref prefixRef, ref scaledRef, localRow, current, ref acc, ref scaledMode, ref lastScaled);
                StoreScaledPrefix4(hiVec, hi3, ref prefixRef, ref scaledRef, localRow + MathBlockSimd.BlockWidth, current + MathBlockSimd.BlockWidth, ref acc, ref scaledMode, ref lastScaled);
                StoreSegmentWithResets4(ref segmentRef, localRow, zLo, ref number);
                StoreSegmentWithResets4(ref segmentRef, localRow + MathBlockSimd.BlockWidth, zHi, ref number);
                lastSegChange = current + Vector256<float>.Count - 1;
            }

            current += Vector256<float>.Count;
            localRow += Vector256<float>.Count;
        }

        if (current > row)
        {
            state.Acc = acc;
            state.ScaledMode = scaledMode;
            state.Number = number;
            state.LastSegChange = lastSegChange;
            state.LastScaledIndex = lastScaled;
            row = current;
        }
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static Vector256<float> ScaleUp256(Vector256<float> value)
    {
        var bits = value.AsUInt32();
        var sign = bits & Vector256.Create(SignMaskBits);
        var magnitude = bits ^ sign;
        var subnormal = Vector256.LessThan(magnitude.AsInt32(), Vector256.Create((int)ExpOneBits)).AsSingle();
        var fromSubnormal = (magnitude | Vector256.Create(TwoToThe23Bits)).AsSingle() - Vector256.Create(TwoToThe23);
        var fromNormal = (magnitude + Vector256.Create(ScaleExp)).AsSingle();
        return (Vector256.ConditionalSelect(subnormal, fromSubnormal, fromNormal).AsUInt32() | sign).AsSingle();
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static void AdvancePrefixPassSimd4(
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
        ref PrefixScanState state)
    {
        var signMask = Vector128.Create(0x7fff_ffff);
        var maxInt = Vector128.Create(int.MaxValue);
        var shiftedExpOne = Vector128.Create(int.MinValue + (int)ExpOneBits - 1);
        var shiftedTiny = Vector128.Create(int.MinValue + (int)TinyBits - 1);
        var eighthTinyVec = Vector128.Create((int)EighthTinyBits);
        var tinyVec = Vector128.Create((int)TinyBits);
        var scaledLimitVec = Vector128.Create(ScaledTinyLimit);
        var lanes = Vector128.Create(0, 1, 2, 3);
        var canUse256 = Vector256.IsHardwareAccelerated && BitConverter.IsLittleEndian;

        do
        {
            var handledByScaled = StepPrefixBlock4(
                ref inputValues, ref flags, ref rowCounts, ref prefixRef, ref scaledRef, ref segmentRef, ref gapRef,
                row - bufOrigin, row, signMask, maxInt, shiftedExpOne, shiftedTiny, eighthTinyVec, tinyVec, scaledLimitVec, lanes,
                ref state);
            row += MathBlockSimd.BlockWidth;
            if (canUse256 && row <= toRow - Vector256<float>.Count)
            {
                var nextAccAbs = BitConverter.SingleToUInt32Bits(state.Acc) & ~SignMaskBits;
                if (handledByScaled && state.ScaledMode && !state.GapMaterialized && Math.Abs(state.Acc) < HalfScaledTinyLimit)
                    break;
                if (!state.ScaledMode && nextAccAbs <= ExponentMaskBits)
                    break;
            }
        }
        while (row <= toRow - MathBlockSimd.BlockWidth);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static bool StepPrefixBlock4(
        ref float inputValues,
        ref byte flags,
        ref float rowCounts,
        ref float prefixRef,
        ref byte scaledRef,
        ref int segmentRef,
        ref int gapRef,
        int localRow,
        int row,
        Vector128<int> signMask,
        Vector128<int> maxInt,
        Vector128<int> shiftedExpOne,
        Vector128<int> shiftedTiny,
        Vector128<int> eighthTinyVec,
        Vector128<int> tinyVec,
        Vector128<float> scaledLimitVec,
        Vector128<int> lanes,
        ref PrefixScanState state)
    {
        var c4 = Vector128.LoadUnsafe(ref rowCounts, (nuint)row);
        var zeroCounts = Vector128.Equals(c4, Vector128<float>.Zero).AsInt32();
        var noReset = zeroCounts == Vector128<int>.Zero;
        if (!noReset && !state.SegmentMaterialized)
        {
            FillIntScratch(ref segmentRef, localRow + 1, state.Number);
            state.SegmentMaterialized = true;
        }

        var flagWord = MathBlockFlagBytes.Read<uint>(ref Unsafe.Add(ref flags, row));
        var vMasked = Vector128.LoadUnsafe(ref inputValues, (nuint)row);
        var unavailable = Vector128<int>.Zero;
        if (flagWord != AllFourScaled)
        {
            unavailable = LoadUnavailableMask4(flagWord);
            vMasked = (vMasked.AsInt32() & ~unavailable).AsSingle();
            if (unavailable != Vector128<int>.Zero && !state.GapMaterialized)
            {
                FillIntScratch(ref gapRef, localRow, state.Gap);
                state.GapMaterialized = true;
            }
        }

        var vAbs = vMasked.AsInt32() & signMask;
        if (!state.ScaledMode && (BitConverter.SingleToUInt32Bits(state.Acc) & ~SignMaskBits) == ExponentMaskBits
            && TryStepInfiniteAcc4(
                vMasked, vAbs, noReset, zeroCounts, unavailable, signMask, maxInt, shiftedExpOne, shiftedTiny, tinyVec, lanes,
                ref prefixRef, ref scaledRef, ref segmentRef, ref gapRef, localRow, row, ref state))
        {
            return false;
        }

        if (state.ScaledMode && Vector128.LessThan(vAbs, tinyVec) == Vector128<int>.AllBitsSet
            && TryStepScaled4(
                vMasked, vAbs, noReset, zeroCounts, eighthTinyVec, tinyVec, scaledLimitVec,
                ref prefixRef, ref scaledRef, localRow, row, ref state))
        {
            StoreMetadata4(ref segmentRef, ref gapRef, localRow, row, noReset, zeroCounts, unavailable, lanes, ref state);
            return true;
        }

        if ((!state.ScaledMode || Math.Abs(state.Acc) >= TwoToThe23)
            && TryStepUnscaled4(
                vMasked, vAbs, noReset, zeroCounts, unavailable, signMask, maxInt, shiftedExpOne, shiftedTiny, tinyVec, lanes,
                ref prefixRef, ref scaledRef, ref segmentRef, ref gapRef, localRow, row, ref state))
        {
            return false;
        }

        if (state.ScaledMode && Math.Abs(state.Acc) < TwoToThe23
            && Vector128.LessThan(vAbs + maxInt, shiftedTiny) == Vector128<int>.Zero
            && TryStepLeadingSubnormalAcc4(
                vMasked, noReset, zeroCounts, unavailable, signMask, maxInt, shiftedTiny, lanes,
                ref prefixRef, ref scaledRef, ref segmentRef, ref gapRef, localRow, row, ref state))
        {
            return false;
        }

        if (TryStepScaled4(
            vMasked, vAbs, noReset, zeroCounts, eighthTinyVec, tinyVec, scaledLimitVec,
            ref prefixRef, ref scaledRef, localRow, row, ref state))
        {
            StoreMetadata4(ref segmentRef, ref gapRef, localRow, row, noReset, zeroCounts, unavailable, lanes, ref state);
            return true;
        }

        StepMaskedValuesWithResets4(
            vMasked, zeroCounts.AsSingle().ExtractMostSignificantBits(),
            ref prefixRef, ref scaledRef, localRow, row, ref state);
        StoreMetadata4(ref segmentRef, ref gapRef, localRow, row, noReset, zeroCounts, unavailable, lanes, ref state);
        return false;
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static Vector128<int> LoadUnavailableMask4(uint flagWord)
    {
        var flagBytes = Vector128.CreateScalarUnsafe(flagWord).AsByte();
        var flagInts = Sse41.IsSupported
            ? Sse41.ConvertToVector128Int32(flagBytes)
            : Vector128.WidenLower(Vector128.WidenLower(flagBytes)).AsInt32();
        return Vector128.Equals(flagInts, Vector128<int>.Zero);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static bool TryStepUnscaled4(
        Vector128<float> vMasked,
        Vector128<int> vAbs,
        bool noReset,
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
        ref PrefixScanState state)
    {
        var subnormalLanes = Vector128.LessThan(vAbs + maxInt, shiftedExpOne);
        var vClean = (vMasked.AsInt32() & ~subnormalLanes).AsSingle();
        var unscaledAcc = state.ScaledMode ? BitConverter.UInt32BitsToSingle(BitConverter.SingleToUInt32Bits(state.Acc) - ScaleExp) : state.Acc;
        var (sVec, s3) = noReset
            ? ComputeUnscaledPrefix4NoReset(unscaledAcc, vClean)
            : ComputeUnscaledPrefix4(unscaledAcc, vClean, (~zeroCounts).AsSingle());
        var sAbs = sVec.AsInt32() & signMask;
        var hitSub = subnormalLanes & Vector128.LessThan(sAbs, tinyVec);
        if (hitSub == Vector128<int>.Zero)
        {
            var sShift = sAbs + maxInt;
            var tinyLanes = Vector128.LessThan(sShift, shiftedTiny);
            if (tinyLanes == Vector128<int>.Zero)
            {
                sVec.StoreUnsafe(ref prefixRef, (nuint)(localRow + 1));
                if (state.ScaledMaterialized)
                    Unsafe.WriteUnaligned(ref Unsafe.Add(ref scaledRef, localRow + 1), 0u);
                if (Vector128.GreaterThanOrEqual(sAbs, Vector128.Create((int)ExponentMaskBits)) != Vector128<int>.Zero)
                    state.LastNonFiniteIndex = row + MathBlockSimd.BlockWidth;
                state.Acc = s3;
                state.ScaledMode = false;
                StoreMetadata4(ref segmentRef, ref gapRef, localRow, row, noReset, zeroCounts, unavailable, lanes, ref state);
                return true;
            }

            if (Vector128.LessThan(sShift, shiftedExpOne) == Vector128<int>.Zero)
            {
                if (!state.ScaledMaterialized)
                {
                    ZeroByteScratch(ref scaledRef, localRow + 1);
                    state.ScaledMaterialized = true;
                }

                StoreTinyPrefix4(sVec, tinyLanes, ref prefixRef, ref scaledRef, localRow, ref state.Acc, ref state.ScaledMode);
                state.LastScaledIndex = row + MathBlockSimd.BlockWidth;
                if (Vector128.GreaterThanOrEqual(sAbs, Vector128.Create((int)ExponentMaskBits)) != Vector128<int>.Zero)
                    state.LastNonFiniteIndex = row + MathBlockSimd.BlockWidth;
                StoreMetadata4(ref segmentRef, ref gapRef, localRow, row, noReset, zeroCounts, unavailable, lanes, ref state);
                return true;
            }

            return false;
        }

        return TryStepSingleSubnormalOnZero4(
            vMasked, vAbs, sVec, sAbs, hitSub, noReset, zeroCounts, unavailable, maxInt, shiftedExpOne, shiftedTiny, tinyVec, lanes,
            ref prefixRef, ref scaledRef, ref segmentRef, ref gapRef, localRow, row, ref state);
    }

    // Handles a 4-row block where a single subnormal lands on exact +0 and is followed by zeros until either a reset or a normal >= TinyLimit absorbs it.
    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static bool TryStepSingleSubnormalOnZero4(
        Vector128<float> vMasked,
        Vector128<int> vAbs,
        Vector128<float> sVec,
        Vector128<int> sAbs,
        Vector128<int> hitSub,
        bool noReset,
        Vector128<int> zeroCounts,
        Vector128<int> unavailable,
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
        ref PrefixScanState state)
    {
        var hitMask = hitSub.AsSingle().ExtractMostSignificantBits();
        if ((hitMask & (hitMask - 1u)) != 0u)
            return false;
        if ((hitSub & ~Vector128.Equals(sVec, Vector128<float>.Zero).AsInt32()) != Vector128<int>.Zero)
            return false;
        var sShift = sAbs + maxInt;
        if (Vector128.LessThan(sShift, shiftedExpOne) != Vector128<int>.Zero)
            return false;

        var canContinue = Vector128.Equals(vMasked, Vector128<float>.Zero).AsInt32() & ~zeroCounts;
        var shiftMask = Vector128.Create(0, -1, -1, -1);
        var subActive = hitSub;
        subActive |= Vector128.Shuffle(subActive, Vector128.Create(0, 0, 1, 2)) & shiftMask & canContinue;
        subActive |= Vector128.Shuffle(subActive, Vector128.Create(0, 0, 1, 2)) & shiftMask & canContinue;
        subActive |= Vector128.Shuffle(subActive, Vector128.Create(0, 0, 1, 2)) & shiftMask & canContinue;
        var terminator = Vector128.Shuffle(subActive, Vector128.Create(0, 0, 1, 2)) & shiftMask & ~subActive;
        if ((terminator & ~zeroCounts & Vector128.LessThan(vAbs, tinyVec)) != Vector128<int>.Zero)
            return false;

        var subBits = vMasked.AsInt32() & hitSub;
        subBits |= Vector128.Shuffle(subBits, Vector128.Create(1, 0, 3, 2));
        subBits |= Vector128.Shuffle(subBits, Vector128.Create(2, 3, 0, 1));
        var subSign = subBits.AsUInt32() & Vector128.Create(SignMaskBits);
        var subMag = subBits.AsUInt32() ^ subSign;
        var subScaled = (((subMag | Vector128.Create(TwoToThe23Bits)).AsSingle() - Vector128.Create(TwoToThe23)).AsUInt32() | subSign).AsSingle();

        if (!state.ScaledMaterialized)
        {
            ZeroByteScratch(ref scaledRef, localRow + 1);
            state.ScaledMaterialized = true;
        }

        var tinyLanes = Vector128.LessThan(sShift, shiftedTiny);
        var baseStored = Vector128.ConditionalSelect(tinyLanes.AsSingle(), (sVec.AsUInt32() + Vector128.Create(ScaleExp)).AsSingle(), sVec);
        var stored = Vector128.ConditionalSelect(subActive.AsSingle(), subScaled, baseStored);
        var scaledLanes = tinyLanes | subActive;
        stored.StoreUnsafe(ref prefixRef, (nuint)(localRow + 1));
        Unsafe.WriteUnaligned(ref Unsafe.Add(ref scaledRef, localRow + 1), (scaledLanes.AsSingle().ExtractMostSignificantBits() * 0x0020_4081u) & AllFourScaled);
        state.LastScaledIndex = row + MathBlockSimd.BlockWidth;
        if (Vector128.GreaterThanOrEqual(sAbs, Vector128.Create((int)ExponentMaskBits)) != Vector128<int>.Zero)
            state.LastNonFiniteIndex = row + MathBlockSimd.BlockWidth;
        state.Acc = stored.GetElement(3);
        state.ScaledMode = scaledLanes.GetElement(3) != 0;
        StoreMetadata4(ref segmentRef, ref gapRef, localRow, row, noReset, zeroCounts, unavailable, lanes, ref state);
        return true;
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static bool TryStepInfiniteAcc4(
        Vector128<float> vMasked,
        Vector128<int> vAbs,
        bool noReset,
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
        ref PrefixScanState state)
    {
        if (noReset)
        {
            if (Vector128.GreaterThanOrEqual(vAbs, Vector128.Create((int)ExponentMaskBits)) != Vector128<int>.Zero)
                return false;
            Vector128.Create(state.Acc).StoreUnsafe(ref prefixRef, (nuint)(localRow + 1));
            if (state.ScaledMaterialized)
                Unsafe.WriteUnaligned(ref Unsafe.Add(ref scaledRef, localRow + 1), 0u);
            state.LastNonFiniteIndex = row + MathBlockSimd.BlockWidth;
            StoreMetadata4(ref segmentRef, ref gapRef, localRow, row, noReset: true, zeroCounts, unavailable, lanes, ref state);
            return true;
        }

        var subnormalLanes = Vector128.LessThan(vAbs + maxInt, shiftedExpOne);
        var vClean = (vMasked.AsInt32() & ~subnormalLanes).AsSingle();
        var (sVec, s3) = ComputeUnscaledPrefix4(0f, vClean, (~zeroCounts).AsSingle());
        var afterReset = zeroCounts;
        afterReset |= Vector128.Shuffle(afterReset, Vector128.Create(0, 0, 1, 2)) & Vector128.Create(0, -1, -1, -1);
        afterReset |= Vector128.Shuffle(afterReset, Vector128.Create(0, 0, 0, 1)) & Vector128.Create(0, 0, -1, -1);
        sVec = Vector128.ConditionalSelect(afterReset.AsSingle(), sVec, Vector128.Create(state.Acc));
        var sAbs = sVec.AsInt32() & signMask;
        if ((subnormalLanes & Vector128.LessThan(sAbs, tinyVec)) == Vector128<int>.Zero)
        {
            var sShift = sAbs + maxInt;
            var tinyLanes = Vector128.LessThan(sShift, shiftedTiny);
            if (tinyLanes == Vector128<int>.Zero)
            {
                sVec.StoreUnsafe(ref prefixRef, (nuint)(localRow + 1));
                if (state.ScaledMaterialized)
                    Unsafe.WriteUnaligned(ref Unsafe.Add(ref scaledRef, localRow + 1), 0u);
                state.LastNonFiniteIndex = row + MathBlockSimd.BlockWidth;
                state.Acc = s3;
                state.ScaledMode = false;
                StoreMetadata4(ref segmentRef, ref gapRef, localRow, row, noReset: false, zeroCounts, unavailable, lanes, ref state);
                return true;
            }

            if (Vector128.LessThan(sShift, shiftedExpOne) == Vector128<int>.Zero)
            {
                if (!state.ScaledMaterialized)
                {
                    ZeroByteScratch(ref scaledRef, localRow + 1);
                    state.ScaledMaterialized = true;
                }

                StoreTinyPrefix4(sVec, tinyLanes, ref prefixRef, ref scaledRef, localRow, ref state.Acc, ref state.ScaledMode);
                state.LastScaledIndex = row + MathBlockSimd.BlockWidth;
                state.LastNonFiniteIndex = row + MathBlockSimd.BlockWidth;
                StoreMetadata4(ref segmentRef, ref gapRef, localRow, row, noReset: false, zeroCounts, unavailable, lanes, ref state);
                return true;
            }
        }

        return false;
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static bool TryStepLeadingSubnormalAcc4(
        Vector128<float> vMasked,
        bool noReset,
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
        ref PrefixScanState state)
    {
        var (sVec, _) = noReset
            ? ComputeUnscaledPrefix4NoReset(0f, vMasked)
            : ComputeUnscaledPrefix4(0f, vMasked, (~zeroCounts).AsSingle());
        var breaks = ~Vector128.Equals(vMasked, Vector128<float>.Zero).AsInt32() | zeroCounts;
        breaks |= Vector128.Shuffle(breaks, Vector128.Create(0, 0, 1, 2)) & Vector128.Create(0, -1, -1, -1);
        breaks |= Vector128.Shuffle(breaks, Vector128.Create(0, 0, 0, 1)) & Vector128.Create(0, 0, -1, -1);
        var sAbs = sVec.AsInt32() & signMask;
        var sShift = sAbs + maxInt;
        if ((Vector128.LessThan(sShift, shiftedTiny) & breaks) == Vector128<int>.Zero)
        {
            var keepAcc = ~breaks;
            var stored = Vector128.ConditionalSelect(keepAcc.AsSingle(), Vector128.Create(state.Acc), sVec);
            stored.StoreUnsafe(ref prefixRef, (nuint)(localRow + 1));
            var scaledMask = keepAcc.AsSingle().ExtractMostSignificantBits();
            if (scaledMask != 0u)
            {
                if (!state.ScaledMaterialized)
                {
                    ZeroByteScratch(ref scaledRef, localRow + 1);
                    state.ScaledMaterialized = true;
                }

                state.LastScaledIndex = row + MathBlockSimd.BlockWidth;
            }

            if (state.ScaledMaterialized)
                Unsafe.WriteUnaligned(ref Unsafe.Add(ref scaledRef, localRow + 1), (scaledMask * 0x0020_4081u) & AllFourScaled);
            if (Vector128.GreaterThanOrEqual(stored.AsInt32() & signMask, Vector128.Create((int)ExponentMaskBits)) != Vector128<int>.Zero)
                state.LastNonFiniteIndex = row + MathBlockSimd.BlockWidth;
            state.Acc = stored.GetElement(3);
            state.ScaledMode = keepAcc.GetElement(3) != 0;
            StoreMetadata4(ref segmentRef, ref gapRef, localRow, row, noReset, zeroCounts, unavailable, lanes, ref state);
            return true;
        }

        return false;
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static bool TryStepScaled4(
        Vector128<float> vMasked,
        Vector128<int> vAbs,
        bool noReset,
        Vector128<int> zeroCounts,
        Vector128<int> eighthTinyVec,
        Vector128<int> tinyVec,
        Vector128<float> scaledLimitVec,
        ref float prefixRef,
        ref byte scaledRef,
        int localRow,
        int row,
        ref PrefixScanState state)
    {
        var startAcc = state.ScaledMode ? state.Acc : 0f;
        var canAddSafely = state.ScaledMode
            ? Vector128.Abs(Vector128.CreateScalarUnsafe(state.Acc)).ToScalar() < HalfScaledTinyLimit
            : state.Acc == 0f;
        if (canAddSafely && Vector128.LessThan(vAbs, eighthTinyVec) == Vector128<int>.AllBitsSet)
        {
            var sv4 = MathBlockSimd.ScaleUp(vMasked);
            var (scVec, sc3) = noReset
                ? ComputeUnscaledPrefix4NoReset(startAcc, sv4)
                : ComputeUnscaledPrefix4(startAcc, sv4, (~zeroCounts).AsSingle());
            if (!state.ScaledMaterialized)
            {
                ZeroByteScratch(ref scaledRef, localRow + 1);
                state.ScaledMaterialized = true;
            }

            StoreScaledPrefix4(scVec, sc3, ref prefixRef, ref scaledRef, localRow, row, ref state.Acc, ref state.ScaledMode, ref state.LastScaledIndex);
            return true;
        }

        if (state.ScaledMode && noReset && Vector128.LessThan(vAbs, tinyVec) == Vector128<int>.AllBitsSet)
        {
            var sv4 = MathBlockSimd.ScaleUp(vMasked);
            var (scVec, sc3) = ComputeUnscaledPrefix4NoReset(state.Acc, sv4);
            if (Vector128.LessThan(Vector128.Abs(scVec), scaledLimitVec) == Vector128<float>.AllBitsSet)
            {
                if (!state.ScaledMaterialized)
                {
                    ZeroByteScratch(ref scaledRef, localRow + 1);
                    state.ScaledMaterialized = true;
                }

                StoreScaledPrefix4(scVec, sc3, ref prefixRef, ref scaledRef, localRow, row, ref state.Acc, ref state.ScaledMode, ref state.LastScaledIndex);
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

    // Kept out of line so the 4-wide SIMD scan stays free of scalar branch pressure and register spills.
    [MethodImpl(MethodImplOptions.NoInlining)]
    private static void StepMaskedValuesWithResets4(
        Vector128<float> vMasked,
        uint resetMask,
        ref float prefixRef,
        ref byte scaledRef,
        int localRow,
        int row,
        ref PrefixScanState state)
    {
        StepLaneWithOptionalReset(vMasked.GetElement(0), (resetMask & 1u) != 0u, ref prefixRef, ref scaledRef, localRow + 1, row + 1, ref state);
        StepLaneWithOptionalReset(vMasked.GetElement(1), (resetMask & 2u) != 0u, ref prefixRef, ref scaledRef, localRow + 2, row + 2, ref state);
        StepLaneWithOptionalReset(vMasked.GetElement(2), (resetMask & 4u) != 0u, ref prefixRef, ref scaledRef, localRow + 3, row + 3, ref state);
        StepLaneWithOptionalReset(vMasked.GetElement(3), (resetMask & 8u) != 0u, ref prefixRef, ref scaledRef, localRow + 4, row + 4, ref state);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void StepLaneWithOptionalReset(
        float val,
        bool reset,
        ref float prefixRef,
        ref byte scaledRef,
        int destLocal,
        int destGlobal,
        ref PrefixScanState state)
    {
        if (reset)
        {
            state.Acc = 0f;
            state.ScaledMode = false;
        }

        StepAvailableValueScalar(val, ref prefixRef, ref scaledRef, destLocal, destGlobal, ref state);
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
    private static (Vector128<float> Vec, float Last) ComputeUnscaledPrefix4FromZero(Vector128<float> vMasked, Vector128<float> keepPrev)
    {
        if (Sse.IsSupported)
        {
            var r0 = Sse.AddScalar(Vector128<float>.Zero, vMasked);
            var r1 = Sse.AddScalar(Sse.And(r0, Sse.Shuffle(keepPrev, keepPrev, 0x55)), Sse.Shuffle(vMasked, vMasked, 0x55));
            var r2 = Sse.AddScalar(Sse.And(r1, Sse.MoveHighToLow(keepPrev, keepPrev)), Sse.MoveHighToLow(vMasked, vMasked));
            var r3 = Sse.AddScalar(Sse.And(r2, Sse.Shuffle(keepPrev, keepPrev, 0xFF)), Sse.Shuffle(vMasked, vMasked, 0xFF));
            return (Sse.MoveLowToHigh(Sse.UnpackLow(r0, r1), Sse.UnpackLow(r2, r3)), r3.ToScalar());
        }

        var k = keepPrev.AsInt32();
        var s0 = 0f + vMasked.GetElement(0);
        var s1 = BitConverter.Int32BitsToSingle(BitConverter.SingleToInt32Bits(s0) & k.GetElement(1)) + vMasked.GetElement(1);
        var s2 = BitConverter.Int32BitsToSingle(BitConverter.SingleToInt32Bits(s1) & k.GetElement(2)) + vMasked.GetElement(2);
        var s3 = BitConverter.Int32BitsToSingle(BitConverter.SingleToInt32Bits(s2) & k.GetElement(3)) + vMasked.GetElement(3);
        return (Vector128.Create(s0, s1, s2, s3), s3);
    }

    // Breaks the loop-carried FP dependency on acc whenever at least one reset occurs in the 8 lanes:
    // rVec starts from +0f through all resets (giving the exact post-reset lanes and acc_out), while
    // pVec starts from acc without resets (giving only the exact lanes before the first reset).
    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static (Vector256<float> Vec, float Last) ComputeUnscaledPrefix8WithResets(
        float acc,
        Vector256<float> vMasked,
        Vector256<int> zeroCounts)
    {
        var loV = vMasked.GetLower();
        var hiV = vMasked.GetUpper();
        var (rLo, rLo3) = ComputeUnscaledPrefix4FromZero(loV, (~zeroCounts.GetLower()).AsSingle());
        var (rHi, rHi3) = ComputeUnscaledPrefix4(rLo3, hiV, (~zeroCounts.GetUpper()).AsSingle());
        var (pLo, pLo3) = ComputeUnscaledPrefix4NoReset(acc, loV);
        var (pHi, _) = ComputeUnscaledPrefix4NoReset(pLo3, hiV);
        var afterOrAtReset = PrefixOr8(zeroCounts);
        var vec = Vector256.ConditionalSelect(afterOrAtReset.AsSingle(), Vector256.Create(rLo, rHi), Vector256.Create(pLo, pHi));
        return (vec, rHi3);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static Vector128<int> PrefixOr4(Vector128<int> mask)
    {
        if (Sse2.IsSupported)
        {
            mask |= Sse2.ShiftLeftLogical128BitLane(mask.AsByte(), 4).AsInt32();
            return mask | Sse2.ShiftLeftLogical128BitLane(mask.AsByte(), 8).AsInt32();
        }

        mask |= Vector128.Shuffle(mask, Vector128.Create(0, 0, 1, 2)) & Vector128.Create(0, -1, -1, -1);
        return mask | (Vector128.Shuffle(mask, Vector128.Create(0, 0, 0, 1)) & Vector128.Create(0, 0, -1, -1));
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static Vector256<int> PrefixOr8(Vector256<int> mask)
    {
        if (Avx2.IsSupported)
        {
            mask |= Avx2.ShiftLeftLogical128BitLane(mask.AsByte(), 4).AsInt32();
            mask |= Avx2.ShiftLeftLogical128BitLane(mask.AsByte(), 8).AsInt32();
            return mask | Vector256.Create(Vector128<int>.Zero, Sse2.Shuffle(mask.GetLower(), 0xFF));
        }

        var lo = PrefixOr4(mask.GetLower());
        var hi = PrefixOr4(mask.GetUpper() | Vector128.Create(lo.GetElement(3)));
        return Vector256.Create(lo, hi);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void StoreMetadata4(
        ref int segmentRef,
        ref int gapRef,
        int localRow,
        int row,
        bool noReset,
        Vector128<int> zeroCounts,
        Vector128<int> unavailable,
        Vector128<int> lanes,
        ref PrefixScanState state)
    {
        if (state.SegmentMaterialized)
        {
            if (noReset)
            {
                Vector128.Create(state.Number).StoreUnsafe(ref segmentRef, (nuint)(localRow + 1));
            }
            else
            {
                StoreSegmentWithResets4(ref segmentRef, localRow, zeroCounts, ref state.Number);
                state.LastSegChange = row + MathBlockSimd.BlockWidth - 1;
            }
        }

        if (state.GapMaterialized)
            StoreGap4Branchless(ref gapRef, localRow, row, unavailable, lanes, ref state.Gap);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void StoreSegmentWithResets4(ref int segmentRef, int localRow, Vector128<int> zeroCounts, ref int number)
    {
        var segStep = -zeroCounts;
        if (Sse2.IsSupported)
        {
            segStep += Sse2.ShiftLeftLogical128BitLane(segStep.AsByte(), 4).AsInt32();
            segStep += Sse2.ShiftLeftLogical128BitLane(segStep.AsByte(), 8).AsInt32();
        }
        else
        {
            segStep += Vector128.Shuffle(segStep, Vector128.Create(0, 0, 1, 2)) & Vector128.Create(0, -1, -1, -1);
            segStep += Vector128.Shuffle(segStep, Vector128.Create(0, 0, 0, 1)) & Vector128.Create(0, 0, -1, -1);
        }

        var segVec = Vector128.Create(number) + segStep;
        segVec.StoreUnsafe(ref segmentRef, (nuint)(localRow + 1));
        number = segVec.GetElement(3);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void StoreSegmentWithResets8(ref int segmentRef, int dst, Vector256<int> zeroCounts, ref int number)
    {
        if (Avx2.IsSupported)
        {
            var step = -zeroCounts;
            step += Avx2.ShiftLeftLogical128BitLane(step.AsByte(), 4).AsInt32();
            step += Avx2.ShiftLeftLogical128BitLane(step.AsByte(), 8).AsInt32();
            step += Vector256.Create(Vector128<int>.Zero, Sse2.Shuffle(step.GetLower(), 0xFF));
            var segVec = Vector256.Create(number) + step;
            segVec.StoreUnsafe(ref segmentRef, (nuint)dst);
            number = segVec.GetElement(7);
            return;
        }

        StoreSegmentWithResets4(ref segmentRef, dst - 1, zeroCounts.GetLower(), ref number);
        StoreSegmentWithResets4(ref segmentRef, dst + MathBlockSimd.BlockWidth - 1, zeroCounts.GetUpper(), ref number);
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
    private static void StoreGap8Branchless(ref int gapRef, int localRow, int row, Vector256<int> unavailable, Vector256<int> lanes8, ref int gap)
    {
        var tag = Vector256.ConditionalSelect(unavailable, Vector256.Create(row) + lanes8, Vector256.Create(gap));
        var lo = tag.GetLower();
        lo = Vector128.Max(lo, Vector128.Shuffle(lo, Vector128.Create(0, 0, 1, 2)));
        lo = Vector128.Max(lo, Vector128.Shuffle(lo, Vector128.Create(0, 0, 0, 1)));
        var lo3 = Sse2.IsSupported ? Sse2.Shuffle(lo, 0xFF) : Vector128.Create(lo.GetElement(3));
        var hi = Vector128.Max(tag.GetUpper(), lo3);
        hi = Vector128.Max(hi, Vector128.Shuffle(hi, Vector128.Create(0, 0, 1, 2)));
        hi = Vector128.Max(hi, Vector128.Shuffle(hi, Vector128.Create(0, 0, 0, 1)));
        Vector256.Create(lo, hi).StoreUnsafe(ref gapRef, (nuint)localRow);
        gap = hi.GetElement(3);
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
        ref PrefixScanState state)
    {
        if (Unsafe.Add(ref rowCounts, row) == 0f)
        {
            if (!state.SegmentMaterialized)
            {
                FillIntScratch(ref segmentRef, localRow + 1, state.Number);
                state.SegmentMaterialized = true;
            }

            state.Acc = 0f;
            state.ScaledMode = false;
            state.Number++;
            state.LastSegChange = row;
        }

        if (Unsafe.Add(ref flags, row) == 0)
        {
            if (!state.GapMaterialized)
            {
                FillIntScratch(ref gapRef, localRow, state.Gap);
                state.GapMaterialized = true;
            }

            state.Gap = row;
            Unsafe.Add(ref prefixRef, localRow + 1) = state.Acc;
            if (state.ScaledMode)
            {
                if (!state.ScaledMaterialized)
                {
                    ZeroByteScratch(ref scaledRef, localRow + 1);
                    state.ScaledMaterialized = true;
                }

                state.LastScaledIndex = row + 1;
            }

            if (state.ScaledMaterialized)
                Unsafe.Add(ref scaledRef, localRow + 1) = state.ScaledMode ? (byte)1 : (byte)0;
            if (!float.IsFinite(state.Acc))
                state.LastNonFiniteIndex = row + 1;
        }
        else
        {
            StepAvailableValueScalar(Unsafe.Add(ref inputValues, row), ref prefixRef, ref scaledRef, localRow + 1, row + 1, ref state);
        }

        if (state.SegmentMaterialized)
            Unsafe.Add(ref segmentRef, localRow + 1) = state.Number;
        if (state.GapMaterialized)
            Unsafe.Add(ref gapRef, localRow) = state.Gap;
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void StepAvailableValueScalar(
        float val,
        ref float prefixRef,
        ref byte scaledRef,
        int destLocal,
        int destGlobal,
        ref PrefixScanState state)
    {
        var acc = state.Acc;
        var scaledMode = state.ScaledMode;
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

        state.Acc = acc;
        state.ScaledMode = scaledMode;
        Unsafe.Add(ref prefixRef, destLocal) = acc;
        if (scaledMode)
        {
            if (!state.ScaledMaterialized)
            {
                ZeroByteScratch(ref scaledRef, destLocal);
                state.ScaledMaterialized = true;
            }

            state.LastScaledIndex = destGlobal;
        }

        if (state.ScaledMaterialized)
            Unsafe.Add(ref scaledRef, destLocal) = scaledMode ? (byte)1 : (byte)0;
        if (!float.IsFinite(acc))
            state.LastNonFiniteIndex = destGlobal;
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
        bool tileHasNoScaled,
        bool tileAllFinite)
    {
        var row = tileFirst;
        if (MathBlockSimd.UseBlocks && tileLast - tileFirst + 1 >= MathBlockSimd.BlockWidth)
        {
            if (outValid.IsEmpty)
            {
                row = PrefixRowsBlocks<ValuesOnly>(
                    prefix, prefixScaled, segment, lastGap, outValues, default,
                    bufOrigin, row, tileLast, start, end, lowReach, highReach, fill,
                    allSameSegment, tileHasNoGap, tileHasNoScaled, tileAllFinite);
            }
            else if (outValues.IsEmpty)
            {
                row = PrefixRowsBlocks<ValidOnly>(
                    prefix, prefixScaled, segment, lastGap, default, outValid,
                    bufOrigin, row, tileLast, start, end, lowReach, highReach, fill,
                    allSameSegment, tileHasNoGap, tileHasNoScaled, tileAllFinite);
            }
            else
            {
                row = PrefixRowsBlocks<ValuesAndValid>(
                    prefix, prefixScaled, segment, lastGap, outValues, outValid,
                    bufOrigin, row, tileLast, start, end, lowReach, highReach, fill,
                    allSameSegment, tileHasNoGap, tileHasNoScaled, tileAllFinite);
            }
        }

        if (row <= tileLast)
        {
            PrefixRowsPassScalar(
                prefix, prefixScaled, segment, lastGap, outValues, outValid,
                bufOrigin, row, tileLast, start, end, lowReach, highReach, fill,
                allSameSegment, tileHasNoGap, tileHasNoScaled);
        }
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
    private static Vector256<float> ComputePrefixDiff8Finite(
        Vector256<float> afterRaw,
        Vector256<float> beforeMasked,
        Vector256<int> continues,
        ulong afterScWord,
        ulong beforeScWord)
    {
        if ((afterScWord | beforeScWord) == 0ul)
            return afterRaw - beforeMasked;
        if (afterScWord == AllEightScaled && beforeScWord == AllEightScaled)
            return ScaleDown256(afterRaw - beforeMasked);

        var aBytes = Vector64.Create(afterScWord).AsByte().ToVector128Unsafe();
        var bBytes = Vector64.Create(beforeScWord).AsByte().ToVector128Unsafe();
        var aFlags = Avx2.IsSupported
            ? Avx2.ConvertToVector256Int32(aBytes)
            : Vector256.WidenLower(Vector128.WidenLower(aBytes).ToVector256Unsafe()).AsInt32();
        var bFlags = Avx2.IsSupported
            ? Avx2.ConvertToVector256Int32(bBytes)
            : Vector256.WidenLower(Vector128.WidenLower(bBytes).ToVector256Unsafe()).AsInt32();
        var aIsSc = -aFlags;
        var bIsSc = -bFlags & continues;
        var aTiny = aIsSc | Vector256.Equals(afterRaw, Vector256<float>.Zero).AsInt32();
        var bTiny = bIsSc | Vector256.Equals(beforeMasked, Vector256<float>.Zero).AsInt32();
        var bothTiny = (aTiny & bTiny).AsSingle();

        var scaleExpVec = Vector256.Create(ScaleExp);
        var two23Vec = Vector256.Create(TwoToThe23);
        var aFlushed = (afterRaw.AsUInt32() - scaleExpVec).AsSingle() & Vector256.GreaterThanOrEqual(Vector256.Abs(afterRaw), two23Vec);
        var bFlushed = (beforeMasked.AsUInt32() - scaleExpVec).AsSingle() & Vector256.GreaterThanOrEqual(Vector256.Abs(beforeMasked), two23Vec);
        var aUnsc = Vector256.ConditionalSelect(aIsSc.AsSingle(), aFlushed, afterRaw);
        var bUnsc = Vector256.ConditionalSelect(bIsSc.AsSingle(), bFlushed, beforeMasked);
        var maskOut = bothTiny.AsUInt32();
        var unscDiff = (aUnsc.AsUInt32() & ~maskOut).AsSingle()
            - (bUnsc.AsUInt32() & ~maskOut).AsSingle();
        var scaledDiff = ScaleDown256((afterRaw & bothTiny) - (beforeMasked & bothTiny));
        return Vector256.ConditionalSelect(bothTiny, scaledDiff, unscDiff);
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
        var aIsSc = -aFlags;
        var bIsSc = -bFlags & continues;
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
        var aIsSc = -aFlags;
        var bIsSc = -bFlags & continues;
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
    private static void WriteValidityMask8(ref byte validRef, ref uint patterns, int offset, Vector256<float> ok)
    {
        var mask = ok.ExtractMostSignificantBits();
        var packed = ((ulong)Unsafe.Add(ref patterns, (int)(mask >> 4)) << 32) | Unsafe.Add(ref patterns, (int)(mask & 0xFu));
        Unsafe.WriteUnaligned(ref Unsafe.Add(ref validRef, offset), packed);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void WriteValidityMask16(ref byte validRef, ref uint patterns, int offset, Vector256<int> ok0, Vector256<int> ok1)
    {
        if (Sse2.IsSupported)
        {
            var p0 = Sse2.PackSignedSaturate(ok0.GetLower(), ok0.GetUpper());
            var p1 = Sse2.PackSignedSaturate(ok1.GetLower(), ok1.GetUpper());
            var bytes = Sse2.PackSignedSaturate(p0, p1).AsByte() & Vector128.Create((byte)1);
            bytes.StoreUnsafe(ref validRef, (nuint)offset);
            return;
        }

        WriteValidityMask8(ref validRef, ref patterns, offset, ok0.AsSingle());
        WriteValidityMask8(ref validRef, ref patterns, offset + Vector256<float>.Count, ok1.AsSingle());
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static int PrefixRowsBlocks256FastFinite<TOutput>(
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
        var localStart = row - bufOrigin;
        ref var prefixRef = ref MemoryMarshal.GetArrayDataReference(prefix);
        ref var afterBase = ref Unsafe.Add(ref prefixRef, localStart + end + 1);
        ref var beforeBase = ref Unsafe.Add(ref prefixRef, localStart + start);
        ref var resultBase = ref Unsafe.Add(ref MemoryMarshal.GetReference(result), TOutput.WritesValues ? row : 0);
        ref var validBase = ref Unsafe.Add(ref MathBlockFlagBytes.Of(ref MemoryMarshal.GetReference(valid)), TOutput.WritesValid ? row : 0);
        ref var patterns = ref MemoryMarshal.GetArrayDataReference(PrefixValidityPatterns);
        var fillBlock = Vector256.Create(fill);
        var exponent = Vector256.Create(ExponentMaskBits);
        var width = (nuint)Vector256<float>.Count;
        var pairWidth = width + width;
        var limit = (nuint)(lastBlock - row);
        nuint offset = 0;
        if (limit >= width)
        {
            var pairLimit = limit - width;
            for (; offset <= pairLimit; offset += pairWidth)
            {
                var diff0 = Vector256.LoadUnsafe(ref afterBase, offset) - Vector256.LoadUnsafe(ref beforeBase, offset);
                var diff1 = Vector256.LoadUnsafe(ref afterBase, offset + width) - Vector256.LoadUnsafe(ref beforeBase, offset + width);
                var nonFin0 = Vector256.Equals(diff0.AsUInt32() & exponent, exponent);
                var nonFin1 = Vector256.Equals(diff1.AsUInt32() & exponent, exponent);
                if (TOutput.WritesValues)
                {
                    Vector256.ConditionalSelect(nonFin0.AsSingle(), fillBlock, diff0).StoreUnsafe(ref resultBase, offset);
                    Vector256.ConditionalSelect(nonFin1.AsSingle(), fillBlock, diff1).StoreUnsafe(ref resultBase, offset + width);
                }

                if (TOutput.WritesValid)
                    WriteValidityMask16(ref validBase, ref patterns, (int)offset, (~nonFin0).AsInt32(), (~nonFin1).AsInt32());
            }
        }

        if (offset <= limit)
        {
            var diff = Vector256.LoadUnsafe(ref afterBase, offset) - Vector256.LoadUnsafe(ref beforeBase, offset);
            var nonFin = Vector256.Equals(diff.AsUInt32() & exponent, exponent);
            if (TOutput.WritesValues)
                Vector256.ConditionalSelect(nonFin.AsSingle(), fillBlock, diff).StoreUnsafe(ref resultBase, offset);
            if (TOutput.WritesValid)
                WriteValidityMask8(ref validBase, ref patterns, (int)offset, (~nonFin).AsSingle());
            offset += width;
        }

        return row + (int)offset;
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
        var localStart = row - bufOrigin;
        ref var prefixRef = ref MemoryMarshal.GetArrayDataReference(prefix);
        ref var afterBase = ref Unsafe.Add(ref prefixRef, localStart + end + 1);
        ref var beforeBase = ref Unsafe.Add(ref prefixRef, localStart + start);
        ref var resultBase = ref Unsafe.Add(ref MemoryMarshal.GetReference(result), TOutput.WritesValues ? row : 0);
        ref var validBase = ref Unsafe.Add(ref MathBlockFlagBytes.Of(ref MemoryMarshal.GetReference(valid)), TOutput.WritesValid ? row : 0);
        ref var patterns = ref MemoryMarshal.GetArrayDataReference(PrefixValidityPatterns);
        var fillBlock = Vector256.Create(fill);
        var exponent = Vector256.Create(ExponentMaskBits);
        var width = (nuint)Vector256<float>.Count;
        var limit = (nuint)(lastBlock - row);
        nuint offset = 0;
        for (; offset <= limit; offset += width)
        {
            var after = Vector256.LoadUnsafe(ref afterBase, offset);
            var before = Vector256.LoadUnsafe(ref beforeBase, offset);
            var operandNonFin = Vector256.Equals(after.AsUInt32() & exponent, exponent)
                | Vector256.Equals(before.AsUInt32() & exponent, exponent);
            var difference = (after.AsUInt32() & ~operandNonFin).AsSingle()
                - (before.AsUInt32() & ~operandNonFin).AsSingle();
            var nonFin = operandNonFin | Vector256.Equals(difference.AsUInt32() & exponent, exponent);
            if (TOutput.WritesValues)
                Vector256.ConditionalSelect(nonFin.AsSingle(), fillBlock, difference).StoreUnsafe(ref resultBase, offset);
            if (TOutput.WritesValid)
                WriteValidityMask8(ref validBase, ref patterns, (int)offset, (~nonFin).AsSingle());
        }

        return row + (int)offset;
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static int PrefixRowsBlocks256FastScaledFinite<TOutput>(
        float[] prefix,
        byte[] prefixScaled,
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
        var localStart = row - bufOrigin;
        ref var prefixRef = ref MemoryMarshal.GetArrayDataReference(prefix);
        ref var scaledRef = ref MemoryMarshal.GetArrayDataReference(prefixScaled);
        ref var afterBase = ref Unsafe.Add(ref prefixRef, localStart + end + 1);
        ref var beforeBase = ref Unsafe.Add(ref prefixRef, localStart + start);
        ref var afterScBase = ref Unsafe.Add(ref scaledRef, localStart + end + 1);
        ref var beforeScBase = ref Unsafe.Add(ref scaledRef, localStart + start);
        ref var resultBase = ref Unsafe.Add(ref MemoryMarshal.GetReference(result), TOutput.WritesValues ? row : 0);
        ref var validBase = ref Unsafe.Add(ref MathBlockFlagBytes.Of(ref MemoryMarshal.GetReference(valid)), TOutput.WritesValid ? row : 0);
        ref var patterns = ref MemoryMarshal.GetArrayDataReference(PrefixValidityPatterns);
        var fillBlock = Vector256.Create(fill);
        var exponent = Vector256.Create(ExponentMaskBits);
        var allOnes = Vector256<int>.AllBitsSet;
        var width = (nuint)Vector256<float>.Count;
        var limit = (nuint)(lastBlock - row);
        nuint offset = 0;
        for (; offset <= limit; offset += width)
        {
            var after = Vector256.LoadUnsafe(ref afterBase, offset);
            var before = Vector256.LoadUnsafe(ref beforeBase, offset);
            var afterSc = MathBlockFlagBytes.Read<ulong>(ref Unsafe.Add(ref afterScBase, (nint)offset));
            var beforeSc = MathBlockFlagBytes.Read<ulong>(ref Unsafe.Add(ref beforeScBase, (nint)offset));
            var difference = ComputePrefixDiff8Finite(after, before, allOnes, afterSc, beforeSc);
            var nonFin = Vector256.Equals(difference.AsUInt32() & exponent, exponent);
            if (TOutput.WritesValues)
                Vector256.ConditionalSelect(nonFin.AsSingle(), fillBlock, difference).StoreUnsafe(ref resultBase, offset);
            if (TOutput.WritesValid)
                WriteValidityMask8(ref validBase, ref patterns, (int)offset, (~nonFin).AsSingle());
        }

        return row + (int)offset;
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static int PrefixRowsBlocks256FastScaled<TOutput>(
        float[] prefix,
        byte[] prefixScaled,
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
        var localStart = row - bufOrigin;
        ref var prefixRef = ref MemoryMarshal.GetArrayDataReference(prefix);
        ref var scaledRef = ref MemoryMarshal.GetArrayDataReference(prefixScaled);
        ref var afterBase = ref Unsafe.Add(ref prefixRef, localStart + end + 1);
        ref var beforeBase = ref Unsafe.Add(ref prefixRef, localStart + start);
        ref var afterScBase = ref Unsafe.Add(ref scaledRef, localStart + end + 1);
        ref var beforeScBase = ref Unsafe.Add(ref scaledRef, localStart + start);
        ref var resultBase = ref Unsafe.Add(ref MemoryMarshal.GetReference(result), TOutput.WritesValues ? row : 0);
        ref var validBase = ref Unsafe.Add(ref MathBlockFlagBytes.Of(ref MemoryMarshal.GetReference(valid)), TOutput.WritesValid ? row : 0);
        ref var patterns = ref MemoryMarshal.GetArrayDataReference(PrefixValidityPatterns);
        var fillBlock = Vector256.Create(fill);
        var exponent = Vector256.Create(ExponentMaskBits);
        var allOnes = Vector256<int>.AllBitsSet;
        var width = (nuint)Vector256<float>.Count;
        var limit = (nuint)(lastBlock - row);
        nuint offset = 0;
        for (; offset <= limit; offset += width)
        {
            var after = Vector256.LoadUnsafe(ref afterBase, offset);
            var before = Vector256.LoadUnsafe(ref beforeBase, offset);
            var afterSc = MathBlockFlagBytes.Read<ulong>(ref Unsafe.Add(ref afterScBase, (nint)offset));
            var beforeSc = MathBlockFlagBytes.Read<ulong>(ref Unsafe.Add(ref beforeScBase, (nint)offset));
            var (difference, operandNonFin) = ComputePrefixDiff8(after, before, allOnes, afterSc, beforeSc, exponent);
            var nonFin = operandNonFin | Vector256.Equals(difference.AsUInt32() & exponent, exponent);
            if (TOutput.WritesValues)
                Vector256.ConditionalSelect(nonFin.AsSingle(), fillBlock, difference).StoreUnsafe(ref resultBase, offset);
            if (TOutput.WritesValid)
                WriteValidityMask8(ref validBase, ref patterns, (int)offset, (~nonFin).AsSingle());
        }

        return row + (int)offset;
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static int PrefixRowsBlocks256NoGapUnscaledFinite<TOutput>(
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
        if (start != lowReach)
        {
            return PrefixRowsBlocks256NoGapUnscaledFiniteOffset<TOutput>(
                prefix, segment, result, valid, bufOrigin, row, lastBlock, start, end, lowReach, highReach, fill);
        }

        var localStart = row - bufOrigin;
        ref var prefixRef = ref MemoryMarshal.GetArrayDataReference(prefix);
        ref var segmentRef = ref MemoryMarshal.GetArrayDataReference(segment);
        ref var afterBase = ref Unsafe.Add(ref prefixRef, localStart + end + 1);
        ref var beforeBase = ref Unsafe.Add(ref prefixRef, localStart + start);
        ref var segLowBase = ref Unsafe.Add(ref segmentRef, localStart + start);
        ref var segLow1Base = ref Unsafe.Add(ref segmentRef, localStart + start + 1);
        ref var segHighReachBase = ref Unsafe.Add(ref segmentRef, localStart + highReach + 1);
        ref var resultBase = ref Unsafe.Add(ref MemoryMarshal.GetReference(result), TOutput.WritesValues ? row : 0);
        ref var validBase = ref Unsafe.Add(ref MathBlockFlagBytes.Of(ref MemoryMarshal.GetReference(valid)), TOutput.WritesValid ? row : 0);
        ref var patterns = ref MemoryMarshal.GetArrayDataReference(PrefixValidityPatterns);
        var fillBlock = Vector256.Create(fill);
        var exponent = Vector256.Create(ExponentMaskBits);
        var width = (nuint)Vector256<float>.Count;
        var pairWidth = width + width;
        var limit = (nuint)(lastBlock - row);
        nuint offset = 0;
        if (limit >= width)
        {
            var pairLimit = limit - width;
            for (; offset <= pairLimit; offset += pairWidth)
            {
                var segLow10 = Vector256.LoadUnsafe(ref segLow1Base, offset);
                var segLow11 = Vector256.LoadUnsafe(ref segLow1Base, offset + width);
                var cont0 = Vector256.Equals(Vector256.LoadUnsafe(ref segLowBase, offset), segLow10);
                var cont1 = Vector256.Equals(Vector256.LoadUnsafe(ref segLowBase, offset + width), segLow11);
                var inRange0 = Vector256.Equals(segLow10, Vector256.LoadUnsafe(ref segHighReachBase, offset));
                var inRange1 = Vector256.Equals(segLow11, Vector256.LoadUnsafe(ref segHighReachBase, offset + width));
                var diff0 = Vector256.LoadUnsafe(ref afterBase, offset) - (Vector256.LoadUnsafe(ref beforeBase, offset).AsInt32() & cont0).AsSingle();
                var diff1 = Vector256.LoadUnsafe(ref afterBase, offset + width) - (Vector256.LoadUnsafe(ref beforeBase, offset + width).AsInt32() & cont1).AsSingle();
                var ok0 = inRange0.AsUInt32() & ~Vector256.Equals(diff0.AsUInt32() & exponent, exponent);
                var ok1 = inRange1.AsUInt32() & ~Vector256.Equals(diff1.AsUInt32() & exponent, exponent);
                if (TOutput.WritesValues)
                {
                    Vector256.ConditionalSelect(ok0.AsSingle(), diff0, fillBlock).StoreUnsafe(ref resultBase, offset);
                    Vector256.ConditionalSelect(ok1.AsSingle(), diff1, fillBlock).StoreUnsafe(ref resultBase, offset + width);
                }

                if (TOutput.WritesValid)
                    WriteValidityMask16(ref validBase, ref patterns, (int)offset, ok0.AsInt32(), ok1.AsInt32());
            }
        }

        if (offset <= limit)
        {
            var segLow1 = Vector256.LoadUnsafe(ref segLow1Base, offset);
            var continues = Vector256.Equals(Vector256.LoadUnsafe(ref segLowBase, offset), segLow1);
            var inRange = Vector256.Equals(segLow1, Vector256.LoadUnsafe(ref segHighReachBase, offset));
            var difference = Vector256.LoadUnsafe(ref afterBase, offset) - (Vector256.LoadUnsafe(ref beforeBase, offset).AsInt32() & continues).AsSingle();
            var ok = (inRange.AsUInt32() & ~Vector256.Equals(difference.AsUInt32() & exponent, exponent)).AsSingle();
            if (TOutput.WritesValues)
                Vector256.ConditionalSelect(ok, difference, fillBlock).StoreUnsafe(ref resultBase, offset);
            if (TOutput.WritesValid)
                WriteValidityMask8(ref validBase, ref patterns, (int)offset, ok);
            offset += width;
        }

        return row + (int)offset;
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static int PrefixRowsBlocks256NoGapUnscaledFiniteOffset<TOutput>(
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
        var localStart = row - bufOrigin;
        ref var prefixRef = ref MemoryMarshal.GetArrayDataReference(prefix);
        ref var segmentRef = ref MemoryMarshal.GetArrayDataReference(segment);
        ref var afterBase = ref Unsafe.Add(ref prefixRef, localStart + end + 1);
        ref var beforeBase = ref Unsafe.Add(ref prefixRef, localStart + start);
        ref var segLowBase = ref Unsafe.Add(ref segmentRef, localStart + start);
        ref var segLow1Base = ref Unsafe.Add(ref segmentRef, localStart + start + 1);
        ref var segLowReachBase = ref Unsafe.Add(ref segmentRef, localStart + lowReach + 1);
        ref var segHighReachBase = ref Unsafe.Add(ref segmentRef, localStart + highReach + 1);
        ref var resultBase = ref Unsafe.Add(ref MemoryMarshal.GetReference(result), TOutput.WritesValues ? row : 0);
        ref var validBase = ref Unsafe.Add(ref MathBlockFlagBytes.Of(ref MemoryMarshal.GetReference(valid)), TOutput.WritesValid ? row : 0);
        ref var patterns = ref MemoryMarshal.GetArrayDataReference(PrefixValidityPatterns);
        var fillBlock = Vector256.Create(fill);
        var exponent = Vector256.Create(ExponentMaskBits);
        var width = (nuint)Vector256<float>.Count;
        var pairWidth = width + width;
        var limit = (nuint)(lastBlock - row);
        nuint offset = 0;
        if (limit >= width)
        {
            var pairLimit = limit - width;
            for (; offset <= pairLimit; offset += pairWidth)
            {
                var cont0 = Vector256.Equals(Vector256.LoadUnsafe(ref segLowBase, offset), Vector256.LoadUnsafe(ref segLow1Base, offset));
                var cont1 = Vector256.Equals(Vector256.LoadUnsafe(ref segLowBase, offset + width), Vector256.LoadUnsafe(ref segLow1Base, offset + width));
                var inRange0 = Vector256.Equals(Vector256.LoadUnsafe(ref segLowReachBase, offset), Vector256.LoadUnsafe(ref segHighReachBase, offset));
                var inRange1 = Vector256.Equals(Vector256.LoadUnsafe(ref segLowReachBase, offset + width), Vector256.LoadUnsafe(ref segHighReachBase, offset + width));
                var diff0 = Vector256.LoadUnsafe(ref afterBase, offset) - (Vector256.LoadUnsafe(ref beforeBase, offset).AsInt32() & cont0).AsSingle();
                var diff1 = Vector256.LoadUnsafe(ref afterBase, offset + width) - (Vector256.LoadUnsafe(ref beforeBase, offset + width).AsInt32() & cont1).AsSingle();
                var ok0 = inRange0.AsUInt32() & ~Vector256.Equals(diff0.AsUInt32() & exponent, exponent);
                var ok1 = inRange1.AsUInt32() & ~Vector256.Equals(diff1.AsUInt32() & exponent, exponent);
                if (TOutput.WritesValues)
                {
                    Vector256.ConditionalSelect(ok0.AsSingle(), diff0, fillBlock).StoreUnsafe(ref resultBase, offset);
                    Vector256.ConditionalSelect(ok1.AsSingle(), diff1, fillBlock).StoreUnsafe(ref resultBase, offset + width);
                }

                if (TOutput.WritesValid)
                    WriteValidityMask16(ref validBase, ref patterns, (int)offset, ok0.AsInt32(), ok1.AsInt32());
            }
        }

        if (offset <= limit)
        {
            var continues = Vector256.Equals(Vector256.LoadUnsafe(ref segLowBase, offset), Vector256.LoadUnsafe(ref segLow1Base, offset));
            var inRange = Vector256.Equals(Vector256.LoadUnsafe(ref segLowReachBase, offset), Vector256.LoadUnsafe(ref segHighReachBase, offset));
            var difference = Vector256.LoadUnsafe(ref afterBase, offset) - (Vector256.LoadUnsafe(ref beforeBase, offset).AsInt32() & continues).AsSingle();
            var ok = (inRange.AsUInt32() & ~Vector256.Equals(difference.AsUInt32() & exponent, exponent)).AsSingle();
            if (TOutput.WritesValues)
                Vector256.ConditionalSelect(ok, difference, fillBlock).StoreUnsafe(ref resultBase, offset);
            if (TOutput.WritesValid)
                WriteValidityMask8(ref validBase, ref patterns, (int)offset, ok);
            offset += width;
        }

        return row + (int)offset;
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
        var localStart = row - bufOrigin;
        ref var prefixRef = ref MemoryMarshal.GetArrayDataReference(prefix);
        ref var segmentRef = ref MemoryMarshal.GetArrayDataReference(segment);
        ref var afterBase = ref Unsafe.Add(ref prefixRef, localStart + end + 1);
        ref var beforeBase = ref Unsafe.Add(ref prefixRef, localStart + start);
        ref var segLowBase = ref Unsafe.Add(ref segmentRef, localStart + start);
        ref var segLow1Base = ref Unsafe.Add(ref segmentRef, localStart + start + 1);
        ref var segLowReachBase = ref Unsafe.Add(ref segmentRef, localStart + lowReach + 1);
        ref var segHighReachBase = ref Unsafe.Add(ref segmentRef, localStart + highReach + 1);
        ref var resultBase = ref Unsafe.Add(ref MemoryMarshal.GetReference(result), TOutput.WritesValues ? row : 0);
        ref var validBase = ref Unsafe.Add(ref MathBlockFlagBytes.Of(ref MemoryMarshal.GetReference(valid)), TOutput.WritesValid ? row : 0);
        ref var patterns = ref MemoryMarshal.GetArrayDataReference(PrefixValidityPatterns);
        var fillBlock = Vector256.Create(fill);
        var exponent = Vector256.Create(ExponentMaskBits);
        var startIsLowReach = start == lowReach;
        var width = (nuint)Vector256<float>.Count;
        var limit = (nuint)(lastBlock - row);
        nuint offset = 0;
        for (; offset <= limit; offset += width)
        {
            var after = Vector256.LoadUnsafe(ref afterBase, offset);
            var beforeRaw = Vector256.LoadUnsafe(ref beforeBase, offset);
            var segLow1 = Vector256.LoadUnsafe(ref segLow1Base, offset);
            var continues = Vector256.Equals(Vector256.LoadUnsafe(ref segLowBase, offset), segLow1);
            var segLowReach1 = startIsLowReach ? segLow1 : Vector256.LoadUnsafe(ref segLowReachBase, offset);
            var inRange = Vector256.Equals(segLowReach1, Vector256.LoadUnsafe(ref segHighReachBase, offset));
            var before = (beforeRaw.AsInt32() & continues).AsSingle();
            var operandNonFin = Vector256.Equals(after.AsUInt32() & exponent, exponent)
                | Vector256.Equals(before.AsUInt32() & exponent, exponent);
            var difference = (after.AsUInt32() & ~operandNonFin).AsSingle()
                - (before.AsUInt32() & ~operandNonFin).AsSingle();
            var finite = ~(operandNonFin | Vector256.Equals(difference.AsUInt32() & exponent, exponent));
            var ok = (inRange.AsUInt32() & finite).AsSingle();
            if (TOutput.WritesValues)
                Vector256.ConditionalSelect(ok, difference, fillBlock).StoreUnsafe(ref resultBase, offset);
            if (TOutput.WritesValid)
                WriteValidityMask8(ref validBase, ref patterns, (int)offset, ok);
        }

        return row + (int)offset;
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static int PrefixRowsBlocks256NoGapScaled<TOutput>(
        float[] prefix,
        byte[] prefixScaled,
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
        float fill,
        bool tileAllFinite)
        where TOutput : struct, IPrefixOutput
    {
        var localStart = row - bufOrigin;
        ref var prefixRef = ref MemoryMarshal.GetArrayDataReference(prefix);
        ref var scaledRef = ref MemoryMarshal.GetArrayDataReference(prefixScaled);
        ref var segmentRef = ref MemoryMarshal.GetArrayDataReference(segment);
        ref var afterBase = ref Unsafe.Add(ref prefixRef, localStart + end + 1);
        ref var beforeBase = ref Unsafe.Add(ref prefixRef, localStart + start);
        ref var afterScBase = ref Unsafe.Add(ref scaledRef, localStart + end + 1);
        ref var beforeScBase = ref Unsafe.Add(ref scaledRef, localStart + start);
        ref var segLowBase = ref Unsafe.Add(ref segmentRef, localStart + start);
        ref var segLow1Base = ref Unsafe.Add(ref segmentRef, localStart + start + 1);
        ref var segLowReachBase = ref Unsafe.Add(ref segmentRef, localStart + lowReach + 1);
        ref var segHighReachBase = ref Unsafe.Add(ref segmentRef, localStart + highReach + 1);
        ref var resultBase = ref Unsafe.Add(ref MemoryMarshal.GetReference(result), TOutput.WritesValues ? row : 0);
        ref var validBase = ref Unsafe.Add(ref MathBlockFlagBytes.Of(ref MemoryMarshal.GetReference(valid)), TOutput.WritesValid ? row : 0);
        ref var patterns = ref MemoryMarshal.GetArrayDataReference(PrefixValidityPatterns);
        var fillBlock = Vector256.Create(fill);
        var exponent = Vector256.Create(ExponentMaskBits);
        var startIsLowReach = start == lowReach;
        var width = (nuint)Vector256<float>.Count;
        var limit = (nuint)(lastBlock - row);
        nuint offset = 0;
        for (; offset <= limit; offset += width)
        {
            var after = Vector256.LoadUnsafe(ref afterBase, offset);
            var beforeRaw = Vector256.LoadUnsafe(ref beforeBase, offset);
            var segLow1 = Vector256.LoadUnsafe(ref segLow1Base, offset);
            var continues = Vector256.Equals(Vector256.LoadUnsafe(ref segLowBase, offset), segLow1);
            var segLowReach1 = startIsLowReach ? segLow1 : Vector256.LoadUnsafe(ref segLowReachBase, offset);
            var inRange = Vector256.Equals(segLowReach1, Vector256.LoadUnsafe(ref segHighReachBase, offset));
            var afterSc = MathBlockFlagBytes.Read<ulong>(ref Unsafe.Add(ref afterScBase, (nint)offset));
            var beforeSc = MathBlockFlagBytes.Read<ulong>(ref Unsafe.Add(ref beforeScBase, (nint)offset));
            Vector256<float> difference;
            Vector256<uint> finite;
            if (tileAllFinite)
            {
                difference = ComputePrefixDiff8Finite(after, (beforeRaw.AsInt32() & continues).AsSingle(), continues, afterSc, beforeSc);
                finite = ~Vector256.Equals(difference.AsUInt32() & exponent, exponent);
            }
            else
            {
                var (diff, operandNonFin) = ComputePrefixDiff8(after, beforeRaw, continues, afterSc, beforeSc, exponent);
                difference = diff;
                finite = ~(operandNonFin | Vector256.Equals(difference.AsUInt32() & exponent, exponent));
            }

            var ok = (inRange.AsUInt32() & finite).AsSingle();
            if (TOutput.WritesValues)
                Vector256.ConditionalSelect(ok, difference, fillBlock).StoreUnsafe(ref resultBase, offset);
            if (TOutput.WritesValid)
                WriteValidityMask8(ref validBase, ref patterns, (int)offset, ok);
        }

        return row + (int)offset;
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static int PrefixRowsBlocks256SameSegmentUnscaledFinite<TOutput>(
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
        var localStart = row - bufOrigin;
        ref var prefixRef = ref MemoryMarshal.GetArrayDataReference(prefix);
        ref var gapRef = ref MemoryMarshal.GetArrayDataReference(lastGap);
        ref var afterBase = ref Unsafe.Add(ref prefixRef, localStart + end + 1);
        ref var beforeBase = ref Unsafe.Add(ref prefixRef, localStart + start);
        ref var gapEndBase = ref Unsafe.Add(ref gapRef, localStart + end);
        ref var resultBase = ref Unsafe.Add(ref MemoryMarshal.GetReference(result), TOutput.WritesValues ? row : 0);
        ref var validBase = ref Unsafe.Add(ref MathBlockFlagBytes.Of(ref MemoryMarshal.GetReference(valid)), TOutput.WritesValid ? row : 0);
        ref var patterns = ref MemoryMarshal.GetArrayDataReference(PrefixValidityPatterns);
        var fillBlock = Vector256.Create(fill);
        var exponent = Vector256.Create(ExponentMaskBits);
        var rowThreshold = Vector256.Create(row + start) + Vector256.Create(0, 1, 2, 3, 4, 5, 6, 7);
        var stepVec = Vector256.Create(Vector256<float>.Count);
        var width = (nuint)Vector256<float>.Count;
        var limit = (nuint)(lastBlock - row);
        nuint offset = 0;
        for (; offset <= limit; offset += width)
        {
            var difference = Vector256.LoadUnsafe(ref afterBase, offset) - Vector256.LoadUnsafe(ref beforeBase, offset);
            var inRange = Vector256.LessThan(Vector256.LoadUnsafe(ref gapEndBase, offset), rowThreshold);
            var ok = (inRange.AsUInt32() & ~Vector256.Equals(difference.AsUInt32() & exponent, exponent)).AsSingle();
            if (TOutput.WritesValues)
                Vector256.ConditionalSelect(ok, difference, fillBlock).StoreUnsafe(ref resultBase, offset);
            if (TOutput.WritesValid)
                WriteValidityMask8(ref validBase, ref patterns, (int)offset, ok);
            rowThreshold += stepVec;
        }

        return row + (int)offset;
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
        var localStart = row - bufOrigin;
        ref var prefixRef = ref MemoryMarshal.GetArrayDataReference(prefix);
        ref var gapRef = ref MemoryMarshal.GetArrayDataReference(lastGap);
        ref var afterBase = ref Unsafe.Add(ref prefixRef, localStart + end + 1);
        ref var beforeBase = ref Unsafe.Add(ref prefixRef, localStart + start);
        ref var gapEndBase = ref Unsafe.Add(ref gapRef, localStart + end);
        ref var resultBase = ref Unsafe.Add(ref MemoryMarshal.GetReference(result), TOutput.WritesValues ? row : 0);
        ref var validBase = ref Unsafe.Add(ref MathBlockFlagBytes.Of(ref MemoryMarshal.GetReference(valid)), TOutput.WritesValid ? row : 0);
        ref var patterns = ref MemoryMarshal.GetArrayDataReference(PrefixValidityPatterns);
        var fillBlock = Vector256.Create(fill);
        var exponent = Vector256.Create(ExponentMaskBits);
        var rowThreshold = Vector256.Create(row + start) + Vector256.Create(0, 1, 2, 3, 4, 5, 6, 7);
        var stepVec = Vector256.Create(Vector256<float>.Count);
        var width = (nuint)Vector256<float>.Count;
        var limit = (nuint)(lastBlock - row);
        nuint offset = 0;
        for (; offset <= limit; offset += width)
        {
            var after = Vector256.LoadUnsafe(ref afterBase, offset);
            var before = Vector256.LoadUnsafe(ref beforeBase, offset);
            var inRange = Vector256.LessThan(Vector256.LoadUnsafe(ref gapEndBase, offset), rowThreshold);
            var operandNonFin = Vector256.Equals(after.AsUInt32() & exponent, exponent)
                | Vector256.Equals(before.AsUInt32() & exponent, exponent);
            var difference = (after.AsUInt32() & ~operandNonFin).AsSingle()
                - (before.AsUInt32() & ~operandNonFin).AsSingle();
            var finite = ~(operandNonFin | Vector256.Equals(difference.AsUInt32() & exponent, exponent));
            var ok = (inRange.AsUInt32() & finite).AsSingle();
            if (TOutput.WritesValues)
                Vector256.ConditionalSelect(ok, difference, fillBlock).StoreUnsafe(ref resultBase, offset);
            if (TOutput.WritesValid)
                WriteValidityMask8(ref validBase, ref patterns, (int)offset, ok);
            rowThreshold += stepVec;
        }

        return row + (int)offset;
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
        float fill,
        bool allSameSegment,
        bool tileHasNoGap,
        bool tileHasNoScaled)
        where TOutput : struct, IPrefixOutput
    {
        var localStart = row - bufOrigin;
        ref var prefixRef = ref MemoryMarshal.GetArrayDataReference(prefix);
        ref var scaledRef = ref MemoryMarshal.GetArrayDataReference(prefixScaled);
        ref var segmentRef = ref MemoryMarshal.GetArrayDataReference(segment);
        ref var gapRef = ref MemoryMarshal.GetArrayDataReference(lastGap);
        ref var afterBase = ref Unsafe.Add(ref prefixRef, localStart + end + 1);
        ref var beforeBase = ref Unsafe.Add(ref prefixRef, localStart + start);
        ref var afterScBase = ref Unsafe.Add(ref scaledRef, localStart + end + 1);
        ref var beforeScBase = ref Unsafe.Add(ref scaledRef, localStart + start);
        ref var segLowBase = ref Unsafe.Add(ref segmentRef, localStart + start);
        ref var segLow1Base = ref Unsafe.Add(ref segmentRef, localStart + start + 1);
        ref var segLowReachBase = ref Unsafe.Add(ref segmentRef, localStart + lowReach + 1);
        ref var segHighReachBase = ref Unsafe.Add(ref segmentRef, localStart + highReach + 1);
        ref var gapEndBase = ref Unsafe.Add(ref gapRef, localStart + end);
        ref var resultBase = ref Unsafe.Add(ref MemoryMarshal.GetReference(result), TOutput.WritesValues ? row : 0);
        ref var validBase = ref Unsafe.Add(ref MathBlockFlagBytes.Of(ref MemoryMarshal.GetReference(valid)), TOutput.WritesValid ? row : 0);
        ref var patterns = ref MemoryMarshal.GetArrayDataReference(PrefixValidityPatterns);
        var fillBlock = Vector256.Create(fill);
        var exponent = Vector256.Create(ExponentMaskBits);
        var rowThreshold = Vector256.Create(row + start) + Vector256.Create(0, 1, 2, 3, 4, 5, 6, 7);
        var stepVec = Vector256.Create(Vector256<float>.Count);
        var startIsLowReach = start == lowReach;
        var width = (nuint)Vector256<float>.Count;
        var limit = (nuint)(lastBlock - row);
        nuint offset = 0;
        for (; offset <= limit; offset += width)
        {
            var after = Vector256.LoadUnsafe(ref afterBase, offset);
            var beforeRaw = Vector256.LoadUnsafe(ref beforeBase, offset);
            var continues = Vector256<int>.AllBitsSet;
            var inRange = Vector256<int>.AllBitsSet;
            if (!allSameSegment)
            {
                var segLow1 = Vector256.LoadUnsafe(ref segLow1Base, offset);
                continues = Vector256.Equals(Vector256.LoadUnsafe(ref segLowBase, offset), segLow1);
                var segLowReach1 = startIsLowReach ? segLow1 : Vector256.LoadUnsafe(ref segLowReachBase, offset);
                inRange = Vector256.Equals(segLowReach1, Vector256.LoadUnsafe(ref segHighReachBase, offset));
            }

            if (!tileHasNoGap)
                inRange &= Vector256.LessThan(Vector256.LoadUnsafe(ref gapEndBase, offset), rowThreshold);
            var afterSc = tileHasNoScaled ? 0ul : MathBlockFlagBytes.Read<ulong>(ref Unsafe.Add(ref afterScBase, (nint)offset));
            var beforeSc = tileHasNoScaled ? 0ul : MathBlockFlagBytes.Read<ulong>(ref Unsafe.Add(ref beforeScBase, (nint)offset));
            var (difference, operandNonFin) = ComputePrefixDiff8(after, beforeRaw, continues, afterSc, beforeSc, exponent);
            var finite = ~(operandNonFin | Vector256.Equals(difference.AsUInt32() & exponent, exponent));
            var ok = (inRange.AsUInt32() & finite).AsSingle();
            if (TOutput.WritesValues)
                Vector256.ConditionalSelect(ok, difference, fillBlock).StoreUnsafe(ref resultBase, offset);
            if (TOutput.WritesValid)
                WriteValidityMask8(ref validBase, ref patterns, (int)offset, ok);
            rowThreshold += stepVec;
        }

        return row + (int)offset;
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
        bool tileHasNoScaled,
        bool tileAllFinite)
        where TOutput : struct, IPrefixOutput
    {
        if (Vector256.IsHardwareAccelerated && BitConverter.IsLittleEndian && tileLast - row + 1 >= Vector256<float>.Count)
        {
            var lastBlock256 = tileLast - Vector256<float>.Count + 1;
            if (tileHasNoScaled)
            {
                if (allSameSegment && tileHasNoGap)
                {
                    row = tileAllFinite
                        ? PrefixRowsBlocks256FastFinite<TOutput>(prefix, result, valid, bufOrigin, row, lastBlock256, start, end, fill)
                        : PrefixRowsBlocks256Fast<TOutput>(prefix, result, valid, bufOrigin, row, lastBlock256, start, end, fill);
                }
                else if (tileHasNoGap)
                {
                    row = tileAllFinite
                        ? PrefixRowsBlocks256NoGapUnscaledFinite<TOutput>(prefix, segment, result, valid, bufOrigin, row, lastBlock256, start, end, lowReach, highReach, fill)
                        : PrefixRowsBlocks256NoGapUnscaled<TOutput>(prefix, segment, result, valid, bufOrigin, row, lastBlock256, start, end, lowReach, highReach, fill);
                }
                else if (allSameSegment)
                {
                    row = tileAllFinite
                        ? PrefixRowsBlocks256SameSegmentUnscaledFinite<TOutput>(prefix, lastGap, result, valid, bufOrigin, row, lastBlock256, start, end, fill)
                        : PrefixRowsBlocks256SameSegmentUnscaled<TOutput>(prefix, lastGap, result, valid, bufOrigin, row, lastBlock256, start, end, fill);
                }
                else
                {
                    row = PrefixRowsBlocks256General<TOutput>(prefix, prefixScaled, segment, lastGap, result, valid, bufOrigin, row, lastBlock256, start, end, lowReach, highReach, fill, allSameSegment, tileHasNoGap, tileHasNoScaled);
                }
            }
            else if (allSameSegment && tileHasNoGap)
            {
                row = tileAllFinite
                    ? PrefixRowsBlocks256FastScaledFinite<TOutput>(prefix, prefixScaled, result, valid, bufOrigin, row, lastBlock256, start, end, fill)
                    : PrefixRowsBlocks256FastScaled<TOutput>(prefix, prefixScaled, result, valid, bufOrigin, row, lastBlock256, start, end, fill);
            }
            else if (tileHasNoGap)
            {
                row = PrefixRowsBlocks256NoGapScaled<TOutput>(prefix, prefixScaled, segment, result, valid, bufOrigin, row, lastBlock256, start, end, lowReach, highReach, fill, tileAllFinite);
            }
            else
            {
                row = PrefixRowsBlocks256General<TOutput>(prefix, prefixScaled, segment, lastGap, result, valid, bufOrigin, row, lastBlock256, start, end, lowReach, highReach, fill, allSameSegment, tileHasNoGap, tileHasNoScaled);
            }
        }

        var lastBlock = tileLast - MathBlockSimd.BlockWidth + 1;
        if (row <= lastBlock)
        {
            row = PrefixRowsBlocks128Tail<TOutput>(
                prefix, prefixScaled, segment, lastGap, result, valid, bufOrigin, row, lastBlock,
                start, end, lowReach, highReach, fill, allSameSegment, tileHasNoGap, tileHasNoScaled);
        }

        return row;
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static int PrefixRowsBlocks128Tail<TOutput>(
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
        float fill,
        bool allSameSegment,
        bool tileHasNoGap,
        bool tileHasNoScaled)
        where TOutput : struct, IPrefixOutput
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
            var continues = Vector128<int>.AllBitsSet;
            var inRange = Vector128<int>.AllBitsSet;
            if (!allSameSegment)
            {
                continues = Vector128.Equals(Vector128.LoadUnsafe(ref segmentRef, (nuint)low), Vector128.LoadUnsafe(ref segmentRef, (nuint)(low + 1)));
                inRange = Vector128.Equals(Vector128.LoadUnsafe(ref segmentRef, (nuint)(localRow + lowReach + 1)), Vector128.LoadUnsafe(ref segmentRef, (nuint)(localRow + highReach + 1)));
            }

            if (!tileHasNoGap)
                inRange &= Vector128.LessThan(Vector128.LoadUnsafe(ref gapRef, (nuint)(localRow + end)), Vector128.Create(row + start) + lanes);
            var afterSc = tileHasNoScaled ? 0u : MathBlockFlagBytes.Read<uint>(ref Unsafe.Add(ref scaledRef, high1));
            var beforeSc = tileHasNoScaled ? 0u : MathBlockFlagBytes.Read<uint>(ref Unsafe.Add(ref scaledRef, low));
            var (difference, operandNonFin) = ComputePrefixDiff4(after, beforeRaw, continues, afterSc, beforeSc, exponent);
            var finite = ~(operandNonFin | Vector128.Equals(difference.AsUInt32() & exponent, exponent));
            var ok = (inRange.AsUInt32() & finite).AsSingle();
            if (TOutput.WritesValues)
                Vector128.ConditionalSelect(ok, difference, fillBlock).StoreUnsafe(ref resultRef, (nuint)row);
            if (TOutput.WritesValid)
                Unsafe.WriteUnaligned(ref Unsafe.Add(ref validRef, row), Unsafe.Add(ref patterns, (int)ok.ExtractMostSignificantBits()));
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
        float fill,
        bool allSameSegment,
        bool tileHasNoGap,
        bool tileHasNoScaled)
    {
        var writeValues = !result.IsEmpty;
        var writeValid = !valid.IsEmpty;
        for (var row = firstRow; row <= last; row++)
        {
            var localRow = row - bufOrigin;
            var low = localRow + start;
            var high = localRow + end;
            var inSeg = allSameSegment || segment[localRow + lowReach + 1] == segment[localRow + highReach + 1];
            var noGap = tileHasNoGap || lastGap[high] < row + start;
            var inRange = inSeg && noGap;
            var afterVal = !tileHasNoScaled && prefixScaled[high + 1] != 0 ? MathBlockSimd.ScaleDown(prefix[high + 1]) : prefix[high + 1];
            var beforeVal = 0f;
            if (allSameSegment || segment[low] == segment[low + 1])
                beforeVal = !tileHasNoScaled && prefixScaled[low] != 0 ? MathBlockSimd.ScaleDown(prefix[low]) : prefix[low];
            var difference = MathBlockSimd.SubtractTinySafe(afterVal, beforeVal);
            var ok = inRange && float.IsFinite(difference);
            if (writeValues)
                result[row] = ok ? difference : fill;
            if (writeValid)
                valid[row] = ok;
        }
    }
}
