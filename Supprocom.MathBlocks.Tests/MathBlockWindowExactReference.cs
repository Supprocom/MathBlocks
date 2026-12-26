using System.Numerics;

namespace Supprocom.MathBlocks.Tests;

// Exact window sums and variances of a double series. Every finite double is m * 2^e with integer m, so scaling the
// whole series by 2^scale (scale = the largest -e) makes every value an integer, and integer prefix sums give exact
// window sums. Errors of computed doubles are measured exactly against these and only then converted to double.
internal sealed class MathBlockWindowExactReference
{
    private readonly BigInteger[] sum;
    private readonly BigInteger[] absoluteSum;
    private readonly BigInteger[] shiftedSum;
    private readonly BigInteger[] shiftedAbsoluteSum;
    private readonly BigInteger[] shiftedSquareSum;

    public MathBlockWindowExactReference(float[] x)
    {
        Count = x.Length;
        Scale = 0;
        foreach (var value in x)
        {
            if (value == 0f)
                continue;
            Decompose(value, out _, out var exponent);
            Scale = Math.Max(Scale, -exponent);
        }
        sum = new BigInteger[x.Length + 1];
        absoluteSum = new BigInteger[x.Length + 1];
        shiftedSum = new BigInteger[x.Length + 1];
        shiftedAbsoluteSum = new BigInteger[x.Length + 1];
        shiftedSquareSum = new BigInteger[x.Length + 1];
        var shift = x.Length > 0 ? ToScaledInteger(x[0], Scale) : BigInteger.Zero;
        for (var index = 0; index < x.Length; index++)
        {
            var value = ToScaledInteger(x[index], Scale);
            var d = value - shift;
            sum[index + 1] = sum[index] + value;
            absoluteSum[index + 1] = absoluteSum[index] + BigInteger.Abs(value);
            shiftedSum[index + 1] = shiftedSum[index] + d;
            shiftedAbsoluteSum[index + 1] = shiftedAbsoluteSum[index] + BigInteger.Abs(d);
            shiftedSquareSum[index + 1] = shiftedSquareSum[index] + d * d;
        }
    }

    public int Count { get; }

    // The series times 2^Scale is an integer series.
    public int Scale { get; }

    public static float Unit => MathF.ScaleB(1f, -24);

    public static float Gamma(float k) => k * Unit / (1f - k * Unit);

    // Row t's window is rows t - width + 1 .. t.
    public float Sum(int row, int width) => ToDouble(WindowSum(sum, row, width), BigInteger.One, Scale);

    // Sum over i <= row of |x_i|.
    public float AbsoluteHistory(int row) => ToDouble(absoluteSum[row + 1], BigInteger.One, Scale);

    // Sum over i <= row of |x_i - x_0| and of (x_i - x_0)^2.
    public float ShiftedAbsoluteHistory(int row) => ToDouble(shiftedAbsoluteSum[row + 1], BigInteger.One, Scale);

    public float ShiftedSquareHistory(int row) => ToDouble(shiftedSquareSum[row + 1], BigInteger.One, 2 * Scale);

    // |S1| = |sum over the window of x_i - x_0|.
    public float ShiftedWindowAbsoluteSum(int row, int width) =>
        ToDouble(BigInteger.Abs(WindowSum(shiftedSum, row, width)), BigInteger.One, Scale);

    // The window sum and mean rounded to the nearest single, ties to even.
    public float RoundedSum(int row, int width) => Round(WindowSum(sum, row, width), BigInteger.One, Scale);

    public float RoundedMean(int row, int width) => Round(WindowSum(sum, row, width), width, Scale);

    // mean^2 for the window.
    public float MeanSquare(int row, int width)
    {
        var s = WindowSum(sum, row, width);
        return ToDouble(s * s, (BigInteger)width * width, 2 * Scale);
    }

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

    // (mean - x_0)^2 for the window.
    public float ShiftedMeanSquare(int row, int width)
    {
        var s1 = WindowSum(shiftedSum, row, width);
        return ToDouble(s1 * s1, (BigInteger)width * width, 2 * Scale);
    }

    public float SumError(float computed, int row, int width) =>
        AbsoluteError(computed, WindowSum(sum, row, width), BigInteger.One, Scale);

    public float MeanError(float computed, int row, int width) =>
        AbsoluteError(computed, WindowSum(sum, row, width), width, Scale);

    // The window's variance is (w S2 - S1^2) / (w q) / 2^(2 Scale), with q = w or w - 1.
    public float Variance(int row, int width, bool sample) =>
        ToDouble(VarianceNumerator(row, width), VarianceDenominator(width, sample), 2 * Scale);

    public float VarianceError(float computed, int row, int width, bool sample) =>
        AbsoluteError(computed, VarianceNumerator(row, width), VarianceDenominator(width, sample), 2 * Scale);

    public bool VarianceIsZero(int row, int width) => VarianceNumerator(row, width).IsZero;

    // |computed - sqrt(v)|, from the exact square: |c - sqrt(v)| = |c^2 - v| / (c + sqrt(v)), and the denominator
    // is evaluated in double from c and sqrt(v), each correct to about 1e-16 relative.
    public float StandardDeviationError(float computed, int row, int width, bool sample)
    {
        var numerator = VarianceNumerator(row, width);
        var denominator = VarianceDenominator(width, sample);
        Decompose(computed, out var mantissa, out var exponent);
        // computed^2 - v = mantissa^2 2^(2 exponent) - numerator / (denominator 2^(2 Scale)).
        var squareExponent = 2 * exponent + 2 * Scale;
        BigInteger difference;
        BigInteger scaleDenominator;
        int binaryScale;
        if (squareExponent >= 0)
        {
            difference = (mantissa * mantissa << squareExponent) * denominator - numerator;
            scaleDenominator = denominator;
            binaryScale = 2 * Scale;
        }
        else
        {
            difference = mantissa * mantissa * denominator - (numerator << -squareExponent);
            scaleDenominator = denominator;
            binaryScale = -2 * exponent;
        }
        var squareError = ToDouble(BigInteger.Abs(difference), scaleDenominator, binaryScale);
        var root = MathF.Sqrt(ToDouble(numerator, denominator, 2 * Scale));
        var rootSum = computed + root;
        return rootSum == 0f ? 0f : squareError / rootSum;
    }

    // value = numerator / (denominator 2^binaryScale), converted with about 60 significant bits before rounding.
    public static float ToDouble(BigInteger numerator, BigInteger denominator, int binaryScale)
    {
        if (numerator.IsZero)
            return 0f;
        var negative = numerator.Sign < 0;
        numerator = BigInteger.Abs(numerator);
        var shift = 64 - (int)(numerator.GetBitLength() - denominator.GetBitLength());
        var quotient = shift >= 0 ? (numerator << shift) / denominator : numerator / (denominator << -shift);
        var result = MathF.ScaleB((float)quotient, -shift - binaryScale);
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

    // |computed - numerator / (denominator 2^binaryScale)| without rounding until the final conversion.
    private static float AbsoluteError(float computed, BigInteger numerator, BigInteger denominator, int binaryScale)
    {
        Decompose(computed, out var mantissa, out var exponent);
        var total = exponent + binaryScale;
        BigInteger difference;
        int scale;
        if (total >= 0)
        {
            difference = (mantissa << total) * denominator - numerator;
            scale = binaryScale;
        }
        else
        {
            difference = mantissa * denominator - (numerator << -total);
            scale = -exponent;
        }
        return ToDouble(BigInteger.Abs(difference), denominator, scale);
    }

    internal BigInteger WindowSumValue(int row, int width) => WindowSum(sum, row, width);

    internal BigInteger VarianceNumeratorValue(int row, int width) => VarianceNumerator(row, width);

    internal float SumFromValue(BigInteger windowSum) => ToDouble(windowSum, BigInteger.One, Scale);

    internal float RoundedSumFromValue(BigInteger windowSum) => Round(windowSum, BigInteger.One, Scale);

    internal float RoundedMeanFromValue(BigInteger windowSum, int width) => Round(windowSum, width, Scale);

    internal float MeanSquareFromValue(BigInteger windowSum, int width) =>
        ToDouble(windowSum * windowSum, (BigInteger)width * width, 2 * Scale);

    internal float SumErrorFromValue(float computed, BigInteger windowSum) =>
        AbsoluteError(computed, windowSum, BigInteger.One, Scale);

    internal float MeanErrorFromValue(float computed, BigInteger windowSum, int width) =>
        AbsoluteError(computed, windowSum, width, Scale);

    internal float VarianceFromValue(BigInteger numerator, BigInteger denominator) =>
        ToDouble(numerator, denominator, 2 * Scale);

    internal float VarianceErrorFromValue(float computed, BigInteger numerator, BigInteger denominator) =>
        AbsoluteError(computed, numerator, denominator, 2 * Scale);

    internal float StandardDeviationErrorFromValue(
        float computed,
        BigInteger numerator,
        BigInteger denominator,
        float root)
    {
        Decompose(computed, out var mantissa, out var exponent);
        var squareExponent = 2 * exponent + 2 * Scale;
        BigInteger difference;
        int binaryScale;
        if (squareExponent >= 0)
        {
            difference = (mantissa * mantissa << squareExponent) * denominator - numerator;
            binaryScale = 2 * Scale;
        }
        else
        {
            difference = mantissa * mantissa * denominator - (numerator << -squareExponent);
            binaryScale = -2 * exponent;
        }

        var squareError = ToDouble(BigInteger.Abs(difference), denominator, binaryScale);
        var rootSum = computed + root;
        return rootSum == 0f ? 0f : squareError / rootSum;
    }

    private static BigInteger WindowSum(BigInteger[] prefix, int row, int width) => prefix[row + 1] - prefix[row + 1 - width];

    private BigInteger VarianceNumerator(int row, int width)
    {
        var s1 = WindowSum(shiftedSum, row, width);
        var s2 = WindowSum(shiftedSquareSum, row, width);
        return width * s2 - s1 * s1;
    }

    private static BigInteger VarianceDenominator(int width, bool sample) => (BigInteger)width * (sample ? width - 1 : width);
}
