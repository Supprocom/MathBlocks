using System.Runtime.CompilerServices;
using System.Runtime.InteropServices;
using System.Runtime.Intrinsics;
using System.Runtime.Intrinsics.X86;

namespace Supprocom.MathBlocks;

// The validity of sequence.sum-over-offsets@1 and sequence.maximum-over-offsets@1 (their -valid siblings) at an O(1) cost per row that does not
// depend on the data scale or on the width of the span, using one single route across all series and all widths. A row is valid when its span is
// reachable (OffsetSpanIsReachable) and every row in it is available; for the sum also when every value in the span and every left-to-right
// running sum is finite. Reachability is two comparisons of the counts; availability (and value finiteness for the sum) is one lookup in
// lastUnavailable. For the sum, one L1-chunked branchless binary64 reset-on-unavailable prefix-sum and van Herk / Gil-Werman block min/max
// sweep bounds every row's partial-sum excursion in O(1) time using hardware maxsd/minsd without branch mispredictions, evaluating the inline
// sequential binary32 sum only for rows inside the exact rounding band around (2 - 2^-24) * 2^127.
public static partial class MathBlockVectorMath
{
    private const int TargetChunkRows = 512;
    private static readonly double FloatOverflowThreshold = System.Math.ScaleB(2.0 - System.Math.ScaleB(1.0, -24), 127);
    private static readonly double HalfFloatMaxUlp = System.Math.ScaleB(1.0, 103);
    private static readonly double DoubleUnitRoundoff = System.Math.ScaleB(1.0, -53);

    [ThreadStatic]
    private static int[]? offsetLastUnavailableScratch;

    [ThreadStatic]
    private static double[]? offsetChunkPrefixScratch;

    [ThreadStatic]
    private static double[]? offsetQuadScratch;

    // The rows of the sum whose reach and availability are fine and that were decided, and the rows in the thin band added in order (read by tests).
    internal static long OverflowDecidedRows;
    internal static long OverflowBandRows;

    // The validity of sequence.sum-over-offsets@1 (sum is true) or sequence.maximum-over-offsets@1 (sum is false), row by row.
    // Processes L1/L2-resident chunks so lastUnavailable, rowValid, and the binary64 prefix/extrema buffers stay hot in cache.
    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    internal static void OffsetValidityRows(
        ReadOnlySpan<float> x,
        ReadOnlySpan<bool> xValid,
        ReadOnlySpan<float> counts,
        int start,
        int end,
        bool sum,
        Span<bool> rowValid)
    {
        var length = rowValid.Length;
        if (length == 0)
            return;

        var firstLong = Math.Max(0L, -(long)start);
        var lastLong = Math.Min(length - 1L, length - 1L - end);
        if (firstLong > lastLong)
        {
            rowValid.Clear();
            return;
        }

        var first = (int)firstLong;
        var last = (int)lastLong;
        rowValid[..first].Clear();
        rowValid[(last + 1)..length].Clear();

        if (!sum)
        {
            var lastUnavailable = GrowIntScratch(ref offsetLastUnavailableScratch, length);
            FillLastUnavailable(xValid, lastUnavailable, 0, last + end + 1, -1);
            FillReachableValidity(counts, lastUnavailable, start, end, first, last + 1, rowValid);
            return;
        }

        DecideSumValidityTiled(x, xValid, counts, first, last, start, end, rowValid);
    }

    // Fused L1-tiled reachability, availability, finiteness, and binary64 prefix/van Herk overflow decision across all widths >= 1.
    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static void DecideSumValidityTiled(
        ReadOnlySpan<float> x,
        ReadOnlySpan<bool> xValid,
        ReadOnlySpan<float> counts,
        int first,
        int last,
        int start,
        int end,
        Span<bool> rowValid)
    {
        var width = (int)((long)end - start + 1L);
        var maxBlocks = (last - first + width) / width;
        var rawBlocks = Math.Max(1, (2 * TargetChunkRows) / width);
        var blocksPerChunk = Math.Min(maxBlocks, rawBlocks >= 4 ? (rawBlocks & ~3) : rawBlocks);
        var chunkMaxRows = blocksPerChunk * width;
        var unavailChunk = GrowIntScratch(ref offsetLastUnavailableScratch, chunkMaxRows + width + 4);
        var prefix = GrowDoubleScratch(ref offsetChunkPrefixScratch, chunkMaxRows + width + 1);
        var quadScratch = GrowDoubleScratch(ref offsetQuadScratch, 12 * width);

        long decidedRows = 0;
        long bandRows = 0;
        var unavailCarry = -1;
        var running = 0.0;
        ref var xRef = ref MemoryMarshal.GetReference(x);
        ref var xValidBytes = ref Unsafe.As<bool, byte>(ref MemoryMarshal.GetReference(xValid));
        ref var unavailRef = ref MemoryMarshal.GetArrayDataReference(unavailChunk);
        ref var flags = ref Unsafe.As<bool, byte>(ref MemoryMarshal.GetReference(rowValid));
        ref var prefRef = ref MemoryMarshal.GetArrayDataReference(prefix);
        ref var scratchRef = ref MemoryMarshal.GetArrayDataReference(quadScratch);

        prefRef = 0.0;
        var maxPrevAbs = AdvancePrefixAndUnavailable(ref xRef, ref xValidBytes, first + start, width, ref unavailCarry, ref running, ref unavailRef, ref prefRef);
        var baseMargin = (width - 1.0) * HalfFloatMaxUlp;
        var prefixMarginScale = 2.0 * (width + 2.0) * DoubleUnitRoundoff;

        for (var chunkRow = first; chunkRow <= last; chunkRow += chunkMaxRows)
        {
            var chunkRows = Math.Min(chunkMaxRows, last - chunkRow + 1);
            var hasNextChunk = chunkRow + chunkMaxRows <= last;
            var newCount = hasNextChunk ? chunkMaxRows : chunkRows - 1;
            var maxNewAbs = AdvancePrefixAndUnavailable(
                ref xRef, ref xValidBytes, chunkRow + start + width, newCount, ref unavailCarry, ref running,
                ref Unsafe.Add(ref unavailRef, width), ref Unsafe.Add(ref prefRef, width));

            if (FillChunkReachableValidity(counts, ref Unsafe.Add(ref unavailRef, width - 1), start, end, chunkRow, chunkRows, rowValid))
            {
                var margin = baseMargin + prefixMarginScale * FastMax(maxPrevAbs, maxNewAbs);
                SweepAndDecideChunk(x, ref prefRef, ref scratchRef, ref flags, chunkRow, start, chunkRows, width, margin, ref decidedRows, ref bandRows);
            }

            if (hasNextChunk)
            {
                prefix.AsSpan(chunkMaxRows, width + 1).CopyTo(prefix);
                Unsafe.Add(ref unavailRef, width - 1) = Unsafe.Add(ref unavailRef, chunkMaxRows + width - 1);
                maxPrevAbs = MaxAbsPrefixSlice(ref prefRef, width + 1);
            }
        }

        if (decidedRows != 0)
            Interlocked.Add(ref OverflowDecidedRows, decidedRows);
        if (bandRows != 0)
            Interlocked.Add(ref OverflowBandRows, bandRows);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void FillReachableValidity(
        ReadOnlySpan<float> counts,
        int[] lastUnavailable,
        int start,
        int end,
        int from,
        int to,
        Span<bool> rowValid)
    {
        var row = from;
        if (MathBlockSimd.UseBlocks && to - from >= MathBlockSimd.BlockWidth)
            row = ValidityBlocks(counts, lastUnavailable, start, end, row, to - MathBlockSimd.BlockWidth, rowValid);
        if (row < to)
            ValidityRowsScalar(counts, lastUnavailable, start, end, row, to, rowValid);
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static bool FillChunkReachableValidity(
        ReadOnlySpan<float> counts,
        ref int unavailEndRef,
        int start,
        int end,
        int chunkRow,
        int chunkRows,
        Span<bool> rowValid)
    {
        uint anyValid = 0u;
        var rel = 0;
        var after = end > 0 ? end : 0;
        if (MathBlockSimd.UseBlocks && chunkRows >= MathBlockSimd.BlockWidth)
        {
            var beforeVector = Vector128.Create(start < 0 ? -(float)start : 0f);
            var afterVector = Vector128.Create((float)after);
            var lanes = Vector128.Create(0, 1, 2, 3);
            ref var countsRef = ref MemoryMarshal.GetReference(counts);
            ref var validRef = ref Unsafe.As<bool, byte>(ref MemoryMarshal.GetReference(rowValid));
            ref var patterns = ref MemoryMarshal.GetArrayDataReference(PrefixValidityPatterns);
            for (; rel <= chunkRows - MathBlockSimd.BlockWidth; rel += MathBlockSimd.BlockWidth)
            {
                var row = chunkRow + rel;
                var reachable = Vector128.GreaterThanOrEqual(Vector128.LoadUnsafe(ref countsRef, (nuint)row), beforeVector)
                    & Vector128.GreaterThanOrEqual(Vector128.LoadUnsafe(ref countsRef, (nuint)(row + after)), afterVector);
                var free = Vector128.LessThan(Vector128.LoadUnsafe(ref unavailEndRef, (nuint)rel), Vector128.Create(row + start) + lanes);
                var mask = (reachable & free.AsSingle()).ExtractMostSignificantBits();
                anyValid |= mask;
                Unsafe.WriteUnaligned(ref Unsafe.Add(ref validRef, row), Unsafe.Add(ref patterns, (int)mask));
            }
        }

        var beforeScalar = start < 0 ? -(float)start : 0f;
        var afterScalar = (float)after;
        for (; rel < chunkRows; rel++)
        {
            var row = chunkRow + rel;
            var valid = counts[row] >= beforeScalar && counts[row + after] >= afterScalar && Unsafe.Add(ref unavailEndRef, rel) < row + start;
            rowValid[row] = valid;
            if (valid)
                anyValid |= 1u;
        }

        return anyValid != 0u;
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static double FastMax(double left, double right) =>
        Sse2.IsSupported
            ? Sse2.MaxScalar(Vector128.CreateScalarUnsafe(left), Vector128.CreateScalarUnsafe(right)).ToScalar()
            : (left >= right ? left : right);

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static double FastMin(double left, double right) =>
        Sse2.IsSupported
            ? Sse2.MinScalar(Vector128.CreateScalarUnsafe(left), Vector128.CreateScalarUnsafe(right)).ToScalar()
            : (left <= right ? left : right);

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static Vector128<double> VecMax(Vector128<double> left, Vector128<double> right) =>
        Sse2.IsSupported ? Sse2.Max(left, right) : Vector128.Max(left, right);

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static double FastAbs(double value) =>
        Vector128.Abs(Vector128.CreateScalarUnsafe(value)).ToScalar();

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static double AdvancePrefixAndUnavailable(
        ref float xRef,
        ref byte xValidBytes,
        int startIndex,
        int count,
        ref int unavailCarry,
        ref double running,
        ref int unavailDest,
        ref double destOrigin)
    {
        var maxVec = Vector128.Create(FastAbs(destOrigin));
        var acc = running;
        var carry = unavailCarry;
        var offset = 0;
        if (Sse2.IsSupported)
        {
            var expMask = Vector128.Create(0x7f80_0000u);
            var carryVec = Vector128.Create(carry);
            for (; offset + 4 <= count; offset += 4)
            {
                var idx = startIndex + offset;
                var f4 = Vector128.LoadUnsafe(ref xRef, (nuint)idx);
                if (!Vector128.EqualsAny(f4.AsUInt32() & expMask, expMask))
                {
                    var rawFlags = Unsafe.ReadUnaligned<uint>(ref Unsafe.Add(ref xValidBytes, idx));
                    if (rawFlags == 0x0101_0101u)
                    {
                        carryVec.StoreUnsafe(ref unavailDest, (nuint)offset);
                        var d01 = Vector128.WidenLower(f4);
                        var d23 = Vector128.WidenUpper(f4);
                        var out01 = Vector128.Create(acc) + d01 + Sse2.UnpackLow(Vector128<double>.Zero, d01);
                        out01.StoreUnsafe(ref destOrigin, (nuint)(offset + 1));
                        acc = out01.GetElement(1);
                        var out23 = Vector128.Create(acc) + d23 + Sse2.UnpackLow(Vector128<double>.Zero, d23);
                        out23.StoreUnsafe(ref destOrigin, (nuint)(offset + 3));
                        acc = out23.GetElement(1);
                        maxVec = VecMax(maxVec, VecMax(Vector128.Abs(out01), Vector128.Abs(out23)));
                        continue;
                    }

                    AdvancePartialFlags4(f4, rawFlags, idx, offset, ref carryVec, ref acc, ref unavailDest, ref destOrigin, ref maxVec);
                    continue;
                }

                carry = carryVec.GetElement(0);
                for (var sub = 0; sub < 4; sub++)
                    StepSinglePrefixAndUnavailable(ref xRef, ref xValidBytes, idx + sub, offset + sub, ref carry, ref acc, ref unavailDest, ref destOrigin, ref maxVec);
                carryVec = Vector128.Create(carry);
            }

            carry = carryVec.GetElement(0);
        }

        for (; offset < count; offset++)
            StepSinglePrefixAndUnavailable(ref xRef, ref xValidBytes, startIndex + offset, offset, ref carry, ref acc, ref unavailDest, ref destOrigin, ref maxVec);

        unavailCarry = carry;
        running = acc;
        return FastMax(maxVec.GetElement(0), maxVec.GetElement(1));
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void AdvancePartialFlags4(
        Vector128<float> f4,
        uint rawFlags,
        int idx,
        int offset,
        ref Vector128<int> carryVec,
        ref double acc,
        ref int unavailDest,
        ref double destOrigin,
        ref Vector128<double> maxVec)
    {
        var none = Vector128.Create(int.MinValue);
        var flagInts = Vector128.WidenLower(Vector128.WidenLower(Vector128.CreateScalar(rawFlags).AsByte())).AsInt32();
        var zeroLane = Vector128.Equals(flagInts, Vector128<int>.Zero);
        var tag = Vector128.ConditionalSelect(zeroLane, Vector128.Create(idx) + Vector128.Create(0, 1, 2, 3), none);
        tag = Vector128.ConditionalSelect(Vector128.Equals(tag, none), Vector128.Shuffle(tag, Vector128.Create(0, 0, 1, 2)), tag);
        tag = Vector128.ConditionalSelect(Vector128.Equals(tag, none), Vector128.Shuffle(tag, Vector128.Create(0, 0, 0, 1)), tag);
        tag = Vector128.ConditionalSelect(Vector128.Equals(tag, none), carryVec, tag);
        tag.StoreUnsafe(ref unavailDest, (nuint)offset);
        carryVec = Vector128.Shuffle(tag, Vector128.Create(3, 3, 3, 3));

        var validLane = ~zeroLane;
        var m01 = Sse2.UnpackLow(validLane, validLane).AsDouble();
        var m23 = Sse2.UnpackHigh(validLane, validLane).AsDouble();
        var d01 = Vector128.WidenLower(f4) & m01;
        var base01 = Vector128.Create(acc) & Sse2.UnpackLow(m01, m01 & Sse2.UnpackHigh(m01, m01));
        var out01 = (base01 + Sse2.UnpackLow(Vector128<double>.Zero, d01) + d01) & m01;
        out01.StoreUnsafe(ref destOrigin, (nuint)(offset + 1));

        var acc1 = Sse2.UnpackHigh(out01, out01);
        var d23 = Vector128.WidenUpper(f4) & m23;
        var base23 = acc1 & Sse2.UnpackLow(m23, m23 & Sse2.UnpackHigh(m23, m23));
        var out23 = (base23 + Sse2.UnpackLow(Vector128<double>.Zero, d23) + d23) & m23;
        out23.StoreUnsafe(ref destOrigin, (nuint)(offset + 3));
        acc = out23.GetElement(1);
        maxVec = VecMax(maxVec, VecMax(Vector128.Abs(out01), Vector128.Abs(out23)));
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void StepSinglePrefixAndUnavailable(
        ref float xRef,
        ref byte xValidBytes,
        int cur,
        int relOffset,
        ref int carry,
        ref double acc,
        ref int unavailDest,
        ref double destOrigin,
        ref Vector128<double> maxVec)
    {
        if (Unsafe.Add(ref xValidBytes, cur) != 0)
        {
            var val = Unsafe.Add(ref xRef, cur);
            if (float.IsFinite(val))
            {
                acc += val;
                Unsafe.Add(ref unavailDest, relOffset) = carry;
                Unsafe.Add(ref destOrigin, relOffset + 1) = acc;
                maxVec = VecMax(maxVec, Vector128.Abs(Vector128.CreateScalarUnsafe(acc)));
                return;
            }
        }

        carry = cur;
        acc = 0.0;
        Unsafe.Add(ref unavailDest, relOffset) = carry;
        Unsafe.Add(ref destOrigin, relOffset + 1) = 0.0;
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static double MaxAbsPrefixSlice(ref double prefRef, int count)
    {
        var maxAbs = 0.0;
        for (var i = 0; i < count; i++)
            maxAbs = FastMax(maxAbs, FastAbs(Unsafe.Add(ref prefRef, i)));
        return maxAbs;
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static void SweepAndDecideChunk(
        ReadOnlySpan<float> x,
        ref double prefRef,
        ref double scratchRef,
        ref byte flags,
        int chunkRow,
        int start,
        int chunkRows,
        int width,
        double margin,
        ref long decidedRows,
        ref long bandRows)
    {
        var relBlock = 0;
        if (Avx.IsSupported && chunkRows >= 4 * width)
        {
            relBlock = SweepQuadBlocksAvx(
                x[(chunkRow + start)..], ref prefRef, ref scratchRef, ref Unsafe.Add(ref flags, chunkRow),
                chunkRows, width, margin, out var quadDecided, out var quadBand);
            decidedRows += quadDecided;
            bandRows += quadBand;
        }

        if (relBlock < chunkRows)
        {
            SweepSingleBlocks(
                x, ref prefRef, ref scratchRef, ref Unsafe.Add(ref scratchRef, width), ref flags,
                chunkRow, start, chunkRows, width, relBlock, margin, ref decidedRows, ref bandRows);
        }
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static int SweepQuadBlocksAvx(
        ReadOnlySpan<float> chunkX,
        ref double prefRef,
        ref double scratchRef,
        ref byte chunkFlags,
        int chunkRows,
        int width,
        double margin,
        out long outDecided,
        out long outBand)
    {
        long localDecided = 0;
        long localBand = 0;
        var limitVec = Vector256.Create(FloatOverflowThreshold);
        var marginVec = Vector256.Create(margin);
        var relBlock = 0;
        for (; relBlock + 4 * width <= chunkRows; relBlock += 4 * width)
        {
            if (width >= 16 && !AnyValidRow(ref chunkFlags, relBlock, 4 * width))
                continue;

            var b0 = relBlock;
            var b1 = b0 + width;
            var b2 = b1 + width;
            var b3 = b2 + width;
            var cMax = Vector256<double>.Zero;
            var cMin = Vector256<double>.Zero;
            for (var k = width - 1; k >= 1; k--)
            {
                var p = LoadQuadPrefix(ref prefRef, b0 + k + 1, b1 + k + 1, b2 + k + 1, b3 + k + 1);
                var slot = (nuint)(12 * k);
                cMax = k == width - 1 ? p : Avx.Max(cMax, p);
                cMin = k == width - 1 ? p : Avx.Min(cMin, p);
                cMax.StoreUnsafe(ref scratchRef, slot);
                cMin.StoreUnsafe(ref scratchRef, slot + 4);
                p.StoreUnsafe(ref scratchRef, slot + 8);
            }

            var p0 = LoadQuadPrefix(ref prefRef, b0 + 1, b1 + 1, b2 + 1, b3 + 1);
            var wMax0 = width == 1 ? p0 : Avx.Max(cMax, p0);
            var wMin0 = width == 1 ? p0 : Avx.Min(cMin, p0);
            var before0 = LoadQuadPrefix(ref prefRef, b0, b1, b2, b3);
            DecideQuadAvx(chunkX, ref chunkFlags, b0, width, before0, wMax0, wMin0, marginVec, limitVec, ref localDecided, ref localBand);

            var nMax = Vector256<double>.Zero;
            var nMin = Vector256<double>.Zero;
            for (var j = 1; j < width; j++)
            {
                var before = j == 1 ? p0 : Vector256.LoadUnsafe(ref scratchRef, (nuint)(12 * (j - 1) + 8));
                var inc = ShiftAndAppendQuad(before, Unsafe.Add(ref prefRef, b3 + width + j));
                nMax = j == 1 ? inc : Avx.Max(nMax, inc);
                nMin = j == 1 ? inc : Avx.Min(nMin, inc);
                var slot = (nuint)(12 * j);
                var wMax = Avx.Max(Vector256.LoadUnsafe(ref scratchRef, slot), nMax);
                var wMin = Avx.Min(Vector256.LoadUnsafe(ref scratchRef, slot + 4), nMin);
                DecideQuadAvx(chunkX, ref chunkFlags, b0 + j, width, before, wMax, wMin, marginVec, limitVec, ref localDecided, ref localBand);
            }
        }

        outDecided = localDecided;
        outBand = localBand;
        return relBlock;
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static Vector256<double> ShiftAndAppendQuad(Vector256<double> before, double next)
    {
        if (Avx2.IsSupported && Sse2.IsSupported)
        {
            var shifted = Avx2.Permute4x64(before, 0b_11_11_10_01);
            var hi = Sse2.UnpackLow(shifted.GetUpper(), Vector128.CreateScalarUnsafe(next));
            return Avx.InsertVector128(shifted, hi, 1);
        }

        return Vector256.Create(before.GetElement(1), before.GetElement(2), before.GetElement(3), next);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static Vector256<double> LoadQuadPrefix(ref double prefRef, int i0, int i1, int i2, int i3) =>
        Vector256.Create(Unsafe.Add(ref prefRef, i0), Unsafe.Add(ref prefRef, i1), Unsafe.Add(ref prefRef, i2), Unsafe.Add(ref prefRef, i3));

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void DecideQuadAvx(
        ReadOnlySpan<float> chunkX,
        ref byte chunkFlags,
        int rel0,
        int width,
        Vector256<double> before,
        Vector256<double> wMax,
        Vector256<double> wMin,
        Vector256<double> marginVec,
        Vector256<double> limitVec,
        ref long localDecided,
        ref long localBand)
    {
        var rel1 = rel0 + width;
        var rel2 = rel1 + width;
        var rel3 = rel2 + width;
        var v0 = Unsafe.Add(ref chunkFlags, rel0);
        var v1 = Unsafe.Add(ref chunkFlags, rel1);
        var v2 = Unsafe.Add(ref chunkFlags, rel2);
        var v3 = Unsafe.Add(ref chunkFlags, rel3);
        var flagMask = v0 | (v1 << 1) | (v2 << 2) | (v3 << 3);

        var largest = Avx.Max(wMax - before, before - wMin);
        var underMask = Avx.MoveMask(Avx.CompareLessThan(largest + marginVec, limitVec));
        var overMask = Avx.MoveMask(Avx.CompareGreaterThan(largest - marginVec, limitVec));
        var bandMask = ~(underMask | overMask) & 0b1111;
        localDecided += System.Numerics.BitOperations.PopCount((uint)(flagMask & ~bandMask));

        if ((flagMask & overMask) != 0)
        {
            var keep = ~overMask;
            Unsafe.Add(ref chunkFlags, rel0) = (byte)(v0 & keep);
            Unsafe.Add(ref chunkFlags, rel1) = (byte)(v1 & (keep >> 1));
            Unsafe.Add(ref chunkFlags, rel2) = (byte)(v2 & (keep >> 2));
            Unsafe.Add(ref chunkFlags, rel3) = (byte)(v3 & (keep >> 3));
        }

        var activeBand = flagMask & bandMask;
        if (activeBand != 0)
            localBand += ResolveBandLanes(chunkX, ref chunkFlags, rel0, width, activeBand);
    }

    [MethodImpl(MethodImplOptions.NoInlining | MethodImplOptions.AggressiveOptimization)]
    private static long ResolveBandLanes(
        ReadOnlySpan<float> chunkX,
        ref byte chunkFlags,
        int rel0,
        int width,
        int activeBand)
    {
        long resolved = 0;
        while (activeBand != 0)
        {
            var lane = System.Numerics.BitOperations.TrailingZeroCount((uint)activeBand);
            activeBand &= activeBand - 1;
            resolved++;
            var rel = rel0 + lane * width;
            if (!SumSpanIsFinite(chunkX.Slice(rel, width)))
                Unsafe.Add(ref chunkFlags, rel) = 0;
        }

        return resolved;
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static void SweepSingleBlocks(
        ReadOnlySpan<float> x,
        ref double prefRef,
        ref double sufMaxRef,
        ref double sufMinRef,
        ref byte flags,
        int chunkRow,
        int start,
        int chunkRows,
        int width,
        int startBlock,
        double margin,
        ref long decidedRows,
        ref long bandRows)
    {
        var limit = FloatOverflowThreshold;
        for (var relBlock = startBlock; relBlock < chunkRows; relBlock += width)
        {
            var blockRows = Math.Min(width, chunkRows - relBlock);
            if (blockRows >= 16 && !AnyValidRow(ref flags, chunkRow + relBlock, blockRows))
                continue;

            var curMax = 0.0;
            var curMin = 0.0;
            for (var k = width - 1; k >= 1; k--)
            {
                var p = Unsafe.Add(ref prefRef, relBlock + k + 1);
                curMax = k == width - 1 ? p : FastMax(curMax, p);
                curMin = k == width - 1 ? p : FastMin(curMin, p);
                Unsafe.Add(ref sufMaxRef, k) = curMax;
                Unsafe.Add(ref sufMinRef, k) = curMin;
            }

            var p0 = Unsafe.Add(ref prefRef, relBlock + 1);
            var wMax0 = width == 1 ? p0 : FastMax(curMax, p0);
            var wMin0 = width == 1 ? p0 : FastMin(curMin, p0);
            DecideSingleExtrema(x, ref flags, chunkRow, start, relBlock, width, Unsafe.Add(ref prefRef, relBlock), wMax0, wMin0, margin, limit, ref decidedRows, ref bandRows);

            var nextMax = 0.0;
            var nextMin = 0.0;
            for (var j = 1; j < blockRows; j++)
            {
                var inc = Unsafe.Add(ref prefRef, relBlock + width + j);
                nextMax = j == 1 ? inc : FastMax(nextMax, inc);
                nextMin = j == 1 ? inc : FastMin(nextMin, inc);
                var wMax = FastMax(Unsafe.Add(ref sufMaxRef, j), nextMax);
                var wMin = FastMin(Unsafe.Add(ref sufMinRef, j), nextMin);
                DecideSingleExtrema(x, ref flags, chunkRow, start, relBlock + j, width, Unsafe.Add(ref prefRef, relBlock + j), wMax, wMin, margin, limit, ref decidedRows, ref bandRows);
            }
        }
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void DecideSingleExtrema(
        ReadOnlySpan<float> x,
        ref byte flags,
        int chunkRow,
        int start,
        int rel,
        int width,
        double before,
        double winMax,
        double winMin,
        double margin,
        double limit,
        ref long decidedRows,
        ref long bandRows)
    {
        var row = chunkRow + rel;
        if (Unsafe.Add(ref flags, row) == 0)
            return;

        var largest = FastMax(winMax - before, before - winMin);
        if (largest + margin < limit)
        {
            decidedRows++;
            return;
        }

        if (largest - margin > limit)
        {
            decidedRows++;
            Unsafe.Add(ref flags, row) = 0;
            return;
        }

        bandRows++;
        if (!SumSpanIsFinite(x.Slice(row + start, width)))
            Unsafe.Add(ref flags, row) = 0;
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static bool AnyValidRow(ref byte flags, int startRow, int count)
    {
        var offset = 0;
        for (; offset + 8 <= count; offset += 8)
        {
            if (Unsafe.ReadUnaligned<ulong>(ref Unsafe.Add(ref flags, startRow + offset)) != 0UL)
                return true;
        }

        for (; offset < count; offset++)
        {
            if (Unsafe.Add(ref flags, startRow + offset) != 0)
                return true;
        }

        return false;
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static bool SumSpanIsFinite(ReadOnlySpan<float> span)
    {
        var sum = 0f;
        for (var index = 0; index < span.Length; index++)
        {
            sum += span[index];
            if (!float.IsFinite(sum))
                return false;
        }

        return true;
    }

    private static int[] GrowIntScratch(ref int[]? slot, int length)
    {
        if (slot is null || slot.Length < length)
            slot = new int[length];
        return slot;
    }

    private static double[] GrowDoubleScratch(ref double[]? slot, int length)
    {
        if (slot is null || slot.Length < length)
            slot = new double[length];
        return slot;
    }

    // lastUnavailable[i]: the last row at or before i whose value is unavailable, or -1, filled over [fromRow, toRow) from carry.
    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static int FillLastUnavailable(ReadOnlySpan<bool> xValid, int[] lastUnavailable, int fromRow, int toRow, int carry)
    {
        var row = fromRow;
        if (MathBlockSimd.UseBlocks && toRow - row >= MathBlockSimd.BlockWidth)
        {
            var lanes = Vector128.Create(0, 1, 2, 3);
            var none = Vector128.Create(int.MinValue);
            var carryVector = Vector128.Create(carry);
            ref var validRef = ref Unsafe.As<bool, byte>(ref MemoryMarshal.GetReference(xValid));
            ref var unavailRef = ref MemoryMarshal.GetArrayDataReference(lastUnavailable);
            for (; row <= toRow - MathBlockSimd.BlockWidth; row += MathBlockSimd.BlockWidth)
            {
                var flagBytes = Vector128.CreateScalar(Unsafe.ReadUnaligned<uint>(ref Unsafe.Add(ref validRef, row))).AsByte();
                var flags = Vector128.WidenLower(Vector128.WidenLower(flagBytes)).AsInt32();
                var tag = Vector128.ConditionalSelect(Vector128.Equals(flags, Vector128<int>.Zero), Vector128.Create(row) + lanes, none);
                tag = Vector128.ConditionalSelect(Vector128.Equals(tag, none), Vector128.Shuffle(tag, Vector128.Create(0, 0, 1, 2)), tag);
                tag = Vector128.ConditionalSelect(Vector128.Equals(tag, none), Vector128.Shuffle(tag, Vector128.Create(0, 0, 0, 1)), tag);
                tag = Vector128.ConditionalSelect(Vector128.Equals(tag, none), carryVector, tag);
                tag.StoreUnsafe(ref unavailRef, (nuint)row);
                carryVector = Vector128.Shuffle(tag, Vector128.Create(3, 3, 3, 3));
            }

            carry = carryVector.GetElement(0);
        }

        for (; row < toRow; row++)
        {
            if (!xValid[row])
                carry = row;
            lastUnavailable[row] = carry;
        }

        return carry;
    }

    // Rows from up to (not including) to, one at a time.
    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static void ValidityRowsScalar(
        ReadOnlySpan<float> counts,
        int[] lastUnavailable,
        int start,
        int end,
        int from,
        int to,
        Span<bool> rowValid)
    {
        var length = rowValid.Length;
        var before = start < 0 ? -(long)start : 0L;
        var after = end > 0 ? (long)end : 0L;
        for (var row = from; row < to; row++)
        {
            var valid = false;
            var last = row + after;
            if (row + (long)start >= 0 && counts[row] >= before && last < length && counts[(int)last] >= after)
                valid = lastUnavailable[(int)(row + (long)end)] < row + (long)start;
            rowValid[row] = valid;
        }
    }

    // Blocks of four rows from row on while the block starts at or before lastRow; returns the first row not done.
    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static int ValidityBlocks(ReadOnlySpan<float> counts, int[] lastUnavailable, int start, int end, int row, long lastRow, Span<bool> rowValid)
    {
        var beforeVector = Vector128.Create(start < 0 ? -(float)start : 0f);
        var after = end > 0 ? end : 0;
        var afterVector = Vector128.Create((float)after);
        var lanes = Vector128.Create(0, 1, 2, 3);
        ref var countsRef = ref MemoryMarshal.GetReference(counts);
        ref var unavailRef = ref MemoryMarshal.GetArrayDataReference(lastUnavailable);
        ref var validRef = ref Unsafe.As<bool, byte>(ref MemoryMarshal.GetReference(rowValid));
        ref var patterns = ref MemoryMarshal.GetArrayDataReference(PrefixValidityPatterns);
        for (; row <= lastRow; row += MathBlockSimd.BlockWidth)
        {
            var reachable = Vector128.GreaterThanOrEqual(Vector128.LoadUnsafe(ref countsRef, (nuint)row), beforeVector)
                & Vector128.GreaterThanOrEqual(Vector128.LoadUnsafe(ref countsRef, (nuint)(row + after)), afterVector);
            var unavailable = Vector128.LoadUnsafe(ref unavailRef, (nuint)(row + end));
            var spanStarts = Vector128.Create(row + start) + lanes;
            var free = Vector128.LessThan(unavailable, spanStarts);
            var valid = reachable & free.AsSingle();
            Unsafe.WriteUnaligned(ref Unsafe.Add(ref validRef, row), Unsafe.Add(ref patterns, (int)valid.ExtractMostSignificantBits()));
        }

        return row;
    }
}
