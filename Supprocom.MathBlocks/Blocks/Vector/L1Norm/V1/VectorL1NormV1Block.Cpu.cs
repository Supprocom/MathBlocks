using System.Runtime.CompilerServices;

namespace Supprocom.MathBlocks;

internal static partial class MathBlockVectorMath
{
    /// <summary>Computes the <c>vector.l1-norm@1</c> mathematical operation.</summary>
    public static float L1Norm(IReadOnlyList<float> values)
    {
        ArgumentNullException.ThrowIfNull(values);
        return L1NormSpan(MathBlockSpans.AsSpan(values));
    }

    // The span form of L1Norm: Sum over the absolute values, accumulated in the same order, without the temporary array.
    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    internal static float L1NormSpan(ReadOnlySpan<float> values)
    {
        if (values.IsEmpty)
            return 0f;

        var firstBits = MathBlockBits32.ToBits(values[0]) & MathBlockBits32.MagnitudeMask;
        if (firstBits >= TinyLimitBits && firstBits < MathBlockBits32.ExponentMask)
            return L1NormNormalStart(values, MathBlockBits32.FromBits(firstBits));

        if (firstBits < TinyLimitBits)
            return L1NormTinyStart(values, firstBits);

        return L1NormNonFiniteStart(values);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static float L1NormNormalStart(ReadOnlySpan<float> values, float first)
    {
        var sum = first;
        var correction = 0f;
        var hasSubnormalCorrection = false;
        for (var index = 1; index < values.Length; index++)
        {
            var valueBits = MathBlockBits32.ToBits(values[index]) & MathBlockBits32.MagnitudeMask;
            if (valueBits < MathBlockBits32.ImplicitBit)
            {
                if (valueBits != 0u)
                {
                    correction = MathBlockSimd.AddTinySafe(correction, MathBlockBits32.FromBits(valueBits));
                    hasSubnormalCorrection = true;
                }

                continue;
            }

            var value = MathBlockBits32.FromBits(valueBits);
            var next = sum + value;
            var error = sum >= value ? sum - next + value : value - next + sum;
            correction = hasSubnormalCorrection ? MathBlockSimd.AddTinySafe(correction, error) : correction + error;
            sum = next;
        }

        return hasSubnormalCorrection ? MathBlockSimd.AddTinySafe(sum, correction) : sum + correction;
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static float L1NormTinyStart(ReadOnlySpan<float> values, uint firstBits)
    {
        var scaledSum = ScaleMagnitudeUp(firstBits);
        var scaledCorrection = 0f;
        var index = 1;
        for (; index < values.Length; index++)
        {
            var valueBits = MathBlockBits32.ToBits(values[index]) & MathBlockBits32.MagnitudeMask;
            if (valueBits >= TinyLimitBits || scaledSum >= ScaledTinyLimit)
                break;

            var scaledValue = ScaleMagnitudeUp(valueBits);
            var next = scaledSum + scaledValue;
            scaledCorrection += scaledSum >= scaledValue
                ? scaledSum - next + scaledValue
                : scaledValue - next + scaledSum;
            scaledSum = next;
        }

        if (index == values.Length)
            return MathBlockSimd.ScaleDown(scaledSum + scaledCorrection);

        var sum = MathBlockSimd.ScaleDown(scaledSum);
        var correction = MathBlockSimd.ScaleDown(scaledCorrection);
        var transitionBits = MathBlockBits32.ToBits(values[index]) & MathBlockBits32.MagnitudeMask;
        var transitionValue = MathBlockBits32.FromBits(transitionBits);
        var transitionNext = MathBlockSimd.AddTinySafe(sum, transitionValue);
        var transitionError = sum >= transitionValue
            ? MathBlockSimd.AddTinySafe(sum - transitionNext, transitionValue)
            : MathBlockSimd.AddTinySafe(transitionValue - transitionNext, sum);
        correction = MathBlockSimd.AddTinySafe(correction, transitionError);
        sum = transitionNext;

        var initialCorrectionBits = MathBlockBits32.ToBits(correction) & MathBlockBits32.MagnitudeMask;
        var hasSubnormalCorrection = initialCorrectionBits != 0u && initialCorrectionBits < TinyLimitBits;
        for (index++; index < values.Length; index++)
        {
            var valueBits = MathBlockBits32.ToBits(values[index]) & MathBlockBits32.MagnitudeMask;
            if (valueBits < MathBlockBits32.ImplicitBit)
            {
                if (valueBits != 0u)
                {
                    correction = MathBlockSimd.AddTinySafe(correction, MathBlockBits32.FromBits(valueBits));
                    hasSubnormalCorrection = true;
                }
                continue;
            }

            var value = MathBlockBits32.FromBits(valueBits);
            var next = sum + value;
            var error = sum >= value ? sum - next + value : value - next + sum;
            if (hasSubnormalCorrection)
            {
                correction = MathBlockSimd.AddTinySafe(correction, error);
                var correctionBits = MathBlockBits32.ToBits(correction) & MathBlockBits32.MagnitudeMask;
                if (correctionBits == 0u || correctionBits >= TinyLimitBits)
                    hasSubnormalCorrection = false;
            }
            else
            {
                correction += error;
            }
            sum = next;
        }

        return hasSubnormalCorrection ? MathBlockSimd.AddTinySafe(sum, correction) : sum + correction;
    }

    private static float L1NormNonFiniteStart(ReadOnlySpan<float> values)
    {
        var sum = 0f;
        var correction = 0f;
        for (var index = 0; index < values.Length; index++)
        {
            var value = MathBlockBits32.Abs(values[index]);
            var next = sum + value;
            correction += sum >= value ? sum - next + value : value - next + sum;
            sum = next;
        }

        return sum + correction;
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static float ScaleMagnitudeUp(uint magnitudeBits) =>
        magnitudeBits < MathBlockBits32.ImplicitBit
            ? (float)(int)magnitudeBits
            : MathBlockBits32.FromBits(magnitudeBits + MathBlockWindowReductionKernel.SubnormalScaleShift);
}
