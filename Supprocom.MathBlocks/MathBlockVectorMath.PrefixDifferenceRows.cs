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
// arrays at t + start and t + end, which the main pass does four rows at a time:
//   in a segment    the rows from min(t, t + start) to max(t, t + end) have one segment number (no start after the first of them);
//   no gap          the last unavailable row up to t + end is before t + start;
//   the prefix      before row t + start is the entry of row t + start - 1 unless row t + start starts its segment (their segment numbers differ), when it is +0.
// The sum is never -0 (it starts at +0 and +0 absorbs -0), so adding +0 for an unavailable row leaves it unchanged, bit for bit.
//
// Values and running sums below MathBlockSimd.TinyLimit in magnitude are handled inline per row and per vector lane via MathBlockSimd.AddTinySafe and MathBlockSimd.SubtractTinySafe,
// avoiding hardware subnormal assists without any whole-series switch while producing exact IEEE-754 binary32 bits.
public static partial class MathBlockVectorMath
{
    private static readonly uint[] PrefixValidityPatterns = BuildPrefixValidityPatterns();

    // UGG override: UGG7001
    // Why: the tile size of the prefix pass; speed only.
    private const int PrefixTileRows = 1024;
    // UGG override: UGG7001
    // Why: the word of four flag bytes that are all one.
    private const uint AllFourScaled = 0x0101_0101u;
    // UGG override: UGG7001
    // Why: 2^50 and 2^49, the thresholds of the scaled summation of tiny values.
    private const float
        ScaledTinyLimit = 562949953421312f,
        HalfScaledTinyLimit = 281474976710656f;

    [ThreadStatic]
    private static float[]? prefixDiffScratch;

    [ThreadStatic]
    private static byte[]? prefixScaledScratch;

    [ThreadStatic]
    private static int[]? prefixSegmentScratch;

    [ThreadStatic]
    private static int[]? prefixLastGapScratch;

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
    // advancing the prefix scan in L2-resident tiles so prefix, segment and lastGap stay hot in L2 cache.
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
        // UGG override: UGG3105
        // Why: no row has its window inside the series: every row gets the fill and is marked invalid, which is the record.
        if (start < -(float)count || end >= count)
        {
            if (!outValues.IsEmpty)
                outValues.Fill(fill);
            if (!outValid.IsEmpty)
                outValid.Clear();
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

        var prefix = GrowFloatScratch(ref prefixDiffScratch, count + 1);
        var isScaled = GrowByteScratch(ref prefixScaledScratch, count + 1);
        var segment = GrowIntScratch(ref prefixSegmentScratch, count + 1);
        var lastGap = GrowIntScratch(ref prefixLastGapScratch, count);
        RunPrefixDifferenceTiled(values, available, counts, prefix, isScaled, segment, lastGap, outValues, outValid, first, last, startInt, endInt, fill);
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
        float fill)
    {
        var lowReach = Math.Min(start, 0);
        var highReach = Math.Max(end, 0);
        prefix[0] = 0f;
        prefixScaled[0] = 0;
        segment[0] = -1;
        var acc = 0f;
        var scaledMode = false;
        var number = 0;
        var gap = -1;
        var computed = 0;

        // A 64-bit counter: the step past the last row can exceed int.MaxValue.
        for (long nextTile = first; nextTile <= last; nextTile += PrefixTileRows)
        {
            var tileFirst = (int)nextTile;
            var tileLast = (int)Math.Min(last, nextTile + PrefixTileRows - 1);
            var needed = tileLast + highReach + 1;
            if (computed < needed)
            {
                (acc, scaledMode, number, gap) = AdvancePrefixPass(
                    values, available, counts, prefix, prefixScaled, segment, lastGap, computed, needed, acc, scaledMode, number, gap);
                computed = needed;
            }

            PrefixRowsTile(prefix, prefixScaled, segment, lastGap, outValues, outValid, tileFirst, tileLast, start, end, lowReach, highReach, fill);
        }
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static (float Acc, bool ScaledMode, int Number, int Gap) AdvancePrefixPass(
        ReadOnlySpan<float> values,
        ReadOnlySpan<bool> available,
        ReadOnlySpan<float> counts,
        float[] prefix,
        byte[] prefixScaled,
        int[] segment,
        int[] lastGap,
        int fromRow,
        int toRow,
        float acc,
        bool scaledMode,
        int number,
        int gap)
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
                ref row, toRow, ref acc, ref scaledMode, ref number, ref gap);
        }

        for (; row < toRow; row++)
        {
            StepPrefixRowScalar(
                ref inputValues, ref flags, ref rowCounts, ref prefixRef, ref scaledRef, ref segmentRef, ref gapRef,
                row, ref acc, ref scaledMode, ref number, ref gap);
        }

        return (acc, scaledMode, number, gap);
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
        ref int row,
        int toRow,
        ref float acc,
        ref bool scaledMode,
        ref int number,
        ref int gap)
    {
        // UGG override: UGG7001
        // Why: IEEE single bit patterns: one step of the exponent field and the scale by it.
        const uint
            ExpOneBits = 1u << 23,
            EighthTinyBits = (124u - 100u) << 23,
            TinyBits = (127u - 100u) << 23,
            ScaleExp = 149u << 23;
        const float TwoToThe23 = 8388608f;
        var signMask = Vector128.Create(0x7fff_ffff);
        var maxInt = Vector128.Create(int.MaxValue);
        var shiftedExpOne = Vector128.Create(int.MinValue + (int)ExpOneBits - 1);
        var shiftedTiny = Vector128.Create(int.MinValue + (int)TinyBits - 1);
        var eighthTinyVec = Vector128.Create((int)EighthTinyBits);
        var tinyVec = Vector128.Create((int)TinyBits);
        var scaledLimitVec = Vector128.Create(ScaledTinyLimit);
        while (row <= toRow - MathBlockSimd.BlockWidth)
        {
            var c4 = Vector128.LoadUnsafe(ref rowCounts, (nuint)row);
            var zeroCounts = Vector128.Equals(c4, Vector128<float>.Zero).AsInt32();
            var flagWord = MathBlockFlagBytes.Read<uint>(ref Unsafe.Add(ref flags, row));
            var v4 = Vector128.LoadUnsafe(ref inputValues, (nuint)row);
            var vMasked = MaskAvailableValues(v4, flagWord);
            var vAbs = vMasked.AsInt32() & signMask;

            if ((!scaledMode || Math.Abs(acc) >= TwoToThe23)
                && Vector128.LessThan(vAbs + maxInt, shiftedExpOne) == Vector128<int>.Zero)
            {
                var unscaledAcc = scaledMode ? BitConverter.UInt32BitsToSingle(BitConverter.SingleToUInt32Bits(acc) - ScaleExp) : acc;
                var sVec = ComputeUnscaledPrefix4(unscaledAcc, vMasked, (~zeroCounts).AsSingle());
                var sShift = (sVec.AsInt32() & signMask) + maxInt;
                if (Vector128.LessThan(sShift, shiftedExpOne) == Vector128<int>.Zero)
                {
                    StoreNormalOrTinyPrefix4(sVec, Vector128.LessThan(sShift, shiftedTiny), ref prefixRef, ref scaledRef, row, ref acc, ref scaledMode);
                    StoreSegmentAndGapWithResets4(ref segmentRef, ref gapRef, row, zeroCounts, ref number, flagWord, ref gap);
                    row += MathBlockSimd.BlockWidth;
                    continue;
                }
            }

            var resetMask = zeroCounts.AsSingle().ExtractMostSignificantBits();
            if (scaledMode && resetMask == 0u)
            {
                if (Vector128.Abs(Vector128.CreateScalarUnsafe(acc)).ToScalar() < HalfScaledTinyLimit
                    && Vector128.LessThan(vAbs, eighthTinyVec) == Vector128<int>.AllBitsSet)
                {
                    acc = StoreScaled4Direct(ref prefixRef, ref scaledRef, row, acc, MathBlockSimd.ScaleUp(vMasked));
                    StoreSegmentAndGap4(ref segmentRef, ref gapRef, row, number, flagWord, ref gap);
                    row += MathBlockSimd.BlockWidth;
                    continue;
                }

                if (Vector128.LessThan(vAbs, tinyVec) == Vector128<int>.AllBitsSet)
                {
                    var sv4 = MathBlockSimd.ScaleUp(vMasked);
                    var sc0 = acc + sv4.GetElement(0);
                    var sc1 = sc0 + sv4.GetElement(1);
                    var sc2 = sc1 + sv4.GetElement(2);
                    var sc3 = sc2 + sv4.GetElement(3);
                    var scVec = Vector128.Create(sc0, sc1, sc2, sc3);
                    if (Vector128.LessThan(Vector128.Abs(scVec), scaledLimitVec) == Vector128<float>.AllBitsSet)
                    {
                        scVec.StoreUnsafe(ref prefixRef, (nuint)(row + 1));
                        Unsafe.WriteUnaligned(ref Unsafe.Add(ref scaledRef, row + 1), 0x0101_0101u);
                        acc = sc3;
                        StoreSegmentAndGap4(ref segmentRef, ref gapRef, row, number, flagWord, ref gap);
                        row += MathBlockSimd.BlockWidth;
                        continue;
                    }
                }
            }

            StepMaskedValuesWithResets4(vMasked, resetMask, ref prefixRef, ref scaledRef, row, ref acc, ref scaledMode);
            StoreSegmentAndGapWithResets4(ref segmentRef, ref gapRef, row, zeroCounts, ref number, flagWord, ref gap);
            row += MathBlockSimd.BlockWidth;
        }
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void StoreNormalOrTinyPrefix4(
        Vector128<float> sVec,
        Vector128<int> tinyLanes,
        ref float prefixRef,
        ref byte scaledRef,
        int row,
        ref float acc,
        ref bool scaledMode)
    {
        if (tinyLanes == Vector128<int>.Zero)
        {
            sVec.StoreUnsafe(ref prefixRef, (nuint)(row + 1));
            Unsafe.WriteUnaligned(ref Unsafe.Add(ref scaledRef, row + 1), 0u);
            acc = sVec.GetElement(3);
            scaledMode = false;
            return;
        }

        var stored = Vector128.ConditionalSelect(tinyLanes.AsSingle(), (sVec.AsUInt32() + Vector128.Create(149u << 23)).AsSingle(), sVec);
        stored.StoreUnsafe(ref prefixRef, (nuint)(row + 1));
        Unsafe.WriteUnaligned(ref Unsafe.Add(ref scaledRef, row + 1), (tinyLanes.AsSingle().ExtractMostSignificantBits() * 0x0020_4081u) & 0x0101_0101u);
        acc = stored.GetElement(3);
        scaledMode = tinyLanes.GetElement(3) != 0;
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void StepMaskedValuesWithResets4(
        Vector128<float> vMasked,
        uint resetMask,
        ref float prefixRef,
        ref byte scaledRef,
        int row,
        ref float acc,
        ref bool scaledMode)
    {
        StepLaneWithOptionalReset(vMasked.GetElement(0), (resetMask & 1u) != 0u, ref prefixRef, ref scaledRef, row + 1, ref acc, ref scaledMode);
        StepLaneWithOptionalReset(vMasked.GetElement(1), (resetMask & 2u) != 0u, ref prefixRef, ref scaledRef, row + 2, ref acc, ref scaledMode);
        StepLaneWithOptionalReset(vMasked.GetElement(2), (resetMask & 4u) != 0u, ref prefixRef, ref scaledRef, row + 3, ref acc, ref scaledMode);
        StepLaneWithOptionalReset(vMasked.GetElement(3), (resetMask & 8u) != 0u, ref prefixRef, ref scaledRef, row + 4, ref acc, ref scaledMode);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void StepLaneWithOptionalReset(
        float val,
        bool reset,
        ref float prefixRef,
        ref byte scaledRef,
        int destIndex,
        ref float acc,
        ref bool scaledMode)
    {
        if (reset)
        {
            acc = 0f;
            scaledMode = false;
        }

        StepAvailableValueScalar(val, ref prefixRef, ref scaledRef, destIndex, ref acc, ref scaledMode);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static float StoreScaled4Direct(ref float prefixRef, ref byte scaledRef, int row, float acc, Vector128<float> sv4)
    {
        var sc0 = acc + sv4.GetElement(0);
        Unsafe.Add(ref prefixRef, row + 1) = sc0;
        var sc1 = sc0 + sv4.GetElement(1);
        Unsafe.Add(ref prefixRef, row + 2) = sc1;
        var sc2 = sc1 + sv4.GetElement(2);
        Unsafe.Add(ref prefixRef, row + 3) = sc2;
        var sc3 = sc2 + sv4.GetElement(3);
        Unsafe.Add(ref prefixRef, row + 4) = sc3;
        Unsafe.WriteUnaligned(ref Unsafe.Add(ref scaledRef, row + 1), 0x0101_0101u);
        return sc3;
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static Vector128<float> MaskAvailableValues(Vector128<float> values, uint flagWord)
    {
        var flagInts = Vector128.WidenLower(Vector128.WidenLower(Vector128.CreateScalar(flagWord).AsByte())).AsInt32();
        return (values.AsInt32() & ~Vector128.Equals(flagInts, Vector128<int>.Zero)).AsSingle();
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static Vector128<float> ComputeUnscaledPrefix4(float acc, Vector128<float> vMasked, Vector128<float> keepPrev)
    {
        if (Sse.IsSupported)
        {
            var r0 = Sse.AddScalar(Sse.And(Vector128.CreateScalarUnsafe(acc), keepPrev), vMasked);
            var r1 = Sse.AddScalar(Sse.And(r0, Vector128.Shuffle(keepPrev, Vector128.Create(1, 1, 1, 1))), Vector128.Shuffle(vMasked, Vector128.Create(1, 1, 1, 1)));
            var r2 = Sse.AddScalar(Sse.And(r1, Vector128.Shuffle(keepPrev, Vector128.Create(2, 2, 2, 2))), Vector128.Shuffle(vMasked, Vector128.Create(2, 2, 2, 2)));
            var r3 = Sse.AddScalar(Sse.And(r2, Vector128.Shuffle(keepPrev, Vector128.Create(3, 3, 3, 3))), Vector128.Shuffle(vMasked, Vector128.Create(3, 3, 3, 3)));
            return Vector128.Create(r0.ToScalar(), r1.ToScalar(), r2.ToScalar(), r3.ToScalar());
        }

        var k = keepPrev.AsInt32();
        var s0 = BitConverter.Int32BitsToSingle(BitConverter.SingleToInt32Bits(acc) & k.GetElement(0)) + vMasked.GetElement(0);
        var s1 = BitConverter.Int32BitsToSingle(BitConverter.SingleToInt32Bits(s0) & k.GetElement(1)) + vMasked.GetElement(1);
        var s2 = BitConverter.Int32BitsToSingle(BitConverter.SingleToInt32Bits(s1) & k.GetElement(2)) + vMasked.GetElement(2);
        var s3 = BitConverter.Int32BitsToSingle(BitConverter.SingleToInt32Bits(s2) & k.GetElement(3)) + vMasked.GetElement(3);
        return Vector128.Create(s0, s1, s2, s3);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void StoreSegmentAndGapWithResets4(
        ref int segmentRef,
        ref int gapRef,
        int row,
        Vector128<int> zeroCounts,
        ref int number,
        uint flagWord,
        ref int gap)
    {
        var segStep = -zeroCounts;
        segStep += Vector128.Shuffle(segStep, Vector128.Create(0, 0, 1, 2)) & Vector128.Create(0, -1, -1, -1);
        segStep += Vector128.Shuffle(segStep, Vector128.Create(0, 0, 0, 1)) & Vector128.Create(0, 0, -1, -1);
        var segVec = Vector128.Create(number) + segStep;
        segVec.StoreUnsafe(ref segmentRef, (nuint)(row + 1));
        number = segVec.GetElement(3);
        StoreGap4Branchless(ref gapRef, row, flagWord, ref gap);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void StoreSegmentAndGap4(ref int segmentRef, ref int gapRef, int row, int number, uint flagWord, ref int gap)
    {
        Vector128.Create(number).StoreUnsafe(ref segmentRef, (nuint)(row + 1));
        StoreGap4Branchless(ref gapRef, row, flagWord, ref gap);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void StoreGap4Branchless(ref int gapRef, int row, uint flagWord, ref int gap)
    {
        var none = Vector128.Create(int.MinValue);
        var flagInts = Vector128.WidenLower(Vector128.WidenLower(Vector128.CreateScalar(flagWord).AsByte())).AsInt32();
        var tag = Vector128.ConditionalSelect(Vector128.Equals(flagInts, Vector128<int>.Zero), Vector128.Create(row) + Vector128.Create(0, 1, 2, 3), none);
        tag = Vector128.ConditionalSelect(Vector128.Equals(tag, none), Vector128.Shuffle(tag, Vector128.Create(0, 0, 1, 2)), tag);
        tag = Vector128.ConditionalSelect(Vector128.Equals(tag, none), Vector128.Shuffle(tag, Vector128.Create(0, 0, 0, 1)), tag);
        tag = Vector128.ConditionalSelect(Vector128.Equals(tag, none), Vector128.Create(gap), tag);
        tag.StoreUnsafe(ref gapRef, (nuint)row);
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
        int row,
        ref float acc,
        ref bool scaledMode,
        ref int number,
        ref int gap)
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
            Unsafe.Add(ref prefixRef, row + 1) = acc;
            Unsafe.Add(ref scaledRef, row + 1) = scaledMode ? (byte)1 : (byte)0;
        }
        else
        {
            StepAvailableValueScalar(Unsafe.Add(ref inputValues, row), ref prefixRef, ref scaledRef, row + 1, ref acc, ref scaledMode);
        }

        Unsafe.Add(ref segmentRef, row + 1) = number;
        Unsafe.Add(ref gapRef, row) = gap;
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void StepAvailableValueScalar(
        float val,
        ref float prefixRef,
        ref byte scaledRef,
        int destIndex,
        ref float acc,
        ref bool scaledMode)
    {
        // UGG override: UGG7001
        // Why: IEEE single bit patterns of the sign, the magnitude and the exponent step.
        const uint
            SignMask = 0x8000_0000u,
            TinyBits = (127u - 100u) << 23,
            ExpOneBits = 1u << 23;
        // UGG override: UGG7001
        // Why: 2^23, from which every IEEE single is an integer.
        const float TwoToThe23 = 8388608f;
        var valAbs = BitConverter.SingleToUInt32Bits(val) & ~SignMask;
        if (valAbs != 0u)
        {
            if (!scaledMode)
            {
                if (valAbs >= TinyBits)
                {
                    var next = acc + val;
                    var nextAbs = BitConverter.SingleToUInt32Bits(next) & ~SignMask;
                    if (nextAbs != 0u && nextAbs < TinyBits)
                    {
                        acc = MathBlockSimd.ScaleUp(next);
                        scaledMode = true;
                    }
                    else
                    {
                        acc = next;
                    }
                }
                else if (acc == 0f)
                {
                    acc = MathBlockSimd.ScaleUp(val);
                    scaledMode = true;
                }
                else if (valAbs >= ExpOneBits)
                {
                    var next = acc + val;
                    var nextAbs = BitConverter.SingleToUInt32Bits(next) & ~SignMask;
                    if (nextAbs != 0u && nextAbs < TinyBits)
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
            else if (valAbs < TinyBits)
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
            else if (Math.Abs(acc) < TwoToThe23)
            {
                acc = val;
                scaledMode = false;
            }
            else
            {
                var next = MathBlockSimd.AddTinySafe(MathBlockSimd.ScaleDown(acc), val);
                var nextAbs = BitConverter.SingleToUInt32Bits(next) & ~SignMask;
                if (nextAbs != 0u && nextAbs < TinyBits)
                {
                    acc = MathBlockSimd.ScaleUp(next);
                    scaledMode = true;
                }
                else
                {
                    acc = next;
                    scaledMode = false;
                }
            }
        }

        Unsafe.Add(ref prefixRef, destIndex) = acc;
        Unsafe.Add(ref scaledRef, destIndex) = scaledMode ? (byte)1 : (byte)0;
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static void PrefixRowsTile(
        float[] prefix,
        byte[] prefixScaled,
        int[] segment,
        int[] lastGap,
        Span<float> outValues,
        Span<bool> outValid,
        int tileFirst,
        int tileLast,
        int start,
        int end,
        int lowReach,
        int highReach,
        float fill)
    {
        var row = tileFirst;
        if (MathBlockSimd.UseBlocks && tileLast - tileFirst + 1 >= MathBlockSimd.BlockWidth)
        {
            if (outValid.IsEmpty)
                row = PrefixRowsBlocksValuesOnly(prefix, prefixScaled, segment, lastGap, outValues, row, tileLast - MathBlockSimd.BlockWidth + 1, start, end, lowReach, highReach, fill);
            else if (outValues.IsEmpty)
                row = PrefixRowsBlocksValidOnly(prefix, prefixScaled, segment, lastGap, outValid, row, tileLast - MathBlockSimd.BlockWidth + 1, start, end, lowReach, highReach);
            else
                row = PrefixRowsBlocksBoth(prefix, prefixScaled, segment, lastGap, outValues, outValid, row, tileLast - MathBlockSimd.BlockWidth + 1, start, end, lowReach, highReach, fill);
        }

        if (row <= tileLast)
            PrefixRowsPassScalar(prefix, prefixScaled, segment, lastGap, outValues, outValid, row, tileLast, start, end, lowReach, highReach, fill);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static Vector128<float> ComputePrefixDiff4(
        Vector128<float> afterRaw,
        Vector128<float> beforeRaw,
        Vector128<int> continues,
        uint afterScWord,
        uint beforeScWord)
    {
        const uint ScaleExp = 149u << 23;
        // UGG override: UGG7001
        // Why: 2^23, from which every IEEE single is an integer.
        const float TwoToThe23 = 8388608f;
        var beforeMasked = (beforeRaw.AsInt32() & continues).AsSingle();
        if ((afterScWord | beforeScWord) == 0u)
            return afterRaw - beforeMasked;
        if (afterScWord == AllFourScaled && beforeScWord == AllFourScaled)
            return MathBlockSimd.ScaleDown(afterRaw - beforeMasked);

        var aFlags = Vector128.WidenLower(Vector128.WidenLower(Vector128.CreateScalar(afterScWord).AsByte())).AsInt32();
        var bFlags = Vector128.WidenLower(Vector128.WidenLower(Vector128.CreateScalar(beforeScWord).AsByte())).AsInt32();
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
        var unscDiff = aUnsc - bUnsc;
        if (bothTiny == Vector128<float>.Zero)
            return unscDiff;
        return Vector128.ConditionalSelect(bothTiny, MathBlockSimd.ScaleDown(afterRaw - beforeMasked), unscDiff);
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static int PrefixRowsBlocksValuesOnly(
        float[] prefix,
        byte[] prefixScaled,
        int[] segment,
        int[] lastGap,
        Span<float> result,
        int row,
        int lastBlock,
        int start,
        int end,
        int lowReach,
        int highReach,
        float fill)
    {
        ref var prefixRef = ref MemoryMarshal.GetArrayDataReference(prefix);
        ref var scaledRef = ref MemoryMarshal.GetArrayDataReference(prefixScaled);
        ref var segmentRef = ref MemoryMarshal.GetArrayDataReference(segment);
        ref var gapRef = ref MemoryMarshal.GetArrayDataReference(lastGap);
        ref var resultRef = ref MemoryMarshal.GetReference(result);
        var fillBlock = Vector128.Create(fill);
        var exponent = Vector128.Create(0x7f80_0000u);
        var lanes = Vector128.Create(0, 1, 2, 3);
        for (; row <= lastBlock; row += MathBlockSimd.BlockWidth)
        {
            var low = row + start;
            var high1 = row + end + 1;
            var after = Vector128.LoadUnsafe(ref prefixRef, (nuint)high1);
            var beforeRaw = Vector128.LoadUnsafe(ref prefixRef, (nuint)low);
            var continues = Vector128.Equals(Vector128.LoadUnsafe(ref segmentRef, (nuint)low), Vector128.LoadUnsafe(ref segmentRef, (nuint)(low + 1)));
            var inRange = Vector128.Equals(Vector128.LoadUnsafe(ref segmentRef, (nuint)(row + lowReach + 1)), Vector128.LoadUnsafe(ref segmentRef, (nuint)(row + highReach + 1)))
                & Vector128.LessThan(Vector128.LoadUnsafe(ref gapRef, (nuint)(row + end)), Vector128.Create(low) + lanes);
            var afterSc = MathBlockFlagBytes.Read<uint>(ref Unsafe.Add(ref scaledRef, high1));
            var beforeSc = MathBlockFlagBytes.Read<uint>(ref Unsafe.Add(ref scaledRef, low));
            var difference = ComputePrefixDiff4(after, beforeRaw, continues, afterSc, beforeSc);
            var finite = ~Vector128.Equals(difference.AsUInt32() & exponent, exponent);
            var ok = (inRange.AsUInt32() & finite).AsSingle();
            Vector128.ConditionalSelect(ok, difference, fillBlock).StoreUnsafe(ref resultRef, (nuint)row);
        }

        return row;
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static int PrefixRowsBlocksValidOnly(
        float[] prefix,
        byte[] prefixScaled,
        int[] segment,
        int[] lastGap,
        Span<bool> valid,
        int row,
        int lastBlock,
        int start,
        int end,
        int lowReach,
        int highReach)
    {
        ref var prefixRef = ref MemoryMarshal.GetArrayDataReference(prefix);
        ref var scaledRef = ref MemoryMarshal.GetArrayDataReference(prefixScaled);
        ref var segmentRef = ref MemoryMarshal.GetArrayDataReference(segment);
        ref var gapRef = ref MemoryMarshal.GetArrayDataReference(lastGap);
        ref var validRef = ref MathBlockFlagBytes.Of(ref MemoryMarshal.GetReference(valid));
        ref var patterns = ref MemoryMarshal.GetArrayDataReference(PrefixValidityPatterns);
        var exponent = Vector128.Create(0x7f80_0000u);
        var lanes = Vector128.Create(0, 1, 2, 3);
        for (; row <= lastBlock; row += MathBlockSimd.BlockWidth)
        {
            var low = row + start;
            var high1 = row + end + 1;
            var after = Vector128.LoadUnsafe(ref prefixRef, (nuint)high1);
            var beforeRaw = Vector128.LoadUnsafe(ref prefixRef, (nuint)low);
            var continues = Vector128.Equals(Vector128.LoadUnsafe(ref segmentRef, (nuint)low), Vector128.LoadUnsafe(ref segmentRef, (nuint)(low + 1)));
            var inRange = Vector128.Equals(Vector128.LoadUnsafe(ref segmentRef, (nuint)(row + lowReach + 1)), Vector128.LoadUnsafe(ref segmentRef, (nuint)(row + highReach + 1)))
                & Vector128.LessThan(Vector128.LoadUnsafe(ref gapRef, (nuint)(row + end)), Vector128.Create(low) + lanes);
            var afterSc = MathBlockFlagBytes.Read<uint>(ref Unsafe.Add(ref scaledRef, high1));
            var beforeSc = MathBlockFlagBytes.Read<uint>(ref Unsafe.Add(ref scaledRef, low));
            var difference = ComputePrefixDiff4(after, beforeRaw, continues, afterSc, beforeSc);
            var finite = ~Vector128.Equals(difference.AsUInt32() & exponent, exponent);
            var ok = (inRange.AsUInt32() & finite).AsSingle();
            Unsafe.WriteUnaligned(ref Unsafe.Add(ref validRef, row), Unsafe.Add(ref patterns, (int)ok.ExtractMostSignificantBits()));
        }

        return row;
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static int PrefixRowsBlocksBoth(
        float[] prefix,
        byte[] prefixScaled,
        int[] segment,
        int[] lastGap,
        Span<float> result,
        Span<bool> valid,
        int row,
        int lastBlock,
        int start,
        int end,
        int lowReach,
        int highReach,
        float fill)
    {
        ref var prefixRef = ref MemoryMarshal.GetArrayDataReference(prefix);
        ref var scaledRef = ref MemoryMarshal.GetArrayDataReference(prefixScaled);
        ref var segmentRef = ref MemoryMarshal.GetArrayDataReference(segment);
        ref var gapRef = ref MemoryMarshal.GetArrayDataReference(lastGap);
        ref var resultRef = ref MemoryMarshal.GetReference(result);
        ref var validRef = ref MathBlockFlagBytes.Of(ref MemoryMarshal.GetReference(valid));
        ref var patterns = ref MemoryMarshal.GetArrayDataReference(PrefixValidityPatterns);
        var fillBlock = Vector128.Create(fill);
        var exponent = Vector128.Create(0x7f80_0000u);
        var lanes = Vector128.Create(0, 1, 2, 3);
        for (; row <= lastBlock; row += MathBlockSimd.BlockWidth)
        {
            var low = row + start;
            var high1 = row + end + 1;
            var after = Vector128.LoadUnsafe(ref prefixRef, (nuint)high1);
            var beforeRaw = Vector128.LoadUnsafe(ref prefixRef, (nuint)low);
            var continues = Vector128.Equals(Vector128.LoadUnsafe(ref segmentRef, (nuint)low), Vector128.LoadUnsafe(ref segmentRef, (nuint)(low + 1)));
            var inRange = Vector128.Equals(Vector128.LoadUnsafe(ref segmentRef, (nuint)(row + lowReach + 1)), Vector128.LoadUnsafe(ref segmentRef, (nuint)(row + highReach + 1)))
                & Vector128.LessThan(Vector128.LoadUnsafe(ref gapRef, (nuint)(row + end)), Vector128.Create(low) + lanes);
            var afterSc = MathBlockFlagBytes.Read<uint>(ref Unsafe.Add(ref scaledRef, high1));
            var beforeSc = MathBlockFlagBytes.Read<uint>(ref Unsafe.Add(ref scaledRef, low));
            var difference = ComputePrefixDiff4(after, beforeRaw, continues, afterSc, beforeSc);
            var finite = ~Vector128.Equals(difference.AsUInt32() & exponent, exponent);
            var ok = (inRange.AsUInt32() & finite).AsSingle();
            Vector128.ConditionalSelect(ok, difference, fillBlock).StoreUnsafe(ref resultRef, (nuint)row);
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
            var low = row + start;
            var high = row + end;
            var inRange = segment[row + lowReach + 1] == segment[row + highReach + 1] && lastGap[high] < low;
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
