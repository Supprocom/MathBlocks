using System.Runtime.CompilerServices;
using System.Runtime.InteropServices;
using System.Runtime.Intrinsics;

namespace Supprocom.MathBlocks;

internal static partial class MathBlockVectorMath
{
    // The validity form of the lag: the rows for which the lag takes a value of the series.
    internal static void SequenceLagValidity(
        ReadOnlySpan<bool> available,
        ReadOnlySpan<float> counts,
        int distance,
        MathBlockFlagOutput valid)
    {
        var count = counts.Length;
        var prefixFalse = Math.Min(distance, count);
        var outFlags = valid.Flags;
        if (!outFlags.IsEmpty)
        {
            if (prefixFalse > 0)
                outFlags[..prefixFalse].Clear();
            if (prefixFalse < count)
            {
                var remaining = count - prefixFalse;
                ShiftValidityFlags(available[..remaining], counts[prefixFalse..count], distance, outFlags[prefixFalse..count]);
            }
        }
        else
        {
            if (prefixFalse > 0)
                WriteFalseChunks(valid, 0, prefixFalse);
            if (prefixFalse < count)
            {
                var remaining = count - prefixFalse;
                WriteShiftedValidityChunks(available[..remaining], counts[prefixFalse..count], distance, prefixFalse, valid);
            }
        }
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static void ShiftValidityFlags(
        ReadOnlySpan<bool> available,
        ReadOnlySpan<float> counts,
        float distance,
        Span<bool> destination)
    {
        var length = destination.Length;
        var index = 0;
        ref var availRef = ref MathBlockFlagBytes.Of(ref MemoryMarshal.GetReference(available));
        ref var countsRef = ref MemoryMarshal.GetReference(counts);
        ref var dstRef = ref MathBlockFlagBytes.Of(ref MemoryMarshal.GetReference(destination));
        if (Vector256.IsHardwareAccelerated && BitConverter.IsLittleEndian && length >= Vector256<float>.Count)
        {
            var distanceVec = Vector256.Create(distance);
            for (; index <= length - Vector256<float>.Count; index += Vector256<float>.Count)
            {
                var mask = Vector256.GreaterThanOrEqual(Vector256.LoadUnsafe(ref countsRef, (nuint)index), distanceVec).ExtractMostSignificantBits();
                var low = ((mask & 0xFu) * 0x0020_4081u) & 0x0101_0101u;
                var high = ((mask >> 4) * 0x0020_4081u) & 0x0101_0101u;
                var availWord = MathBlockFlagBytes.Read<ulong>(ref Unsafe.Add(ref availRef, index));
                Unsafe.WriteUnaligned(ref Unsafe.Add(ref dstRef, index), (low | ((ulong)high << 32)) & availWord);
            }
        }

        if (MathBlockSimd.UseBlocks && BitConverter.IsLittleEndian && index <= length - MathBlockSimd.BlockWidth)
        {
            var distanceVec = Vector128.Create(distance);
            for (; index <= length - MathBlockSimd.BlockWidth; index += MathBlockSimd.BlockWidth)
            {
                var mask = Vector128.GreaterThanOrEqual(Vector128.LoadUnsafe(ref countsRef, (nuint)index), distanceVec).ExtractMostSignificantBits();
                var countWord = (mask * 0x0020_4081u) & 0x0101_0101u;
                var availWord = MathBlockFlagBytes.Read<uint>(ref Unsafe.Add(ref availRef, index));
                Unsafe.WriteUnaligned(ref Unsafe.Add(ref dstRef, index), countWord & availWord);
            }
        }

        for (; index < length; index++)
            destination[index] = counts[index] >= distance && available[index];
    }

    private static void WriteShiftedValidityChunks(
        ReadOnlySpan<bool> available,
        ReadOnlySpan<float> counts,
        float distance,
        int outputStart,
        MathBlockFlagOutput valid)
    {
        Span<bool> chunk = stackalloc bool[Vector256<byte>.Count * sizeof(uint)];
        var remaining = available.Length;
        var offset = 0;
        while (offset < remaining)
        {
            var sliceLength = Math.Min(chunk.Length, remaining - offset);
            var slice = chunk[..sliceLength];
            ShiftValidityFlags(available.Slice(offset, sliceLength), counts.Slice(offset, sliceLength), distance, slice);
            valid.WriteNumbers(outputStart + offset, slice);
            offset += sliceLength;
        }
    }

    private static void WriteFalseChunks(MathBlockFlagOutput valid, int outputStart, int length)
    {
        Span<bool> chunk = stackalloc bool[Vector256<byte>.Count * sizeof(uint)];
        chunk.Clear();
        var offset = 0;
        while (offset < length)
        {
            var sliceLength = Math.Min(chunk.Length, length - offset);
            valid.WriteNumbers(outputStart + offset, chunk[..sliceLength]);
            offset += sliceLength;
        }
    }
}
