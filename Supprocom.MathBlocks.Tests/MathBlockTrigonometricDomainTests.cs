using System.Numerics;
using System.Runtime.CompilerServices;
using System.Runtime.InteropServices;
using System.Runtime.Intrinsics;
using System.Runtime.Intrinsics.X86;
using Xunit.Abstractions;
using static Supprocom.MathBlocks.Tests.MathBlockElementwiseTestSupport;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Verifies sine, cosine and tangent on the domain |x| &lt;= 2^24: the constants of the reduction by quarter turns, the accuracy against the
/// double-precision library sine over every float from 2^20 to 2^24 and a million random floats, the NaN and invalid result beyond the bound, and
/// the agreement with the sine and cosine of the reduction by octants where that reduction is exact.
/// </summary>
public sealed class MathBlockTrigonometricDomainTests(ITestOutputHelper output)
{
    private const float Limit = 16_777_216f;
    private const double AbsoluteBound = 2.5e-7;

    // The library's literals (ScalarMathBlocks.cs), as the signed 12-bit integers and exponents that the derivation test reproduces.
    private static readonly (float Literal, int Mantissa, int Exponent)[] Pieces =
    [
        (1.5708008f, 3217, -11), (-4.4535846e-06f, -2391, -29), (-8.706138e-10f, -3829, -42), (6.2228e-14f, 1121, -54),
        (5.7208605e-18f, 3377, -69), (3.281839e-22f, 1587, -82), (1.6446172e-26f, 1303, -96)
    ];

    /// <summary>
    /// Derives the seven pieces of pi/2 from pi to 400 bits: each is the previous remainder rounded to 12 significant bits, so every product of a
    /// piece with a 12-bit half of the quarter-turn count is exact. Verifies the library's literals are those pieces and that 84 bits plus the
    /// leading bit leave less than 2^-100 of pi/2 out.
    /// </summary>
    [Fact]
    public void PiOverTwoPiecesAreDerivedExactlyAndHaveAtMostTwelveBits()
    {
        const int scale = 400;
        var one = BigInteger.One << scale;
        BigInteger ArctanInverse(int n)
        {
            var term = one / n;
            var total = term;
            var squared = (BigInteger)n * n;
            for (var k = 3; !term.IsZero; k += 2)
            {
                term /= squared;
                total += (k / 2 % 2 == 1 ? -1 : 1) * (term / k);
            }

            return total;
        }

        var pi = 4 * (4 * ArctanInverse(5) - ArctanInverse(239));
        var remainder = pi / 2;
        foreach (var (literal, mantissa, exponent) in Pieces)
        {
            var length = (int)(BigInteger.Abs(remainder).GetBitLength());
            // The unit of the last of 12 significant bits, relative to the 2^scale fixed point.
            var shift = length - 12;
            var half = BigInteger.One << (shift - 1);
            var rounded = remainder.Sign >= 0 ? (remainder + half) >> shift : -((-remainder + half) >> shift);
            Assert.True(BigInteger.Abs(rounded) < 4096);
            // A piece whose rounding ends in zero bits has fewer than 12 significant bits: compare the odd mantissa and its exponent.
            var oddMantissa = (int)rounded;
            var oddExponent = shift - scale;
            while (oddMantissa % 2 == 0)
            {
                oddMantissa /= 2;
                oddExponent++;
            }

            Assert.Equal(mantissa, oddMantissa);
            Assert.Equal(exponent, oddExponent);
            Assert.Equal(MathF.ScaleB(mantissa, exponent), literal);
            remainder -= rounded << shift;
        }

        Assert.True(BigInteger.Abs(remainder) < (BigInteger.One << (scale - 100)));
    }

    /// <summary>
    /// Verifies the absolute error against the double-precision sine and cosine of the same float is at most 2.5e-7 for every float from 2^20 to 2^24
    /// inclusive, both signs, and that the sine is odd and the cosine even bit for bit. Writes the maximum error and its argument.
    /// </summary>
    [Fact]
    public void SineAndCosineMatchTheReferenceAtEveryFloatFromTwoToTheTwentyToTwoToTheTwentyFour()
    {
        var first = BitConverter.SingleToInt32Bits(1_048_576f);
        var last = BitConverter.SingleToInt32Bits(Limit);
        var count = last - first + 1L;
        const int chunks = 64;
        var results = new Stats[chunks];
        var options = new ParallelOptions { MaxDegreeOfParallelism = Math.Max(1, Environment.ProcessorCount) };
        _ = Parallel.For(0, chunks, options, chunk =>
        {
            var local = new Stats();
            var from = first + (int)(count * chunk / chunks);
            var to = first + (int)(count * (chunk + 1) / chunks);
            for (var bits = from; bits < to; bits++)
                local.CheckPair(BitConverter.Int32BitsToSingle(bits));
            results[chunk] = local;
        });

        var stats = new Stats();
        foreach (var local in results)
            stats.Merge(local);

        stats.Report(output, "every float in [2^20, 2^24], both signs");
        stats.AssertWithin();
    }

    /// <summary>Verifies the same bound on a million random floats whose exponents are spread uniformly up to 2^24, both signs.</summary>
    [Fact]
    public void SineAndCosineMatchTheReferenceOnRandomFloatsOverAllExponents()
    {
        var stats = new Stats();
        var random = new Random(20_261_124);
        for (var index = 0; index < 1_000_000; index++)
        {
            // Exponent field 1 (2^-126) to 151 (2^24).
            var exponent = random.Next(1, 152);
            var bits = (exponent << 23) | random.Next(0, 1 << 23);
            var x = BitConverter.Int32BitsToSingle(bits);
            if (x > Limit)
                x = Limit;
            stats.Check(random.Next(2) == 0 ? x : -x);
        }

        stats.Report(output, "10^6 random floats, exponents 2^-126 to 2^24");
        stats.AssertWithin();
    }

    /// <summary>
    /// Verifies the tangent against the double-precision tangent where |cos| is at least 1e-3, over every 7th float from 2^20 to 2^24 and 10^6 random
    /// floats: the relative error is reported in units of 2^-23 and bounded by the argument-reduction error over |cos| (the sine and the cosine each
    /// carry at most 2.5e-7 absolute), and the result is finite or NaN everywhere, NaN exactly where the cosine is zero or the argument is outside
    /// the domain.
    /// </summary>
    [Fact]
    public void TangentMatchesTheReferenceWhereTheCosineIsNotSmall()
    {
        var first = BitConverter.SingleToInt32Bits(1_048_576f);
        var last = BitConverter.SingleToInt32Bits(Limit);
        var strideCount = ((last - first) / 7L) + 1L;
        const int chunks = 32;
        var chunkResults = new TangentStats[chunks];
        var options = new ParallelOptions { MaxDegreeOfParallelism = Math.Max(1, Environment.ProcessorCount) };
        _ = Parallel.For(0, chunks, options, chunk =>
        {
            var local = new TangentStats();
            var from = strideCount * chunk / chunks;
            var to = strideCount * (chunk + 1) / chunks;
            for (var index = from; index < to; index++)
                local.Check(BitConverter.Int32BitsToSingle(first + (int)(index * 7)));
            chunkResults[chunk] = local;
        });

        var stats = new TangentStats();
        foreach (var local in chunkResults)
            stats.Merge(local);
        var random = new Random(20_261_125);
        for (var index = 0; index < 1_000_000; index++)
        {
            var exponent = random.Next(1, 152);
            var x = BitConverter.Int32BitsToSingle((exponent << 23) | random.Next(0, 1 << 23));
            stats.Check(random.Next(2) == 0 ? Math.Min(x, Limit) : -Math.Min(x, Limit));
        }

        stats.Report(output);
        Assert.True(stats.WorstBoundRatio <= 1.0, $"The tangent error exceeds the bound derived from the sine and cosine bounds (ratio {stats.WorstBoundRatio}).");
        Assert.True(float.IsNaN(MathBlockScalar.Tangent(Limit * 2f)));
    }

    /// <summary>Verifies 2^24 is valid and the next float is NaN, for sine, cosine and tangent and for the negatives; NaN, the infinities and the largest floats are NaN.</summary>
    [Fact]
    public void TheBoundIsInclusiveAndEverythingBeyondItIsNaN()
    {
        var beyond = float.BitIncrement(Limit);
        Assert.Equal(16_777_218f, beyond);
        foreach (var sign in new[] { 1f, -1f })
        {
            var inside = sign * Limit;
            var outside = sign * beyond;
            Assert.True(float.IsFinite(MathBlockScalar.Sine(inside)));
            Assert.True(float.IsFinite(MathBlockScalar.Cosine(inside)));
            Assert.True(float.IsFinite(MathBlockScalar.Tangent(inside)));
            Assert.True(float.IsNaN(MathBlockScalar.Sine(outside)));
            Assert.True(float.IsNaN(MathBlockScalar.Cosine(outside)));
            Assert.True(float.IsNaN(MathBlockScalar.Tangent(outside)));
            Assert.True(Math.Abs(Math.Sin(inside) - MathBlockScalar.Sine(inside)) <= AbsoluteBound);
            Assert.True(Math.Abs(Math.Cos(inside) - MathBlockScalar.Cosine(inside)) <= AbsoluteBound);
        }

        foreach (var value in new[]
                 {
                     float.NaN, float.PositiveInfinity, float.NegativeInfinity, float.MaxValue, -float.MaxValue, 1e30f, -1e30f, 1e9f, -1e9f,
                     1e7f * 3f, -1e7f * 3f
                 })
        {
            Assert.True(float.IsNaN(MathBlockScalar.Sine(value)), $"sine {value:R}");
            Assert.True(float.IsNaN(MathBlockScalar.Cosine(value)), $"cosine {value:R}");
            Assert.True(float.IsNaN(MathBlockScalar.Tangent(value)), $"tangent {value:R}");
        }

        // Signed zeros: the sine and the tangent of -0 are -0, of +0 are +0; the cosine is 1.
        Assert.Equal(BitConverter.SingleToInt32Bits(float.NegativeZero), BitConverter.SingleToInt32Bits(MathBlockScalar.Sine(float.NegativeZero)));
        Assert.Equal(BitConverter.SingleToInt32Bits(0f), BitConverter.SingleToInt32Bits(MathBlockScalar.Sine(0f)));
        Assert.Equal(BitConverter.SingleToInt32Bits(float.NegativeZero), BitConverter.SingleToInt32Bits(MathBlockScalar.Tangent(float.NegativeZero)));
        Assert.Equal(1f, MathBlockScalar.Cosine(float.NegativeZero));
        Assert.Equal(1f, MathBlockScalar.Cosine(0f));
    }

    /// <summary>
    /// Verifies the bound through the scalar operations, the elementwise forms with their per-row validity siblings, and the dispatch module's CoreCLR
    /// evaluation: 2^24 is valid, the next float, NaN, the infinities and the largest floats are invalid, and the same rows agree on every path.
    /// </summary>
    [Theory]
    [InlineData("sine")]
    [InlineData("cosine")]
    [InlineData("tangent")]
    public void TheBoundHoldsThroughTheOperationsTheFormsAndTheDispatchModule(string name)
    {
        var source = $"scalar.{name}";
        var rows = new[]
        {
            0.5f, -0.5f, Limit, -Limit, float.BitIncrement(Limit), -float.BitIncrement(Limit), float.NaN, float.PositiveInfinity,
            float.NegativeInfinity, float.MaxValue, -float.MaxValue, 1e9f, 16_777_215f, 3e7f
        };
        var expectedValid = new[] { true, true, true, true, false, false, false, false, false, false, false, false, true, false };
        var fill = MathBlockValue.Scalar(-777f);
        var operation = MathBlockCatalog.Standard.Get(source);
        var contract = Cuda.MathBlockCudaDeviceModule.GetOperation($"{source}@1");
        // A valid vector holds finite values only: NaN and the infinities reach the operations as invalid scalars, and every row as one of the finite rows.
        var finiteRows = rows.Where(float.IsFinite).ToArray();
        var finiteValid = expectedValid.Where((_, row) => float.IsFinite(rows[row])).ToArray();
        var form = Form(source).Evaluate(MathBlockValue.Vector(finiteRows), fill).AsVector().ToArray();
        var flags = Validity(source).Evaluate(MathBlockValue.Vector(finiteRows)).AsBooleanVector().ToArray();
        for (var row = 0; row < rows.Length; row++)
        {
            var scalar = operation.Evaluate(MathBlockValue.Scalar(rows[row]));
            var dispatched = contract.EvaluateCoreCLR(MathBlockValue.Scalar(rows[row]));
            Assert.Equal(expectedValid[row], scalar.IsValid);
            Assert.Equal(expectedValid[row], dispatched.IsValid);
            if (scalar.IsValid)
                Assert.Equal(BitConverter.SingleToInt32Bits(scalar.AsScalar()), BitConverter.SingleToInt32Bits(dispatched.AsScalar()));
        }

        for (var row = 0; row < finiteRows.Length; row++)
        {
            Assert.Equal(finiteValid[row], flags[row]);
            if (finiteValid[row])
                Assert.Equal(
                    BitConverter.SingleToInt32Bits(operation.Evaluate(MathBlockValue.Scalar(finiteRows[row])).AsScalar()),
                    BitConverter.SingleToInt32Bits(form[row]));
            else
                Assert.Equal(-777f, form[row]);
        }
    }

    /// <summary>
    /// Compares the sine and cosine with those of the reduction by octants at every 7th positive float from 0 to 8192 (the sine is odd and the cosine even in
    /// both, so the negative half repeats it; every float would take about four minutes at nice 19, over the two-minute limit). Below 8192 the
    /// reduction by octants is exact, so the results differ only by rounding. Reports how many results differ and the largest difference.
    /// </summary>
    [Fact]
    public void ResultsInsideTheOldGoodRangeAgreeWithTheOldImplementationToRounding()
    {
        var last = BitConverter.SingleToInt32Bits(8192f);
        var count = (last / 7) + 1L;
        const int chunks = 64;
        var results = new OldVsNewOutcome[chunks];
        var options = new ParallelOptions { MaxDegreeOfParallelism = Math.Max(1, Environment.ProcessorCount) };
        _ = Parallel.For(0, chunks, options, chunk =>
        {
            var from = count * chunk / chunks;
            var to = count * (chunk + 1) / chunks;
            results[chunk] = CompareOldVsNewChunk(from, to);
        });

        var total = 0L;
        var sineDiffers = 0L;
        var cosineDiffers = 0L;
        var sineMax = 0.0;
        var cosineMax = 0.0;
        var sineAt = 0f;
        var cosineAt = 0f;
        foreach (var result in results)
        {
            total += result.Total;
            sineDiffers += result.SineDiffers;
            cosineDiffers += result.CosineDiffers;
            if (result.SineMax > sineMax)
            {
                sineMax = result.SineMax;
                sineAt = result.SineAt;
            }

            if (result.CosineMax > cosineMax)
            {
                cosineMax = result.CosineMax;
                cosineAt = result.CosineAt;
            }
        }

        output.WriteLine($"old vs new over {total} floats of [0, 8192] (every 7th): sine differs {sineDiffers} (max {sineMax:E3} at {sineAt:R}), cosine differs {cosineDiffers} (max {cosineMax:E3} at {cosineAt:R}).");
        Assert.True(sineMax <= 3e-7, $"sine max difference {sineMax}");
        Assert.True(cosineMax <= 3e-7, $"cosine max difference {cosineMax}");
    }

    [StructLayout(LayoutKind.Auto)]
    private readonly record struct OldVsNewOutcome(long Total, long SineDiffers, long CosineDiffers, double SineMax, double CosineMax, float SineAt, float CosineAt);

    // Bit-identical fused AVX2 evaluation of MathBlockTrigonometricOldOracle.Sine and .Cosine for 8 values in (0, 8192].
    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void EvalOldSinCosAvx2(Vector256<float> x, out Vector256<float> oldSine, out Vector256<float> oldCosine)
    {
        var octantValue = Avx.Floor(Avx.Divide(x, Vector256.Create(0.78539816339744830962f)));
        var octantFloat = Avx.Subtract(octantValue, Avx.Multiply(Avx.Floor(Avx.Multiply(octantValue, Vector256.Create(0.125f))), Vector256.Create(8f)));
        var octant = Avx.ConvertToVector256Int32WithTruncation(octantFloat);
        var oddBit = Avx2.And(octant, Vector256.Create(1));
        octant = Avx2.And(Avx2.Add(octant, oddBit), Vector256.Create(7));
        octantValue = Avx.Add(octantValue, Avx.ConvertToVector256Single(oddBit));

        var reduced = Avx.Subtract(x, Avx.Multiply(octantValue, Vector256.Create(0.78515625f)));
        reduced = Avx.Subtract(reduced, Avx.Multiply(octantValue, Vector256.Create(0.00024187564849853515625f)));
        reduced = Avx.Subtract(reduced, Avx.Multiply(octantValue, Vector256.Create(0.0000000377489497744594108f)));
        var square = Avx.Multiply(reduced, reduced);

        var cosPoly = Avx.Add(Avx.Multiply(Vector256.Create(-0.0000000000113585365213876817300f), square), Vector256.Create(0.00000000208757008419747316778f));
        cosPoly = Avx.Subtract(Avx.Multiply(cosPoly, square), Vector256.Create(0.000000275573141792967388112f));
        cosPoly = Avx.Add(Avx.Multiply(cosPoly, square), Vector256.Create(0.0000248015872888517045348f));
        cosPoly = Avx.Subtract(Avx.Multiply(cosPoly, square), Vector256.Create(0.00138888888888730564116f));
        cosPoly = Avx.Add(Avx.Multiply(cosPoly, square), Vector256.Create(0.0416666666666665929218f));
        var cosBase = Avx.Add(Avx.Subtract(Vector256.Create(1f), Avx.Multiply(Vector256.Create(0.5f), square)), Avx.Multiply(Avx.Multiply(square, square), cosPoly));

        var sinPoly = Avx.Subtract(Avx.Multiply(Vector256.Create(0.000000000158962301576546568060f), square), Vector256.Create(0.0000000250507477628578072866f));
        sinPoly = Avx.Add(Avx.Multiply(sinPoly, square), Vector256.Create(0.00000275573136213857245213f));
        sinPoly = Avx.Subtract(Avx.Multiply(sinPoly, square), Vector256.Create(0.000198412698295895385996f));
        sinPoly = Avx.Add(Avx.Multiply(sinPoly, square), Vector256.Create(0.00833333333332211858878f));
        sinPoly = Avx.Subtract(Avx.Multiply(sinPoly, square), Vector256.Create(0.166666666666666307295f));
        var sinBase = Avx.Add(reduced, Avx.Multiply(Avx.Multiply(reduced, square), sinPoly));

        // After rounding odd octants up, octant is in {0, 2, 4, 6}: bit 1 swaps sin/cos, bit 2 negates sin, and (octant + 2) bit 2 negates cos.
        var useCosMask = Avx2.CompareEqual(Avx2.And(octant, Vector256.Create(2)), Vector256.Create(2)).AsSingle();
        var sineSignMask = Avx2.ShiftLeftLogical(Avx2.And(octant, Vector256.Create(4)), 29).AsSingle();
        var cosineSignMask = Avx2.ShiftLeftLogical(Avx2.And(Avx2.Add(octant, Vector256.Create(2)), Vector256.Create(4)), 29).AsSingle();
        oldSine = Avx.Xor(Avx.BlendVariable(sinBase, cosBase, useCosMask), sineSignMask);
        oldCosine = Avx.Xor(Avx.BlendVariable(cosBase, sinBase, useCosMask), cosineSignMask);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void CompareOldVsNewValue(
        float x, float oldSine, float oldCosine,
        ref long sineDiffers, ref double sineMax, ref float sineAt,
        ref long cosineDiffers, ref double cosineMax, ref float cosineAt)
    {
        var newSine = MathBlockScalar.Sine(x);
        if (BitConverter.SingleToInt32Bits(newSine) != BitConverter.SingleToInt32Bits(oldSine))
        {
            sineDiffers++;
            var difference = Math.Abs((double)newSine - oldSine);
            if (difference > sineMax)
            {
                sineMax = difference;
                sineAt = x;
            }
        }

        var newCosine = MathBlockScalar.Cosine(x);
        if (BitConverter.SingleToInt32Bits(newCosine) != BitConverter.SingleToInt32Bits(oldCosine))
        {
            cosineDiffers++;
            var difference = Math.Abs((double)newCosine - oldCosine);
            if (difference > cosineMax)
            {
                cosineMax = difference;
                cosineAt = x;
            }
        }
    }

    private static unsafe OldVsNewOutcome CompareOldVsNewChunk(long from, long to)
    {
        var total = 0L;
        var sineDiffers = 0L;
        var cosineDiffers = 0L;
        var sineMax = 0.0;
        var cosineMax = 0.0;
        var sineAt = 0f;
        var cosineAt = 0f;
        var index = from;
        if (index == 0 && index < to)
        {
            CompareOldVsNewValue(
                0f, MathBlockTrigonometricOldOracle.Sine(0f), MathBlockTrigonometricOldOracle.Cosine(0f),
                ref sineDiffers, ref sineMax, ref sineAt, ref cosineDiffers, ref cosineMax, ref cosineAt);
            total++;
            index = 1;
        }

        var bits = (int)(index * 7);
        var pOld = stackalloc float[16];
        if (Avx2.IsSupported)
        {
            var offset7 = Vector256.Create(0, 7, 14, 21, 28, 35, 42, 49);
            while (index + 8 <= to)
            {
                var xVec = Avx2.Add(Vector256.Create(bits), offset7).AsSingle();
                EvalOldSinCosAvx2(xVec, out var oldSineVec, out var oldCosineVec);
                Avx.Store(pOld, oldSineVec);
                Avx.Store(pOld + 8, oldCosineVec);
                var b = bits;
                for (var lane = 0; lane < 8; lane++, b += 7)
                {
                    CompareOldVsNewValue(
                        BitConverter.Int32BitsToSingle(b), pOld[lane], pOld[lane + 8],
                        ref sineDiffers, ref sineMax, ref sineAt, ref cosineDiffers, ref cosineMax, ref cosineAt);
                }

                total += 8;
                index += 8;
                bits += 56;
            }
        }

        while (index < to)
        {
            var x = BitConverter.Int32BitsToSingle(bits);
            CompareOldVsNewValue(
                x, MathBlockTrigonometricOldOracle.Sine(x), MathBlockTrigonometricOldOracle.Cosine(x),
                ref sineDiffers, ref sineMax, ref sineAt, ref cosineDiffers, ref cosineMax, ref cosineAt);
            total++;
            index++;
            bits += 7;
        }

        return new OldVsNewOutcome(total, sineDiffers, cosineDiffers, sineMax, cosineMax, sineAt, cosineAt);
    }

    private sealed class TangentStats
    {
        private const double TwoTo23 = 8_388_608.0;
        private double worstUnits;
        private float worstArgument;
        private double worstMidUnits;
        private long checkedCount;

        public double WorstBoundRatio { get; private set; }

        public void Check(float x)
        {
            var actual = MathBlockScalar.Tangent(x);
            Assert.False(float.IsInfinity(actual));
            var (sine, cosine) = Math.SinCos((double)x);
            var absCosine = Math.Abs(cosine);
            if (absCosine < 1e-3)
                return;
            var reference = sine / cosine;
            var relativeError = Math.Abs(actual - reference) / Math.Abs(reference);
            var units = relativeError * TwoTo23;
            checkedCount++;
            // The sine and the cosine each have at most 2.5e-7 absolute error: the tangent's relative error is at most that over |sin| plus that over |cos|, plus its own rounding.
            var bound = (2.5e-7 * ((1.0 / Math.Abs(sine)) + (1.0 / absCosine))) + 1.2e-7;
            WorstBoundRatio = Math.Max(WorstBoundRatio, relativeError / bound);
            if (Math.Abs(reference) is >= 0.25 and <= 4)
                worstMidUnits = Math.Max(worstMidUnits, units);
            if (units > worstUnits)
            {
                worstUnits = units;
                worstArgument = x;
            }
        }

        public void Merge(TangentStats other)
        {
            checkedCount += other.checkedCount;
            WorstBoundRatio = Math.Max(WorstBoundRatio, other.WorstBoundRatio);
            worstMidUnits = Math.Max(worstMidUnits, other.worstMidUnits);
            if (other.worstUnits > worstUnits)
            {
                worstUnits = other.worstUnits;
                worstArgument = other.worstArgument;
            }
        }

        public void Report(ITestOutputHelper output) =>
            output.WriteLine($"tangent: {checkedCount} arguments with |cos| >= 1e-3; max relative error {worstUnits:F2} x 2^-23 at x={worstArgument:R}; worst ratio to the bound {WorstBoundRatio:F3}; max relative error {worstMidUnits:F2} x 2^-23 where 0.25 <= |tan| <= 4.");
    }

    private sealed class Stats
    {
        private double sineMax;
        private double cosineMax;
        private float sineAt;
        private float cosineAt;
        private long count;

        public void Check(float x)
        {
            count++;
            var sine = MathBlockScalar.Sine(x);
            var cosine = MathBlockScalar.Cosine(x);
            var (refSine, refCosine) = Math.SinCos((double)x);
            UpdateError(x, Math.Abs(sine - refSine), Math.Abs(cosine - refCosine));

            // The sine is odd and the cosine even bit for bit.
            if (BitConverter.SingleToInt32Bits(MathBlockScalar.Sine(-x)) != BitConverter.SingleToInt32Bits(-sine) && x != 0f)
                throw new InvalidOperationException($"sine is not odd at {x:R}");
            if (BitConverter.SingleToInt32Bits(MathBlockScalar.Cosine(-x)) != BitConverter.SingleToInt32Bits(cosine))
                throw new InvalidOperationException($"cosine is not even at {x:R}");
        }

        // Checks x > 0 and -x together without calling Sine, Cosine, or SinCos twice per magnitude.
        public void CheckPair(float x)
        {
            count += 2;
            var sine = MathBlockScalar.Sine(x);
            if (BitConverter.SingleToInt32Bits(MathBlockScalar.Sine(-x)) != BitConverter.SingleToInt32Bits(-sine))
                throw new InvalidOperationException($"sine is not odd at {x:R}");
            var cosine = MathBlockScalar.Cosine(x);
            if (BitConverter.SingleToInt32Bits(MathBlockScalar.Cosine(-x)) != BitConverter.SingleToInt32Bits(cosine))
                throw new InvalidOperationException($"cosine is not even at {x:R}");
            var (refSine, refCosine) = Math.SinCos((double)x);
            UpdateError(x, Math.Abs(sine - refSine), Math.Abs(cosine - refCosine));
        }

        public void Merge(Stats other)
        {
            count += other.count;
            if (other.sineMax > sineMax)
            {
                sineMax = other.sineMax;
                sineAt = other.sineAt;
            }

            if (other.cosineMax > cosineMax)
            {
                cosineMax = other.cosineMax;
                cosineAt = other.cosineAt;
            }
        }

        public void Report(ITestOutputHelper output, string label) =>
            output.WriteLine($"{label}: {count} arguments; max sine error {sineMax:E3} at x={sineAt:R}; max cosine error {cosineMax:E3} at x={cosineAt:R}.");

        public void AssertWithin()
        {
            Assert.True(sineMax <= AbsoluteBound, $"sine error {sineMax:E3} at {sineAt:R}");
            Assert.True(cosineMax <= AbsoluteBound, $"cosine error {cosineMax:E3} at {cosineAt:R}");
        }

        private void UpdateError(float x, double sineError, double cosineError)
        {
            if (sineError > sineMax)
            {
                sineMax = sineError;
                sineAt = x;
            }

            if (cosineError > cosineMax)
            {
                cosineMax = cosineError;
                cosineAt = x;
            }
        }
    }
}
