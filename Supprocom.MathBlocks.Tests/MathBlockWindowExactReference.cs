using System.Numerics;

namespace Supprocom.MathBlocks.Tests;

// Exact window sums and variances of a series of finite singles. Every finite single is m * 2^e with integer m, so scaling
// the whole series by 2^Scale (the largest -e) makes every value an integer, and integer prefix sums give exact window
// sums.
internal sealed class MathBlockWindowExactReference
{
    private readonly BigInteger[] sum;
    private readonly BigInteger[] squareSum;

    public MathBlockWindowExactReference(float[] x)
    {
        Scale = 0;
        foreach (var value in x)
        {
            if (value == 0f)
                continue;
            Decompose(value, out _, out var exponent);
            Scale = Math.Max(Scale, -exponent);
        }
        sum = new BigInteger[x.Length + 1];
        squareSum = new BigInteger[x.Length + 1];
        for (var index = 0; index < x.Length; index++)
        {
            var value = ToScaledInteger(x[index], Scale);
            sum[index + 1] = sum[index] + value;
            squareSum[index + 1] = squareSum[index] + value * value;
        }
    }

    // The series times 2^Scale is an integer series.
    public int Scale { get; }

    // numerator / (denominator 2^binaryScale) rounded to the nearest single, ties to even, including subnormals.
    public static float Round(BigInteger numerator, BigInteger denominator, int binaryScale)
    {
        if (numerator.IsZero)
            return 0f;
        var negative = numerator.Sign < 0;
        var magnitude = BigInteger.Abs(numerator);
        // quotient = floor(magnitude 2^k / denominator) has 61 or 62 bits; value = (quotient + fraction) 2^(-k - scale).
        var k = 61 - (int)(magnitude.GetBitLength() - denominator.GetBitLength());
        var scaled = k >= 0 ? magnitude << k : magnitude;
        var divisor = k >= 0 ? denominator : denominator << -k;
        var quotient = BigInteger.DivRem(scaled, divisor, out var remainder);
        var unitExponent = -k - binaryScale;
        var most = (int)quotient.GetBitLength() - 1 + unitExponent;
        var least = Math.Max(most - 23, -149);
        var drop = least - unitExponent;
        BigInteger significand;
        bool round;
        bool sticky;
        if (drop <= 0)
        {
            significand = quotient << -drop;
            round = false;
            sticky = !remainder.IsZero;
        }
        else
        {
            significand = quotient >> drop;
            round = !((quotient >> (drop - 1)) & BigInteger.One).IsZero;
            sticky = !(quotient & ((BigInteger.One << (drop - 1)) - 1)).IsZero || !remainder.IsZero;
        }
        if (round && (sticky || !significand.IsEven))
            significand += 1;
        var result = MathF.ScaleB((float)significand, least);
        return negative ? -result : result;
    }

    public static void Decompose(float value, out BigInteger mantissa, out int exponent)
    {
        var bits = BitConverter.SingleToInt32Bits(value);
        var negative = bits < 0;
        var biased = (bits >> 23) & 0xFF;
        long fraction = bits & 0x7F_FFFF;
        if (biased == 0)
        {
            exponent = -149;
        }
        else
        {
            fraction |= 1L << 23;
            exponent = biased - 150;
        }
        while (fraction != 0 && (fraction & 1) == 0)
        {
            fraction >>= 1;
            exponent++;
        }
        mantissa = negative ? -(BigInteger)fraction : fraction;
    }

    private static BigInteger ToScaledInteger(float value, int scale)
    {
        if (value == 0f)
            return BigInteger.Zero;
        Decompose(value, out var mantissa, out var exponent);
        return mantissa << (exponent + scale);
    }

    // Row t's window is rows t - width + 1 .. t.
    internal BigInteger WindowSumValue(int row, int width) => sum[row + 1] - sum[row + 1 - width];

    // The window's variance is this over width q 2^(2 Scale), with q = width or width - 1.
    internal BigInteger VarianceNumeratorValue(int row, int width)
    {
        var s1 = WindowSumValue(row, width);
        return width * (squareSum[row + 1] - squareSum[row + 1 - width]) - s1 * s1;
    }

    internal float RoundedSumFromValue(BigInteger windowSum) => Round(windowSum, BigInteger.One, Scale);

    internal float RoundedMeanFromValue(BigInteger windowSum, int width) => Round(windowSum, width, Scale);

    // The sign of value^2 - numerator / (denominator 2^(2 Scale)), without rounding.
    internal int CompareSquare(float value, BigInteger numerator, BigInteger denominator)
    {
        Decompose(value, out var mantissa, out var exponent);
        var shift = 2 * (exponent + Scale);
        var square = mantissa * mantissa * denominator;
        return shift >= 0 ? (square << shift).CompareTo(numerator) : square.CompareTo(numerator << -shift);
    }
}
