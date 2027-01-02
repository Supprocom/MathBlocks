using System.Runtime.CompilerServices;
using System.Runtime.Intrinsics;
using System.Runtime.Intrinsics.X86;

namespace Supprocom.MathBlocks;

// L1-cache-friendly Vector256<float> row kernels for MathBlockBatchEvaluator.
// Every kernel preserves exact IEEE 754 / MathBlocks bits on finite rows and writes quiet NaN (0x7fc00000)
// whenever any input operand or the computed result is non-finite.
internal static unsafe class MathBlockBatchRowKernels
{
    internal static uint ExponentMask => MathBlockBits32.ExponentMask;

    internal static float QuietNaN => MathBlockPrimitives.NaN;

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    internal static int PopCount(ulong word)
    {
        var count = 0;
        if (Popcnt.X64.IsSupported)
        {
            count = (int)Popcnt.X64.PopCount(word);
        }
        else
        {
            var unit = (ulong)MathBlockSampleSizes.Single;
            while (word != 0UL)
            {
                word &= word - unit;
                count++;
            }
        }

        return count;
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    internal static Vector256<uint> FiniteMask(Vector256<float> value)
    {
        var mask = Vector256.Create(ExponentMask);
        return ~Vector256.Equals(Vector256.AsUInt32(value) & mask, mask);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    internal static Vector256<float> SelectFinite(Vector256<uint> finiteMask, Vector256<float> value) =>
        Vector256.ConditionalSelect(Vector256.AsSingle(finiteMask), value, Vector256.Create(QuietNaN));

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    internal static void CopyColumnBlock(ReadOnlySpan<float> column, int startRow, int length, int lag, Span<float> dst)
    {
        var invalidPrefix = lag > startRow ? MathBlockPrimitives.Min(length, lag - startRow) : 0;
        if (invalidPrefix > 0)
            dst[..invalidPrefix].Fill(QuietNaN);

        var copyLength = length - invalidPrefix;
        if (copyLength > 0)
            SanitizeCopy(column.Slice(startRow + invalidPrefix - lag, copyLength), dst.Slice(invalidPrefix, copyLength));
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    internal static void FillConstant(float value, Span<float> dst) =>
        dst.Fill(float.IsFinite(value) ? value : QuietNaN);

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    internal static void SanitizeCopy(ReadOnlySpan<float> src, Span<float> dst)
    {
        var index = 0;
        var lanes = Vector256<float>.Count;
        if (Vector256.IsHardwareAccelerated && src.Length >= lanes)
        {
            fixed (float* pSrc = src)
            fixed (float* pDst = dst)
            {
                var limit = src.Length - lanes;
                for (; index <= limit; index += lanes)
                {
                    var v = Vector256.Load(pSrc + index);
                    Vector256.Store(SelectFinite(FiniteMask(v), v), pDst + index);
                }
            }
        }

        for (; index < src.Length; index++)
        {
            var value = src[index];
            dst[index] = float.IsFinite(value) ? value : QuietNaN;
        }
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    internal static void ExecuteRowOp(
        MathBlockBatchOpCode opCode,
        MathBlockRowKernel? catalogKernel,
        int catalogArity,
        float constant,
        ReadOnlySpan<float> first,
        ReadOnlySpan<float> second,
        ReadOnlySpan<float> third,
        Span<float> dst)
    {
        if (!TryExecuteUnaryOp(opCode, constant, first, dst))
            ExecuteMultiOperandOp(opCode, catalogKernel, catalogArity, first, second, third, dst);
    }

    private static bool TryExecuteUnaryOp(MathBlockBatchOpCode opCode, float constant, ReadOnlySpan<float> first, Span<float> dst)
    {
        switch (opCode)
        {
            case MathBlockBatchOpCode.RowAbsolute:
                RunUnary<AbsoluteOp>(first, dst);
                return true;
            case MathBlockBatchOpCode.RowNegate:
                RunUnary<NegateOp>(first, dst);
                return true;
            case MathBlockBatchOpCode.RowPositivePart:
                RunUnary<PositivePartOp>(first, dst);
                return true;
            case MathBlockBatchOpCode.RowReciprocal:
                RunUnary<ReciprocalOp>(first, dst);
                return true;
            case MathBlockBatchOpCode.RowSign:
                RunUnary<SignOp>(first, dst);
                return true;
            case MathBlockBatchOpCode.RowSquare:
                RunUnary<SquareOp>(first, dst);
                return true;
            case MathBlockBatchOpCode.RowSquareRoot:
                RunUnary<SquareRootOp>(first, dst);
                return true;
            case MathBlockBatchOpCode.RowExponential:
                RunScalarUnary<ExponentialOp>(first, dst);
                return true;
            case MathBlockBatchOpCode.RowNaturalLogarithm:
                RunScalarUnary<NaturalLogarithmOp>(first, dst);
                return true;
            case MathBlockBatchOpCode.RowAddScalar:
                RunBinaryScalar<AddOp>(first, constant, dst);
                return true;
            case MathBlockBatchOpCode.RowScale:
                RunBinaryScalar<MultiplyOp>(first, constant, dst);
                return true;
            case MathBlockBatchOpCode.RowPowerScalar:
                RunPowerScalar(first, constant, dst);
                return true;
            case MathBlockBatchOpCode.RowBooleanNot:
                RunBooleanNot(first, dst);
                return true;
            default:
                return false;
        }
    }

    private static void ExecuteMultiOperandOp(
        MathBlockBatchOpCode opCode,
        MathBlockRowKernel? catalogKernel,
        int catalogArity,
        ReadOnlySpan<float> first,
        ReadOnlySpan<float> second,
        ReadOnlySpan<float> third,
        Span<float> dst)
    {
        switch (opCode)
        {
            case MathBlockBatchOpCode.RowAdd:
                RunBinary<AddOp>(first, second, dst);
                break;
            case MathBlockBatchOpCode.RowSubtract:
                RunBinary<SubtractOp>(first, second, dst);
                break;
            case MathBlockBatchOpCode.RowMultiply:
                RunBinary<MultiplyOp>(first, second, dst);
                break;
            case MathBlockBatchOpCode.RowDivide:
                RunBinary<DivideOp>(first, second, dst);
                break;
            case MathBlockBatchOpCode.RowMinimum:
                RunBinary<MinimumOp>(first, second, dst);
                break;
            case MathBlockBatchOpCode.RowMaximum:
                RunBinary<MaximumOp>(first, second, dst);
                break;
            case MathBlockBatchOpCode.RowPower:
                RunPower(first, second, dst);
                break;
            case MathBlockBatchOpCode.RowEqual:
                RunCompare<EqualOp>(first, second, dst);
                break;
            case MathBlockBatchOpCode.RowLessThan:
                RunCompare<LessThanOp>(first, second, dst);
                break;
            case MathBlockBatchOpCode.RowGreaterThan:
                RunCompare<GreaterThanOp>(first, second, dst);
                break;
            case MathBlockBatchOpCode.RowSelect:
                RunSelect(first, second, third, dst);
                break;
            case MathBlockBatchOpCode.RowBooleanAnd:
                RunBooleanBinary<AndOp>(first, second, dst);
                break;
            case MathBlockBatchOpCode.RowBooleanOr:
                RunBooleanBinary<OrOp>(first, second, dst);
                break;
            case MathBlockBatchOpCode.RowBooleanXor:
                RunBooleanBinary<XorOp>(first, second, dst);
                break;
            case MathBlockBatchOpCode.RowCatalogElementwise:
                RunCatalogElementwise(catalogKernel, catalogArity, first, second, third, dst);
                break;
            default:
                throw new ArgumentOutOfRangeException(nameof(opCode), $"OpCode '{opCode}' is not a row operation.");
        }
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static void RunUnary<TOp>(ReadOnlySpan<float> src, Span<float> dst)
        where TOp : struct, IUnaryVecOp
    {
        var index = 0;
        var lanes = Vector256<float>.Count;
        if (Vector256.IsHardwareAccelerated && src.Length >= lanes)
        {
            fixed (float* pSrc = src)
            fixed (float* pDst = dst)
            {
                var limit = src.Length - lanes;
                for (; index <= limit; index += lanes)
                {
                    var a = Vector256.Load(pSrc + index);
                    var r = TOp.ApplyVector(a);
                    var valid = FiniteMask(a) & FiniteMask(r);
                    Vector256.Store(SelectFinite(valid, r), pDst + index);
                }
            }
        }

        for (; index < src.Length; index++)
        {
            var a = src[index];
            var r = TOp.ApplyScalar(a);
            dst[index] = float.IsFinite(a) && float.IsFinite(r) ? r : QuietNaN;
        }
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static void RunBinary<TOp>(ReadOnlySpan<float> left, ReadOnlySpan<float> right, Span<float> dst)
        where TOp : struct, IBinaryVecOp
    {
        var index = 0;
        var lanes = Vector256<float>.Count;
        if (Vector256.IsHardwareAccelerated && dst.Length >= lanes)
        {
            fixed (float* pLeft = left)
            fixed (float* pRight = right)
            fixed (float* pDst = dst)
            {
                var limit = dst.Length - lanes;
                for (; index <= limit; index += lanes)
                {
                    var a = Vector256.Load(pLeft + index);
                    var b = Vector256.Load(pRight + index);
                    var r = TOp.ApplyVector(a, b);
                    var valid = FiniteMask(a) & FiniteMask(b) & FiniteMask(r);
                    Vector256.Store(SelectFinite(valid, r), pDst + index);
                }
            }
        }

        for (; index < dst.Length; index++)
        {
            var a = left[index];
            var b = right[index];
            var r = TOp.ApplyScalar(a, b);
            dst[index] = float.IsFinite(a) && float.IsFinite(b) && float.IsFinite(r) ? r : QuietNaN;
        }
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static void RunBinaryScalar<TOp>(ReadOnlySpan<float> left, float scalar, Span<float> dst)
        where TOp : struct, IBinaryVecOp
    {
        if (!float.IsFinite(scalar))
        {
            dst.Fill(QuietNaN);
        }
        else
        {
            var index = 0;
            var lanes = Vector256<float>.Count;
            if (Vector256.IsHardwareAccelerated && dst.Length >= lanes)
            {
                var b = Vector256.Create(scalar);
                fixed (float* pLeft = left)
                fixed (float* pDst = dst)
                {
                    var limit = dst.Length - lanes;
                    for (; index <= limit; index += lanes)
                    {
                        var a = Vector256.Load(pLeft + index);
                        var r = TOp.ApplyVector(a, b);
                        var valid = FiniteMask(a) & FiniteMask(r);
                        Vector256.Store(SelectFinite(valid, r), pDst + index);
                    }
                }
            }

            for (; index < dst.Length; index++)
            {
                var a = left[index];
                var r = TOp.ApplyScalar(a, scalar);
                dst[index] = float.IsFinite(a) && float.IsFinite(r) ? r : QuietNaN;
            }
        }
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static void RunCompare<TOp>(ReadOnlySpan<float> left, ReadOnlySpan<float> right, Span<float> dst)
        where TOp : struct, ICompareVecOp
    {
        var index = 0;
        var lanes = Vector256<float>.Count;
        if (Vector256.IsHardwareAccelerated && dst.Length >= lanes)
        {
            var one = Vector256.Create(MathBlockBounds.UnitMaximum);
            var zero = Vector256<float>.Zero;
            fixed (float* pLeft = left)
            fixed (float* pRight = right)
            fixed (float* pDst = dst)
            {
                var limit = dst.Length - lanes;
                for (; index <= limit; index += lanes)
                {
                    var a = Vector256.Load(pLeft + index);
                    var b = Vector256.Load(pRight + index);
                    var cmp = TOp.ApplyVector(a, b);
                    var r = Vector256.ConditionalSelect(cmp, one, zero);
                    var valid = FiniteMask(a) & FiniteMask(b);
                    Vector256.Store(SelectFinite(valid, r), pDst + index);
                }
            }
        }

        for (; index < dst.Length; index++)
        {
            var a = left[index];
            var b = right[index];
            dst[index] = float.IsFinite(a) && float.IsFinite(b)
                ? (TOp.ApplyScalar(a, b) ? MathBlockBounds.UnitMaximum : 0f)
                : QuietNaN;
        }
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static void RunSelect(ReadOnlySpan<float> condition, ReadOnlySpan<float> whenTrue, ReadOnlySpan<float> whenFalse, Span<float> dst)
    {
        var index = 0;
        var lanes = Vector256<float>.Count;
        if (Vector256.IsHardwareAccelerated && dst.Length >= lanes)
        {
            var zero = Vector256<float>.Zero;
            fixed (float* pCond = condition)
            fixed (float* pTrue = whenTrue)
            fixed (float* pFalse = whenFalse)
            fixed (float* pDst = dst)
            {
                var limit = dst.Length - lanes;
                for (; index <= limit; index += lanes)
                {
                    var c = Vector256.Load(pCond + index);
                    var t = Vector256.Load(pTrue + index);
                    var f = Vector256.Load(pFalse + index);
                    var isTrue = ~Vector256.Equals(c, zero);
                    var r = Vector256.ConditionalSelect(isTrue, t, f);
                    var valid = FiniteMask(c) & FiniteMask(t) & FiniteMask(f);
                    Vector256.Store(SelectFinite(valid, r), pDst + index);
                }
            }
        }

        for (; index < dst.Length; index++)
        {
            var c = condition[index];
            var t = whenTrue[index];
            var f = whenFalse[index];
            dst[index] = float.IsFinite(c) && float.IsFinite(t) && float.IsFinite(f)
                ? (c != 0f ? t : f)
                : QuietNaN;
        }
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static void RunBooleanBinary<TOp>(ReadOnlySpan<float> left, ReadOnlySpan<float> right, Span<float> dst)
        where TOp : struct, IBoolBinaryOp
    {
        for (var index = 0; index < dst.Length; index++)
        {
            var a = left[index];
            var b = right[index];
            dst[index] = float.IsFinite(a) && float.IsFinite(b)
                ? (TOp.Apply(a != 0f, b != 0f) ? MathBlockBounds.UnitMaximum : 0f)
                : QuietNaN;
        }
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static void RunBooleanNot(ReadOnlySpan<float> src, Span<float> dst)
    {
        for (var index = 0; index < dst.Length; index++)
        {
            var a = src[index];
            dst[index] = float.IsFinite(a)
                ? (a == 0f ? MathBlockBounds.UnitMaximum : 0f)
                : QuietNaN;
        }
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static void RunScalarUnary<TOp>(ReadOnlySpan<float> src, Span<float> dst)
        where TOp : struct, IScalarUnaryOp
    {
        for (var index = 0; index < dst.Length; index++)
        {
            var a = src[index];
            if (float.IsFinite(a))
            {
                var r = TOp.Apply(a);
                dst[index] = float.IsFinite(r) ? r : QuietNaN;
            }
            else
            {
                dst[index] = QuietNaN;
            }
        }
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static void RunPowerScalar(ReadOnlySpan<float> left, float exponent, Span<float> dst)
    {
        if (!float.IsFinite(exponent))
        {
            dst.Fill(QuietNaN);
        }
        else if (MathBlockSimd.AllFinite(left))
        {
            MathBlockSingleElementaryVector.Power(left, exponent, dst);
            SanitizeCopy(dst, dst);
        }
        else
        {
            for (var index = 0; index < dst.Length; index++)
            {
                var a = left[index];
                if (float.IsFinite(a))
                {
                    var r = MathBlockScalar.Power(a, exponent);
                    dst[index] = float.IsFinite(r) ? r : QuietNaN;
                }
                else
                {
                    dst[index] = QuietNaN;
                }
            }
        }
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static void RunPower(ReadOnlySpan<float> left, ReadOnlySpan<float> right, Span<float> dst)
    {
        if (MathBlockSimd.AllFinite(left) && MathBlockSimd.AllFinite(right))
        {
            MathBlockSingleElementaryVector.Power(left, right, dst);
            SanitizeCopy(dst, dst);
        }
        else
        {
            for (var index = 0; index < dst.Length; index++)
            {
                var a = left[index];
                var b = right[index];
                if (float.IsFinite(a) && float.IsFinite(b))
                {
                    var r = MathBlockScalar.Power(a, b);
                    dst[index] = float.IsFinite(r) ? r : QuietNaN;
                }
                else
                {
                    dst[index] = QuietNaN;
                }
            }
        }
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static void RunCatalogElementwise(
        MathBlockRowKernel? catalogKernel,
        int arity,
        ReadOnlySpan<float> first,
        ReadOnlySpan<float> second,
        ReadOnlySpan<float> third,
        Span<float> dst)
    {
        if (catalogKernel is null)
            throw new InvalidOperationException("Catalog elementwise step has no resolved row kernel.");

        var isForm = IsCatalogForm(CatalogRowKind.Form);
        var allFinite = MathBlockSimd.AllFinite(first)
            && (arity < MathBlockSampleSizes.Pair || MathBlockSimd.AllFinite(second))
            && (arity < MathBlockSampleSizes.Triangle || MathBlockSimd.AllFinite(third));

        if (allFinite)
        {
            var block = new MathBlockRowBlock
            {
                First = new MathBlockRowArgument(first),
                Second = arity >= MathBlockSampleSizes.Pair ? new MathBlockRowArgument(second) : default,
                Third = arity >= MathBlockSampleSizes.Triangle ? new MathBlockRowArgument(third) : default,
                IsForm = isForm,
                Fill = QuietNaN,
                Numbers = dst,
                Flags = default,
                Domain = MathBlockDomainContext.Default
            };
            catalogKernel(in block);
            SanitizeCopy(dst, dst);
        }
        else
        {
            var oneRow = MathBlockSampleSizes.Single;
            for (var row = 0; row < dst.Length; row++)
            {
                var rowFinite = float.IsFinite(first[row])
                    && (arity < MathBlockSampleSizes.Pair || float.IsFinite(second[row]))
                    && (arity < MathBlockSampleSizes.Triangle || float.IsFinite(third[row]));
                if (!rowFinite)
                {
                    dst[row] = QuietNaN;
                }
                else
                {
                    var block = new MathBlockRowBlock
                    {
                        First = new MathBlockRowArgument(first.Slice(row, oneRow)),
                        Second = arity >= MathBlockSampleSizes.Pair ? new MathBlockRowArgument(second.Slice(row, oneRow)) : default,
                        Third = arity >= MathBlockSampleSizes.Triangle ? new MathBlockRowArgument(third.Slice(row, oneRow)) : default,
                        IsForm = isForm,
                        Fill = QuietNaN,
                        Numbers = dst.Slice(row, oneRow),
                        Flags = default,
                        Domain = MathBlockDomainContext.Default
                    };
                    catalogKernel(in block);
                    if (!float.IsFinite(dst[row]))
                        dst[row] = QuietNaN;
                }
            }
        }
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static bool IsCatalogForm(CatalogRowKind rowKind) => rowKind == CatalogRowKind.Form;

    private enum CatalogRowKind
    {
        Function,
        Form
    }

    private interface IScalarUnaryOp
    {
        static abstract float Apply(float a);
    }

    private readonly struct ExponentialOp : IScalarUnaryOp
    {
        public static float Apply(float a) => MathBlockScalar.Exponential(a);
    }

    private readonly struct NaturalLogarithmOp : IScalarUnaryOp
    {
        public static float Apply(float a) => MathBlockScalar.NaturalLogarithm(a);
    }

    private interface IUnaryVecOp
    {
        static abstract Vector256<float> ApplyVector(Vector256<float> a);
        static abstract float ApplyScalar(float a);
    }

    private interface IBinaryVecOp
    {
        static abstract Vector256<float> ApplyVector(Vector256<float> a, Vector256<float> b);
        static abstract float ApplyScalar(float a, float b);
    }

    private interface ICompareVecOp
    {
        static abstract Vector256<float> ApplyVector(Vector256<float> a, Vector256<float> b);
        static abstract bool ApplyScalar(float a, float b);
    }

    private interface IBoolBinaryOp
    {
        static abstract bool Apply(bool a, bool b);
    }

    private readonly struct AbsoluteOp : IUnaryVecOp
    {
        public static Vector256<float> ApplyVector(Vector256<float> a) => Vector256.Abs(a);
        public static float ApplyScalar(float a) => MathBlockPrimitives.Abs(a);
    }

    private readonly struct NegateOp : IUnaryVecOp
    {
        public static Vector256<float> ApplyVector(Vector256<float> a) => -a;
        public static float ApplyScalar(float a) => -a;
    }

    private readonly struct PositivePartOp : IUnaryVecOp
    {
        public static Vector256<float> ApplyVector(Vector256<float> a) =>
            Vector256.ConditionalSelect(Vector256.GreaterThan(a, Vector256<float>.Zero), a, Vector256<float>.Zero);
        public static float ApplyScalar(float a) => MathBlockPrimitives.Max(a, 0f);
    }

    private readonly struct ReciprocalOp : IUnaryVecOp
    {
        public static Vector256<float> ApplyVector(Vector256<float> a) => Vector256.Create(MathBlockBounds.UnitMaximum) / a;
        public static float ApplyScalar(float a) => MathBlockBounds.UnitMaximum / a;
    }

    private readonly struct SignOp : IUnaryVecOp
    {
        public static Vector256<float> ApplyVector(Vector256<float> a)
        {
            var zero = Vector256<float>.Zero;
            var one = Vector256.Create(MathBlockBounds.UnitMaximum);
            var minusOne = Vector256.Create(-MathBlockBounds.UnitMaximum);
            return Vector256.ConditionalSelect(
                Vector256.GreaterThan(a, zero),
                one,
                Vector256.ConditionalSelect(Vector256.LessThan(a, zero), minusOne, zero));
        }

        public static float ApplyScalar(float a) => MathBlockScalar.Sign(a);
    }

    private readonly struct SquareOp : IUnaryVecOp
    {
        public static Vector256<float> ApplyVector(Vector256<float> a) => a * a;
        public static float ApplyScalar(float a) => a * a;
    }

    private readonly struct SquareRootOp : IUnaryVecOp
    {
        public static Vector256<float> ApplyVector(Vector256<float> a) => Vector256.Sqrt(a);
        public static float ApplyScalar(float a) => MathBlockPrimitives.Sqrt(a);
    }

    private readonly struct AddOp : IBinaryVecOp
    {
        public static Vector256<float> ApplyVector(Vector256<float> a, Vector256<float> b) => a + b;
        public static float ApplyScalar(float a, float b) => a + b;
    }

    private readonly struct SubtractOp : IBinaryVecOp
    {
        public static Vector256<float> ApplyVector(Vector256<float> a, Vector256<float> b) => a - b;
        public static float ApplyScalar(float a, float b) => a - b;
    }

    private readonly struct MultiplyOp : IBinaryVecOp
    {
        public static Vector256<float> ApplyVector(Vector256<float> a, Vector256<float> b) => a * b;
        public static float ApplyScalar(float a, float b) => a * b;
    }

    private readonly struct DivideOp : IBinaryVecOp
    {
        public static Vector256<float> ApplyVector(Vector256<float> a, Vector256<float> b) => a / b;
        public static float ApplyScalar(float a, float b) => a / b;
    }

    private readonly struct MinimumOp : IBinaryVecOp
    {
        public static Vector256<float> ApplyVector(Vector256<float> a, Vector256<float> b)
        {
            var tie = Vector256.AsSingle(Vector256.AsUInt32(a) | Vector256.AsUInt32(b));
            return Vector256.ConditionalSelect(
                Vector256.LessThan(a, b),
                a,
                Vector256.ConditionalSelect(Vector256.GreaterThan(a, b), b, tie));
        }

        public static float ApplyScalar(float a, float b) => MathBlockPrimitives.Min(a, b);
    }

    private readonly struct MaximumOp : IBinaryVecOp
    {
        public static Vector256<float> ApplyVector(Vector256<float> a, Vector256<float> b)
        {
            var tie = Vector256.AsSingle(Vector256.AsUInt32(a) & Vector256.AsUInt32(b));
            return Vector256.ConditionalSelect(
                Vector256.GreaterThan(a, b),
                a,
                Vector256.ConditionalSelect(Vector256.LessThan(a, b), b, tie));
        }

        public static float ApplyScalar(float a, float b) => MathBlockPrimitives.Max(a, b);
    }

    private readonly struct EqualOp : ICompareVecOp
    {
        public static Vector256<float> ApplyVector(Vector256<float> a, Vector256<float> b) => Vector256.Equals(a, b);
        public static bool ApplyScalar(float a, float b) => a == b;
    }

    private readonly struct LessThanOp : ICompareVecOp
    {
        public static Vector256<float> ApplyVector(Vector256<float> a, Vector256<float> b) => Vector256.LessThan(a, b);
        public static bool ApplyScalar(float a, float b) => a < b;
    }

    private readonly struct GreaterThanOp : ICompareVecOp
    {
        public static Vector256<float> ApplyVector(Vector256<float> a, Vector256<float> b) => Vector256.GreaterThan(a, b);
        public static bool ApplyScalar(float a, float b) => a > b;
    }

    private readonly struct AndOp : IBoolBinaryOp
    {
        public static bool Apply(bool a, bool b) => a && b;
    }

    private readonly struct OrOp : IBoolBinaryOp
    {
        public static bool Apply(bool a, bool b) => a || b;
    }

    private readonly struct XorOp : IBoolBinaryOp
    {
        public static bool Apply(bool a, bool b) => a != b;
    }
}
