using System.Runtime.CompilerServices;
using System.Runtime.InteropServices;
using System.Runtime.Intrinsics;

namespace Supprocom.MathBlocks;

// Block loops over single-precision spans. Every operation here gives, element for element, exactly the value the scalar
// function gives. IEEE 754 addition, subtraction, multiplication, division and square root are correctly rounded per
// element whether done in a vector register or a scalar one, and the JIT does not contract a vector multiply and add
// into a fused multiply-add, so a packed result has the same bits as the scalar result. Minimum and maximum reproduce
// MathBlockPrimitives.Min and Max for operands that are not NaN, see the callers' precondition.
internal static class MathBlockSimd
{
    // The singles in one 128-bit block. Callers use blocks only where Vector128 is hardware accelerated.
    internal static int BlockWidth => Vector128<float>.Count;

    // UGG override: UGG7001
    // Why: the exponent field of IEEE single; C# has no constant expression that takes it from the type.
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

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    internal static void Add(ReadOnlySpan<float> left, ReadOnlySpan<float> right, Span<float> result)
    {
        var index = 0;
        for (; UseBlocks && index <= result.Length - BlockWidth; index += BlockWidth)
            (Vector128.Create<float>(left[index..]) + Vector128.Create<float>(right[index..])).CopyTo(result[index..]);
        for (; index < result.Length; index++)
            result[index] = left[index] + right[index];
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    internal static void Subtract(ReadOnlySpan<float> left, ReadOnlySpan<float> right, Span<float> result)
    {
        var index = 0;
        for (; UseBlocks && index <= result.Length - BlockWidth; index += BlockWidth)
            (Vector128.Create<float>(left[index..]) - Vector128.Create<float>(right[index..])).CopyTo(result[index..]);
        for (; index < result.Length; index++)
            result[index] = left[index] - right[index];
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    internal static void Multiply(ReadOnlySpan<float> left, ReadOnlySpan<float> right, Span<float> result)
    {
        var index = 0;
        for (; UseBlocks && index <= result.Length - BlockWidth; index += BlockWidth)
            (Vector128.Create<float>(left[index..]) * Vector128.Create<float>(right[index..])).CopyTo(result[index..]);
        for (; index < result.Length; index++)
            result[index] = left[index] * right[index];
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    internal static void Divide(ReadOnlySpan<float> left, ReadOnlySpan<float> right, Span<float> result)
    {
        var index = 0;
        for (; UseBlocks && index <= result.Length - BlockWidth; index += BlockWidth)
            (Vector128.Create<float>(left[index..]) / Vector128.Create<float>(right[index..])).CopyTo(result[index..]);
        for (; index < result.Length; index++)
            result[index] = left[index] / right[index];
    }

    // value * scalar per element, in that operand order.
    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    internal static void Scale(ReadOnlySpan<float> values, float scalar, Span<float> result)
    {
        var index = 0;
        var multiplier = Vector128.Create(scalar);
        for (; UseBlocks && index <= result.Length - BlockWidth; index += BlockWidth)
            (Vector128.Create<float>(values[index..]) * multiplier).CopyTo(result[index..]);
        for (; index < result.Length; index++)
            result[index] = values[index] * scalar;
    }

    // value + scalar per element, in that operand order.
    internal static void AddScalar(ReadOnlySpan<float> values, float scalar, Span<float> result)
    {
        var index = 0;
        var addend = Vector128.Create(scalar);
        for (; UseBlocks && index <= result.Length - BlockWidth; index += BlockWidth)
            (Vector128.Create<float>(values[index..]) + addend).CopyTo(result[index..]);
        for (; index < result.Length; index++)
            result[index] = values[index] + scalar;
    }

    internal static void Absolute(ReadOnlySpan<float> values, Span<float> result)
    {
        var index = 0;
        for (; UseBlocks && index <= result.Length - BlockWidth; index += BlockWidth)
            Vector128.Abs(Vector128.Create<float>(values[index..])).CopyTo(result[index..]);
        for (; index < result.Length; index++)
            result[index] = Math.Abs(values[index]);
    }

    internal static void PositivePart(ReadOnlySpan<float> values, Span<float> result)
    {
        var index = 0;
        var zero = Vector128<float>.Zero;
        for (; UseBlocks && index <= result.Length - BlockWidth; index += BlockWidth)
            MaximumWithoutNaN(Vector128.Create<float>(values[index..]), zero).CopyTo(result[index..]);
        for (; index < result.Length; index++)
            result[index] = Math.Max(values[index], 0f);
    }

    internal static void Square(ReadOnlySpan<float> values, Span<float> result)
    {
        var index = 0;
        for (; UseBlocks && index <= result.Length - BlockWidth; index += BlockWidth)
        {
            var block = Vector128.Create<float>(values[index..]);
            (block * block).CopyTo(result[index..]);
        }

        for (; index < result.Length; index++)
        {
            var value = values[index];
            result[index] = value * value;
        }
    }

    internal static void SquareRoot(ReadOnlySpan<float> values, Span<float> result)
    {
        var index = 0;
        for (; UseBlocks && index <= result.Length - BlockWidth; index += BlockWidth)
            Vector128.Sqrt(Vector128.Create<float>(values[index..])).CopyTo(result[index..]);
        for (; index < result.Length; index++)
            result[index] = Math.Sqrt(values[index]);
    }

    // Specialized 4-lane Vector128 elementwise evaluators for the 12 exact IEEE / min / max scalar twins, covering
    // Values, Validity (1f / 0f), and ValuesWithFlags (float output + bool rowValid).
    internal static bool TryGetElementwiseUnary(string sourceIdentity, out Action<ReadOnlySpan<float>, float, bool, Span<float>, Span<bool>>? kernel)
    {
        kernel = sourceIdentity switch
        {
            "scalar.absolute@1" => static (x, fill, validityOnly, output, flags) => RunElementwiseUnary<AbsoluteOp>(x, fill, validityOnly, output, flags),
            "scalar.negate@1" => static (x, fill, validityOnly, output, flags) => RunElementwiseUnary<NegateOp>(x, fill, validityOnly, output, flags),
            "scalar.positive-part@1" => static (x, fill, validityOnly, output, flags) => RunElementwiseUnary<PositivePartOp>(x, fill, validityOnly, output, flags),
            "scalar.reciprocal@1" => static (x, fill, validityOnly, output, flags) => RunElementwiseUnary<ReciprocalOp>(x, fill, validityOnly, output, flags),
            "scalar.square@1" => static (x, fill, validityOnly, output, flags) => RunElementwiseUnary<SquareOp>(x, fill, validityOnly, output, flags),
            "scalar.square-root@1" => static (x, fill, validityOnly, output, flags) => RunElementwiseUnary<SquareRootOp>(x, fill, validityOnly, output, flags),
            _ => null
        };
        return kernel is not null;
    }

    internal static bool TryGetElementwiseBinary(
        string sourceIdentity,
        out Action<ReadOnlySpan<float>, float, bool, ReadOnlySpan<float>, float, bool, float, bool, Span<float>, Span<bool>>? kernel)
    {
        kernel = sourceIdentity switch
        {
            "scalar.add@1" => static (l, lc, lv, r, rc, rv, fill, vo, o, f) => RunElementwiseBinary<AddOp>(l, lc, lv, r, rc, rv, fill, vo, o, f),
            "scalar.subtract@1" => static (l, lc, lv, r, rc, rv, fill, vo, o, f) => RunElementwiseBinary<SubtractOp>(l, lc, lv, r, rc, rv, fill, vo, o, f),
            "scalar.multiply@1" => static (l, lc, lv, r, rc, rv, fill, vo, o, f) => RunElementwiseBinary<MultiplyOp>(l, lc, lv, r, rc, rv, fill, vo, o, f),
            "scalar.divide@1" => static (l, lc, lv, r, rc, rv, fill, vo, o, f) => RunElementwiseBinary<DivideOp>(l, lc, lv, r, rc, rv, fill, vo, o, f),
            "scalar.minimum@1" => static (l, lc, lv, r, rc, rv, fill, vo, o, f) => RunElementwiseBinary<MinimumOp>(l, lc, lv, r, rc, rv, fill, vo, o, f),
            "scalar.maximum@1" => static (l, lc, lv, r, rc, rv, fill, vo, o, f) => RunElementwiseBinary<MaximumOp>(l, lc, lv, r, rc, rv, fill, vo, o, f),
            _ => null
        };
        return kernel is not null;
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static void RunElementwiseUnary<TOp>(
        ReadOnlySpan<float> values,
        float fill,
        bool validityOnly,
        Span<float> output,
        Span<bool> rowValid)
        where TOp : struct, IElementwiseUnaryOp
    {
        var count = output.Length;
        var index = 0;
        if (UseBlocks && count >= BlockWidth)
        {
            var mask = Vector128.Create(ExponentMask);
            var fillVec = Vector128.Create(fill);
            var oneVec = Vector128.Create(1f);
            if (validityOnly)
            {
                for (; index <= count - BlockWidth; index += BlockWidth)
                {
                    var raw = TOp.ApplyVector(Vector128.Create<float>(values[index..]));
                    var finite = ~Vector128.Equals(raw.AsUInt32() & mask, mask);
                    Vector128.ConditionalSelect(finite.AsSingle(), oneVec, Vector128<float>.Zero).CopyTo(output[index..]);
                }
            }
            else if (rowValid.IsEmpty)
            {
                for (; index <= count - BlockWidth; index += BlockWidth)
                {
                    var raw = TOp.ApplyVector(Vector128.Create<float>(values[index..]));
                    var finite = ~Vector128.Equals(raw.AsUInt32() & mask, mask);
                    Vector128.ConditionalSelect(finite.AsSingle(), raw, fillVec).CopyTo(output[index..]);
                }
            }
            else
            {
                for (; index <= count - BlockWidth; index += BlockWidth)
                {
                    var raw = TOp.ApplyVector(Vector128.Create<float>(values[index..]));
                    var finite = ~Vector128.Equals(raw.AsUInt32() & mask, mask);
                    Vector128.ConditionalSelect(finite.AsSingle(), raw, fillVec).CopyTo(output[index..]);
                    WriteValidityFlags4(rowValid, index, finite);
                }
            }
        }

        for (; index < count; index++)
            WriteScalarTail(output, rowValid, index, TOp.ApplyScalar(values[index]), fill, validityOnly);
    }

    private static void RunElementwiseBinary<TOp>(
        ReadOnlySpan<float> left,
        float leftConstant,
        bool leftIsVector,
        ReadOnlySpan<float> right,
        float rightConstant,
        bool rightIsVector,
        float fill,
        bool validityOnly,
        Span<float> output,
        Span<bool> rowValid)
        where TOp : struct, IElementwiseBinaryOp
    {
        if (leftIsVector && rightIsVector)
        {
            RunBinaryVectorVector<TOp>(left, right, fill, validityOnly, output, rowValid);
            return;
        }

        if (leftIsVector)
        {
            RunBinaryVectorScalar<TOp>(left, rightConstant, fill, validityOnly, output, rowValid);
            return;
        }

        RunBinaryScalarVector<TOp>(leftConstant, right, fill, validityOnly, output, rowValid);
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static void RunBinaryVectorVector<TOp>(
        ReadOnlySpan<float> left,
        ReadOnlySpan<float> right,
        float fill,
        bool validityOnly,
        Span<float> output,
        Span<bool> rowValid)
        where TOp : struct, IElementwiseBinaryOp
    {
        var count = output.Length;
        var index = 0;
        if (UseBlocks && count >= BlockWidth)
        {
            var mask = Vector128.Create(ExponentMask);
            var fillVec = Vector128.Create(fill);
            var oneVec = Vector128.Create(1f);
            var withFlags = !rowValid.IsEmpty;
            for (; index <= count - BlockWidth; index += BlockWidth)
            {
                var raw = TOp.ApplyVector(Vector128.Create<float>(left[index..]), Vector128.Create<float>(right[index..]));
                var finite = ~Vector128.Equals(raw.AsUInt32() & mask, mask);
                if (validityOnly)
                {
                    Vector128.ConditionalSelect(finite.AsSingle(), oneVec, Vector128<float>.Zero).CopyTo(output[index..]);
                }
                else
                {
                    Vector128.ConditionalSelect(finite.AsSingle(), raw, fillVec).CopyTo(output[index..]);
                    if (withFlags)
                        WriteValidityFlags4(rowValid, index, finite);
                }
            }
        }

        for (; index < count; index++)
            WriteScalarTail(output, rowValid, index, TOp.ApplyScalar(left[index], right[index]), fill, validityOnly);
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static void RunBinaryVectorScalar<TOp>(
        ReadOnlySpan<float> left,
        float rightConstant,
        float fill,
        bool validityOnly,
        Span<float> output,
        Span<bool> rowValid)
        where TOp : struct, IElementwiseBinaryOp
    {
        var count = output.Length;
        var index = 0;
        if (UseBlocks && count >= BlockWidth)
        {
            var mask = Vector128.Create(ExponentMask);
            var fillVec = Vector128.Create(fill);
            var oneVec = Vector128.Create(1f);
            var rightVec = Vector128.Create(rightConstant);
            var withFlags = !rowValid.IsEmpty;
            for (; index <= count - BlockWidth; index += BlockWidth)
            {
                var raw = TOp.ApplyVector(Vector128.Create<float>(left[index..]), rightVec);
                var finite = ~Vector128.Equals(raw.AsUInt32() & mask, mask);
                if (validityOnly)
                {
                    Vector128.ConditionalSelect(finite.AsSingle(), oneVec, Vector128<float>.Zero).CopyTo(output[index..]);
                }
                else
                {
                    Vector128.ConditionalSelect(finite.AsSingle(), raw, fillVec).CopyTo(output[index..]);
                    if (withFlags)
                        WriteValidityFlags4(rowValid, index, finite);
                }
            }
        }

        for (; index < count; index++)
            WriteScalarTail(output, rowValid, index, TOp.ApplyScalar(left[index], rightConstant), fill, validityOnly);
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static void RunBinaryScalarVector<TOp>(
        float leftConstant,
        ReadOnlySpan<float> right,
        float fill,
        bool validityOnly,
        Span<float> output,
        Span<bool> rowValid)
        where TOp : struct, IElementwiseBinaryOp
    {
        var count = output.Length;
        var index = 0;
        if (UseBlocks && count >= BlockWidth)
        {
            var mask = Vector128.Create(ExponentMask);
            var fillVec = Vector128.Create(fill);
            var oneVec = Vector128.Create(1f);
            var leftVec = Vector128.Create(leftConstant);
            var withFlags = !rowValid.IsEmpty;
            for (; index <= count - BlockWidth; index += BlockWidth)
            {
                var raw = TOp.ApplyVector(leftVec, Vector128.Create<float>(right[index..]));
                var finite = ~Vector128.Equals(raw.AsUInt32() & mask, mask);
                if (validityOnly)
                {
                    Vector128.ConditionalSelect(finite.AsSingle(), oneVec, Vector128<float>.Zero).CopyTo(output[index..]);
                }
                else
                {
                    Vector128.ConditionalSelect(finite.AsSingle(), raw, fillVec).CopyTo(output[index..]);
                    if (withFlags)
                        WriteValidityFlags4(rowValid, index, finite);
                }
            }
        }

        for (; index < count; index++)
            WriteScalarTail(output, rowValid, index, TOp.ApplyScalar(leftConstant, right[index]), fill, validityOnly);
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

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void WriteScalarTail(Span<float> output, Span<bool> rowValid, int index, float raw, float fill, bool validityOnly)
    {
        var finite = Math.IsFinite(raw);
        if (validityOnly)
        {
            output[index] = finite ? 1f : 0f;
            return;
        }

        output[index] = finite ? raw : fill;
        if (!rowValid.IsEmpty)
            rowValid[index] = finite;
    }

    // The scaled domain: a value x with |x| below TinyLimit is held as x * 2^149, which is an integer count of the smallest subnormal (2^-149).
    internal static readonly float TinyLimit = BitConverter.Int32BitsToSingle((127 - 100) << 23);

    private const uint TinyLimitBits = (127u - 100u) << 23;
    private const uint TinyLimitMinusOne = TinyLimitBits - 1u;
    private const uint SignBit = 0x8000_0000u;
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

    private interface IElementwiseUnaryOp
    {
        static abstract Vector128<float> ApplyVector(Vector128<float> value);
        static abstract float ApplyScalar(float value);
    }

    private interface IElementwiseBinaryOp
    {
        static abstract Vector128<float> ApplyVector(Vector128<float> left, Vector128<float> right);
        static abstract float ApplyScalar(float left, float right);
    }

    private readonly struct AbsoluteOp : IElementwiseUnaryOp
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static Vector128<float> ApplyVector(Vector128<float> value) => Vector128.Abs(value);
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static float ApplyScalar(float value) => Math.Abs(value);
    }

    private readonly struct NegateOp : IElementwiseUnaryOp
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static Vector128<float> ApplyVector(Vector128<float> value) => -value;
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static float ApplyScalar(float value) => -value;
    }

    private readonly struct PositivePartOp : IElementwiseUnaryOp
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static Vector128<float> ApplyVector(Vector128<float> value) => MaximumWithoutNaN(value, Vector128<float>.Zero);
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static float ApplyScalar(float value) => Math.Max(value, 0f);
    }

    private readonly struct ReciprocalOp : IElementwiseUnaryOp
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static Vector128<float> ApplyVector(Vector128<float> value) => Vector128.Create(1f) / value;
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static float ApplyScalar(float value) => 1f / value;
    }

    private readonly struct SquareOp : IElementwiseUnaryOp
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static Vector128<float> ApplyVector(Vector128<float> value) => value * value;
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static float ApplyScalar(float value) => value * value;
    }

    private readonly struct SquareRootOp : IElementwiseUnaryOp
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static Vector128<float> ApplyVector(Vector128<float> value) => Vector128.Sqrt(value);
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static float ApplyScalar(float value) => Math.Sqrt(value);
    }

    private readonly struct AddOp : IElementwiseBinaryOp
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static Vector128<float> ApplyVector(Vector128<float> left, Vector128<float> right) => left + right;
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static float ApplyScalar(float left, float right) => left + right;
    }

    private readonly struct SubtractOp : IElementwiseBinaryOp
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static Vector128<float> ApplyVector(Vector128<float> left, Vector128<float> right) => left - right;
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static float ApplyScalar(float left, float right) => left - right;
    }

    private readonly struct MultiplyOp : IElementwiseBinaryOp
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static Vector128<float> ApplyVector(Vector128<float> left, Vector128<float> right) => left * right;
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static float ApplyScalar(float left, float right) => left * right;
    }

    private readonly struct DivideOp : IElementwiseBinaryOp
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static Vector128<float> ApplyVector(Vector128<float> left, Vector128<float> right) => left / right;
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static float ApplyScalar(float left, float right) => left / right;
    }

    private readonly struct MinimumOp : IElementwiseBinaryOp
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static Vector128<float> ApplyVector(Vector128<float> left, Vector128<float> right) => MinimumWithoutNaN(left, right);
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static float ApplyScalar(float left, float right) => Math.Min(left, right);
    }

    private readonly struct MaximumOp : IElementwiseBinaryOp
    {
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static Vector128<float> ApplyVector(Vector128<float> left, Vector128<float> right) => MaximumWithoutNaN(left, right);
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        public static float ApplyScalar(float left, float right) => Math.Max(left, right);
    }
}
