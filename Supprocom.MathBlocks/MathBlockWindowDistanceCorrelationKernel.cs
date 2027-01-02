using System.Runtime.CompilerServices;
using System.Runtime.Intrinsics;

namespace Supprocom.MathBlocks;

// The kernel of window.statistics.distance-correlation: MathBlockDistanceEstimate, which the device runs too, with vectors
// where the hardware has them, with the same bits. The estimate holds the cuts of a series in one Vector256 and takes
// 64 rows a word; the exact form takes four rows of the window side by side in Vector128.

/// <summary>Computes rolling distance correlation over exact small windows and cut-point estimates on wider windows.</summary>
/// <remarks>
/// window.statistics.distance-correlation and window-valid.statistics.distance-correlation, version 2. Up to a width of 24
/// the value is taken over all pairs of rows. Above it the value is an estimate from 7 cut points of each series. The
/// results make a small jump at the width where the estimate begins.
/// </remarks>
internal sealed unsafe class MathBlockWindowDistanceCorrelationKernel : MathBlockWindowKernel
{
    private const int WordRows = sizeof(ulong) * 8;

    private static int CutLanes => Vector256<float>.Count;

    private static int PaddedRows => (MathBlockDistanceEstimate.ExactWidth + Vector128<float>.Count - MathBlockSampleSizes.Single) / Vector128<float>.Count * Vector128<float>.Count;

    // The pairs of Green's network, the comparisons of MathBlockDistanceEstimate.Sort in its order.
    private static ReadOnlySpan<byte> Network =>
    [
        0, 13, 1, 12, 2, 15, 3, 14, 4, 8, 5, 6, 7, 11, 9, 10, 0, 5, 1, 7, 2, 9, 3, 4, 6, 13, 8, 14, 10, 15, 11, 12,
        0, 1, 2, 3, 4, 5, 6, 8, 7, 9, 10, 11, 12, 13, 14, 15, 0, 2, 1, 3, 4, 10, 5, 11, 6, 7, 8, 9, 12, 14, 13, 15,
        1, 2, 3, 12, 4, 6, 5, 7, 8, 10, 9, 11, 13, 14, 1, 4, 2, 6, 5, 8, 7, 10, 9, 13, 11, 14, 2, 4, 3, 6, 9, 12,
        11, 13, 3, 5, 6, 8, 7, 9, 10, 12, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 6, 7, 8, 9
    ];

    internal override void Run(
        object? prepared,
        IReadOnlyList<MathBlockValue> inputs,
        int count,
        int width,
        float fill,
        Span<float> values,
        Span<bool> valid)
    {
        MathBlockWindowSliceKernel.FillPrefix(width - 1, fill, values, valid);
        fixed (float* x = inputs[0].AsVector().Span, y = inputs[1].AsVector().Span)
        {
            for (var end = width - 1; end < count; end++)
            {
                var first = end - width + 1;
                MathBlockWindowSliceKernel.StoreRow(end, Row(x + first, y + first, width), fill, values, valid);
            }
        }
    }

    // MathBlockDistanceEstimate.Value of one window.
    private static float Row(float* x, float* y, int width)
    {
        if (width <= MathBlockDistanceEstimate.ExactWidth)
            return Vector128.IsHardwareAccelerated ? Exact(x, y, width) : MathBlockDistanceEstimate.Value(x, y, width);
        return Vector256.IsHardwareAccelerated ? Estimate(x, y, width) : MathBlockDistanceEstimate.Value(x, y, width);
    }

    private static void Sort(Vector128<float>* values)
    {
        var network = Network;
        for (var step = 0; step < network.Length; step += MathBlockSampleSizes.Pair)
        {
            var a = values[network[step]];
            var b = values[network[step + 1]];
            var less = Vector128.LessThan(a, b);
            values[network[step]] = Vector128.ConditionalSelect(less, a, b);
            values[network[step + 1]] = Vector128.ConditionalSelect(less, b, a);
        }
    }

    // The samples of both series sorted side by side, and from them and the extremes both frames.
    private static void Frames(
        float* x, float* y, int width, float* extremesX, float* extremesY,
        float* sortedX, float* sortedY, float* frameX, float* frameY)
    {
        var both = stackalloc Vector128<float>[MathBlockDistanceEstimate.Sample];
        for (var sample = 0; sample < MathBlockDistanceEstimate.Sample; sample++)
        {
            var row = MathBlockDistanceEstimate.SampleRow(sample, width);
            both[sample] = Vector128.Create(x[row], y[row], 0f, 0f);
        }

        Sort(both);
        for (var sample = 0; sample < MathBlockDistanceEstimate.Sample; sample++)
        {
            sortedX[sample] = both[sample].GetElement(0);
            sortedY[sample] = both[sample].GetElement(1);
        }

        MathBlockDistanceEstimate.Scale(extremesX[0], extremesX[1], sortedX[MathBlockDistanceEstimate.Sample / 2], frameX);
        MathBlockDistanceEstimate.Scale(extremesY[0], extremesY[1], sortedY[MathBlockDistanceEstimate.Sample / 2], frameY);
    }

    // MathBlockDistanceEstimate.Extremes, eight rows a step. The sign of a zero extreme may differ, which Centred removes.
    private static void Extremes(float* values, int width, float* extremes)
    {
        if (width < Vector256<float>.Count)
        {
            MathBlockDistanceEstimate.Extremes(values, width, extremes);
            return;
        }

        var low = Vector256.Create(values[0]);
        var high = low;
        var last = width - Vector256<float>.Count;
        for (var row = 0; ; row += Vector256<float>.Count)
        {
            // The last step ends at the last row and repeats some rows.
            var value = Vector256.Load(values + (row < last ? row : last));
            low = Vector256.ConditionalSelect(Vector256.LessThan(value, low), value, low);
            high = Vector256.ConditionalSelect(Vector256.GreaterThan(value, high), value, high);
            if (row >= last)
                break;
        }

        var smallest = low.GetElement(0);
        var largest = high.GetElement(0);
        for (var lane = 1; lane < Vector256<float>.Count; lane++)
        {
            smallest = low.GetElement(lane) < smallest ? low.GetElement(lane) : smallest;
            largest = high.GetElement(lane) > largest ? high.GetElement(lane) : largest;
        }

        extremes[0] = smallest;
        extremes[1] = largest;
    }

    // One row against the cuts of one series: its bits, and its parts of the sums below the cuts.
    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void Below(float value, Vector256<float> cuts, ref Vector256<float> below, byte* bits)
    {
        var d = Vector256.Create(value) - cuts;
        *bits = (byte)d.ExtractMostSignificantBits();
        below += d & Vector256.LessThan(d, Vector256<float>.Zero);
    }

    // From 64 bytes of 8 places each to 8 words of 64 rows each, one for each place.
    private static void Words(byte* bits, ulong* words)
    {
        var lower = Vector256.Load(bits);
        var upper = Vector256.Load(bits + Vector256<byte>.Count);
        for (var place = 7; place >= 0; place--)
        {
            words[place] = lower.ExtractMostSignificantBits() | ((ulong)upper.ExtractMostSignificantBits() << 32);
            lower += lower;
            upper += upper;
        }
    }

    private static float Estimate(float* x, float* y, int width)
    {
        // UGG override: UGG7001
        // Why: the smallest and the largest value.
        var extremesX = stackalloc float[2];
        // UGG override: UGG7001
        // Why: as above.
        var extremesY = stackalloc float[2];
        Extremes(x, width, extremesX);
        Extremes(y, width, extremesY);
        if (!(extremesX[1] > extremesX[0]) || !(extremesY[1] > extremesY[0]))
            return float.NaN;
        var sortedX = stackalloc float[MathBlockDistanceEstimate.Sample];
        var sortedY = stackalloc float[MathBlockDistanceEstimate.Sample];
        // UGG override: UGG7001
        // Why: the four numbers of a frame (Scale).
        var frameX = stackalloc float[4];
        // UGG override: UGG7001
        // Why: as above.
        var frameY = stackalloc float[4];
        Frames(x, y, width, extremesX, extremesY, sortedX, sortedY, frameX, frameY);
        // The places after the cuts take no part; 0 keeps their lanes finite.
        var cutX = stackalloc float[CutLanes];
        var cutY = stackalloc float[CutLanes];
        ZeroFloats(cutX, CutLanes);
        ZeroFloats(cutY, CutLanes);
        MathBlockDistanceEstimate.Places(sortedX, extremesX, frameX, cutX);
        MathBlockDistanceEstimate.Places(sortedY, extremesY, frameY, cutY);
        MathBlockDistanceEstimate.SortCuts(cutX);
        MathBlockDistanceEstimate.SortCuts(cutY);
        var countX = stackalloc int[MathBlockDistanceEstimate.Cuts];
        var countY = stackalloc int[MathBlockDistanceEstimate.Cuts];
        var joint = stackalloc int[MathBlockDistanceEstimate.Cuts * MathBlockDistanceEstimate.Cuts];
        ZeroInts(countX, MathBlockDistanceEstimate.Cuts);
        ZeroInts(countY, MathBlockDistanceEstimate.Cuts);
        ZeroInts(joint, MathBlockDistanceEstimate.Cuts * MathBlockDistanceEstimate.Cuts);
        var belowX = stackalloc float[CutLanes];
        var belowY = stackalloc float[CutLanes];
        AccumulateEstimateBlocks(
            x, y, width, frameX, frameY, Vector256.Load(cutX), Vector256.Load(cutY),
            countX, countY, joint, belowX, belowY, out var totalX, out var totalY);
        return MathBlockDistanceEstimate.Finish(
            cutX, belowX, countX, totalX, cutY, belowY, countY, totalY, joint, width);
    }

    private static void AccumulateEstimateBlocks(
        float* x,
        float* y,
        int width,
        float* frameX,
        float* frameY,
        Vector256<float> lanesX,
        Vector256<float> lanesY,
        int* countX,
        int* countY,
        int* joint,
        float* belowX,
        float* belowY,
        out float totalX,
        out float totalY)
    {
        var sumsX = Vector256<float>.Zero;
        var sumsY = Vector256<float>.Zero;
        var bitsX = stackalloc byte[WordRows];
        var bitsY = stackalloc byte[WordRows];
        var wordX = stackalloc ulong[CutLanes];
        var wordY = stackalloc ulong[CutLanes];
        totalX = 0f;
        totalY = 0f;
        for (var start = 0; start < width; start += WordRows)
        {
            var rows = width - start < WordRows ? width - start : WordRows;
            if (rows < WordRows)
            {
                ZeroBytes(bitsX, WordRows);
                ZeroBytes(bitsY, WordRows);
            }

            for (var row = 0; row < rows; row++)
            {
                var u = MathBlockDistanceEstimate.Centred(x[start + row], frameX);
                var v = MathBlockDistanceEstimate.Centred(y[start + row], frameY);
                totalX += u;
                totalY += v;
                Below(u, lanesX, ref sumsX, bitsX + row);
                Below(v, lanesY, ref sumsY, bitsY + row);
            }

            Words(bitsX, wordX);
            Words(bitsY, wordY);
            for (var first = 0; first < MathBlockDistanceEstimate.Cuts; first++)
            {
                var word = wordX[first];
                countX[first] += MathBlockBitCount.Of(word);
                countY[first] += MathBlockBitCount.Of(wordY[first]);
                for (var second = 0; second < MathBlockDistanceEstimate.Cuts; second++)
                    joint[(first * MathBlockDistanceEstimate.Cuts) + second] += MathBlockBitCount.Of(word & wordY[second]);
            }
        }

        sumsX.Store(belowX);
        sumsY.Store(belowY);
    }

    // The all-pairs form with rows i .. i + 3 side by side, each lane in the order of the shared form.
    private static float Exact(float* x, float* y, int width)
    {
        // UGG override: UGG7001
        // Why: the smallest and the largest value.
        var extremesX = stackalloc float[2];
        // UGG override: UGG7001
        // Why: as above.
        var extremesY = stackalloc float[2];
        Extremes(x, width, extremesX);
        Extremes(y, width, extremesY);
        if (!(extremesX[1] > extremesX[0]) || !(extremesY[1] > extremesY[0]))
            return float.NaN;
        var sortedX = stackalloc float[MathBlockDistanceEstimate.Sample];
        var sortedY = stackalloc float[MathBlockDistanceEstimate.Sample];
        // UGG override: UGG7001
        // Why: the four numbers of a frame (Scale).
        var frameX = stackalloc float[4];
        // UGG override: UGG7001
        // Why: as above.
        var frameY = stackalloc float[4];
        Frames(x, y, width, extremesX, extremesY, sortedX, sortedY, frameX, frameY);
        var u = stackalloc float[PaddedRows];
        var v = stackalloc float[PaddedRows];
        ZeroFloats(u, PaddedRows);
        ZeroFloats(v, PaddedRows);
        for (var row = 0; row < width; row++)
        {
            u[row] = MathBlockDistanceEstimate.Centred(x[row], frameX);
            v[row] = MathBlockDistanceEstimate.Centred(y[row], frameY);
        }

        var a = stackalloc float[PaddedRows];
        var b = stackalloc float[PaddedRows];
        ComputeExactRowMeans(u, v, width, a, b, out var totalA, out var totalB);
        return AccumulateExactMoments(u, v, a, b, width, totalA, totalB);
    }

    private static void ComputeExactRowMeans(
        float* u,
        float* v,
        int width,
        float* a,
        float* b,
        out float totalA,
        out float totalB)
    {
        var sumsA = stackalloc float[PaddedRows];
        var sumsB = stackalloc float[PaddedRows];
        var members = Vector128.Create((float)width);
        for (var row = 0; row < width; row += Vector128<float>.Count)
        {
            var valueU = Vector128.Load(u + row);
            var valueV = Vector128.Load(v + row);
            var sumA = Vector128<float>.Zero;
            var sumB = Vector128<float>.Zero;
            for (var other = 0; other < width; other++)
            {
                sumA += Vector128.Abs(valueU - Vector128.Create(u[other]));
                sumB += Vector128.Abs(valueV - Vector128.Create(v[other]));
            }

            sumA.Store(sumsA + row);
            sumB.Store(sumsB + row);
            (sumA / members).Store(a + row);
            (sumB / members).Store(b + row);
        }

        totalA = 0f;
        totalB = 0f;
        for (var row = 0; row < width; row++)
        {
            totalA += sumsA[row];
            totalB += sumsB[row];
        }
    }

    private static float AccumulateExactMoments(
        float* u,
        float* v,
        float* a,
        float* b,
        int width,
        float totalA,
        float totalB)
    {
        var meanA = Vector128.Create(totalA / ((float)width * width));
        var meanB = Vector128.Create(totalB / ((float)width * width));
        var twice = Vector128.Create(2f);
        var covariance = 0f;
        var varianceX = 0f;
        var varianceY = 0f;
        var partsAB = stackalloc float[Vector128<float>.Count];
        var partsAA = stackalloc float[Vector128<float>.Count];
        var partsBB = stackalloc float[Vector128<float>.Count];
        for (var row = 0; row < width; row += Vector128<float>.Count)
        {
            var valueU = Vector128.Load(u + row);
            var valueV = Vector128.Load(v + row);
            var rowA = Vector128.Load(a + row);
            var rowB = Vector128.Load(b + row);
            var p = meanA - (twice * rowA);
            var q = meanB - (twice * rowB);
            var ab = p * q;
            var aa = p * p;
            var bb = q * q;
            var index = Vector128.Create(row, row + 1, row + 2, row + 3);
            var lastLane = row + Vector128<float>.Count - MathBlockSampleSizes.Single;
            var end = lastLane < width ? lastLane : width;
            for (var other = 0; other < end; other++)
            {
                var before = Vector128.LessThan(Vector128.Create(other), index).AsSingle();
                p = Vector128.Abs(valueU - Vector128.Create(u[other])) - rowA - Vector128.Create(a[other]) + meanA;
                q = Vector128.Abs(valueV - Vector128.Create(v[other])) - rowB - Vector128.Create(b[other]) + meanB;
                ab += before & (twice * p * q);
                aa += before & (twice * p * p);
                bb += before & (twice * q * q);
            }

            ab.Store(partsAB);
            aa.Store(partsAA);
            bb.Store(partsBB);
            for (var lane = 0; lane < Vector128<float>.Count && row + lane < width; lane++)
            {
                covariance += partsAB[lane];
                varianceX += partsAA[lane];
                varianceY += partsBB[lane];
            }
        }

        return MathBlockDistanceEstimate.Ratio(covariance, varianceX, varianceY);
    }

    private static void ZeroFloats(float* values, int count)
    {
        for (var index = 0; index < count; index++)
            values[index] = 0f;
    }

    private static void ZeroInts(int* values, int count)
    {
        for (var index = 0; index < count; index++)
            values[index] = 0;
    }

    private static void ZeroBytes(byte* values, int count)
    {
        for (var index = 0; index < count; index++)
            values[index] = 0;
    }
}
