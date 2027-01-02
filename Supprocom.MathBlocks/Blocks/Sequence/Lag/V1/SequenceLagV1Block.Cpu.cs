using System.Runtime.CompilerServices;
using System.Runtime.InteropServices;
using System.Runtime.Intrinsics;
using System.Runtime.Intrinsics.X86;

namespace Supprocom.MathBlocks;

internal static partial class MathBlockVectorMath
{
    // Row t of the lag is x[t - distance] when t - distance is inside the series, rows t - distance through t are chained
    // (counts[t] >= distance) and x[t - distance] is available. Any other row holds the fill and is unavailable.
    // A distance equal to the series length leaves every row unavailable.
    // Returns false when any count is not a non-negative integer.
    internal static bool SequenceLag(
        ReadOnlySpan<float> x,
        ReadOnlySpan<bool> available,
        ReadOnlySpan<float> counts,
        int distance,
        float fill,
        Span<float> values)
    {
        var count = x.Length;
        var prefixFill = Math.Min(distance, count);
        if (prefixFill > 0)
        {
            if (!CountsAreValid(counts[..prefixFill]))
                return false;
            values[..prefixFill].Fill(fill);
        }

        if (prefixFill < count)
        {
            var remaining = count - prefixFill;
            return ShiftValuesCore(x[..remaining], available[..remaining], counts[prefixFill..count], distance, fill, values[prefixFill..count]);
        }

        return true;
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static bool ShiftValuesCore(
        ReadOnlySpan<float> source,
        ReadOnlySpan<bool> available,
        ReadOnlySpan<float> counts,
        float distance,
        float fill,
        Span<float> destination)
    {
        var length = destination.Length;
        var index = 0;
        ref var srcRef = ref MemoryMarshal.GetReference(source);
        ref var availRef = ref MathBlockFlagBytes.Of(ref MemoryMarshal.GetReference(available));
        ref var countsRef = ref MemoryMarshal.GetReference(counts);
        ref var dstRef = ref MemoryMarshal.GetReference(destination);
        if (Vector256.IsHardwareAccelerated && length >= Vector256<float>.Count)
        {
            var distanceVec = Vector256.Create(distance);
            var fillVec = Vector256.Create(fill);
            var zeroFloat = Vector256<float>.Zero;
            var zeroInt = Vector256<int>.Zero;
            var broken256 = Vector256<float>.Zero;
            for (; index <= length - Vector256<float>.Count; index += Vector256<float>.Count)
            {
                var c = Vector256.LoadUnsafe(ref countsRef, (nuint)index);
                broken256 |= Vector256.LessThan(c, zeroFloat) | ~Vector256.Equals(c, Vector256.Truncate(c));
                var countOk = Vector256.GreaterThanOrEqual(c, distanceVec);
                var availBytes = Vector64.LoadUnsafe(ref availRef, (nuint)index).ToVector128Unsafe();
                var availInt = Avx2.IsSupported
                    ? Avx2.ConvertToVector256Int32(availBytes)
                    : Vector256.WidenLower(Vector128.WidenLower(availBytes).ToVector256Unsafe()).AsInt32();
                var ok = countOk & Vector256.GreaterThan(availInt, zeroInt).AsSingle();
                Vector256.ConditionalSelect(ok, Vector256.LoadUnsafe(ref srcRef, (nuint)index), fillVec).StoreUnsafe(ref dstRef, (nuint)index);
            }

            if (broken256.ExtractMostSignificantBits() != 0u)
                return false;
        }

        if (MathBlockSimd.UseBlocks && index <= length - MathBlockSimd.BlockWidth)
        {
            var distanceVec = Vector128.Create(distance);
            var fillVec = Vector128.Create(fill);
            var zeroFloat = Vector128<float>.Zero;
            var zeroInt = Vector128<int>.Zero;
            var broken128 = Vector128<float>.Zero;
            for (; index <= length - MathBlockSimd.BlockWidth; index += MathBlockSimd.BlockWidth)
            {
                var c = Vector128.LoadUnsafe(ref countsRef, (nuint)index);
                broken128 |= Vector128.LessThan(c, zeroFloat) | ~Vector128.Equals(c, Vector128.Truncate(c));
                var countOk = Vector128.GreaterThanOrEqual(c, distanceVec);
                var availWord = MathBlockFlagBytes.Read<uint>(ref Unsafe.Add(ref availRef, index));
                var availBytes = Vector128.CreateScalarUnsafe(availWord).AsByte();
                var availInt = Sse41.IsSupported
                    ? Sse41.ConvertToVector128Int32(availBytes)
                    : Vector128.WidenLower(Vector128.WidenLower(availBytes)).AsInt32();
                var ok = countOk & Vector128.GreaterThan(availInt, zeroInt).AsSingle();
                Vector128.ConditionalSelect(ok, Vector128.LoadUnsafe(ref srcRef, (nuint)index), fillVec).StoreUnsafe(ref dstRef, (nuint)index);
            }

            if (broken128.ExtractMostSignificantBits() != 0u)
                return false;
        }

        for (; index < length; index++)
        {
            var c = counts[index];
            if (c < 0f || c != Math.Truncate(c))
                return false;
            destination[index] = c >= distance && available[index] ? source[index] : fill;
        }

        return true;
    }
}
