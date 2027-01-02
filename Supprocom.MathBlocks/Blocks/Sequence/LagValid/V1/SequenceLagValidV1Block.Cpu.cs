using System.Runtime.CompilerServices;
using System.Runtime.InteropServices;
using System.Runtime.Intrinsics;

namespace Supprocom.MathBlocks;

internal static partial class MathBlockVectorMath
{
    // The validity form of the lag: the rows for which the lag takes a value of the series.
    // Returns false when any count is not a non-negative integer.
    internal static bool SequenceLagValidity(
        ReadOnlySpan<bool> available,
        ReadOnlySpan<float> counts,
        int distance,
        MathBlockFlagOutput valid)
    {
        var count = counts.Length;
        var prefixFalse = Math.Min(distance, count);
        if (prefixFalse > 0 && !CountsAreValid(counts[..prefixFalse]))
            return false;
        var outFlags = valid.Flags;
        if (!outFlags.IsEmpty)
        {
            if (prefixFalse > 0)
                outFlags[..prefixFalse].Clear();
            if (prefixFalse < count)
            {
                var remaining = count - prefixFalse;
                return ShiftValidityFlags(available[..remaining], counts[prefixFalse..count], distance, outFlags[prefixFalse..count]);
            }

            return true;
        }

        if (prefixFalse > 0)
            WriteFalseChunks(valid, 0, prefixFalse);
        if (prefixFalse < count)
        {
            var remaining = count - prefixFalse;
            return WriteShiftedValidityChunks(available[..remaining], counts[prefixFalse..count], distance, prefixFalse, valid);
        }

        return true;
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static bool ShiftValidityFlags(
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
            var zeroFloat = Vector256<float>.Zero;
            var broken256 = Vector256<float>.Zero;
            for (; index <= length - Vector256<float>.Count; index += Vector256<float>.Count)
            {
                var c = Vector256.LoadUnsafe(ref countsRef, (nuint)index);
                broken256 |= Vector256.LessThan(c, zeroFloat) | ~Vector256.Equals(c, Vector256.Truncate(c));
                var mask = Vector256.GreaterThanOrEqual(c, distanceVec).ExtractMostSignificantBits();
                var low = ((mask & 0xFu) * 0x0020_4081u) & 0x0101_0101u;
                var high = ((mask >> 4) * 0x0020_4081u) & 0x0101_0101u;
                var availWord = MathBlockFlagBytes.Read<ulong>(ref Unsafe.Add(ref availRef, index));
                Unsafe.WriteUnaligned(ref Unsafe.Add(ref dstRef, index), (low | ((ulong)high << 32)) & availWord);
            }

            if (broken256.ExtractMostSignificantBits() != 0u)
                return false;
        }

        if (MathBlockSimd.UseBlocks && BitConverter.IsLittleEndian && index <= length - MathBlockSimd.BlockWidth)
        {
            var distanceVec = Vector128.Create(distance);
            var zeroFloat = Vector128<float>.Zero;
            var broken128 = Vector128<float>.Zero;
            for (; index <= length - MathBlockSimd.BlockWidth; index += MathBlockSimd.BlockWidth)
            {
                var c = Vector128.LoadUnsafe(ref countsRef, (nuint)index);
                broken128 |= Vector128.LessThan(c, zeroFloat) | ~Vector128.Equals(c, Vector128.Truncate(c));
                var mask = Vector128.GreaterThanOrEqual(c, distanceVec).ExtractMostSignificantBits();
                var countWord = (mask * 0x0020_4081u) & 0x0101_0101u;
                var availWord = MathBlockFlagBytes.Read<uint>(ref Unsafe.Add(ref availRef, index));
                Unsafe.WriteUnaligned(ref Unsafe.Add(ref dstRef, index), countWord & availWord);
            }

            if (broken128.ExtractMostSignificantBits() != 0u)
                return false;
        }

        for (; index < length; index++)
        {
            var c = counts[index];
            if (c < 0f || c != Math.Truncate(c))
                return false;
            destination[index] = c >= distance && available[index];
        }

        return true;
    }

    private static bool WriteShiftedValidityChunks(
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
            if (!ShiftValidityFlags(available.Slice(offset, sliceLength), counts.Slice(offset, sliceLength), distance, slice))
                return false;
            valid.WriteNumbers(outputStart + offset, slice);
            offset += sliceLength;
        }

        return true;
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
