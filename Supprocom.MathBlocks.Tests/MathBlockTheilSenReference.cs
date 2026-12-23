using System.Numerics;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// The exact reference of window.statistics.theil-sen-slope: every pair of one window, the values as whole numbers of the
/// window's grid 2^(E - 51), the slopes compared as fractions, and the median's slopes rounded to float once.
/// </summary>
internal static class MathBlockTheilSenReference
{
    public static (bool Valid, float Value) Window(ReadOnlySpan<float> x, ReadOnlySpan<float> y)
    {
        var (onX, exponentX) = Grid(x);
        var (onY, exponentY) = Grid(y);
        var slopes = new List<(long Rise, long Run)>();
        for (var first = 0; first < onX.Length; first++)
        {
            for (var second = first + 1; second < onX.Length; second++)
            {
                var run = onX[second] - onX[first];
                var rise = onY[second] - onY[first];
                if (run != 0)
                    slopes.Add(run > 0 ? (rise, run) : (-rise, -run));
            }
        }

        if (slopes.Count == 0)
            return (false, 0f);
        slopes.Sort((left, right) => ((BigInteger)left.Rise * right.Run).CompareTo((BigInteger)right.Rise * left.Run));
        var lower = Nearest(slopes[(slopes.Count - 1) / 2], exponentY - exponentX);
        var upper = Nearest(slopes[slopes.Count / 2], exponentY - exponentX);
        var median = (slopes.Count & 1) != 0 ? lower : (lower * 0.5f) + (upper * 0.5f);
        return (float.IsFinite(median), median);
    }

    private static (long[] Units, int Exponent) Grid(ReadOnlySpan<float> values)
    {
        var largest = 0;
        foreach (var value in values)
            largest = Math.Max(largest, BitConverter.SingleToInt32Bits(value) & int.MaxValue);
        var exponent = (largest >> 23) - 127;
        var result = new long[values.Length];
        for (var index = 0; index < values.Length; index++)
            result[index] = (long)Math.Round(values[index] * Math.ScaleB(1.0, 51 - exponent));
        return (result, exponent);
    }

    // The fraction times 2^scale, rounded to the nearest float with ties to even.
    private static float Nearest((long Rise, long Run) slope, int scale)
    {
        if (slope.Rise == 0)
            return 0f;
        BigInteger numerator = Math.Abs(slope.Rise);
        BigInteger denominator = slope.Run;
        if (scale > 0)
            numerator <<= scale;
        else
            denominator <<= -scale;
        // The exponent of the last place: 24 bits of quotient, or the subnormal place.
        var place = (int)(numerator.GetBitLength() - denominator.GetBitLength()) - 24;
        place = Math.Max(place, -149);
        BigInteger quotient;
        BigInteger rest;
        BigInteger divisor;
        while (true)
        {
            divisor = place > 0 ? denominator << place : denominator;
            quotient = BigInteger.DivRem(place < 0 ? numerator << -place : numerator, divisor, out rest);
            if (quotient < (1 << 24))
                break;
            place++;
        }

        if (rest * 2 > divisor || (rest * 2 == divisor && !quotient.IsEven))
            quotient++;
        var magnitude = (float)Math.ScaleB((double)quotient, place);
        return slope.Rise < 0 ? -magnitude : magnitude;
    }
}
