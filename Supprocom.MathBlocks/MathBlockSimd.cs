using System.Runtime.CompilerServices;
using System.Runtime.InteropServices;
using System.Runtime.Intrinsics;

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
        if (UseBlocks && values.Length >= BlockWidth)
        {
            var mask = Vector128.Create(ExponentMask);
            for (; index <= values.Length - BlockWidth; index += BlockWidth)
            {
                var bits = Vector128.AsUInt32(Vector128.Create<float>(values[index..]));
                if (Vector128.EqualsAny(bits & mask, mask))
                    return false;
            }
        }

        for (; index < values.Length; index++)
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
        var tie = Vector128.AsSingle(Vector128.AsUInt32(left) & Vector128.AsUInt32(right));
        return Vector128.ConditionalSelect(
            Vector128.GreaterThan(left, right),
            left,
            Vector128.ConditionalSelect(Vector128.LessThan(left, right), right, tie));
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
        for (; UseBlocks && index <= result.Length - BlockWidth; index += BlockWidth)
            SquareOp.ApplyVector(Vector128.Create<float>(values[index..])).CopyTo(result[index..]);
        for (; index < result.Length; index++)
            result[index] = SquareOp.ApplyScalar(values[index]);
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static void Apply<TOp, TRight>(ReadOnlySpan<float> left, TRight right, Span<float> result)
        where TOp : struct, IElementwiseBinaryOp
        where TRight : struct, IBlockRows, allows ref struct
    {
        var index = 0;
        for (; UseBlocks && index <= result.Length - BlockWidth; index += BlockWidth)
            TOp.ApplyVector(Vector128.Create<float>(left[index..]), right.Load(index)).CopyTo(result[index..]);
        for (; index < result.Length; index++)
            result[index] = TOp.ApplyScalar(left[index], right[index]);
    }

    // The row kernel of a one-argument operation that has a block form.
    internal static bool Unary<TOp>(in MathBlockRowBlock block)
        where TOp : struct, IElementwiseUnaryOp
    {
        var first = block.First;
        return first.IsColumn
            ? Unary<TOp, SpanRows>(new SpanRows(first.Numbers), in block)
            : Unary<TOp, ConstantRows>(new ConstantRows(first.Number), in block);
    }

    // The row kernel of a two-argument operation that has a block form.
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
        if (UseBlocks && count >= BlockWidth && !block.ArgumentsMayFail)
        {
            var fillBlock = Vector128.Create(fill);
            var filled = isForm ? Vector128<uint>.AllBitsSet : Vector128<uint>.Zero;
            var missed = Vector128<uint>.Zero;
            for (; index <= count - BlockWidth; index += BlockWidth)
                missed |= WriteBlock(TOp.ApplyVector(values.Load(index)), index, filled, fillBlock, numbers, flags);
            computed = missed == Vector128<uint>.Zero;
        }

        for (; index < count; index++)
            computed &= WriteRow(TOp.ApplyScalar(values[index]), index, isForm, fill, numbers, flags);
        return computed;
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
        if (UseBlocks && count >= BlockWidth && !block.ArgumentsMayFail)
        {
            var fillBlock = Vector128.Create(fill);
            var filled = isForm ? Vector128<uint>.AllBitsSet : Vector128<uint>.Zero;
            var missed = Vector128<uint>.Zero;
            for (; index <= count - BlockWidth; index += BlockWidth)
                missed |= WriteBlock(TOp.ApplyVector(left.Load(index), right.Load(index)), index, filled, fillBlock, numbers, flags);
            computed = missed == Vector128<uint>.Zero;
        }

        for (; index < count; index++)
            computed &= WriteRow(TOp.ApplyScalar(left[index], right[index]), index, isForm, fill, numbers, flags);
        return computed;
    }

    // Stores one block of results: in a form, a lane that is not finite takes the fill. Returns the mask of those lanes.
    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static Vector128<uint> WriteBlock(Vector128<float> raw, int index, Vector128<uint> filled, Vector128<float> fill, Span<float> numbers, Span<bool> flags)
    {
        var mask = Vector128.Create(ExponentMask);
        var missed = Vector128.Equals(raw.AsUInt32() & mask, mask);
        if (!numbers.IsEmpty)
            Vector128.ConditionalSelect((missed & filled).AsSingle(), fill, raw).CopyTo(numbers[index..]);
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
        if (UseBlocks && first.IsColumn && second.IsColumn)
        {
            for (; index <= flags.Length - BlockWidth; index += BlockWidth)
            {
                var left = Vector128.Create<float>(first.Numbers[index..]);
                var right = Vector128.Create<float>(second.Numbers[index..]);
                WriteValidityFlags4(flags, index, TOp.ApplyVector(left, right).AsUInt32());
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
        for (; UseBlocks && index <= flags.Length - Vector128<byte>.Count; index += Vector128<byte>.Count)
            TOp.ApplyVector(Vector128.Create<byte>(leftBytes[index..]), Vector128.Create<byte>(rightBytes[index..])).CopyTo(bytes[index..]);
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
        if (UseBlocks && count >= BlockWidth && !block.ArgumentsMayFail && whenTrue.IsColumn && whenFalse.IsColumn)
        {
            var fillBlock = Vector128.Create(fill);
            var filled = isForm ? Vector128<uint>.AllBitsSet : Vector128<uint>.Zero;
            var missed = Vector128<uint>.Zero;
            for (; index <= count - BlockWidth; index += BlockWidth)
            {
                var set = Vector128.Create(
                    condition[index] ? uint.MaxValue : 0u,
                    condition[index + 1] ? uint.MaxValue : 0u,
                    condition[index + 2] ? uint.MaxValue : 0u,
                    condition[index + 3] ? uint.MaxValue : 0u);
                var raw = Vector128.ConditionalSelect(
                    set.AsSingle(),
                    Vector128.Create<float>(whenTrue.Numbers[index..]),
                    Vector128.Create<float>(whenFalse.Numbers[index..]));
                missed |= WriteBlock(raw, index, filled, fillBlock, numbers, flags);
            }

            computed = missed == Vector128<uint>.Zero;
        }

        for (; index < count; index++)
            computed &= WriteRow(condition[index] ? whenTrue[index] : whenFalse[index], index, isForm, fill, numbers, flags);
        return computed;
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

    // UGG override: UGG7001
    // Why: the IEEE single bit patterns of 2^-100 and of the sign.
    private const uint
        TinyLimitBits = (127u - 100u) << 23,
        TinyLimitMinusOne = TinyLimitBits - 1u,
        SignBit = 0x8000_0000u;
    // UGG override: UGG7001
    // Why: one unit of the IEEE single exponent field: the bits of the smallest normal value.
    private const uint ExponentOne = 1u << 23;
    private const uint ScaleExponent = 149u << 23;
    private const uint TwoToThe23Bits = 0x4b00_0000u;
    private const uint MantissaMask = 0x007F_FFFFu;
    // UGG override: UGG7001
    // Why: 2^23, from which every IEEE single is an integer.
    private const float TwoToThe23 = 8388608f;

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

        // The BlockWidth rows that start at row.
        Vector128<float> Load(int row);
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
        public Vector128<float> Load(int row) => Vector128.Create<float>(_values[row..]);
    }

    [StructLayout(LayoutKind.Auto)]
    private readonly struct ConstantRows(float value) : IBlockRows
    {
        private readonly float _value = value;
        private readonly Vector128<float> _block = Vector128.Create(value);

        public float this[int row]
        {
            [MethodImpl(MethodImplOptions.AggressiveInlining)]
            get => _value;
        }

        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public Vector128<float> Load(int row) => _block;
    }

    internal interface IElementwiseUnaryOp
    {
        static abstract Vector128<float> ApplyVector(Vector128<float> value);
        static abstract float ApplyScalar(float value);
    }

    internal interface IElementwiseBinaryOp
    {
        static abstract Vector128<float> ApplyVector(Vector128<float> left, Vector128<float> right);
        static abstract float ApplyScalar(float left, float right);
    }

    internal readonly struct AbsoluteOp : IElementwiseUnaryOp
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static Vector128<float> ApplyVector(Vector128<float> value) => Vector128.Abs(value);
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static float ApplyScalar(float value) => Math.Abs(value);
    }

    internal readonly struct NegateOp : IElementwiseUnaryOp
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static Vector128<float> ApplyVector(Vector128<float> value) => -value;
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static float ApplyScalar(float value) => -value;
    }

    internal readonly struct PositivePartOp : IElementwiseUnaryOp
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static Vector128<float> ApplyVector(Vector128<float> value) => MaximumWithoutNaN(value, Vector128<float>.Zero);
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static float ApplyScalar(float value) => Math.Max(value, 0f);
    }

    internal readonly struct ReciprocalOp : IElementwiseUnaryOp
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static Vector128<float> ApplyVector(Vector128<float> value) => Vector128.Create(1f) / value;
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static float ApplyScalar(float value) => 1f / value;
    }

    internal readonly struct SquareOp : IElementwiseUnaryOp
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static Vector128<float> ApplyVector(Vector128<float> value) => value * value;
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static float ApplyScalar(float value) => value * value;
    }

    internal readonly struct SquareRootOp : IElementwiseUnaryOp
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static Vector128<float> ApplyVector(Vector128<float> value) => Vector128.Sqrt(value);
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static float ApplyScalar(float value) => Math.Sqrt(value);
    }

    internal readonly struct AddOp : IElementwiseBinaryOp
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static Vector128<float> ApplyVector(Vector128<float> left, Vector128<float> right) => left + right;
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static float ApplyScalar(float left, float right) => left + right;
    }

    internal readonly struct SubtractOp : IElementwiseBinaryOp
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static Vector128<float> ApplyVector(Vector128<float> left, Vector128<float> right) => left - right;
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static float ApplyScalar(float left, float right) => left - right;
    }

    internal readonly struct MultiplyOp : IElementwiseBinaryOp
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static Vector128<float> ApplyVector(Vector128<float> left, Vector128<float> right) => left * right;
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static float ApplyScalar(float left, float right) => left * right;
    }

    internal readonly struct DivideOp : IElementwiseBinaryOp
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static Vector128<float> ApplyVector(Vector128<float> left, Vector128<float> right) => left / right;
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static float ApplyScalar(float left, float right) => left / right;
    }

    internal readonly struct MinimumOp : IElementwiseBinaryOp
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static Vector128<float> ApplyVector(Vector128<float> left, Vector128<float> right) => MinimumWithoutNaN(left, right);
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static float ApplyScalar(float left, float right) => Math.Min(left, right);
    }

    internal readonly struct MaximumOp : IElementwiseBinaryOp
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static Vector128<float> ApplyVector(Vector128<float> left, Vector128<float> right) => MaximumWithoutNaN(left, right);
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static float ApplyScalar(float left, float right) => Math.Max(left, right);
    }

    internal interface IElementwiseComparisonOp
    {
        static abstract Vector128<float> ApplyVector(Vector128<float> left, Vector128<float> right);
        static abstract bool ApplyScalar(float left, float right);
    }

    // Flags are bytes that hold 0 or 1.
    internal interface IElementwiseLogicOp
    {
        static abstract Vector128<byte> ApplyVector(Vector128<byte> left, Vector128<byte> right);
        static abstract bool ApplyScalar(bool left, bool right);
    }

    internal readonly struct EqualOp : IElementwiseComparisonOp
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static Vector128<float> ApplyVector(Vector128<float> left, Vector128<float> right) => Vector128.Equals(left, right);
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static bool ApplyScalar(float left, float right) => left == right;
    }

    internal readonly struct LessThanOp : IElementwiseComparisonOp
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static Vector128<float> ApplyVector(Vector128<float> left, Vector128<float> right) => Vector128.LessThan(left, right);
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static bool ApplyScalar(float left, float right) => left < right;
    }

    internal readonly struct GreaterThanOp : IElementwiseComparisonOp
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static Vector128<float> ApplyVector(Vector128<float> left, Vector128<float> right) => Vector128.GreaterThan(left, right);
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static bool ApplyScalar(float left, float right) => left > right;
    }

    internal readonly struct AndOp : IElementwiseLogicOp
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static Vector128<byte> ApplyVector(Vector128<byte> left, Vector128<byte> right) => left & right;
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static bool ApplyScalar(bool left, bool right) => left && right;
    }

    internal readonly struct OrOp : IElementwiseLogicOp
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static Vector128<byte> ApplyVector(Vector128<byte> left, Vector128<byte> right) => left | right;
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static bool ApplyScalar(bool left, bool right) => left || right;
    }

    internal readonly struct XorOp : IElementwiseLogicOp
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static Vector128<byte> ApplyVector(Vector128<byte> left, Vector128<byte> right) => left ^ right;
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static bool ApplyScalar(bool left, bool right) => left != right;
    }

    internal readonly struct NotOp : IElementwiseLogicOp
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static Vector128<byte> ApplyVector(Vector128<byte> left, Vector128<byte> right) => left ^ Vector128.Create((byte)1);
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static bool ApplyScalar(bool left, bool right) => !left;
    }
}
