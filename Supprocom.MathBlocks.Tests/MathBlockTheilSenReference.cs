using System.Numerics;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// The exact reference of window.statistics.theil-sen-slope: every pair of one window, the values as whole numbers of the
/// window's grid 2^(E - 51), each slope its exact quotient rounded once to float, and the median of those.
/// </summary>
internal static class MathBlockTheilSenReference
{
    public static (bool Valid, float Value) Window(ReadOnlySpan<float> x, ReadOnlySpan<float> y)
    {
        var (onX, exponentX) = Grid(x);
        var (onY, exponentY) = Grid(y);
        var slopes = new List<float>();
        for (var first = 0; first < onX.Length; first++)
        {
            for (var second = first + 1; second < onX.Length; second++)
            {
                var run = onX[second] - onX[first];
                var rise = onY[second] - onY[first];
                if (run != 0)
                    slopes.Add(Nearest(run > 0 ? (rise, run) : (-rise, -run), exponentY - exponentX) + 0f);
            }
        }

        if (slopes.Count == 0)
            return (false, 0f);
        if (!slopes.TrueForAll(float.IsFinite))
            return (false, 0f);
        slopes.Sort();
        var lower = slopes[(slopes.Count - 1) / 2];
        var upper = slopes[slopes.Count / 2];
        var median = (slopes.Count & 1) != 0 ? lower : (lower * 0.5f) + (upper * 0.5f) + 0f;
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
