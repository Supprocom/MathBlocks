using System.Reflection;
using Xunit.Abstractions;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Verifies the hyperbolic tangent accuracy, odd symmetry, and +-1 saturation for |x| >= 20 (including where exponentials overflow), and that
/// the reflection of the log-gamma takes the absolute value of the sine so negative non-integers have a finite value.
/// </summary>
public sealed class MathBlockTanhLogGammaFixTests(ITestOutputHelper output)
{
    private const int OneBits = 0x3f80_0000;
    private const int NegativeOneBits = unchecked((int)0xbf80_0000);
    private const int TenBits = 0x4120_0000;
    private const int TwentyBits = 0x41a0_0000;
    private const int MagnitudeMask = 0x7fff_ffff;

    private static readonly Func<float, float> HyperbolicTangent = UnaryKernel("scalar.hyperbolic-tangent");
    private static readonly Func<float, float> NaturalLogarithm = UnaryKernel("scalar.natural-logarithm");
    private static readonly Func<float, float> Sine = UnaryKernel("scalar.sine");
    private static readonly Func<float, float> LogGamma = UnaryKernel("special.log-gamma");

    private static Func<float, float> UnaryKernel(string identifier) =>
        (Func<float, float>)typeof(MathBlockOperation)
            .GetProperty("UnaryKernel", BindingFlags.Instance | BindingFlags.NonPublic)!
            .GetValue(MathBlockCatalog.Standard.Get(identifier))!;

    /// <summary>
    /// Verifies the hyperbolic tangent stays within 1 ULP of <see cref="Math.Tanh(double)"/> with exact odd symmetry for every float in +-[9, 88.7]
    /// and across 2^22 random finite floats, and equals exact +-1 where |x| >= 20.
    /// </summary>
    [Fact]
    public void HyperbolicTangentIsWithinOneUlpOfMathTanh()
    {
        var options = new ParallelOptions { MaxDegreeOfParallelism = Math.Max(1, Environment.ProcessorCount) };
        var rangeChecked = VerifyHyperbolicTangentRange(options);
        var samplesChecked = VerifyHyperbolicTangentSamples(options);
        output.WriteLine($"tanh: {rangeChecked} floats of +-[9, 88.7] within 1 ULP with exact odd symmetry and +-1 saturation for |x| >= 20; {samplesChecked} random finite floats verified.");
    }

    private static bool WithinOneUlpFinite(int actualBits, int expectedBits)
    {
        if ((expectedBits & MagnitudeMask) == 0)
            return actualBits == expectedBits;
        if ((actualBits ^ expectedBits) < 0)
            return false;
        var actualMag = actualBits & MagnitudeMask;
        // The hyperbolic tangent is never past 1.
        if (actualMag > OneBits)
            return false;
        var expectedMag = expectedBits & MagnitudeMask;
        return Math.Abs(actualMag - expectedMag) <= 1;
    }

    private static long VerifyHyperbolicTangentRange(ParallelOptions options)
    {
        var first = BitConverter.SingleToInt32Bits(9f);
        var last = BitConverter.SingleToInt32Bits(88.7f);
        const int rangeChunk = 1 << 18;
        var rangeCount = last - first + 1;
        var rangeChunks = (rangeCount + rangeChunk - 1) / rangeChunk;
        var rangeChecked = 0L;
        var rangeError = default(string);
        _ = Parallel.For(0, rangeChunks, options, chunk =>
        {
            var start = first + (chunk * rangeChunk);
            var end = Math.Min(last + 1, start + rangeChunk);
            var local = 0L;
            for (var bits = start; bits < end; bits++)
            {
                var xPos = BitConverter.Int32BitsToSingle(bits);
                var xNeg = -xPos;
                var actualPos = HyperbolicTangent(xPos);
                var actualNeg = HyperbolicTangent(xNeg);
                var actualPosBits = BitConverter.SingleToInt32Bits(actualPos);
                var actualNegBits = BitConverter.SingleToInt32Bits(actualNeg);
                if (actualNegBits != (actualPosBits ^ int.MinValue))
                {
                    _ = Interlocked.CompareExchange(ref rangeError, $"symmetry mismatch at {xPos:R}: pos {actualPos:R} (0x{actualPosBits:X8}) neg {actualNeg:R} (0x{actualNegBits:X8})", null);
                    return;
                }

                if (bits >= TwentyBits)
                {
                    if (actualPosBits != OneBits || actualNegBits != NegativeOneBits)
                    {
                        _ = Interlocked.CompareExchange(ref rangeError, $"saturation mismatch at {xPos:R}: pos {actualPos:R} neg {actualNeg:R}", null);
                        return;
                    }
                }
                else
                {
                    var expectedBits = bits >= TenBits ? OneBits : BitConverter.SingleToInt32Bits((float)Math.Tanh(xPos));
                    if (!WithinOneUlpFinite(actualPosBits, expectedBits))
                    {
                        var expected = BitConverter.Int32BitsToSingle(expectedBits);
                        _ = Interlocked.CompareExchange(ref rangeError, $"accuracy mismatch at {xPos:R}: expected {expected:R} (0x{expectedBits:X8}) actual {actualPos:R} (0x{actualPosBits:X8})", null);
                        return;
                    }
                }

                local += 2;
            }

            _ = Interlocked.Add(ref rangeChecked, local);
        });
        Assert.Null(rangeError);
        return rangeChecked;
    }

    private static long VerifyHyperbolicTangentSamples(ParallelOptions options)
    {
        const int sampleCount = 1 << 22;
        var samples = new float[sampleCount];
        var random = new Random(20_261_126);
        for (var index = 0; index < sampleCount; index++)
            samples[index] = BitConverter.Int32BitsToSingle(random.Next(int.MinValue, 0x7f80_0000) ^ (random.Next(2) << 31));

        const int sampleChunk = 1 << 16;
        var sampleChunks = sampleCount / sampleChunk;
        var checkedCount = 0L;
        var sampleError = default(string);
        _ = Parallel.For(0, sampleChunks, options, chunk =>
        {
            var start = chunk * sampleChunk;
            var end = start + sampleChunk;
            var localChecked = 0L;
            for (var index = start; index < end; index++)
            {
                var value = samples[index];
                if (!float.IsFinite(value))
                    continue;
                var actual = HyperbolicTangent(value);
                var negated = HyperbolicTangent(-value);
                var actualBits = BitConverter.SingleToInt32Bits(actual);
                var negatedBits = BitConverter.SingleToInt32Bits(negated);
                if (negatedBits != (actualBits ^ int.MinValue))
                {
                    _ = Interlocked.CompareExchange(ref sampleError, $"random symmetry mismatch at {value:R}: actual {actual:R} (0x{actualBits:X8}) negated {negated:R} (0x{negatedBits:X8})", null);
                    return;
                }

                if (MathF.Abs(value) >= 20f)
                {
                    var expectedBits = value < 0f ? NegativeOneBits : OneBits;
                    if (actualBits != expectedBits)
                    {
                        _ = Interlocked.CompareExchange(ref sampleError, $"random saturation mismatch at {value:R}: expected {BitConverter.Int32BitsToSingle(expectedBits):R} actual {actual:R}", null);
                        return;
                    }
                }
                else
                {
                    var expected = (float)Math.Tanh(value);
                    var expectedBits = BitConverter.SingleToInt32Bits(expected);
                    if (!WithinOneUlpFinite(actualBits, expectedBits))
                    {
                        _ = Interlocked.CompareExchange(ref sampleError, $"random accuracy mismatch at {value:R}: expected {expected:R} (0x{expectedBits:X8}) actual {actual:R} (0x{actualBits:X8})", null);
                        return;
                    }
                }

                localChecked++;
            }

            _ = Interlocked.Add(ref checkedCount, localChecked);
        });
        Assert.Null(sampleError);
        return checkedCount;
    }

    /// <summary>Verifies the hyperbolic tangent is exactly +1 and -1 from 88.72 (where the exponential overflows) to the largest float and at the infinities, and NaN stays NaN.</summary>
    [Fact]
    public void HyperbolicTangentIsPlusOrMinusOneWhereTheExponentialsOverflow()
    {
        foreach (var value in new[] { 88.72284f, 88.73f, 89f, 104f, 1e5f, 1e20f, float.MaxValue })
        {
            Assert.Equal(1f, HyperbolicTangent(value));
            Assert.Equal(-1f, HyperbolicTangent(-value));
        }

        Assert.True(float.IsNaN(MathBlockTrigonometricOldOracle.HyperbolicTangent(89f)));
        Assert.True(float.IsNaN(MathBlockTrigonometricOldOracle.HyperbolicTangent(-104.5f)));
        Assert.Equal(1f, HyperbolicTangent(20.000002f));
        Assert.Equal(1f, HyperbolicTangent(float.PositiveInfinity));
        Assert.Equal(-1f, HyperbolicTangent(float.NegativeInfinity));
        Assert.True(float.IsNaN(HyperbolicTangent(float.NaN)));
        Assert.Equal(1f, MathBlockCatalog.Standard.Get("scalar.hyperbolic-tangent").Evaluate([MathBlockValue.Scalar(1000f)]).AsScalar());
        var form = MathBlockElementwiseTestSupport.Form("scalar.hyperbolic-tangent")
            .Evaluate([MathBlockValue.Vector([1000f, -1000f, 0.5f]), MathBlockValue.Scalar(-777f)]).AsVector().ToArray();
        Assert.Equal(1f, form[0]);
        Assert.Equal(-1f, form[1]);
    }

    /// <summary>
    /// Verifies the reflection branch is bit-identical to the old formula over every 1009th float of (0, 0.5), where the sine is positive and the absolute
    /// value changes nothing, and that the negative non-integers of the intervals (-10, 0) now have a finite value that matches the recurrence
    /// log|G(x)| = log|G(x + 1)| - log|x| (checked at least 0.02 from the poles, where the rounding of pi times x dominates), and that the poles stay invalid.
    /// </summary>
    [Fact]
    public void LogGammaReflectionIsUnchangedBelowOneHalfAndFiniteOnTheNegativeIntervals()
    {
        var first = BitConverter.SingleToInt32Bits(float.Epsilon);
        var last = BitConverter.SingleToInt32Bits(0.49999997f);
        long identical = 0;
        for (var bits = first; bits <= last; bits += 1_009)
        {
            var x = BitConverter.Int32BitsToSingle(bits);
            var old = NaturalLogarithm(MathF.PI) - NaturalLogarithm(Sine(MathF.PI * x)) -
                      LogGamma(1f - x);
            if (!float.IsFinite(old))
                continue;
            Assert.Equal(BitConverter.SingleToInt32Bits(old), BitConverter.SingleToInt32Bits(LogGamma(x)));
            identical++;
        }

        long finite = 0;
        long compared = 0;
        var worst = 0.0;
        for (var interval = 0; interval < 10; interval++)
        {
            var from = BitConverter.SingleToInt32Bits((float)interval);
            var to = BitConverter.SingleToInt32Bits(interval + 1f);
            var step = 2_003;
            for (var bits = from + 1; bits < to; bits += step)
            {
                var x = -BitConverter.Int32BitsToSingle(bits);
                var actual = LogGamma(x);
                Assert.True(float.IsFinite(actual), $"log-gamma({x:R}) is not finite");
                finite++;
                var distance = Math.Min(Math.Abs(x - Math.Round(x, MidpointRounding.ToEven)), 1.0);
                var shifted = x + 1f;
                if (distance < 0.02 || (shifted <= 0f && shifted == MathF.Floor(shifted)))
                    continue;
                var reference = LogGamma(shifted) - Math.Log(Math.Abs((double)x));
                var error = Math.Abs(actual - reference) / (1.0 + Math.Abs(reference));
                worst = Math.Max(worst, error);
                compared++;
            }
        }

        output.WriteLine($"log-gamma: {identical} reflections identical to the old formula; {finite} negative non-integers finite, {compared} compared with the recurrence, worst relative difference {worst:E2}.");
        Assert.True(worst < 5e-4, $"recurrence difference {worst}");
        Assert.True(Math.Abs(LogGamma(-0.5f) - 1.2655121) < 1e-4);
        Assert.True(Math.Abs(LogGamma(-1.5f) - 0.8600470) < 1e-4);

        // The poles stay invalid.
        foreach (var pole in new[] { 0f, -0f, -1f, -2f, -3f, -100f, -8_388_608f })
            Assert.True(float.IsNaN(LogGamma(pole)), $"pole {pole}");
        Assert.False(MathBlockCatalog.Standard.Get("special.log-gamma").Evaluate([MathBlockValue.Scalar(-2f)]).IsValid);
        Assert.True(MathBlockCatalog.Standard.Get("special.log-gamma").Evaluate([MathBlockValue.Scalar(-2.5f)]).IsValid);
    }
}
