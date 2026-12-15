using System.Runtime.CompilerServices;
using System.Runtime.InteropServices;
using System.Runtime.Intrinsics;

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

    private const int PrefixTileRows = 1024;
    private const float ScaledTinyLimit = 562949953421312f;
    private const float HalfScaledTinyLimit = 281474976710656f;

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
        var patterns = new uint[16];
        for (var mask = 0; mask < patterns.Length; mask++)
        {
            for (var lane = 0; lane < 4; lane++)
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

        for (var tileFirst = first; tileFirst <= last; tileFirst += PrefixTileRows)
        {
            var tileLast = Math.Min(last, tileFirst + PrefixTileRows - 1);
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
        ref var flags = ref Unsafe.As<bool, byte>(ref MemoryMarshal.GetReference(available));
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
        const uint ExpOneBits = 1u << 23;
        const uint EighthTinyBits = (124u - 100u) << 23;
        const uint TinyBits = (127u - 100u) << 23;
        var signMask = Vector128.Create(0x7fff_ffff);
        var maxInt = Vector128.Create(int.MaxValue);
        var shiftedExpOne = Vector128.Create(int.MinValue + (int)ExpOneBits - 1);
        var shiftedTiny = Vector128.Create(int.MinValue + (int)TinyBits - 1);
        var eighthTinyVec = Vector128.Create((int)EighthTinyBits);
        var tinyVec = Vector128.Create((int)TinyBits);
        var scaledLimitVec = Vector128.Create(ScaledTinyLimit);
        while (row <= toRow - MathBlockSimd.BlockWidth)
        {
            if (!Vector128.EqualsAny(Vector128.LoadUnsafe(ref rowCounts, (nuint)row), Vector128<float>.Zero))
            {
                var flagWord = Unsafe.ReadUnaligned<uint>(ref Unsafe.Add(ref flags, row));
                var v4 = Vector128.LoadUnsafe(ref inputValues, (nuint)row);
                var vMasked = flagWord == 0x0101_0101u ? v4 : MaskAvailableValues(v4, flagWord);
                var vAbs = vMasked.AsInt32() & signMask;
                if (!scaledMode)
                {
                    var vShifted = vAbs + maxInt;
                    if (Vector128.LessThan(vShifted, shiftedTiny) == Vector128<int>.Zero
                        || (acc != 0f && Vector128.LessThan(vShifted, shiftedExpOne) == Vector128<int>.Zero))
                    {
                        var s0 = acc + vMasked.GetElement(0);
                        var s1 = s0 + vMasked.GetElement(1);
                        var s2 = s1 + vMasked.GetElement(2);
                        var s3 = s2 + vMasked.GetElement(3);
                        var sVec = Vector128.Create(s0, s1, s2, s3);
                        if (Vector128.LessThan((sVec.AsInt32() & signMask) + maxInt, shiftedTiny) == Vector128<int>.Zero)
                        {
                            sVec.StoreUnsafe(ref prefixRef, (nuint)(row + 1));
                            Unsafe.WriteUnaligned(ref Unsafe.Add(ref scaledRef, row + 1), 0u);
                            acc = s3;
                            StoreSegmentAndGap4(ref segmentRef, ref gapRef, row, number, flagWord, ref gap);
                            row += MathBlockSimd.BlockWidth;
                            continue;
                        }
                    }
                }
                else if (Vector128.Abs(Vector128.CreateScalarUnsafe(acc)).ToScalar() < HalfScaledTinyLimit
                    && Vector128.LessThan(vAbs, eighthTinyVec) == Vector128<int>.AllBitsSet)
                {
                    acc = StoreScaled4Direct(ref prefixRef, ref scaledRef, row, acc, MathBlockSimd.ScaleUp(vMasked));
                    StoreSegmentAndGap4(ref segmentRef, ref gapRef, row, number, flagWord, ref gap);
                    row += MathBlockSimd.BlockWidth;
                    continue;
                }
                else if (Vector128.LessThan(vAbs, tinyVec) == Vector128<int>.AllBitsSet)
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

                StepMaskedValues4(vMasked, ref prefixRef, ref scaledRef, row, ref acc, ref scaledMode);
                StoreSegmentAndGap4(ref segmentRef, ref gapRef, row, number, flagWord, ref gap);
                row += MathBlockSimd.BlockWidth;
                continue;
            }

            for (var sub = 0; sub < MathBlockSimd.BlockWidth; sub++)
            {
                StepPrefixRowScalar(
                    ref inputValues, ref flags, ref rowCounts, ref prefixRef, ref scaledRef, ref segmentRef, ref gapRef,
                    row + sub, ref acc, ref scaledMode, ref number, ref gap);
            }

            row += MathBlockSimd.BlockWidth;
        }
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void StepMaskedValues4(
        Vector128<float> vMasked,
        ref float prefixRef,
        ref byte scaledRef,
        int row,
        ref float acc,
        ref bool scaledMode)
    {
        StepAvailableValueScalar(vMasked.GetElement(0), ref prefixRef, ref scaledRef, row + 1, ref acc, ref scaledMode);
        StepAvailableValueScalar(vMasked.GetElement(1), ref prefixRef, ref scaledRef, row + 2, ref acc, ref scaledMode);
        StepAvailableValueScalar(vMasked.GetElement(2), ref prefixRef, ref scaledRef, row + 3, ref acc, ref scaledMode);
        StepAvailableValueScalar(vMasked.GetElement(3), ref prefixRef, ref scaledRef, row + 4, ref acc, ref scaledMode);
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
    private static void StoreSegmentAndGap4(ref int segmentRef, ref int gapRef, int row, int number, uint flagWord, ref int gap)
    {
        Vector128.Create(number).StoreUnsafe(ref segmentRef, (nuint)(row + 1));
        if (flagWord == 0x0101_0101u)
        {
            Vector128.Create(gap).StoreUnsafe(ref gapRef, (nuint)row);
            return;
        }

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
        const uint SignMask = 0x8000_0000u;
        const uint TinyBits = (127u - 100u) << 23;
        const uint ExpOneBits = 1u << 23;
        var valAbs = BitConverter.SingleToUInt32Bits(val) & ~SignMask;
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
            else if (valAbs != 0u)
            {
                if (acc == 0f)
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
        const float TwoToThe23 = 8388608f;
        var beforeMasked = (beforeRaw.AsInt32() & continues).AsSingle();
        if ((afterScWord | beforeScWord) == 0u)
            return afterRaw - beforeMasked;
        if (afterScWord == 0x0101_0101u && beforeScWord == 0x0101_0101u)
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
            var afterSc = Unsafe.ReadUnaligned<uint>(ref Unsafe.Add(ref scaledRef, high1));
            var beforeSc = Unsafe.ReadUnaligned<uint>(ref Unsafe.Add(ref scaledRef, low));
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
        ref var validRef = ref Unsafe.As<bool, byte>(ref MemoryMarshal.GetReference(valid));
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
            var afterSc = Unsafe.ReadUnaligned<uint>(ref Unsafe.Add(ref scaledRef, high1));
            var beforeSc = Unsafe.ReadUnaligned<uint>(ref Unsafe.Add(ref scaledRef, low));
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
        ref var validRef = ref Unsafe.As<bool, byte>(ref MemoryMarshal.GetReference(valid));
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
            var afterSc = Unsafe.ReadUnaligned<uint>(ref Unsafe.Add(ref scaledRef, high1));
            var beforeSc = Unsafe.ReadUnaligned<uint>(ref Unsafe.Add(ref scaledRef, low));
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
