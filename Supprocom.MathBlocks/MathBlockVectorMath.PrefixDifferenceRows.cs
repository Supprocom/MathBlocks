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
internal static partial class MathBlockVectorMath
{
    private static readonly uint[] PrefixValidityPatterns = BuildPrefixValidityPatterns();

    private const uint AllFourScaled = 0x0101_0101u;
    private const ulong AllEightScaled = 0x0101_0101_0101_0101ul;
    // Tile width of 1024 rows (32 * 32 = 4 KB per 4-byte scratch array) so tiles stay L1-resident; speed only.
    private static readonly int PrefixTileRows = Vector256<byte>.Count * Vector256<byte>.Count;
    private static readonly float
        ScaledTinyLimit = MathBlockSimd.ScaleUp(MathBlockSimd.TinyLimit),
        HalfScaledTinyLimit = ScaledTinyLimit / MathBlockSampleSizes.Pair,
        TwoToThe23 = MathBlockBounds.UnitMaximum / (float.BitIncrement(MathBlockBounds.UnitMaximum) - MathBlockBounds.UnitMaximum);
    private static readonly uint
        SignMaskBits = BitConverter.SingleToUInt32Bits(-MathBlockBounds.UnitMaximum) ^ BitConverter.SingleToUInt32Bits(MathBlockBounds.UnitMaximum),
        TinyLimitBits = BitConverter.SingleToUInt32Bits(MathBlockSimd.TinyLimit),
        ExponentOneBits = BitConverter.SingleToUInt32Bits(MathBlockBounds.UnitMaximum) - BitConverter.SingleToUInt32Bits(MathBlockBounds.UnitMaximum / MathBlockSampleSizes.Pair);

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

    // Evaluates values and/or validity, validating counts inline; returns a whole-call invalid Reason when any count is not a non-negative integer.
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
        var ok = PrefixDifferenceRowsCore(
            values,
            available,
            counts,
            start,
            end,
            fill,
            wantValues ? result.AsSpan(0, count) : Span<float>.Empty,
            wantValid ? valid.AsSpan(0, count) : Span<bool>.Empty,
            validateCounts: true);
        return ok
            ? new PrefixDifferenceRows(result, valid, null)
            : PrefixDifferenceWhole("Every count must be a non-negative integer.");
    }

    // Writes the values and/or validity flags of sequence.prefix-difference-over-offsets@1 directly into caller spans without allocating,
    // advancing the prefix scan in L1-resident sliding tiles so prefix, segment and lastGap stay hot in L1 cache.
    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    internal static void PrefixDifferenceRowsInto(
        ReadOnlySpan<float> values,
        ReadOnlySpan<bool> available,
        ReadOnlySpan<float> counts,
        float start,
        float end,
        float fill,
        Span<float> result,
        Span<bool> valid) =>
        _ = PrefixDifferenceRowsCore(values, available, counts, start, end, fill, result, valid, validateCounts: false);

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static bool PrefixDifferenceRowsCore(
        ReadOnlySpan<float> values,
        ReadOnlySpan<bool> available,
        ReadOnlySpan<float> counts,
        float start,
        float end,
        float fill,
        Span<float> result,
        Span<bool> valid,
        bool validateCounts)
    {
        var count = values.Length;
        if (available.Length != count || counts.Length != count)
            throw new ArgumentException("The three series must have equal length.", nameof(counts));
        if (count == 0)
            return true;

        var outValues = result.IsEmpty ? Span<float>.Empty : result[..count];
        var outValid = valid.IsEmpty ? Span<bool>.Empty : valid[..count];
        if (start < -(float)count || end >= count)
        {
            if (validateCounts && !CountsAreValid(counts))
                return false;
            if (!outValues.IsEmpty)
                outValues.Fill(fill);
            if (!outValid.IsEmpty)
                outValid.Clear();
            MathBlockTrace.RecordSkip(16);
            return true;
        }

        var startInt = (int)start;
        var endInt = (int)end;
        var first = Math.Max(0, -startInt);
        var last = Math.Min(count - 1, count - 1 - endInt);
        if (first > last)
        {
            if (validateCounts && !CountsAreValid(counts))
                return false;
            if (!outValues.IsEmpty)
                outValues.Fill(fill);
            if (!outValid.IsEmpty)
                outValid.Clear();
            return true;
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
        var windowSpan = highReach - lowReach;
        var useSliding = windowSpan <= 2 * PrefixTileRows;
        var scratchRows = useSliding ? Math.Min(count, PrefixTileRows + windowSpan) : count;
        var prefix = GrowFloatScratch(ref prefixDiffScratch, scratchRows + 1);
        var isScaled = GrowByteScratch(ref prefixScaledScratch, scratchRows + 1);
        var segment = GrowIntScratch(ref prefixSegmentScratch, scratchRows + 1);
        var lastGap = GrowIntScratch(ref prefixLastGapScratch, scratchRows);
        return RunPrefixDifferenceTiled(
            values, available, counts, prefix, isScaled, segment, lastGap, outValues, outValid,
            first, last, startInt, endInt, lowReach, highReach, useSliding, validateCounts, fill);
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
    private static bool RunPrefixDifferenceTiled(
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
        bool useSliding,
        bool validateCounts,
        float fill)
    {
        prefix[0] = 0f;
        prefixScaled[0] = 0;
        segment[0] = -1;
        var acc = 0f;
        var scaledMode = false;
        var number = 0;
        var gap = -1;
        var computed = 0;
        var bufOrigin = 0;

        // A 64-bit counter: the step past the last row can exceed int.MaxValue.
        for (long nextTile = first; nextTile <= last; nextTile += PrefixTileRows)
        {
            var tileFirst = (int)nextTile;
            var tileLast = (int)Math.Min(last, nextTile + PrefixTileRows - 1);
            if (useSliding)
            {
                var keepFrom = tileFirst + lowReach;
                if (bufOrigin < keepFrom)
                {
                    var overlap = computed - keepFrom;
                    var shift = keepFrom - bufOrigin;
                    prefix.AsSpan(shift, overlap + 1).CopyTo(prefix);
                    prefixScaled.AsSpan(shift, overlap + 1).CopyTo(prefixScaled);
                    segment.AsSpan(shift, overlap + 1).CopyTo(segment);
                    lastGap.AsSpan(shift, overlap).CopyTo(lastGap);
                    bufOrigin = keepFrom;
                }
            }

            var needed = tileLast + highReach + 1;
            if (computed < needed)
            {
                if (!AdvancePrefixPass(
                    values, available, counts, prefix, prefixScaled, segment, lastGap,
                    computed, needed, bufOrigin, validateCounts, ref acc, ref scaledMode, ref number, ref gap))
                {
                    return false;
                }

                computed = needed;
            }

            PrefixRowsTile(
                prefix, prefixScaled, segment, lastGap, outValues, outValid,
                tileFirst, tileLast, start, end, lowReach, highReach, bufOrigin, fill);
        }

        return !validateCounts || computed >= values.Length || CountsAreValid(counts[computed..]);
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static bool AdvancePrefixPass(
        ReadOnlySpan<float> values,
        ReadOnlySpan<bool> available,
        ReadOnlySpan<float> counts,
        float[] prefix,
        byte[] prefixScaled,
        int[] segment,
        int[] lastGap,
        int fromRow,
        int toRow,
        int bufOrigin,
        bool validateCounts,
        ref float acc,
        ref bool scaledMode,
        ref int number,
        ref int gap)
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
            if (!AdvancePrefixPassSimd(
                ref inputValues, ref flags, ref rowCounts, ref prefixRef, ref scaledRef, ref segmentRef, ref gapRef,
                ref row, toRow, bufOrigin, validateCounts, ref acc, ref scaledMode, ref number, ref gap))
            {
                return false;
            }
        }

        for (; row < toRow; row++)
        {
            if (validateCounts)
            {
                var c = Unsafe.Add(ref rowCounts, row);
                if (c < 0f || c != Math.Truncate(c))
                    return false;
            }

            StepPrefixRowScalar(
                ref inputValues, ref flags, ref rowCounts, ref prefixRef, ref scaledRef, ref segmentRef, ref gapRef,
                row, row - bufOrigin, ref acc, ref scaledMode, ref number, ref gap);
        }

        return true;
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static bool AdvancePrefixPassSimd(
        ref float inputValues,
        ref byte flags,
        ref float rowCounts,
        ref float prefixRef,
        ref byte scaledRef,
        ref int segmentRef,
        ref int gapRef,
        ref int row,
        int toRow,
        int bufOrigin,
        bool validateCounts,
        ref float acc,
        ref bool scaledMode,
        ref int number,
        ref int gap)
    {
        const uint
            ExpOneBits = 1u << 23,
            EighthTinyBits = (124u - 100u) << 23,
            TinyBits = (127u - 100u) << 23;
        var signMask = Vector128.Create(0x7fff_ffff);
        var maxInt = Vector128.Create(int.MaxValue);
        var shiftedExpOne = Vector128.Create(int.MinValue + (int)ExpOneBits - 1);
        var shiftedTiny = Vector128.Create(int.MinValue + (int)TinyBits - 1);
        var eighthTinyVec = Vector128.Create((int)EighthTinyBits);
        var tinyVec = Vector128.Create((int)TinyBits);
        var scaledLimitVec = Vector128.Create(ScaledTinyLimit);
        var lanes = Vector128.Create(0, 1, 2, 3);
        var brokenCounts = Vector128<float>.Zero;
        while (row <= toRow - MathBlockSimd.BlockWidth)
        {
            var bufRow = row - bufOrigin;
            var c4 = Vector128.LoadUnsafe(ref rowCounts, (nuint)row);
            if (validateCounts)
                brokenCounts |= Vector128.LessThan(c4, Vector128<float>.Zero) | ~Vector128.Equals(c4, Vector128.Truncate(c4));
            var zeroCounts = Vector128.Equals(c4, Vector128<float>.Zero).AsInt32();
            var flagWord = MathBlockFlagBytes.Read<uint>(ref Unsafe.Add(ref flags, row));
            var flagInts = Vector128.WidenLower(Vector128.WidenLower(Vector128.CreateScalar(flagWord).AsByte())).AsInt32();
            var unavailable = Vector128.Equals(flagInts, Vector128<int>.Zero);
            var v4 = Vector128.LoadUnsafe(ref inputValues, (nuint)row);
            var vMasked = (v4.AsInt32() & ~unavailable).AsSingle();
            var vAbs = vMasked.AsInt32() & signMask;
            var subnormalMask = Vector128.LessThan(vAbs + maxInt, shiftedExpOne);

            if (subnormalMask == Vector128<int>.Zero)
            {
                if (!scaledMode || Math.Abs(acc) >= TwoToThe23)
                {
                    var noReset = zeroCounts == Vector128<int>.Zero;
                    if (TryStepNormalNoSubnormal4(
                        vMasked, zeroCounts, noReset, signMask, maxInt, shiftedTiny, shiftedExpOne,
                        ref prefixRef, ref scaledRef, bufRow, ref acc, ref scaledMode))
                    {
                        StoreSegmentAndGapFast4(ref segmentRef, ref gapRef, row, bufRow, noReset, zeroCounts, ref number, unavailable, lanes, ref gap);
                        row += MathBlockSimd.BlockWidth;
                        continue;
                    }
                }
            }
            else if (!scaledMode
                && zeroCounts == Vector128<int>.Zero
                && (BitConverter.SingleToUInt32Bits(acc) & 0x7fff_ffffu) >= TinyBits
                && TryStepSubnormalUnderNormal4(vMasked, subnormalMask, signMask, tinyVec, ref prefixRef, ref scaledRef, bufRow, ref acc))
            {
                StoreSegmentAndGap4(ref segmentRef, ref gapRef, row, bufRow, number, unavailable, lanes, ref gap);
                row += MathBlockSimd.BlockWidth;
                continue;
            }

            var resetMask = zeroCounts.AsSingle().ExtractMostSignificantBits();
            if (scaledMode && resetMask == 0u
                && TryStepScaledNoReset4(vMasked, vAbs, eighthTinyVec, tinyVec, scaledLimitVec, ref prefixRef, ref scaledRef, bufRow, ref acc))
            {
                StoreSegmentAndGap4(ref segmentRef, ref gapRef, row, bufRow, number, unavailable, lanes, ref gap);
                row += MathBlockSimd.BlockWidth;
                continue;
            }

            StepMaskedValuesWithResets4(vMasked, resetMask, ref prefixRef, ref scaledRef, bufRow, ref acc, ref scaledMode);
            StoreSegmentAndGapWithResets4(ref segmentRef, ref gapRef, row, bufRow, zeroCounts, ref number, unavailable, lanes, ref gap);
            row += MathBlockSimd.BlockWidth;
        }

        return !validateCounts || brokenCounts.ExtractMostSignificantBits() == 0u;
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static bool TryStepNormalNoSubnormal4(
        Vector128<float> vMasked,
        Vector128<int> zeroCounts,
        bool noReset,
        Vector128<int> signMask,
        Vector128<int> maxInt,
        Vector128<int> shiftedTiny,
        Vector128<int> shiftedExpOne,
        ref float prefixRef,
        ref byte scaledRef,
        int bufRow,
        ref float acc,
        ref bool scaledMode)
    {
        const uint ScaleExp = 149u << 23;
        var unscaledAcc = scaledMode ? BitConverter.UInt32BitsToSingle(BitConverter.SingleToUInt32Bits(acc) - ScaleExp) : acc;
        var (sVec, s3) = noReset
            ? ComputeUnscaledPrefix4NoReset(unscaledAcc, vMasked)
            : ComputeUnscaledPrefix4(unscaledAcc, vMasked, (~zeroCounts).AsSingle());
        var sShift = (sVec.AsInt32() & signMask) + maxInt;
        var tinyLanes = Vector128.LessThan(sShift, shiftedTiny);
        if (tinyLanes == Vector128<int>.Zero)
        {
            sVec.StoreUnsafe(ref prefixRef, (nuint)(bufRow + 1));
            Unsafe.WriteUnaligned(ref Unsafe.Add(ref scaledRef, bufRow + 1), 0u);
            acc = s3;
            scaledMode = false;
            return true;
        }

        if (Vector128.LessThan(sShift, shiftedExpOne) == Vector128<int>.Zero)
        {
            StoreTinyPrefix4(sVec, tinyLanes, ref prefixRef, ref scaledRef, bufRow, ref acc, ref scaledMode);
            return true;
        }

        return false;
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static bool TryStepSubnormalUnderNormal4(
        Vector128<float> vMasked,
        Vector128<int> subnormalMask,
        Vector128<int> signMask,
        Vector128<int> tinyVec,
        ref float prefixRef,
        ref byte scaledRef,
        int bufRow,
        ref float acc)
    {
        var vClean = (vMasked.AsInt32() & ~subnormalMask).AsSingle();
        var (sVec, s3) = ComputeUnscaledPrefix4NoReset(acc, vClean);
        if (Vector128.GreaterThanOrEqual(sVec.AsInt32() & signMask, tinyVec) != Vector128<int>.AllBitsSet)
            return false;
        sVec.StoreUnsafe(ref prefixRef, (nuint)(bufRow + 1));
        Unsafe.WriteUnaligned(ref Unsafe.Add(ref scaledRef, bufRow + 1), 0u);
        acc = s3;
        return true;
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static bool TryStepScaledNoReset4(
        Vector128<float> vMasked,
        Vector128<int> vAbs,
        Vector128<int> eighthTinyVec,
        Vector128<int> tinyVec,
        Vector128<float> scaledLimitVec,
        ref float prefixRef,
        ref byte scaledRef,
        int bufRow,
        ref float acc)
    {
        if (Vector128.Abs(Vector128.CreateScalarUnsafe(acc)).ToScalar() < HalfScaledTinyLimit
            && Vector128.LessThan(vAbs, eighthTinyVec) == Vector128<int>.AllBitsSet)
        {
            acc = StoreScaled4Direct(ref prefixRef, ref scaledRef, bufRow, acc, MathBlockSimd.ScaleUp(vMasked));
            return true;
        }

        if (Vector128.LessThan(vAbs, tinyVec) == Vector128<int>.AllBitsSet)
        {
            var (scVec, sc3) = ComputeUnscaledPrefix4NoReset(acc, MathBlockSimd.ScaleUp(vMasked));
            if (Vector128.LessThan(Vector128.Abs(scVec), scaledLimitVec) == Vector128<float>.AllBitsSet)
            {
                scVec.StoreUnsafe(ref prefixRef, (nuint)(bufRow + 1));
                Unsafe.WriteUnaligned(ref Unsafe.Add(ref scaledRef, bufRow + 1), AllFourScaled);
                acc = sc3;
                return true;
            }
        }

        return false;
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void StoreTinyPrefix4(
        Vector128<float> sVec,
        Vector128<int> tinyLanes,
        ref float prefixRef,
        ref byte scaledRef,
        int bufRow,
        ref float acc,
        ref bool scaledMode)
    {
        var stored = Vector128.ConditionalSelect(tinyLanes.AsSingle(), (sVec.AsUInt32() + Vector128.Create(149u << 23)).AsSingle(), sVec);
        stored.StoreUnsafe(ref prefixRef, (nuint)(bufRow + 1));
        Unsafe.WriteUnaligned(ref Unsafe.Add(ref scaledRef, bufRow + 1), (tinyLanes.AsSingle().ExtractMostSignificantBits() * 0x0020_4081u) & AllFourScaled);
        acc = stored.GetElement(3);
        scaledMode = tinyLanes.GetElement(3) != 0;
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void StepMaskedValuesWithResets4(
        Vector128<float> vMasked,
        uint resetMask,
        ref float prefixRef,
        ref byte scaledRef,
        int bufRow,
        ref float acc,
        ref bool scaledMode)
    {
        StepLaneWithOptionalReset(vMasked.GetElement(0), (resetMask & 1u) != 0u, ref prefixRef, ref scaledRef, bufRow + 1, ref acc, ref scaledMode);
        StepLaneWithOptionalReset(vMasked.GetElement(1), (resetMask & 2u) != 0u, ref prefixRef, ref scaledRef, bufRow + 2, ref acc, ref scaledMode);
        StepLaneWithOptionalReset(vMasked.GetElement(2), (resetMask & 4u) != 0u, ref prefixRef, ref scaledRef, bufRow + 3, ref acc, ref scaledMode);
        StepLaneWithOptionalReset(vMasked.GetElement(3), (resetMask & 8u) != 0u, ref prefixRef, ref scaledRef, bufRow + 4, ref acc, ref scaledMode);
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
    private static float StoreScaled4Direct(ref float prefixRef, ref byte scaledRef, int bufRow, float acc, Vector128<float> sv4)
    {
        var (scVec, sc3) = ComputeUnscaledPrefix4NoReset(acc, sv4);
        scVec.StoreUnsafe(ref prefixRef, (nuint)(bufRow + 1));
        Unsafe.WriteUnaligned(ref Unsafe.Add(ref scaledRef, bufRow + 1), AllFourScaled);
        return sc3;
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
        int row,
        int bufRow,
        bool noReset,
        Vector128<int> zeroCounts,
        ref int number,
        Vector128<int> unavailable,
        Vector128<int> lanes,
        ref int gap)
    {
        if (noReset)
            StoreSegmentAndGap4(ref segmentRef, ref gapRef, row, bufRow, number, unavailable, lanes, ref gap);
        else
            StoreSegmentAndGapWithResets4(ref segmentRef, ref gapRef, row, bufRow, zeroCounts, ref number, unavailable, lanes, ref gap);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void StoreSegmentAndGapWithResets4(
        ref int segmentRef,
        ref int gapRef,
        int row,
        int bufRow,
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
        segVec.StoreUnsafe(ref segmentRef, (nuint)(bufRow + 1));
        number = segVec.GetElement(3);
        StoreGap4Branchless(ref gapRef, row, bufRow, unavailable, lanes, ref gap);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void StoreSegmentAndGap4(
        ref int segmentRef,
        ref int gapRef,
        int row,
        int bufRow,
        int number,
        Vector128<int> unavailable,
        Vector128<int> lanes,
        ref int gap)
    {
        Vector128.Create(number).StoreUnsafe(ref segmentRef, (nuint)(bufRow + 1));
        StoreGap4Branchless(ref gapRef, row, bufRow, unavailable, lanes, ref gap);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void StoreGap4Branchless(ref int gapRef, int row, int bufRow, Vector128<int> unavailable, Vector128<int> lanes, ref int gap)
    {
        var tag = Vector128.ConditionalSelect(unavailable, Vector128.Create(row) + lanes, Vector128.Create(gap));
        tag = Vector128.Max(tag, Vector128.Shuffle(tag, Vector128.Create(0, 0, 1, 2)));
        tag = Vector128.Max(tag, Vector128.Shuffle(tag, Vector128.Create(0, 0, 0, 1)));
        tag.StoreUnsafe(ref gapRef, (nuint)bufRow);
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
        int bufRow,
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
            Unsafe.Add(ref prefixRef, bufRow + 1) = acc;
            Unsafe.Add(ref scaledRef, bufRow + 1) = scaledMode ? (byte)1 : (byte)0;
        }
        else
        {
            StepAvailableValueScalar(Unsafe.Add(ref inputValues, row), ref prefixRef, ref scaledRef, bufRow + 1, ref acc, ref scaledMode);
        }

        Unsafe.Add(ref segmentRef, bufRow + 1) = number;
        Unsafe.Add(ref gapRef, bufRow) = gap;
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
        var valAbs = BitConverter.SingleToUInt32Bits(val) & ~SignMaskBits;
        if (valAbs != 0u)
        {
            if (!scaledMode)
            {
                if (valAbs >= TinyLimitBits)
                {
                    var next = acc + val;
                    var nextAbs = BitConverter.SingleToUInt32Bits(next) & ~SignMaskBits;
                    if (nextAbs != 0u && nextAbs < TinyLimitBits)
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
                else if (valAbs >= ExponentOneBits)
                {
                    var next = acc + val;
                    var nextAbs = BitConverter.SingleToUInt32Bits(next) & ~SignMaskBits;
                    if (nextAbs != 0u && nextAbs < TinyLimitBits)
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
            else if (valAbs < TinyLimitBits)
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
                var nextAbs = BitConverter.SingleToUInt32Bits(next) & ~SignMaskBits;
                if (nextAbs != 0u && nextAbs < TinyLimitBits)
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
        int bufOrigin,
        float fill)
    {
        var row = tileFirst;
        if (MathBlockSimd.UseBlocks && tileLast - tileFirst + 1 >= MathBlockSimd.BlockWidth)
        {
            if (outValid.IsEmpty)
                row = PrefixRowsBlocks<ValuesOnly>(prefix, prefixScaled, segment, lastGap, outValues, default, row, tileLast, start, end, lowReach, highReach, bufOrigin, fill);
            else if (outValues.IsEmpty)
                row = PrefixRowsBlocks<ValidOnly>(prefix, prefixScaled, segment, lastGap, default, outValid, row, tileLast, start, end, lowReach, highReach, bufOrigin, fill);
            else
                row = PrefixRowsBlocks<ValuesAndValid>(prefix, prefixScaled, segment, lastGap, outValues, outValid, row, tileLast, start, end, lowReach, highReach, bufOrigin, fill);
        }

        if (row <= tileLast)
            PrefixRowsPassScalar(prefix, prefixScaled, segment, lastGap, outValues, outValid, row, tileLast, start, end, lowReach, highReach, bufOrigin, fill);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static Vector256<float> ComputePrefixDiff8(
        Vector256<float> afterRaw,
        Vector256<float> beforeRaw,
        Vector256<int> continues,
        ulong afterScWord,
        ulong beforeScWord)
    {
        var beforeMasked = (beforeRaw.AsInt32() & continues).AsSingle();
        if ((afterScWord | beforeScWord) == 0ul)
            return afterRaw - beforeMasked;
        if (afterScWord == AllEightScaled && beforeScWord == AllEightScaled)
        {
            var scaledDiff = afterRaw - beforeMasked;
            return Vector256.Create(MathBlockSimd.ScaleDown(scaledDiff.GetLower()), MathBlockSimd.ScaleDown(scaledDiff.GetUpper()));
        }

        var lo = ComputePrefixDiff4(afterRaw.GetLower(), beforeRaw.GetLower(), continues.GetLower(), (uint)afterScWord, (uint)beforeScWord);
        var hi = ComputePrefixDiff4(afterRaw.GetUpper(), beforeRaw.GetUpper(), continues.GetUpper(), (uint)(afterScWord >> 32), (uint)(beforeScWord >> 32));
        return Vector256.Create(lo, hi);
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
    private static int PrefixRowsBlocks256<TOutput>(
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
        int bufOrigin,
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
        var lowOff = start - bufOrigin;
        var high1Off = end + 1 - bufOrigin;
        var lowReach1Off = lowReach + 1 - bufOrigin;
        var highReach1Off = highReach + 1 - bufOrigin;
        var gapOff = end - bufOrigin;
        var fillBlock = Vector256.Create(fill);
        var exponent = Vector256.Create(0x7f80_0000u);
        var lanes = Vector256.Create(0, 1, 2, 3, 4, 5, 6, 7);
        for (; row <= lastBlock; row += Vector256<float>.Count)
        {
            var low = row + start;
            var lowBuf = row + lowOff;
            var high1Buf = row + high1Off;
            var after = Vector256.LoadUnsafe(ref prefixRef, (nuint)high1Buf);
            var beforeRaw = Vector256.LoadUnsafe(ref prefixRef, (nuint)lowBuf);
            var continues = Vector256.Equals(Vector256.LoadUnsafe(ref segmentRef, (nuint)lowBuf), Vector256.LoadUnsafe(ref segmentRef, (nuint)(lowBuf + 1)));
            var inRange = Vector256.Equals(Vector256.LoadUnsafe(ref segmentRef, (nuint)(row + lowReach1Off)), Vector256.LoadUnsafe(ref segmentRef, (nuint)(row + highReach1Off)))
                & Vector256.LessThan(Vector256.LoadUnsafe(ref gapRef, (nuint)(row + gapOff)), Vector256.Create(low) + lanes);
            var afterSc = MathBlockFlagBytes.Read<ulong>(ref Unsafe.Add(ref scaledRef, high1Buf));
            var beforeSc = MathBlockFlagBytes.Read<ulong>(ref Unsafe.Add(ref scaledRef, lowBuf));
            var difference = ComputePrefixDiff8(after, beforeRaw, continues, afterSc, beforeSc);
            var finite = ~Vector256.Equals(difference.AsUInt32() & exponent, exponent);
            var ok = (inRange.AsUInt32() & finite).AsSingle();
            if (TOutput.WritesValues)
                Vector256.ConditionalSelect(ok, difference, fillBlock).StoreUnsafe(ref resultRef, (nuint)row);
            if (TOutput.WritesValid)
            {
                var mask = ok.ExtractMostSignificantBits();
                var packed = ((ulong)Unsafe.Add(ref patterns, (int)(mask >> 4)) << 32) | Unsafe.Add(ref patterns, (int)(mask & 0xFu));
                Unsafe.WriteUnaligned(ref Unsafe.Add(ref validRef, row), packed);
            }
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
        int row,
        int tileLast,
        int start,
        int end,
        int lowReach,
        int highReach,
        int bufOrigin,
        float fill)
        where TOutput : struct, IPrefixOutput
    {
        if (Vector256.IsHardwareAccelerated && BitConverter.IsLittleEndian && tileLast - row + 1 >= Vector256<float>.Count)
        {
            row = PrefixRowsBlocks256<TOutput>(
                prefix, prefixScaled, segment, lastGap, result, valid, row, tileLast - Vector256<float>.Count + 1, start, end, lowReach, highReach, bufOrigin, fill);
        }

        var lastBlock = tileLast - MathBlockSimd.BlockWidth + 1;
        ref var prefixRef = ref MemoryMarshal.GetArrayDataReference(prefix);
        ref var scaledRef = ref MemoryMarshal.GetArrayDataReference(prefixScaled);
        ref var segmentRef = ref MemoryMarshal.GetArrayDataReference(segment);
        ref var gapRef = ref MemoryMarshal.GetArrayDataReference(lastGap);
        ref var resultRef = ref MemoryMarshal.GetReference(result);
        ref var validRef = ref MathBlockFlagBytes.Of(ref MemoryMarshal.GetReference(valid));
        ref var patterns = ref MemoryMarshal.GetArrayDataReference(PrefixValidityPatterns);
        var lowOff = start - bufOrigin;
        var high1Off = end + 1 - bufOrigin;
        var lowReach1Off = lowReach + 1 - bufOrigin;
        var highReach1Off = highReach + 1 - bufOrigin;
        var gapOff = end - bufOrigin;
        var fillBlock = Vector128.Create(fill);
        var exponent = Vector128.Create(0x7f80_0000u);
        var lanes = Vector128.Create(0, 1, 2, 3);
        for (; row <= lastBlock; row += MathBlockSimd.BlockWidth)
        {
            var low = row + start;
            var lowBuf = row + lowOff;
            var high1Buf = row + high1Off;
            var after = Vector128.LoadUnsafe(ref prefixRef, (nuint)high1Buf);
            var beforeRaw = Vector128.LoadUnsafe(ref prefixRef, (nuint)lowBuf);
            var continues = Vector128.Equals(Vector128.LoadUnsafe(ref segmentRef, (nuint)lowBuf), Vector128.LoadUnsafe(ref segmentRef, (nuint)(lowBuf + 1)));
            var inRange = Vector128.Equals(Vector128.LoadUnsafe(ref segmentRef, (nuint)(row + lowReach1Off)), Vector128.LoadUnsafe(ref segmentRef, (nuint)(row + highReach1Off)))
                & Vector128.LessThan(Vector128.LoadUnsafe(ref gapRef, (nuint)(row + gapOff)), Vector128.Create(low) + lanes);
            var afterSc = MathBlockFlagBytes.Read<uint>(ref Unsafe.Add(ref scaledRef, high1Buf));
            var beforeSc = MathBlockFlagBytes.Read<uint>(ref Unsafe.Add(ref scaledRef, lowBuf));
            var difference = ComputePrefixDiff4(after, beforeRaw, continues, afterSc, beforeSc);
            var finite = ~Vector128.Equals(difference.AsUInt32() & exponent, exponent);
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
        int firstRow,
        int last,
        int start,
        int end,
        int lowReach,
        int highReach,
        int bufOrigin,
        float fill)
    {
        var writeValues = !result.IsEmpty;
        var writeValid = !valid.IsEmpty;
        var lowOff = start - bufOrigin;
        var highOff = end - bufOrigin;
        var lowReach1Off = lowReach + 1 - bufOrigin;
        var highReach1Off = highReach + 1 - bufOrigin;
        for (var row = firstRow; row <= last; row++)
        {
            var low = row + start;
            var lowBuf = row + lowOff;
            var highBuf = row + highOff;
            var inRange = segment[row + lowReach1Off] == segment[row + highReach1Off] && lastGap[highBuf] < low;
            var afterVal = prefixScaled[highBuf + 1] != 0 ? MathBlockSimd.ScaleDown(prefix[highBuf + 1]) : prefix[highBuf + 1];
            var beforeVal = 0f;
            if (segment[lowBuf] == segment[lowBuf + 1])
                beforeVal = prefixScaled[lowBuf] != 0 ? MathBlockSimd.ScaleDown(prefix[lowBuf]) : prefix[lowBuf];
            var difference = MathBlockSimd.SubtractTinySafe(afterVal, beforeVal);
            var ok = inRange && float.IsFinite(difference);
            if (writeValues)
                result[row] = ok ? difference : fill;
            if (writeValid)
                valid[row] = ok;
        }
    }
}
