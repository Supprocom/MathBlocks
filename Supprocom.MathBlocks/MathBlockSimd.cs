using System.Runtime.CompilerServices;
using System.Runtime.InteropServices;
using System.Runtime.Intrinsics;
using System.Runtime.Intrinsics.X86;

namespace Supprocom.MathBlocks;

// Block loops over single-precision spans. Every operation here gives, element for element, exactly the value the scalar
// function gives. IEEE 754 addition, subtraction, multiplication, division and square root are correctly rounded per
// element whether done in a vector register or a scalar one, and the JIT does not contract a vector multiply and add
// into a fused multiply-add, so a packed result has the same bits as the scalar result. Minimum and maximum reproduce
// MathBlockPrimitives.Min and Max for operands that are not NaN: the columns of a row kernel hold finite numbers.
internal static class MathBlockSimd
{
    // The singles in one 128-bit block. Callers use blocks only where Vector128 is hardware accelerated.
    internal static int BlockWidth => Vector128<float>.Count;

    private const uint ExponentMask = 0x7f80_0000u;

    internal static bool UseBlocks => Vector128.IsHardwareAccelerated;

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    internal static bool AllFinite(ReadOnlySpan<float> values)
    {
        var index = 0;
        var length = values.Length;
        ref var source = ref MemoryMarshal.GetReference(values);
        if (Vector256.IsHardwareAccelerated && length >= Vector256<float>.Count)
        {
            var mask = Vector256.Create(ExponentMask);
            var missed = Vector256<uint>.Zero;
            for (; index <= length - Vector256<float>.Count; index += Vector256<float>.Count)
                missed |= Vector256.Equals(Vector256.LoadUnsafe(ref source, (nuint)index).AsUInt32() & mask, mask);
            if (missed != Vector256<uint>.Zero)
                return false;
        }

        if (UseBlocks && index <= length - BlockWidth)
        {
            var mask = Vector128.Create(ExponentMask);
            var missed = Vector128<uint>.Zero;
            for (; index <= length - BlockWidth; index += BlockWidth)
                missed |= Vector128.Equals(Vector128.LoadUnsafe(ref source, (nuint)index).AsUInt32() & mask, mask);
            if (missed != Vector128<uint>.Zero)
                return false;
        }

        for (; index < length; index++)
            if (!Math.IsFinite(values[index]))
                return false;
        return true;
    }

    // True when no element of the block is infinite or NaN.
    internal static bool BlockIsFinite(Vector128<float> block)
    {
        var mask = Vector128.Create(ExponentMask);
        return !Vector128.EqualsAny(Vector128.AsUInt32(block) & mask, mask);
    }

    // Minimum for operands that are not NaN: equal zeros give -0 if either is -0 (bitwise OR), matching Math.Min.
    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    internal static Vector128<float> MinimumWithoutNaN(Vector128<float> left, Vector128<float> right)
    {
        if (Sse.IsSupported)
            return Sse.Or(Sse.Min(left, right), Sse.Min(right, left));
        var tie = Vector128.AsSingle(Vector128.AsUInt32(left) | Vector128.AsUInt32(right));
        return Vector128.ConditionalSelect(
            Vector128.LessThan(left, right),
            left,
            Vector128.ConditionalSelect(Vector128.GreaterThan(left, right), right, tie));
    }

    // Maximum for operands that are not NaN: equal zeros give +0 unless both are -0 (bitwise AND), matching Math.Max.
    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    internal static Vector128<float> MaximumWithoutNaN(Vector128<float> left, Vector128<float> right)
    {
        if (Sse.IsSupported)
            return Sse.And(Sse.Max(left, right), Sse.Max(right, left));
        var tie = Vector128.AsSingle(Vector128.AsUInt32(left) & Vector128.AsUInt32(right));
        return Vector128.ConditionalSelect(
            Vector128.GreaterThan(left, right),
            left,
            Vector128.ConditionalSelect(Vector128.LessThan(left, right), right, tie));
    }

    // Minimum for operands that are not NaN: equal zeros give -0 if either is -0 (bitwise OR), matching Math.Min.
    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    internal static Vector256<float> MinimumWithoutNaN256(Vector256<float> left, Vector256<float> right)
    {
        if (Avx.IsSupported)
            return Avx.Or(Avx.Min(left, right), Avx.Min(right, left));
        var tie = Vector256.AsSingle(Vector256.AsUInt32(left) | Vector256.AsUInt32(right));
        return Vector256.ConditionalSelect(
            Vector256.LessThan(left, right),
            left,
            Vector256.ConditionalSelect(Vector256.GreaterThan(left, right), right, tie));
    }

    // Maximum for operands that are not NaN: equal zeros give +0 unless both are -0 (bitwise AND), matching Math.Max.
    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    internal static Vector256<float> MaximumWithoutNaN256(Vector256<float> left, Vector256<float> right)
    {
        if (Avx.IsSupported)
            return Avx.And(Avx.Max(left, right), Avx.Max(right, left));
        var tie = Vector256.AsSingle(Vector256.AsUInt32(left) & Vector256.AsUInt32(right));
        return Vector256.ConditionalSelect(
            Vector256.GreaterThan(left, right),
            left,
            Vector256.ConditionalSelect(Vector256.LessThan(left, right), right, tie));
    }

    internal static void Add(ReadOnlySpan<float> left, ReadOnlySpan<float> right, Span<float> result) =>
        Apply<AddOp, SpanRows>(left, new SpanRows(right), result);

    internal static void Subtract(ReadOnlySpan<float> left, ReadOnlySpan<float> right, Span<float> result) =>
        Apply<SubtractOp, SpanRows>(left, new SpanRows(right), result);

    internal static void Multiply(ReadOnlySpan<float> left, ReadOnlySpan<float> right, Span<float> result) =>
        Apply<MultiplyOp, SpanRows>(left, new SpanRows(right), result);

    internal static void Divide(ReadOnlySpan<float> left, ReadOnlySpan<float> right, Span<float> result) =>
        Apply<DivideOp, SpanRows>(left, new SpanRows(right), result);

    // value * scalar per element, in that operand order.
    internal static void Scale(ReadOnlySpan<float> values, float scalar, Span<float> result) =>
        Apply<MultiplyOp, ConstantRows>(values, new ConstantRows(scalar), result);

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    internal static void Square(ReadOnlySpan<float> values, Span<float> result)
    {
        var index = 0;
        var safeCount = Math.Min(values.Length, result.Length);
        ref var src = ref MemoryMarshal.GetReference(values);
        ref var dst = ref MemoryMarshal.GetReference(result);
        if (Vector256.IsHardwareAccelerated && safeCount >= Vector256<float>.Count)
        {
            for (; index <= safeCount - Vector256<float>.Count; index += Vector256<float>.Count)
                SquareOp.ApplyVector256(Vector256.LoadUnsafe(ref src, (nuint)index)).StoreUnsafe(ref dst, (nuint)index);
        }

        if (UseBlocks && index <= safeCount - BlockWidth)
        {
            for (; index <= safeCount - BlockWidth; index += BlockWidth)
                SquareOp.ApplyVector(Vector128.LoadUnsafe(ref src, (nuint)index)).StoreUnsafe(ref dst, (nuint)index);
        }

        for (; index < result.Length; index++)
            result[index] = SquareOp.ApplyScalar(values[index]);
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static void Apply<TOp, TRight>(ReadOnlySpan<float> left, TRight right, Span<float> result)
        where TOp : struct, IElementwiseBinaryOp
        where TRight : struct, IBlockRows, allows ref struct
    {
        var index = 0;
        var safeCount = Math.Min(left.Length, right.Available(result.Length));
        ref var leftRef = ref MemoryMarshal.GetReference(left);
        ref var dstRef = ref MemoryMarshal.GetReference(result);
        if (Vector256.IsHardwareAccelerated && safeCount >= Vector256<float>.Count)
        {
            for (; index <= safeCount - Vector256<float>.Count; index += Vector256<float>.Count)
                TOp.ApplyVector256(Vector256.LoadUnsafe(ref leftRef, (nuint)index), right.Load256((nuint)index)).StoreUnsafe(ref dstRef, (nuint)index);
        }

        if (UseBlocks && index <= safeCount - BlockWidth)
        {
            for (; index <= safeCount - BlockWidth; index += BlockWidth)
                TOp.ApplyVector(Vector128.LoadUnsafe(ref leftRef, (nuint)index), right.Load(index)).StoreUnsafe(ref dstRef, (nuint)index);
        }

        for (; index < result.Length; index++)
            result[index] = TOp.ApplyScalar(left[index], right[index]);
    }

    // The row kernel of a one-argument operation that has a block form.
    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    internal static bool Unary<TOp>(in MathBlockRowBlock block)
        where TOp : struct, IElementwiseUnaryOp
    {
        var first = block.First;
        return first.IsColumn
            ? Unary<TOp, SpanRows>(new SpanRows(first.Numbers), in block)
            : Unary<TOp, ConstantRows>(new ConstantRows(first.Number), in block);
    }

    // The row kernel of a two-argument operation that has a block form.
    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    internal static bool Binary<TOp>(in MathBlockRowBlock block)
        where TOp : struct, IElementwiseBinaryOp
    {
        var first = block.First;
        var second = block.Second;
        if (first.IsColumn)
        {
            return second.IsColumn
                ? Binary<TOp, SpanRows, SpanRows>(new SpanRows(first.Numbers), new SpanRows(second.Numbers), in block)
                : Binary<TOp, SpanRows, ConstantRows>(new SpanRows(first.Numbers), new ConstantRows(second.Number), in block);
        }

        return second.IsColumn
            ? Binary<TOp, ConstantRows, SpanRows>(new ConstantRows(first.Number), new SpanRows(second.Numbers), in block)
            : Binary<TOp, ConstantRows, ConstantRows>(new ConstantRows(first.Number), new ConstantRows(second.Number), in block);
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static bool Unary<TOp, TValues>(TValues values, in MathBlockRowBlock block)
        where TOp : struct, IElementwiseUnaryOp
        where TValues : struct, IBlockRows, allows ref struct
    {
        var numbers = block.Numbers;
        var flags = block.Flags;
        var isForm = block.IsForm;
        var fill = block.Fill;
        var count = block.Rows;
        var index = 0;
        var computed = true;
        if (!block.ArgumentsMayFail)
        {
            var safeCount = values.Available(OutputRows(numbers, flags));
            if (Vector256.IsHardwareAccelerated && safeCount >= Vector256<float>.Count)
            {
                if (!numbers.IsEmpty && flags.IsEmpty)
                {
                    computed = Unary256ValuesOnly<TOp, TValues>(values, numbers, isForm, fill, safeCount, out index);
                    if (index == count)
                        return computed;
                }
                else
                {
                    computed &= Unary256WithFlags<TOp, TValues>(values, numbers, flags, isForm, fill, safeCount, out index);
                }
            }

            if (UseBlocks && index <= safeCount - BlockWidth)
            {
                var fillBlock = Vector128.Create(fill);
                var filled = isForm ? Vector128<uint>.AllBitsSet : Vector128<uint>.Zero;
                var missed = Vector128<uint>.Zero;
                for (; index <= safeCount - BlockWidth; index += BlockWidth)
                    missed |= WriteBlock(TOp.ApplyVector(values.Load(index)), index, filled, fillBlock, numbers, flags);
                computed &= missed == Vector128<uint>.Zero;
            }
        }

        for (; index < count; index++)
            computed &= WriteRow(TOp.ApplyScalar(values[index]), index, isForm, fill, numbers, flags);
        return computed;
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization | MethodImplOptions.AggressiveInlining)]
    private static bool Unary256ValuesOnly<TOp, TValues>(
        TValues values,
        Span<float> numbers,
        bool isForm,
        float fill,
        int safeCount,
        out int index)
        where TOp : struct, IElementwiseUnaryOp
        where TValues : struct, IBlockRows, allows ref struct
    {
        ref var dst = ref MemoryMarshal.GetReference(numbers);
        var width = (nuint)Vector256<float>.Count;
        var pairWidth = width + width;
        var limit = (nuint)safeCount;
        nuint offset = 0;
        if (TOp.AlwaysFinite)
        {
            if (limit >= pairWidth)
            {
                var unrollEnd = limit - pairWidth;
                for (; offset <= unrollEnd; offset += pairWidth)
                {
                    TOp.ApplyVector256(values.Load256(offset)).StoreUnsafe(ref dst, offset);
                    TOp.ApplyVector256(values.Load256(offset + width)).StoreUnsafe(ref dst, offset + width);
                }
            }

            if (offset <= limit - width)
            {
                TOp.ApplyVector256(values.Load256(offset)).StoreUnsafe(ref dst, offset);
                offset += width;
            }

            index = (int)offset;
            return true;
        }

        var expMask = Vector256.Create(ExponentMask);
        var missed0 = Vector256<uint>.Zero;
        var missed1 = Vector256<uint>.Zero;
        if (limit >= pairWidth)
        {
            var unrollEnd = limit - pairWidth;
            for (; offset <= unrollEnd; offset += pairWidth)
            {
                var raw0 = TOp.ApplyVector256(values.Load256(offset));
                var raw1 = TOp.ApplyVector256(values.Load256(offset + width));
                missed0 |= Vector256.Equals(raw0.AsUInt32() & expMask, expMask);
                missed1 |= Vector256.Equals(raw1.AsUInt32() & expMask, expMask);
                raw0.StoreUnsafe(ref dst, offset);
                raw1.StoreUnsafe(ref dst, offset + width);
            }
        }

        if (offset <= limit - width)
        {
            var raw = TOp.ApplyVector256(values.Load256(offset));
            missed0 |= Vector256.Equals(raw.AsUInt32() & expMask, expMask);
            raw.StoreUnsafe(ref dst, offset);
            offset += width;
        }

        index = (int)offset;
        if ((missed0 | missed1) == Vector256<uint>.Zero)
            return true;
        if (isForm)
            FillNonFinite256(ref dst, offset, fill);
        return false;
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static bool Unary256WithFlags<TOp, TValues>(
        TValues values,
        Span<float> numbers,
        Span<bool> flags,
        bool isForm,
        float fill,
        int safeCount,
        out int index)
        where TOp : struct, IElementwiseUnaryOp
        where TValues : struct, IBlockRows, allows ref struct
    {
        index = 0;
        var expMask = Vector256.Create(ExponentMask);
        var missed = Vector256<uint>.Zero;
        ref var dstFlags = ref MemoryMarshal.GetReference(MemoryMarshal.AsBytes(flags));
        if (numbers.IsEmpty)
        {
            for (; index <= safeCount - Vector256<float>.Count; index += Vector256<float>.Count)
            {
                var raw = TOp.ApplyVector256(values.Load256((nuint)index));
                var missedLane = Vector256.Equals(raw.AsUInt32() & expMask, expMask);
                missed |= missedLane;
                WriteValidityFlags8(ref dstFlags, flags, index, ~missedLane);
            }
        }
        else
        {
            ref var dst = ref MemoryMarshal.GetReference(numbers);
            var fillBlock = Vector256.Create(fill);
            var filled = isForm ? Vector256<uint>.AllBitsSet : Vector256<uint>.Zero;
            for (; index <= safeCount - Vector256<float>.Count; index += Vector256<float>.Count)
            {
                var raw = TOp.ApplyVector256(values.Load256((nuint)index));
                var missedLane = Vector256.Equals(raw.AsUInt32() & expMask, expMask);
                missed |= missedLane;
                Vector256.ConditionalSelect((missedLane & filled).AsSingle(), fillBlock, raw).StoreUnsafe(ref dst, (nuint)index);
                WriteValidityFlags8(ref dstFlags, flags, index, ~missedLane);
            }
        }

        return missed == Vector256<uint>.Zero;
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static bool Binary<TOp, TLeft, TRight>(TLeft left, TRight right, in MathBlockRowBlock block)
        where TOp : struct, IElementwiseBinaryOp
        where TLeft : struct, IBlockRows, allows ref struct
        where TRight : struct, IBlockRows, allows ref struct
    {
        var numbers = block.Numbers;
        var flags = block.Flags;
        var isForm = block.IsForm;
        var fill = block.Fill;
        var count = block.Rows;
        var index = 0;
        var computed = true;
        if (!block.ArgumentsMayFail)
        {
            var safeCount = left.Available(right.Available(OutputRows(numbers, flags)));
            if (Vector256.IsHardwareAccelerated && safeCount >= Vector256<float>.Count)
            {
                if (!numbers.IsEmpty && flags.IsEmpty)
                {
                    computed = Binary256ValuesOnly<TOp, TLeft, TRight>(left, right, numbers, isForm, fill, safeCount, out index);
                    if (index == count)
                        return computed;
                }
                else
                {
                    computed &= Binary256WithFlags<TOp, TLeft, TRight>(left, right, numbers, flags, isForm, fill, safeCount, out index);
                }
            }

            if (UseBlocks && index <= safeCount - BlockWidth)
            {
                var fillBlock = Vector128.Create(fill);
                var filled = isForm ? Vector128<uint>.AllBitsSet : Vector128<uint>.Zero;
                var missed = Vector128<uint>.Zero;
                for (; index <= safeCount - BlockWidth; index += BlockWidth)
                    missed |= WriteBlock(TOp.ApplyVector(left.Load(index), right.Load(index)), index, filled, fillBlock, numbers, flags);
                computed &= missed == Vector128<uint>.Zero;
            }
        }

        for (; index < count; index++)
            computed &= WriteRow(TOp.ApplyScalar(left[index], right[index]), index, isForm, fill, numbers, flags);
        return computed;
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization | MethodImplOptions.AggressiveInlining)]
    private static bool Binary256ValuesOnly<TOp, TLeft, TRight>(
        TLeft left,
        TRight right,
        Span<float> numbers,
        bool isForm,
        float fill,
        int safeCount,
        out int index)
        where TOp : struct, IElementwiseBinaryOp
        where TLeft : struct, IBlockRows, allows ref struct
        where TRight : struct, IBlockRows, allows ref struct
    {
        ref var dst = ref MemoryMarshal.GetReference(numbers);
        var width = (nuint)Vector256<float>.Count;
        var pairWidth = width + width;
        var limit = (nuint)safeCount;
        nuint offset = 0;
        if (TOp.AlwaysFinite)
        {
            if (limit >= pairWidth)
            {
                var unrollEnd = limit - pairWidth;
                for (; offset <= unrollEnd; offset += pairWidth)
                {
                    var raw0 = TOp.ApplyVector256(left.Load256(offset), right.Load256(offset));
                    var raw1 = TOp.ApplyVector256(left.Load256(offset + width), right.Load256(offset + width));
                    raw0.StoreUnsafe(ref dst, offset);
                    raw1.StoreUnsafe(ref dst, offset + width);
                }
            }

            if (offset <= limit - width)
            {
                TOp.ApplyVector256(left.Load256(offset), right.Load256(offset)).StoreUnsafe(ref dst, offset);
                offset += width;
            }

            index = (int)offset;
            return true;
        }

        var expMask = Vector256.Create(ExponentMask);
        var missed0 = Vector256<uint>.Zero;
        var missed1 = Vector256<uint>.Zero;
        if (limit >= pairWidth)
        {
            var unrollEnd = limit - pairWidth;
            for (; offset <= unrollEnd; offset += pairWidth)
            {
                var raw0 = TOp.ApplyVector256(left.Load256(offset), right.Load256(offset));
                var raw1 = TOp.ApplyVector256(left.Load256(offset + width), right.Load256(offset + width));
                missed0 |= Vector256.Equals(raw0.AsUInt32() & expMask, expMask);
                missed1 |= Vector256.Equals(raw1.AsUInt32() & expMask, expMask);
                raw0.StoreUnsafe(ref dst, offset);
                raw1.StoreUnsafe(ref dst, offset + width);
            }
        }

        if (offset <= limit - width)
        {
            var raw = TOp.ApplyVector256(left.Load256(offset), right.Load256(offset));
            missed0 |= Vector256.Equals(raw.AsUInt32() & expMask, expMask);
            raw.StoreUnsafe(ref dst, offset);
            offset += width;
        }

        index = (int)offset;
        if ((missed0 | missed1) == Vector256<uint>.Zero)
            return true;
        if (isForm)
            FillNonFinite256(ref dst, offset, fill);
        return false;
    }

    [MethodImpl(MethodImplOptions.NoInlining | MethodImplOptions.AggressiveOptimization)]
    private static void FillNonFinite256(ref float dst, nuint count, float fill)
    {
        var width = (nuint)Vector256<float>.Count;
        var expMask = Vector256.Create(ExponentMask);
        var fillBlock = Vector256.Create(fill);
        for (nuint offset = 0; offset < count; offset += width)
        {
            var raw = Vector256.LoadUnsafe(ref dst, offset);
            var missedLane = Vector256.Equals(raw.AsUInt32() & expMask, expMask);
            Vector256.ConditionalSelect(missedLane.AsSingle(), fillBlock, raw).StoreUnsafe(ref dst, offset);
        }
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static bool Binary256WithFlags<TOp, TLeft, TRight>(
        TLeft left,
        TRight right,
        Span<float> numbers,
        Span<bool> flags,
        bool isForm,
        float fill,
        int safeCount,
        out int index)
        where TOp : struct, IElementwiseBinaryOp
        where TLeft : struct, IBlockRows, allows ref struct
        where TRight : struct, IBlockRows, allows ref struct
    {
        index = 0;
        var expMask = Vector256.Create(ExponentMask);
        var missed = Vector256<uint>.Zero;
        ref var dstFlags = ref MemoryMarshal.GetReference(MemoryMarshal.AsBytes(flags));
        if (numbers.IsEmpty)
        {
            for (; index <= safeCount - Vector256<float>.Count; index += Vector256<float>.Count)
            {
                var raw = TOp.ApplyVector256(left.Load256((nuint)index), right.Load256((nuint)index));
                var missedLane = Vector256.Equals(raw.AsUInt32() & expMask, expMask);
                missed |= missedLane;
                WriteValidityFlags8(ref dstFlags, flags, index, ~missedLane);
            }
        }
        else
        {
            ref var dst = ref MemoryMarshal.GetReference(numbers);
            var fillBlock = Vector256.Create(fill);
            var filled = isForm ? Vector256<uint>.AllBitsSet : Vector256<uint>.Zero;
            for (; index <= safeCount - Vector256<float>.Count; index += Vector256<float>.Count)
            {
                var raw = TOp.ApplyVector256(left.Load256((nuint)index), right.Load256((nuint)index));
                var missedLane = Vector256.Equals(raw.AsUInt32() & expMask, expMask);
                missed |= missedLane;
                Vector256.ConditionalSelect((missedLane & filled).AsSingle(), fillBlock, raw).StoreUnsafe(ref dst, (nuint)index);
                WriteValidityFlags8(ref dstFlags, flags, index, ~missedLane);
            }
        }

        return missed == Vector256<uint>.Zero;
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static int OutputRows(Span<float> numbers, Span<bool> flags)
    {
        if (numbers.IsEmpty)
            return flags.Length;
        if (flags.IsEmpty)
            return numbers.Length;
        return Math.Min(numbers.Length, flags.Length);
    }

    // Stores one block of results: in a form, a lane that is not finite takes the fill. Returns the mask of those lanes.
    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static Vector128<uint> WriteBlock(Vector128<float> raw, int index, Vector128<uint> filled, Vector128<float> fill, Span<float> numbers, Span<bool> flags)
    {
        var mask = Vector128.Create(ExponentMask);
        var missed = Vector128.Equals(raw.AsUInt32() & mask, mask);
        if (!numbers.IsEmpty)
            Vector128.ConditionalSelect((missed & filled).AsSingle(), fill, raw).StoreUnsafe(ref MemoryMarshal.GetReference(numbers), (nuint)index);
        if (!flags.IsEmpty)
            WriteValidityFlags4(flags, index, ~missed);
        return missed;
    }

    // Stores one row of results and returns whether the row is computed: its result is finite.
    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    internal static bool WriteRow(float raw, int index, bool isForm, float fill, Span<float> numbers, Span<bool> flags)
    {
        var finite = Math.IsFinite(raw);
        if (!numbers.IsEmpty)
            numbers[index] = finite || !isForm ? raw : fill;
        if (!flags.IsEmpty)
            flags[index] = finite;
        return finite;
    }

    // The row kernel of a comparison: one flag for each row.
    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    internal static bool Compare<TOp>(in MathBlockRowBlock block)
        where TOp : struct, IElementwiseComparisonOp
    {
        var first = block.First;
        var second = block.Second;
        var flags = block.Flags;
        var index = 0;
        if (first.IsColumn && second.IsColumn)
        {
            var leftNumbers = first.Numbers;
            var rightNumbers = second.Numbers;
            var safeCount = Math.Min(flags.Length, Math.Min(leftNumbers.Length, rightNumbers.Length));
            ref var leftRef = ref MemoryMarshal.GetReference(leftNumbers);
            ref var rightRef = ref MemoryMarshal.GetReference(rightNumbers);
            if (Vector256.IsHardwareAccelerated && safeCount >= Vector256<float>.Count)
            {
                ref var dstFlags = ref MemoryMarshal.GetReference(MemoryMarshal.AsBytes(flags));
                for (; index <= safeCount - Vector256<float>.Count; index += Vector256<float>.Count)
                {
                    var left = Vector256.LoadUnsafe(ref leftRef, (nuint)index);
                    var right = Vector256.LoadUnsafe(ref rightRef, (nuint)index);
                    WriteValidityFlags8(ref dstFlags, flags, index, TOp.ApplyVector256(left, right).AsUInt32());
                }
            }

            if (UseBlocks && index <= safeCount - BlockWidth)
            {
                for (; index <= safeCount - BlockWidth; index += BlockWidth)
                {
                    var left = Vector128.LoadUnsafe(ref leftRef, (nuint)index);
                    var right = Vector128.LoadUnsafe(ref rightRef, (nuint)index);
                    WriteValidityFlags4(flags, index, TOp.ApplyVector(left, right).AsUInt32());
                }
            }
        }

        for (; index < flags.Length; index++)
            flags[index] = TOp.ApplyScalar(first[index], second[index]);
        return true;
    }

    // The row kernel of a logic operation, on the flags as bytes. An operation with one argument reads it twice.
    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    internal static bool Logic<TOp>(in MathBlockRowBlock block)
        where TOp : struct, IElementwiseLogicOp
    {
        var left = block.First.Flags;
        var right = block.Second.Flags.IsEmpty ? left : block.Second.Flags;
        var flags = block.Flags;
        var index = 0;
        var leftBytes = MemoryMarshal.AsBytes(left);
        var rightBytes = MemoryMarshal.AsBytes(right);
        var bytes = MemoryMarshal.AsBytes(flags);
        var safeCount = Math.Min(bytes.Length, Math.Min(leftBytes.Length, rightBytes.Length));
        ref var leftRef = ref MemoryMarshal.GetReference(leftBytes);
        ref var rightRef = ref MemoryMarshal.GetReference(rightBytes);
        ref var dstRef = ref MemoryMarshal.GetReference(bytes);
        if (Vector256.IsHardwareAccelerated && safeCount >= Vector256<byte>.Count)
        {
            for (; index <= safeCount - Vector256<byte>.Count; index += Vector256<byte>.Count)
            {
                var value = TOp.ApplyVector256(
                    Vector256.LoadUnsafe(ref leftRef, (nuint)index),
                    Vector256.LoadUnsafe(ref rightRef, (nuint)index));
                value.StoreUnsafe(ref dstRef, (nuint)index);
            }
        }

        if (UseBlocks && index <= safeCount - Vector128<byte>.Count)
        {
            for (; index <= safeCount - Vector128<byte>.Count; index += Vector128<byte>.Count)
            {
                var value = TOp.ApplyVector(
                    Vector128.LoadUnsafe(ref leftRef, (nuint)index),
                    Vector128.LoadUnsafe(ref rightRef, (nuint)index));
                value.StoreUnsafe(ref dstRef, (nuint)index);
            }
        }

        for (; index < flags.Length; index++)
            flags[index] = TOp.ApplyScalar(left[index], right[index]);
        return true;
    }

    // The row kernel of a selection: the second argument where the flag of the first is set, and the third otherwise.
    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    internal static bool Select(in MathBlockRowBlock block)
    {
        var condition = block.First.Flags;
        var whenTrue = block.Second;
        var whenFalse = block.Third;
        var numbers = block.Numbers;
        var flags = block.Flags;
        var isForm = block.IsForm;
        var fill = block.Fill;
        var count = block.Rows;
        var index = 0;
        var computed = true;
        if (!block.ArgumentsMayFail && whenTrue.IsColumn && whenFalse.IsColumn)
        {
            var trueNumbers = whenTrue.Numbers;
            var falseNumbers = whenFalse.Numbers;
            var condBytes = MemoryMarshal.AsBytes(condition);
            var safeCount = Math.Min(OutputRows(numbers, flags), Math.Min(condBytes.Length, Math.Min(trueNumbers.Length, falseNumbers.Length)));
            if (Vector256.IsHardwareAccelerated && safeCount >= Vector256<float>.Count)
            {
                if (!numbers.IsEmpty && flags.IsEmpty)
                    computed &= Select256NumbersOnly(condBytes, trueNumbers, falseNumbers, numbers, isForm, fill, safeCount, out index);
                else
                    computed &= Select256WithFlags(condBytes, trueNumbers, falseNumbers, numbers, flags, isForm, fill, safeCount, out index);
            }

            if (UseBlocks && index <= safeCount - BlockWidth)
            {
                var fillBlock = Vector128.Create(fill);
                var filled = isForm ? Vector128<uint>.AllBitsSet : Vector128<uint>.Zero;
                var missed = Vector128<uint>.Zero;
                ref var trueRef = ref MemoryMarshal.GetReference(trueNumbers);
                ref var falseRef = ref MemoryMarshal.GetReference(falseNumbers);
                for (; index <= safeCount - BlockWidth; index += BlockWidth)
                {
                    var set = Vector128.Create(
                        condition[index] ? uint.MaxValue : 0u,
                        condition[index + 1] ? uint.MaxValue : 0u,
                        condition[index + 2] ? uint.MaxValue : 0u,
                        condition[index + 3] ? uint.MaxValue : 0u);
                    var raw = Vector128.ConditionalSelect(
                        set.AsSingle(),
                        Vector128.LoadUnsafe(ref trueRef, (nuint)index),
                        Vector128.LoadUnsafe(ref falseRef, (nuint)index));
                    missed |= WriteBlock(raw, index, filled, fillBlock, numbers, flags);
                }

                computed &= missed == Vector128<uint>.Zero;
            }
        }

        for (; index < count; index++)
            computed &= WriteRow(condition[index] ? whenTrue[index] : whenFalse[index], index, isForm, fill, numbers, flags);
        return computed;
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static Vector256<float> SelectMask256(ref byte conditionBytes, int index)
    {
        var cond8 = Vector64.LoadUnsafe(ref conditionBytes, (nuint)index);
        var cond16 = Vector128.WidenLower(cond8.ToVector128Unsafe());
        var cond32 = Vector256.WidenLower(cond16.ToVector256Unsafe()).AsInt32();
        return Vector256.GreaterThan(cond32, Vector256<int>.Zero).AsSingle();
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static bool Select256NumbersOnly(
        ReadOnlySpan<byte> condBytes,
        ReadOnlySpan<float> trueNumbers,
        ReadOnlySpan<float> falseNumbers,
        Span<float> numbers,
        bool isForm,
        float fill,
        int safeCount,
        out int index)
    {
        index = 0;
        ref var condRef = ref MemoryMarshal.GetReference(condBytes);
        ref var trueRef = ref MemoryMarshal.GetReference(trueNumbers);
        ref var falseRef = ref MemoryMarshal.GetReference(falseNumbers);
        ref var dst = ref MemoryMarshal.GetReference(numbers);
        var expMask = Vector256.Create(ExponentMask);
        var missed = Vector256<uint>.Zero;
        if (isForm)
        {
            var fillBlock = Vector256.Create(fill);
            for (; index <= safeCount - Vector256<float>.Count; index += Vector256<float>.Count)
            {
                var raw = Vector256.ConditionalSelect(
                    SelectMask256(ref condRef, index),
                    Vector256.LoadUnsafe(ref trueRef, (nuint)index),
                    Vector256.LoadUnsafe(ref falseRef, (nuint)index));
                var missedLane = Vector256.Equals(raw.AsUInt32() & expMask, expMask);
                missed |= missedLane;
                Vector256.ConditionalSelect(missedLane.AsSingle(), fillBlock, raw).StoreUnsafe(ref dst, (nuint)index);
            }
        }
        else
        {
            for (; index <= safeCount - Vector256<float>.Count; index += Vector256<float>.Count)
            {
                var raw = Vector256.ConditionalSelect(
                    SelectMask256(ref condRef, index),
                    Vector256.LoadUnsafe(ref trueRef, (nuint)index),
                    Vector256.LoadUnsafe(ref falseRef, (nuint)index));
                missed |= Vector256.Equals(raw.AsUInt32() & expMask, expMask);
                raw.StoreUnsafe(ref dst, (nuint)index);
            }
        }

        return missed == Vector256<uint>.Zero;
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static bool Select256WithFlags(
        ReadOnlySpan<byte> condBytes,
        ReadOnlySpan<float> trueNumbers,
        ReadOnlySpan<float> falseNumbers,
        Span<float> numbers,
        Span<bool> flags,
        bool isForm,
        float fill,
        int safeCount,
        out int index)
    {
        index = 0;
        ref var condRef = ref MemoryMarshal.GetReference(condBytes);
        ref var trueRef = ref MemoryMarshal.GetReference(trueNumbers);
        ref var falseRef = ref MemoryMarshal.GetReference(falseNumbers);
        ref var dstFlags = ref MemoryMarshal.GetReference(MemoryMarshal.AsBytes(flags));
        var expMask = Vector256.Create(ExponentMask);
        var missed = Vector256<uint>.Zero;
        if (numbers.IsEmpty)
        {
            for (; index <= safeCount - Vector256<float>.Count; index += Vector256<float>.Count)
            {
                var raw = Vector256.ConditionalSelect(
                    SelectMask256(ref condRef, index),
                    Vector256.LoadUnsafe(ref trueRef, (nuint)index),
                    Vector256.LoadUnsafe(ref falseRef, (nuint)index));
                var missedLane = Vector256.Equals(raw.AsUInt32() & expMask, expMask);
                missed |= missedLane;
                WriteValidityFlags8(ref dstFlags, flags, index, ~missedLane);
            }
        }
        else
        {
            ref var dst = ref MemoryMarshal.GetReference(numbers);
            var fillBlock = Vector256.Create(fill);
            var filled = isForm ? Vector256<uint>.AllBitsSet : Vector256<uint>.Zero;
            for (; index <= safeCount - Vector256<float>.Count; index += Vector256<float>.Count)
            {
                var raw = Vector256.ConditionalSelect(
                    SelectMask256(ref condRef, index),
                    Vector256.LoadUnsafe(ref trueRef, (nuint)index),
                    Vector256.LoadUnsafe(ref falseRef, (nuint)index));
                var missedLane = Vector256.Equals(raw.AsUInt32() & expMask, expMask);
                missed |= missedLane;
                Vector256.ConditionalSelect((missedLane & filled).AsSingle(), fillBlock, raw).StoreUnsafe(ref dst, (nuint)index);
                WriteValidityFlags8(ref dstFlags, flags, index, ~missedLane);
            }
        }

        return missed == Vector256<uint>.Zero;
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void WriteValidityFlags8(ref byte destination, Span<bool> rowValid, int index, Vector256<uint> finiteMask)
    {
        var bits = finiteMask.AsSingle().ExtractMostSignificantBits();
        if (BitConverter.IsLittleEndian)
        {
            var low = ((bits & 0xFu) * 0x0020_4081u) & 0x0101_0101u;
            var high = ((bits >> 4) * 0x0020_4081u) & 0x0101_0101u;
            Vector64.Create(low | ((ulong)high << 32)).AsByte().StoreUnsafe(ref destination, (nuint)index);
            return;
        }

        for (var lane = 0; lane < Vector256<float>.Count; lane++)
            rowValid[index + lane] = (bits & (1u << lane)) != 0u;
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void WriteValidityFlags4(Span<bool> rowValid, int index, Vector128<uint> finiteMask)
    {
        var bits = finiteMask.AsSingle().ExtractMostSignificantBits();
        if (BitConverter.IsLittleEndian)
        {
            var packed = (bits * 0x0020_4081u) & 0x0101_0101u;
            Unsafe.WriteUnaligned(ref MathBlockFlagBytes.Of(ref MemoryMarshal.GetReference(rowValid[index..])), packed);
            return;
        }

        rowValid[index] = (bits & 1u) != 0u;
        rowValid[index + 1] = (bits & 2u) != 0u;
        rowValid[index + 2] = (bits & 4u) != 0u;
        rowValid[index + 3] = (bits & 8u) != 0u;
    }

    // The scaled domain: a value x with |x| below TinyLimit is held as x * 2^149, which is an integer count of the smallest subnormal (2^-149).
    internal static readonly float TinyLimit = BitConverter.Int32BitsToSingle((127 - 100) << 23);

    // The IEEE single bit patterns of 2^-100, the sign bit, one exponent unit (the smallest normal), and 2^23.
    private static readonly uint
        TinyLimitBits = BitConverter.SingleToUInt32Bits(TinyLimit),
        TinyLimitMinusOne = TinyLimitBits - (uint)MathBlockSampleSizes.Single,
        SignBit = BitConverter.SingleToUInt32Bits(-MathBlockBounds.UnitMaximum) ^ BitConverter.SingleToUInt32Bits(MathBlockBounds.UnitMaximum),
        ExponentOne = BitConverter.SingleToUInt32Bits(MathBlockBounds.UnitMaximum) - BitConverter.SingleToUInt32Bits(MathBlockBounds.UnitMaximum / MathBlockSampleSizes.Pair);
    private const uint ScaleExponent = 149u << 23;
    private const uint TwoToThe23Bits = 0x4b00_0000u;
    private const uint MantissaMask = 0x007F_FFFFu;
    private static readonly float TwoToThe23 =
        MathBlockBounds.UnitMaximum / (float.BitIncrement(MathBlockBounds.UnitMaximum) - MathBlockBounds.UnitMaximum);

    // Adds value to a running prefix sum (never -0.0f) without hardware subnormal assists, preserving exact IEEE-754 binary32 bits.
    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    internal static float AddTinySafe(float sum, float value)
    {
        var sumAbs = BitConverter.SingleToUInt32Bits(sum) & ~SignBit;
        var valAbs = BitConverter.SingleToUInt32Bits(value) & ~SignBit;
        if (sumAbs - 1u >= TinyLimitMinusOne && valAbs - 1u >= TinyLimitMinusOne)
            return sum + value;
        if (sumAbs < TinyLimitBits && valAbs < TinyLimitBits)
            return ScaleDown(ScaleUp(sum) + ScaleUp(value));
        if (valAbs < ExponentOne)
            return sum + 0f;
        if (sumAbs < ExponentOne)
            return 0f + value;
        return sum + value;
    }

    // Subtracts two prefix values (neither -0.0f) without hardware subnormal assists, preserving exact IEEE-754 binary32 bits.
    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    internal static float SubtractTinySafe(float after, float before)
    {
        var afterAbs = BitConverter.SingleToUInt32Bits(after) & ~SignBit;
        var beforeAbs = BitConverter.SingleToUInt32Bits(before) & ~SignBit;
        if (afterAbs - 1u >= TinyLimitMinusOne && beforeAbs - 1u >= TinyLimitMinusOne)
            return after - before;
        if (afterAbs < TinyLimitBits && beforeAbs < TinyLimitBits)
            return ScaleDown(ScaleUp(after) - ScaleUp(before));
        if (beforeAbs < ExponentOne)
            return after - 0f;
        if (afterAbs < ExponentOne)
            return 0f - before;
        return after - before;
    }

    // Four-lane SIMD prefix subtraction without hardware subnormal assists across pure or mixed subnormal/normal lanes.
    // Fully inlined so caller SIMD loops remain leaf functions without volatile XMM register spills across calls.
    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    internal static Vector128<float> SubtractTinySafe(Vector128<float> after, Vector128<float> before)
    {
        var signMask = Vector128.Create(0x7fff_ffff);
        var maxInt = Vector128.Create(int.MaxValue);
        var shiftedExpOne = Vector128.Create(int.MinValue + (int)ExponentOne - 1);
        var shiftedTiny = Vector128.Create(int.MinValue + (int)TinyLimitBits - 1);
        var afterAbs = after.AsInt32() & signMask;
        var beforeAbs = before.AsInt32() & signMask;
        var aShift = afterAbs + maxInt;
        var bShift = beforeAbs + maxInt;
        var assistMask = Vector128.LessThan(aShift, shiftedExpOne)
            | Vector128.LessThan(bShift, shiftedExpOne)
            | (Vector128.LessThan(aShift, shiftedTiny) & Vector128.LessThan(bShift, shiftedTiny));
        if (assistMask == Vector128<int>.Zero)
            return after - before;

        var tinyVec = Vector128.Create((int)TinyLimitBits);
        var bothTiny = Vector128.LessThan(afterAbs, tinyVec) & Vector128.LessThan(beforeAbs, tinyVec);
        if (bothTiny == Vector128<int>.AllBitsSet)
            return ScaleDown(ScaleUp(after) - ScaleUp(before));

        var expOneVec = Vector128.Create((int)ExponentOne);
        var flushAfter = ~bothTiny & Vector128.LessThan(afterAbs, expOneVec);
        var flushBefore = ~bothTiny & Vector128.LessThan(beforeAbs, expOneVec);
        var flushedAfter = (after.AsInt32() & ~flushAfter).AsSingle();
        var flushedBefore = (before.AsInt32() & ~flushBefore).AsSingle();
        var mask = bothTiny.AsSingle();
        var safeAfter = Vector128.ConditionalSelect(mask, ScaleUp(after & mask), flushedAfter);
        var safeBefore = Vector128.ConditionalSelect(mask, ScaleUp(before & mask), flushedBefore);
        var rawDiff = safeAfter - safeBefore;
        return Vector128.ConditionalSelect(mask, ScaleDown(rawDiff), rawDiff);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    internal static float ScaleUp(float value)
    {
        var bits = BitConverter.SingleToUInt32Bits(value);
        var sign = bits & SignBit;
        var magnitude = bits ^ sign;
        var scaled = magnitude < ExponentOne
            ? (float)(int)magnitude
            : BitConverter.UInt32BitsToSingle(magnitude + ScaleExponent);
        return BitConverter.UInt32BitsToSingle(BitConverter.SingleToUInt32Bits(scaled) | sign);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    internal static Vector128<float> ScaleUp(Vector128<float> value)
    {
        var bits = value.AsUInt32();
        var sign = bits & Vector128.Create(SignBit);
        var magnitude = bits ^ sign;
        var subnormal = Vector128.LessThan(magnitude.AsInt32(), Vector128.Create((int)ExponentOne)).AsSingle();
        var fromSubnormal = (magnitude | Vector128.Create(TwoToThe23Bits)).AsSingle() - Vector128.Create(TwoToThe23);
        var fromNormal = (magnitude + Vector128.Create(ScaleExponent)).AsSingle();
        return (Vector128.ConditionalSelect(subnormal, fromSubnormal, fromNormal).AsUInt32() | sign).AsSingle();
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    internal static float ScaleDown(float value)
    {
        var bits = BitConverter.SingleToUInt32Bits(value);
        var sign = bits & SignBit;
        var magnitude = BitConverter.UInt32BitsToSingle(bits ^ sign);
        var scaled = magnitude < TwoToThe23
            ? (uint)(int)magnitude
            : BitConverter.SingleToUInt32Bits(magnitude) - ScaleExponent;
        return BitConverter.UInt32BitsToSingle(scaled | sign);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    internal static Vector128<float> ScaleDown(Vector128<float> value)
    {
        var bits = value.AsUInt32();
        var sign = bits & Vector128.Create(SignBit);
        var magnitude = (bits ^ sign).AsSingle();
        var large = Vector128.GreaterThanOrEqual(magnitude, Vector128.Create(TwoToThe23)).AsUInt32();
        var fromInteger = (magnitude + Vector128.Create(TwoToThe23)).AsUInt32() & Vector128.Create(MantissaMask);
        var fromLarge = magnitude.AsUInt32() - Vector128.Create(ScaleExponent);
        return (Vector128.ConditionalSelect(large, fromLarge, fromInteger) | sign).AsSingle();
    }

    private interface IBlockRows
    {
        float this[int row] { get; }

        // The number of rows available, capped at requested.
        int Available(int requested);

        // The BlockWidth rows that start at row.
        Vector128<float> Load(int row);

        // The 256-bit block of rows that start at row.
        Vector256<float> Load256(nuint row);
    }

    private readonly ref struct SpanRows(ReadOnlySpan<float> values) : IBlockRows
    {
        private readonly ReadOnlySpan<float> _values = values;

        public float this[int row]
        {
            [MethodImpl(MethodImplOptions.AggressiveInlining)]
            get => _values[row];
        }

        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public int Available(int requested) => Math.Min(_values.Length, requested);

        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public Vector128<float> Load(int row) => Vector128.LoadUnsafe(ref MemoryMarshal.GetReference(_values), (nuint)row);

        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public Vector256<float> Load256(nuint row) => Vector256.LoadUnsafe(ref MemoryMarshal.GetReference(_values), row);
    }

    [StructLayout(LayoutKind.Auto)]
    private readonly struct ConstantRows(float value) : IBlockRows
    {
        private readonly float _value = value;
        private readonly Vector256<float> _wideBlock = Vector256.Create(value);

        public float this[int row]
        {
            [MethodImpl(MethodImplOptions.AggressiveInlining)]
            get => _value;
        }

        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public int Available(int requested) => requested;

        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public Vector128<float> Load(int row) => _wideBlock.GetLower();

        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public Vector256<float> Load256(nuint row) => _wideBlock;
    }

    internal interface IElementwiseUnaryOp
    {
        static abstract bool AlwaysFinite { get; }
        static abstract Vector256<float> ApplyVector256(Vector256<float> value);
        static abstract Vector128<float> ApplyVector(Vector128<float> value);
        static abstract float ApplyScalar(float value);
    }

    internal interface IElementwiseBinaryOp
    {
        static abstract bool AlwaysFinite { get; }
        static abstract Vector256<float> ApplyVector256(Vector256<float> left, Vector256<float> right);
        static abstract Vector128<float> ApplyVector(Vector128<float> left, Vector128<float> right);
        static abstract float ApplyScalar(float left, float right);
    }

    internal readonly struct AbsoluteOp : IElementwiseUnaryOp
    {
        public static bool AlwaysFinite => true;
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static Vector256<float> ApplyVector256(Vector256<float> value) => Vector256.Abs(value);
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static Vector128<float> ApplyVector(Vector128<float> value) => Vector128.Abs(value);
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static float ApplyScalar(float value) => Math.Abs(value);
    }

    internal readonly struct NegateOp : IElementwiseUnaryOp
    {
        public static bool AlwaysFinite => true;
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static Vector256<float> ApplyVector256(Vector256<float> value) => -value;
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static Vector128<float> ApplyVector(Vector128<float> value) => -value;
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static float ApplyScalar(float value) => -value;
    }

    internal readonly struct PositivePartOp : IElementwiseUnaryOp
    {
        public static bool AlwaysFinite => true;
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static Vector256<float> ApplyVector256(Vector256<float> value) =>
            Avx.IsSupported ? Avx.Max(value, Vector256<float>.Zero) : MaximumWithoutNaN256(value, Vector256<float>.Zero);
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static Vector128<float> ApplyVector(Vector128<float> value) =>
            Sse.IsSupported ? Sse.Max(value, Vector128<float>.Zero) : MaximumWithoutNaN(value, Vector128<float>.Zero);
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static float ApplyScalar(float value) => Math.Max(value, 0f);
    }

    internal readonly struct ReciprocalOp : IElementwiseUnaryOp
    {
        public static bool AlwaysFinite => false;
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static Vector256<float> ApplyVector256(Vector256<float> value) => Vector256.Create(1f) / value;
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static Vector128<float> ApplyVector(Vector128<float> value) => Vector128.Create(1f) / value;
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static float ApplyScalar(float value) => 1f / value;
    }

    internal readonly struct SquareOp : IElementwiseUnaryOp
    {
        public static bool AlwaysFinite => false;
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static Vector256<float> ApplyVector256(Vector256<float> value) => value * value;
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static Vector128<float> ApplyVector(Vector128<float> value) => value * value;
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static float ApplyScalar(float value) => value * value;
    }

    internal readonly struct SquareRootOp : IElementwiseUnaryOp
    {
        public static bool AlwaysFinite => false;
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static Vector256<float> ApplyVector256(Vector256<float> value) => Vector256.Sqrt(value);
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static Vector128<float> ApplyVector(Vector128<float> value) => Vector128.Sqrt(value);
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static float ApplyScalar(float value) => Math.Sqrt(value);
    }

    internal readonly struct AddOp : IElementwiseBinaryOp
    {
        public static bool AlwaysFinite => false;
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static Vector256<float> ApplyVector256(Vector256<float> left, Vector256<float> right) => left + right;
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static Vector128<float> ApplyVector(Vector128<float> left, Vector128<float> right) => left + right;
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static float ApplyScalar(float left, float right) => left + right;
    }

    internal readonly struct SubtractOp : IElementwiseBinaryOp
    {
        public static bool AlwaysFinite => false;
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static Vector256<float> ApplyVector256(Vector256<float> left, Vector256<float> right) => left - right;
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static Vector128<float> ApplyVector(Vector128<float> left, Vector128<float> right) => left - right;
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static float ApplyScalar(float left, float right) => left - right;
    }

    internal readonly struct MultiplyOp : IElementwiseBinaryOp
    {
        public static bool AlwaysFinite => false;
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static Vector256<float> ApplyVector256(Vector256<float> left, Vector256<float> right) => left * right;
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static Vector128<float> ApplyVector(Vector128<float> left, Vector128<float> right) => left * right;
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static float ApplyScalar(float left, float right) => left * right;
    }

    internal readonly struct DivideOp : IElementwiseBinaryOp
    {
        public static bool AlwaysFinite => false;
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static Vector256<float> ApplyVector256(Vector256<float> left, Vector256<float> right) => left / right;
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static Vector128<float> ApplyVector(Vector128<float> left, Vector128<float> right) => left / right;
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static float ApplyScalar(float left, float right) => left / right;
    }

    internal readonly struct MinimumOp : IElementwiseBinaryOp
    {
        public static bool AlwaysFinite => true;
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static Vector256<float> ApplyVector256(Vector256<float> left, Vector256<float> right) => MinimumWithoutNaN256(left, right);
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static Vector128<float> ApplyVector(Vector128<float> left, Vector128<float> right) => MinimumWithoutNaN(left, right);
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static float ApplyScalar(float left, float right) => Math.Min(left, right);
    }

    internal readonly struct MaximumOp : IElementwiseBinaryOp
    {
        public static bool AlwaysFinite => true;
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static Vector256<float> ApplyVector256(Vector256<float> left, Vector256<float> right) => MaximumWithoutNaN256(left, right);
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static Vector128<float> ApplyVector(Vector128<float> left, Vector128<float> right) => MaximumWithoutNaN(left, right);
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static float ApplyScalar(float left, float right) => Math.Max(left, right);
    }

    internal interface IElementwiseComparisonOp
    {
        static abstract Vector256<float> ApplyVector256(Vector256<float> left, Vector256<float> right);
        static abstract Vector128<float> ApplyVector(Vector128<float> left, Vector128<float> right);
        static abstract bool ApplyScalar(float left, float right);
    }

    // Flags are bytes that hold 0 or 1.
    internal interface IElementwiseLogicOp
    {
        static abstract Vector256<byte> ApplyVector256(Vector256<byte> left, Vector256<byte> right);
        static abstract Vector128<byte> ApplyVector(Vector128<byte> left, Vector128<byte> right);
        static abstract bool ApplyScalar(bool left, bool right);
    }

    internal readonly struct EqualOp : IElementwiseComparisonOp
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static Vector256<float> ApplyVector256(Vector256<float> left, Vector256<float> right) => Vector256.Equals(left, right);
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static Vector128<float> ApplyVector(Vector128<float> left, Vector128<float> right) => Vector128.Equals(left, right);
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static bool ApplyScalar(float left, float right) => left == right;
    }

    internal readonly struct LessThanOp : IElementwiseComparisonOp
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static Vector256<float> ApplyVector256(Vector256<float> left, Vector256<float> right) => Vector256.LessThan(left, right);
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static Vector128<float> ApplyVector(Vector128<float> left, Vector128<float> right) => Vector128.LessThan(left, right);
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static bool ApplyScalar(float left, float right) => left < right;
    }

    internal readonly struct GreaterThanOp : IElementwiseComparisonOp
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static Vector256<float> ApplyVector256(Vector256<float> left, Vector256<float> right) => Vector256.GreaterThan(left, right);
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static Vector128<float> ApplyVector(Vector128<float> left, Vector128<float> right) => Vector128.GreaterThan(left, right);
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static bool ApplyScalar(float left, float right) => left > right;
    }

    internal readonly struct AndOp : IElementwiseLogicOp
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static Vector256<byte> ApplyVector256(Vector256<byte> left, Vector256<byte> right) => left & right;
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static Vector128<byte> ApplyVector(Vector128<byte> left, Vector128<byte> right) => left & right;
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static bool ApplyScalar(bool left, bool right) => left && right;
    }

    internal readonly struct OrOp : IElementwiseLogicOp
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static Vector256<byte> ApplyVector256(Vector256<byte> left, Vector256<byte> right) => left | right;
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static Vector128<byte> ApplyVector(Vector128<byte> left, Vector128<byte> right) => left | right;
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static bool ApplyScalar(bool left, bool right) => left || right;
    }

    internal readonly struct XorOp : IElementwiseLogicOp
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static Vector256<byte> ApplyVector256(Vector256<byte> left, Vector256<byte> right) => left ^ right;
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static Vector128<byte> ApplyVector(Vector128<byte> left, Vector128<byte> right) => left ^ right;
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static bool ApplyScalar(bool left, bool right) => left != right;
    }

    internal readonly struct NotOp : IElementwiseLogicOp
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static Vector256<byte> ApplyVector256(Vector256<byte> left, Vector256<byte> right) => left ^ Vector256.Create((byte)1);
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static Vector128<byte> ApplyVector(Vector128<byte> left, Vector128<byte> right) => left ^ Vector128.Create((byte)1);
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static bool ApplyScalar(bool left, bool right) => !left;
    }
}
