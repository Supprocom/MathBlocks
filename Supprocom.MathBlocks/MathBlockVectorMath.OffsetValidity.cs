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
internal static partial class MathBlockVectorMath
{
    private const int FlagsPerVector = sizeof(uint);
    private const int FlagsPerWideVector = sizeof(ulong);
    private const int ByteSweepWidth = sizeof(ulong);
    private const uint FourTrueFlags = 0x0101_0101u;
    private static readonly int TargetChunkRows = Vector256<byte>.Count * Vector128<byte>.Count;
    private static int QuadWidth => Vector256<double>.Count;
    private static int PackedSweepWidth => Vector128<byte>.Count;
    private static readonly double HalfFloatMaxUlp = BitConverter.Int64BitsToDouble((1023L + 103L) << 52);
    private static readonly double FloatOverflowThreshold = (double)float.MaxValue + HalfFloatMaxUlp;
    private static readonly double DoubleUnitRoundoff = BitConverter.Int64BitsToDouble((1023L - 53L) << 52);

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
            FillReachableValidity(
                counts, ref Unsafe.Add(ref MemoryMarshal.GetArrayDataReference(lastUnavailable), first + end),
                start, end, first, last - first + 1, rowValid);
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
        var rawBlocks = Math.Max(MathBlockSampleSizes.Single, (MathBlockSampleSizes.Pair * TargetChunkRows) / width);
        var blocksPerChunk = Math.Min(maxBlocks, rawBlocks >= QuadWidth ? (rawBlocks & ~(QuadWidth - 1)) : rawBlocks);
        var chunkMaxRows = blocksPerChunk * width;
        var unavailChunk = GrowIntScratch(ref offsetLastUnavailableScratch, (long)chunkMaxRows + width + 4);
        var prefix = GrowDoubleScratch(ref offsetChunkPrefixScratch, (long)chunkMaxRows + width + 1);
        var quadScratch = GrowDoubleScratch(ref offsetQuadScratch, 8L * width);

        long decidedRows = 0;
        long bandRows = 0;
        var unavailCarry = -1;
        var running = 0.0;
        ref var xRef = ref MemoryMarshal.GetReference(x);
        ref var xValidBytes = ref MathBlockFlagBytes.Of(ref MemoryMarshal.GetReference(xValid));
        ref var unavailRef = ref MemoryMarshal.GetArrayDataReference(unavailChunk);
        ref var flags = ref MathBlockFlagBytes.Of(ref MemoryMarshal.GetReference(rowValid));
        ref var prefRef = ref MemoryMarshal.GetArrayDataReference(prefix);
        ref var scratchRef = ref MemoryMarshal.GetArrayDataReference(quadScratch);

        prefRef = 0.0;
        var maxPrevAbs = AdvancePrefixAndUnavailable(ref xRef, ref xValidBytes, first + start, width, ref unavailCarry, ref running, ref unavailRef, ref prefRef);
        var baseMargin = (width - 1.0) * HalfFloatMaxUlp;
        var prefixMarginScale = 2.0 * (width + 2.0) * DoubleUnitRoundoff;

        // A 64-bit counter: the step past the last row can exceed int.MaxValue.
        for (long nextChunk = first; nextChunk <= last; nextChunk += chunkMaxRows)
        {
            var chunkRow = (int)nextChunk;
            var chunkRows = Math.Min(chunkMaxRows, last - chunkRow + 1);
            var hasNextChunk = chunkMaxRows <= last - chunkRow;
            var newCount = hasNextChunk ? chunkMaxRows : chunkRows - 1;
            var maxNewAbs = AdvancePrefixAndUnavailable(
                ref xRef, ref xValidBytes, chunkRow + start + width, newCount, ref unavailCarry, ref running,
                ref Unsafe.Add(ref unavailRef, width), ref Unsafe.Add(ref prefRef, width));

            if (FillReachableValidity(counts, ref Unsafe.Add(ref unavailRef, width - 1), start, end, chunkRow, chunkRows, rowValid))
            {
                var margin = baseMargin + prefixMarginScale * FastMax(maxPrevAbs, maxNewAbs);
                SweepAndDecideChunk(x, ref prefRef, ref scratchRef, ref flags, rowValid.Length, chunkRow, start, chunkRows, width, margin, ref decidedRows, ref bandRows);
            }

            if (hasNextChunk)
            {
                prefix.AsSpan(chunkMaxRows, width + MathBlockSampleSizes.Single).CopyTo(prefix);
                Unsafe.Add(ref unavailRef, width - 1) = Unsafe.Add(ref unavailRef, chunkMaxRows + width - 1);
                maxPrevAbs = MaxAbsPrefixSlice(ref prefRef, width + 1);
            }
        }

        if (decidedRows != 0)
            Interlocked.Add(ref OverflowDecidedRows, decidedRows);
        if (bandRows != 0)
            Interlocked.Add(ref OverflowBandRows, bandRows);
    }

    // The reach and availability flags of chunkRows rows from chunkRow on, whose spans all lie inside the series. unavailEndRef is the last
    // unavailable row up to the end of the first row's span. Returns whether any of the rows is valid.
    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static bool FillReachableValidity(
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
        var beforeScalar = start < 0 ? -(float)start : 0f;
        var afterScalar = (float)after;
        ref var countsRef = ref MemoryMarshal.GetReference(counts);
        ref var validRef = ref MathBlockFlagBytes.Of(ref MemoryMarshal.GetReference(rowValid));
        ref var patterns = ref MemoryMarshal.GetArrayDataReference(PrefixValidityPatterns);
        if (Vector256.IsHardwareAccelerated && BitConverter.IsLittleEndian && chunkRows >= Vector256<float>.Count)
        {
            var beforeVector256 = Vector256.Create(beforeScalar);
            var lanes256 = Vector256.Create(0, 1, 2, 3, 4, 5, 6, 7);
            var step256 = Vector256.Create(Vector256<int>.Count);
            var rowStart256 = Vector256.Create(chunkRow + start) + lanes256;
            if (after == 0)
            {
                for (; rel <= chunkRows - Vector256<float>.Count; rel += Vector256<float>.Count)
                {
                    var row = chunkRow + rel;
                    var reachable = Vector256.GreaterThanOrEqual(Vector256.LoadUnsafe(ref countsRef, (nuint)row), beforeVector256);
                    var free = Vector256.LessThan(Vector256.LoadUnsafe(ref unavailEndRef, (nuint)rel), rowStart256);
                    rowStart256 += step256;
                    var mask = (reachable & free.AsSingle()).ExtractMostSignificantBits();
                    anyValid |= mask;
                    var packed = ((ulong)Unsafe.Add(ref patterns, (int)(mask >> 4)) << 32) | Unsafe.Add(ref patterns, (int)(mask & 0xFu));
                    Unsafe.WriteUnaligned(ref Unsafe.Add(ref validRef, row), packed);
                }
            }
            else
            {
                var afterVector256 = Vector256.Create(afterScalar);
                for (; rel <= chunkRows - Vector256<float>.Count; rel += Vector256<float>.Count)
                {
                    var row = chunkRow + rel;
                    var reachable = Vector256.GreaterThanOrEqual(Vector256.LoadUnsafe(ref countsRef, (nuint)row), beforeVector256)
                        & Vector256.GreaterThanOrEqual(Vector256.LoadUnsafe(ref countsRef, (nuint)(row + after)), afterVector256);
                    var free = Vector256.LessThan(Vector256.LoadUnsafe(ref unavailEndRef, (nuint)rel), rowStart256);
                    rowStart256 += step256;
                    var mask = (reachable & free.AsSingle()).ExtractMostSignificantBits();
                    anyValid |= mask;
                    var packed = ((ulong)Unsafe.Add(ref patterns, (int)(mask >> 4)) << 32) | Unsafe.Add(ref patterns, (int)(mask & 0xFu));
                    Unsafe.WriteUnaligned(ref Unsafe.Add(ref validRef, row), packed);
                }
            }
        }

        if (MathBlockSimd.UseBlocks && BitConverter.IsLittleEndian && rel <= chunkRows - MathBlockSimd.BlockWidth)
        {
            var beforeVector = Vector128.Create(beforeScalar);
            var afterVector = Vector128.Create(afterScalar);
            var lanes = Vector128.Create(0, 1, 2, 3);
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
            var expMask = Vector128.Create(0x7f80_0000);
            var lanes = Vector128.Create(0, 1, 2, 3);
            var carryVec = Vector128.Create(carry);
            var accVec = Vector128.Create(acc);
            for (; offset + FlagsPerVector <= count; offset += FlagsPerVector)
            {
                var idx = startIndex + offset;
                var f4 = Vector128.LoadUnsafe(ref xRef, (nuint)idx);
                var rawFlags = MathBlockFlagBytes.Read<uint>(ref Unsafe.Add(ref xValidBytes, idx));
                var nonFinite = Vector128.Equals(f4.AsInt32() & expMask, expMask);
                if (rawFlags == FourTrueFlags && nonFinite == Vector128<int>.Zero)
                {
                    carryVec.StoreUnsafe(ref unavailDest, (nuint)offset);
                    var d01 = Vector128.WidenLower(f4);
                    var d23 = Vector128.WidenUpper(f4);
                    var loc01 = d01 + Sse2.UnpackLow(Vector128<double>.Zero, d01);
                    var loc23 = Sse2.UnpackHigh(loc01, loc01) + (d23 + Sse2.UnpackLow(Vector128<double>.Zero, d23));
                    var out01 = accVec + loc01;
                    var out23 = accVec + loc23;
                    out01.StoreUnsafe(ref destOrigin, (nuint)(offset + 1));
                    out23.StoreUnsafe(ref destOrigin, (nuint)(offset + 3));
                    accVec = Sse2.UnpackHigh(out23, out23);
                    maxVec = VecMax(maxVec, VecMax(Vector128.Abs(out01), Vector128.Abs(out23)));
                    continue;
                }

                AdvanceMixedFlags4(f4, rawFlags, nonFinite, lanes, idx, offset, ref carryVec, ref accVec, ref unavailDest, ref destOrigin, ref maxVec);
            }

            carry = carryVec.GetElement(0);
            acc = accVec.GetElement(0);
        }

        for (; offset < count; offset++)
            StepSinglePrefixAndUnavailable(ref xRef, ref xValidBytes, startIndex + offset, offset, ref carry, ref acc, ref unavailDest, ref destOrigin, ref maxVec);

        unavailCarry = carry;
        running = acc;
        return FastMax(maxVec.GetElement(0), maxVec.GetElement(1));
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void AdvanceMixedFlags4(
        Vector128<float> f4,
        uint rawFlags,
        Vector128<int> nonFinite,
        Vector128<int> lanes,
        int idx,
        int offset,
        ref Vector128<int> carryVec,
        ref Vector128<double> accVec,
        ref int unavailDest,
        ref double destOrigin,
        ref Vector128<double> maxVec)
    {
        var flagBytes = Vector128.CreateScalarUnsafe(rawFlags).AsByte();
        var flagInts = Sse41.IsSupported
            ? Sse41.ConvertToVector128Int32(flagBytes)
            : Vector128.WidenLower(Vector128.WidenLower(flagBytes)).AsInt32();
        var badLane = nonFinite | Vector128.Equals(flagInts, Vector128<int>.Zero);
        var goodLane = ~badLane;

        var tag = Vector128.ConditionalSelect(badLane, Vector128.Create(idx) + lanes, carryVec);
        tag = Vector128.Max(tag, Vector128.Shuffle(tag, Vector128.Create(0, 0, 1, 2)));
        tag = Vector128.Max(tag, Vector128.Shuffle(tag, Vector128.Create(0, 0, 0, 1)));
        tag.StoreUnsafe(ref unavailDest, (nuint)offset);
        carryVec = Vector128.Shuffle(tag, Vector128.Create(3, 3, 3, 3));

        var cleanF4 = (f4.AsInt32() & goodLane).AsSingle();
        var m01 = Sse2.UnpackLow(goodLane, goodLane).AsDouble();
        var m23 = Sse2.UnpackHigh(goodLane, goodLane).AsDouble();
        var d01 = Vector128.WidenLower(cleanF4);
        var d23 = Vector128.WidenUpper(cleanF4);
        var prop01 = Sse2.UnpackLow(m01, m01 & Sse2.UnpackHigh(m01, m01));
        var prop23Local = Sse2.UnpackLow(m23, m23 & Sse2.UnpackHigh(m23, m23));
        var prop23 = Sse2.UnpackHigh(prop01, prop01) & prop23Local;
        var loc01 = (d01 + Sse2.UnpackLow(Vector128<double>.Zero, d01)) & m01;
        var loc23 = (Sse2.UnpackHigh(loc01, loc01) & prop23Local) + ((d23 + Sse2.UnpackLow(Vector128<double>.Zero, d23)) & m23);
        var out01 = (accVec & prop01) + loc01;
        var out23 = (accVec & prop23) + loc23;
        out01.StoreUnsafe(ref destOrigin, (nuint)(offset + 1));
        out23.StoreUnsafe(ref destOrigin, (nuint)(offset + 3));
        accVec = Sse2.UnpackHigh(out23, out23);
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
        int totalRows,
        int chunkRow,
        int start,
        int chunkRows,
        int width,
        double margin,
        ref long decidedRows,
        ref long bandRows)
    {
        var relBlock = 0;
        if (Avx.IsSupported && chunkRows >= 4L * width)
        {
            if (width <= PackedSweepWidth)
            {
                relBlock = SweepQuadBlocksPacked16Avx(
                    x[(chunkRow + start)..], ref prefRef, ref scratchRef, ref Unsafe.Add(ref flags, chunkRow),
                    totalRows - chunkRow, chunkRows, width, margin, out var smallDecided, out var smallBand);
                decidedRows += smallDecided;
                bandRows += smallBand;
            }

            if (relBlock + (long)QuadWidth * width <= chunkRows)
            {
                relBlock = SweepQuadBlocksAvx(
                    x[(chunkRow + start)..], ref prefRef, ref scratchRef, ref Unsafe.Add(ref flags, chunkRow),
                    relBlock, chunkRows, width, margin, out var quadDecided, out var quadBand);
                decidedRows += quadDecided;
                bandRows += quadBand;
            }
        }

        if (relBlock < chunkRows)
        {
            SweepSingleBlocks(
                x, ref prefRef, ref scratchRef, ref Unsafe.Add(ref scratchRef, width), ref flags,
                chunkRow, start, chunkRows, width, relBlock, margin, ref decidedRows, ref bandRows);
        }
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static int SweepQuadBlocksPacked16Avx(
        ReadOnlySpan<float> chunkX,
        ref double prefRef,
        ref double scratchRef,
        ref byte chunkFlags,
        int readableFlags,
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
        var widthMask = (1u << width) - 1u;
        var readSpan = Math.Max(32, 3 * width + 16);
        var relBlock = 0;
        for (; relBlock + (long)QuadWidth * width <= chunkRows && relBlock + readSpan <= readableFlags; relBlock += QuadWidth * width)
        {
            var b0 = relBlock;
            var b1 = b0 + width;
            var b2 = b1 + width;
            var b3 = b2 + width;
            var validBits = LoadQuadValidBits16(ref chunkFlags, b0, b1, b2, b3, width, widthMask);
            if (validBits == 0UL)
                continue;

            var cMax = Vector256<double>.Zero;
            var cMin = Vector256<double>.Zero;
            for (var k = width - 1; k >= MathBlockSampleSizes.Single; k--)
            {
                var p = LoadQuadPrefix(ref prefRef, b0 + k + 1, b1 + k + 1, b2 + k + 1, b3 + k + 1);
                var slot = (nuint)(8 * k);
                cMax = k == width - 1 ? p : Avx.Max(cMax, p);
                cMin = k == width - 1 ? p : Avx.Min(cMin, p);
                cMax.StoreUnsafe(ref scratchRef, slot);
                cMin.StoreUnsafe(ref scratchRef, slot + 4);
            }

            var p0 = LoadQuadPrefix(ref prefRef, b0 + 1, b1 + 1, b2 + 1, b3 + 1);
            var wMax0 = width == MathBlockSampleSizes.Single ? p0 : Avx.Max(cMax, p0);
            var wMin0 = width == MathBlockSampleSizes.Single ? p0 : Avx.Min(cMin, p0);
            var before0 = LoadQuadPrefix(ref prefRef, b0, b1, b2, b3);
            ClassifyQuadStep16(before0, wMax0, wMin0, marginVec, limitVec, 0, out var overBits, out var bandBits);

            var nMax = Vector256<double>.Zero;
            var nMin = Vector256<double>.Zero;
            for (var j = 1; j < width; j++)
            {
                var before = j == MathBlockSampleSizes.Single ? p0 : LoadQuadPrefix(ref prefRef, b0 + j, b1 + j, b2 + j, b3 + j);
                var inc = LoadQuadPrefix(ref prefRef, b1 + j, b2 + j, b3 + j, b3 + width + j);
                nMax = j == MathBlockSampleSizes.Single ? inc : Avx.Max(nMax, inc);
                nMin = j == MathBlockSampleSizes.Single ? inc : Avx.Min(nMin, inc);
                var slot = (nuint)(8 * j);
                var wMax = Avx.Max(Vector256.LoadUnsafe(ref scratchRef, slot), nMax);
                var wMin = Avx.Min(Vector256.LoadUnsafe(ref scratchRef, slot + 4), nMin);
                ClassifyQuadStep16(before, wMax, wMin, marginVec, limitVec, j, out var stepOver, out var stepBand);
                overBits |= stepOver;
                bandBits |= stepBand;
            }

            localDecided += PopCount64(validBits & ~bandBits);
            var toClear = validBits & overBits;
            if (toClear != 0UL)
                ClearPackedQuadFlags16(ref chunkFlags, b0, width, toClear);

            var activeBands = validBits & bandBits;
            if (activeBands != 0UL)
                localBand += ResolvePackedQuadBands16(chunkX, ref chunkFlags, b0, width, activeBands);
        }

        outDecided = localDecided;
        outBand = localBand;
        return relBlock;
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static ulong LoadQuadValidBits16(ref byte chunkFlags, int b0, int b1, int b2, int b3, int width, uint widthMask)
    {
        if (Avx2.IsSupported && width <= ByteSweepWidth)
        {
            var m32 = (uint)~Avx2.MoveMask(Avx2.CompareEqual(Vector256.LoadUnsafe(ref chunkFlags, (nuint)b0), Vector256<byte>.Zero));
            return (m32 & widthMask)
                | ((ulong)((m32 >> width) & widthMask) << 16)
                | ((ulong)((m32 >> (2 * width)) & widthMask) << 32)
                | ((ulong)((m32 >> (3 * width)) & widthMask) << 48);
        }

        var zero = Vector128<byte>.Zero;
        var m0 = (uint)~Sse2.MoveMask(Sse2.CompareEqual(Vector128.LoadUnsafe(ref chunkFlags, (nuint)b0), zero)) & widthMask;
        var m1 = (uint)~Sse2.MoveMask(Sse2.CompareEqual(Vector128.LoadUnsafe(ref chunkFlags, (nuint)b1), zero)) & widthMask;
        var m2 = (uint)~Sse2.MoveMask(Sse2.CompareEqual(Vector128.LoadUnsafe(ref chunkFlags, (nuint)b2), zero)) & widthMask;
        var m3 = (uint)~Sse2.MoveMask(Sse2.CompareEqual(Vector128.LoadUnsafe(ref chunkFlags, (nuint)b3), zero)) & widthMask;
        return m0 | ((ulong)m1 << 16) | ((ulong)m2 << 32) | ((ulong)m3 << 48);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void ClassifyQuadStep16(
        Vector256<double> before,
        Vector256<double> wMax,
        Vector256<double> wMin,
        Vector256<double> marginVec,
        Vector256<double> limitVec,
        int j,
        out ulong overStep,
        out ulong bandStep)
    {
        const ulong SpreadMul = 0x0000_2000_4000_8001UL;
        const ulong SpreadMask = 0x0001_0001_0001_0001UL;
        var largest = Avx.Max(wMax - before, before - wMin);
        var underMask = Avx.MoveMask(Avx.CompareLessThan(largest + marginVec, limitVec));
        var overMask = Avx.MoveMask(Avx.CompareGreaterThan(largest - marginVec, limitVec));
        var bandMask = ~(underMask | overMask) & 0b1111;
        overStep = (((ulong)(uint)overMask * SpreadMul) & SpreadMask) << j;
        bandStep = (((ulong)(uint)bandMask * SpreadMul) & SpreadMask) << j;
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void ClearPackedQuadFlags16(ref byte chunkFlags, int b0, int width, ulong toClear)
    {
        while (toClear != 0UL)
        {
            var bit = TrailingZeroCount64(toClear);
            toClear &= toClear - 1;
            Unsafe.Add(ref chunkFlags, b0 + (bit >> 4) * width + (bit & 15)) = 0;
        }
    }

    [MethodImpl(MethodImplOptions.NoInlining | MethodImplOptions.AggressiveOptimization)]
    private static long ResolvePackedQuadBands16(ReadOnlySpan<float> chunkX, ref byte chunkFlags, int b0, int width, ulong activeBands)
    {
        long resolved = 0;
        while (activeBands != 0UL)
        {
            var bit = TrailingZeroCount64(activeBands);
            activeBands &= activeBands - 1;
            resolved++;
            var rel = b0 + (bit >> 4) * width + (bit & 15);
            if (!SumSpanIsFinite(chunkX.Slice(rel, width)))
                Unsafe.Add(ref chunkFlags, rel) = 0;
        }

        return resolved;
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static int SweepQuadBlocksAvx(
        ReadOnlySpan<float> chunkX,
        ref double prefRef,
        ref double scratchRef,
        ref byte chunkFlags,
        int startRelBlock,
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
        var relBlock = startRelBlock;
        for (; relBlock + (long)QuadWidth * width <= chunkRows; relBlock += QuadWidth * width)
        {
            if (width >= PackedSweepWidth && !AnyValidRow(ref chunkFlags, relBlock, 4 * width))
                continue;

            var b0 = relBlock;
            var b1 = b0 + width;
            var b2 = b1 + width;
            var b3 = b2 + width;
            var cMax = Vector256<double>.Zero;
            var cMin = Vector256<double>.Zero;
            for (var k = width - 1; k >= MathBlockSampleSizes.Single; k--)
            {
                var p = LoadQuadPrefix(ref prefRef, b0 + k + 1, b1 + k + 1, b2 + k + 1, b3 + k + 1);
                var slot = (nuint)(8 * k);
                cMax = k == width - 1 ? p : Avx.Max(cMax, p);
                cMin = k == width - 1 ? p : Avx.Min(cMin, p);
                cMax.StoreUnsafe(ref scratchRef, slot);
                cMin.StoreUnsafe(ref scratchRef, slot + 4);
            }

            var p0 = LoadQuadPrefix(ref prefRef, b0 + 1, b1 + 1, b2 + 1, b3 + 1);
            var wMax0 = width == MathBlockSampleSizes.Single ? p0 : Avx.Max(cMax, p0);
            var wMin0 = width == MathBlockSampleSizes.Single ? p0 : Avx.Min(cMin, p0);
            var before0 = LoadQuadPrefix(ref prefRef, b0, b1, b2, b3);
            DecideQuadAvx(chunkX, ref chunkFlags, b0, width, before0, wMax0, wMin0, marginVec, limitVec, ref localDecided, ref localBand);

            var nMax = Vector256<double>.Zero;
            var nMin = Vector256<double>.Zero;
            for (var j = 1; j < width; j++)
            {
                var before = j == MathBlockSampleSizes.Single ? p0 : LoadQuadPrefix(ref prefRef, b0 + j, b1 + j, b2 + j, b3 + j);
                var inc = LoadQuadPrefix(ref prefRef, b1 + j, b2 + j, b3 + j, b3 + width + j);
                nMax = j == MathBlockSampleSizes.Single ? inc : Avx.Max(nMax, inc);
                nMin = j == MathBlockSampleSizes.Single ? inc : Avx.Min(nMin, inc);
                var slot = (nuint)(8 * j);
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
        localDecided += PopCount64((uint)(flagMask & ~bandMask));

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
            var lane = TrailingZeroCount64((uint)activeBand);
            activeBand &= activeBand - 1;
            resolved++;
            var rel = rel0 + lane * width;
            if (!SumSpanIsFinite(chunkX.Slice(rel, width)))
                Unsafe.Add(ref chunkFlags, rel) = 0;
        }

        return resolved;
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static int PopCount64(ulong value)
    {
        if (Popcnt.X64.IsSupported)
            return (int)Popcnt.X64.PopCount(value);
        value -= (value >> 1) & 0x5555_5555_5555_5555UL;
        value = (value & 0x3333_3333_3333_3333UL) + ((value >> 2) & 0x3333_3333_3333_3333UL);
        value = (value + (value >> 4)) & 0x0F0F_0F0F_0F0F_0F0FUL;
        return (int)((value * 0x0101_0101_0101_0101UL) >> 56);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static int TrailingZeroCount64(ulong value)
    {
        if (Bmi1.X64.IsSupported)
            return (int)Bmi1.X64.TrailingZeroCount(value);
        if (value == 0UL)
            return 64;
        var count = 0;
        while ((value & 1UL) == 0UL)
        {
            value >>= 1;
            count++;
        }
        return count;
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
            if (!AnyValidRow(ref flags, chunkRow + relBlock, blockRows))
                continue;

            var curMax = 0.0;
            var curMin = 0.0;
            for (var k = width - 1; k >= MathBlockSampleSizes.Single; k--)
            {
                var p = Unsafe.Add(ref prefRef, relBlock + k + 1);
                curMax = k == width - 1 ? p : FastMax(curMax, p);
                curMin = k == width - 1 ? p : FastMin(curMin, p);
                Unsafe.Add(ref sufMaxRef, k) = curMax;
                Unsafe.Add(ref sufMinRef, k) = curMin;
            }

            var p0 = Unsafe.Add(ref prefRef, relBlock + 1);
            var wMax0 = width == MathBlockSampleSizes.Single ? p0 : FastMax(curMax, p0);
            var wMin0 = width == MathBlockSampleSizes.Single ? p0 : FastMin(curMin, p0);
            DecideSingleExtrema(x, ref flags, chunkRow, start, relBlock, width, Unsafe.Add(ref prefRef, relBlock), wMax0, wMin0, margin, limit, ref decidedRows, ref bandRows);

            var nextMax = 0.0;
            var nextMin = 0.0;
            for (var j = 1; j < blockRows; j++)
            {
                var inc = Unsafe.Add(ref prefRef, relBlock + width + j);
                nextMax = j == MathBlockSampleSizes.Single ? inc : FastMax(nextMax, inc);
                nextMin = j == MathBlockSampleSizes.Single ? inc : FastMin(nextMin, inc);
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
        for (; offset + FlagsPerWideVector <= count; offset += FlagsPerWideVector)
        {
            if (MathBlockFlagBytes.Read<ulong>(ref Unsafe.Add(ref flags, startRow + offset)) != 0UL)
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

    private static int[] GrowIntScratch(ref int[]? slot, long length)
    {
        if (slot is null || slot.Length < length)
            slot = new int[length];
        return slot;
    }

    private static double[] GrowDoubleScratch(ref double[]? slot, long length)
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
        ref var validRef = ref MathBlockFlagBytes.Of(ref MemoryMarshal.GetReference(xValid));
        ref var unavailRef = ref MemoryMarshal.GetArrayDataReference(lastUnavailable);
        if (Avx2.IsSupported && BitConverter.IsLittleEndian && toRow - row >= Vector256<int>.Count)
        {
            var lanes256 = Vector256.Create(0, 1, 2, 3, 4, 5, 6, 7);
            var step256 = Vector256.Create(Vector256<int>.Count);
            var none256 = Vector256.Create(int.MinValue);
            var rowVec = Vector256.Create(row) + lanes256;
            var carry256 = Vector256.Create(carry);
            for (; row <= toRow - Vector256<int>.Count; row += Vector256<int>.Count)
            {
                var rawFlags = MathBlockFlagBytes.Read<ulong>(ref Unsafe.Add(ref validRef, row));
                var flags = Avx2.ConvertToVector256Int32(Vector128.CreateScalarUnsafe(rawFlags).AsByte());
                var local = Vector256.ConditionalSelect(Vector256.Equals(flags, Vector256<int>.Zero), rowVec, none256);
                rowVec += step256;
                local = Vector256.Max(local, Vector256.Shuffle(local, Vector256.Create(0, 0, 1, 2, 4, 4, 5, 6)));
                local = Vector256.Max(local, Vector256.Shuffle(local, Vector256.Create(0, 0, 0, 1, 4, 4, 4, 5)));
                local = Vector256.Max(local, Vector256.Shuffle(local, Vector256.Create(0, 0, 0, 0, 3, 3, 3, 3)));
                Vector256.Max(local, carry256).StoreUnsafe(ref unavailRef, (nuint)row);
                carry256 = Vector256.Max(carry256, Vector256.Shuffle(local, Vector256.Create(7, 7, 7, 7, 7, 7, 7, 7)));
            }

            carry = carry256.GetElement(0);
        }

        if (MathBlockSimd.UseBlocks && BitConverter.IsLittleEndian && toRow - row >= MathBlockSimd.BlockWidth)
        {
            var lanes = Vector128.Create(0, 1, 2, 3);
            var none = Vector128.Create(int.MinValue);
            var carryVector = Vector128.Create(carry);
            for (; row <= toRow - MathBlockSimd.BlockWidth; row += MathBlockSimd.BlockWidth)
            {
                var flagBytes = Vector128.CreateScalarUnsafe(MathBlockFlagBytes.Read<uint>(ref Unsafe.Add(ref validRef, row))).AsByte();
                var flags = Sse41.IsSupported
                    ? Sse41.ConvertToVector128Int32(flagBytes)
                    : Vector128.WidenLower(Vector128.WidenLower(flagBytes)).AsInt32();
                var local = Vector128.ConditionalSelect(Vector128.Equals(flags, Vector128<int>.Zero), Vector128.Create(row) + lanes, none);
                local = Vector128.Max(local, Vector128.Shuffle(local, Vector128.Create(0, 0, 1, 2)));
                local = Vector128.Max(local, Vector128.Shuffle(local, Vector128.Create(0, 0, 0, 1)));
                Vector128.Max(local, carryVector).StoreUnsafe(ref unavailRef, (nuint)row);
                carryVector = Vector128.Max(carryVector, Vector128.Shuffle(local, Vector128.Create(3, 3, 3, 3)));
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
}
