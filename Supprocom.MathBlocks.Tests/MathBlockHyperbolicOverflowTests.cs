using Xunit.Abstractions;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Verifies the hyperbolic sine and cosine stay finite up to |x| of about 89.415 (the exponential overflows at 88.72), stay within 1 ULP of
/// <see cref="Math.Sinh(double)"/> and <see cref="Math.Cosh(double)"/> with exact odd/even symmetry across the full finite sweep, and verifies
/// the declared domain 0..34 of the factorial.
/// </summary>
public sealed class MathBlockHyperbolicOverflowTests(ITestOutputHelper output)
{
    private const float FullRangeFrom = 70f;
    private const float Upper = 88.8f;
    private const int Stride = 7;

    // Below 2^-13 (0x3900_0000), sinh(x) = x + O(x^3/6) rounds exactly to x and cosh(x) = 1 + O(x^2/2) rounds exactly to 1f.
    private const int TinyCutoffBits = 0x3900_0000;
    private const int HalfBits = 0x3f00_0000;
    private const int OneBits = 0x3f80_0000;
    private const int InfinityBits = 0x7f80_0000;

    // A sweep runs its floats in chunks side by side. A chunk stops at its first failing float, and the first failing float of the lowest chunk
    // is then asserted.
    private const int Chunks = 128;

    private static readonly ParallelOptions Sweep = new() { MaxDegreeOfParallelism = Math.Max(1, Environment.ProcessorCount) };

    // Fuses sinh and cosh accuracy and symmetry checks into one pass so each magnitude is swept once for both functions and both signs.
    private static readonly Lazy<SweepOutcome> CachedSweep = new(RunFusedAccuracySweep, LazyThreadSafetyMode.ExecutionAndPublication);

    /// <summary>
    /// Verifies the hyperbolic sine stays within 1 ULP of <see cref="Math.Sinh(double)"/> and preserves exact bit-for-bit odd symmetry across
    /// every float of +-[70, 88.8] and every 7th float of +-[0, 70].
    /// </summary>
    [Fact]
    public void HyperbolicSineIsWithinOneUlpOfMathSinh() =>
        VerifyAccuracyAndSymmetry("sinh", cosine: false);

    /// <summary>
    /// Verifies the hyperbolic cosine stays within 1 ULP of <see cref="Math.Cosh(double)"/> and preserves exact bit-for-bit even symmetry across
    /// every float of +-[70, 88.8] and every 7th float of +-[0, 70].
    /// </summary>
    [Fact]
    public void HyperbolicCosineIsWithinOneUlpOfMathCosh() =>
        VerifyAccuracyAndSymmetry("cosh", cosine: true);

    /// <summary>
    /// Verifies for every float of +-[88.7, 89.5] that the hyperbolic sine is within 4 * 2^-23 relative of Math.Sinh on the double where that is within
    /// float range, and is an infinity (invalid) where it is beyond.
    /// </summary>
    [Fact]
    public void HyperbolicSineIsAccurateAcrossTheOverflowEdge() =>
        VerifyEdgeAccuracy("sinh", cosine: false);

    /// <summary>
    /// Verifies for every float of +-[88.7, 89.5] that the hyperbolic cosine is within 4 * 2^-23 relative of Math.Cosh on the double where that is within
    /// float range, and is +infinity (invalid) where it is beyond.
    /// </summary>
    [Fact]
    public void HyperbolicCosineIsAccurateAcrossTheOverflowEdge() =>
        VerifyEdgeAccuracy("cosh", cosine: true);

    /// <summary>Verifies NaN stays NaN, the infinities stay infinite and the signs are right beyond the old overflow.</summary>
    [Fact]
    public void HyperbolicSineAndCosineKeepNaNAndSignsAtTheEdges()
    {
        Assert.True(float.IsNaN(MathBlockScalar.HyperbolicSine(float.NaN)));
        Assert.True(float.IsNaN(MathBlockScalar.HyperbolicCosine(float.NaN)));
        Assert.Equal(float.PositiveInfinity, MathBlockScalar.HyperbolicSine(float.PositiveInfinity));
        Assert.Equal(float.NegativeInfinity, MathBlockScalar.HyperbolicSine(float.NegativeInfinity));
        Assert.Equal(float.PositiveInfinity, MathBlockScalar.HyperbolicCosine(float.NegativeInfinity));
        Assert.True(float.IsFinite(MathBlockScalar.HyperbolicSine(89f)) && MathBlockScalar.HyperbolicSine(89f) > 0f);
        Assert.True(float.IsFinite(MathBlockScalar.HyperbolicSine(-89f)) && MathBlockScalar.HyperbolicSine(-89f) < 0f);
        Assert.True(float.IsInfinity(MathBlockScalar.HyperbolicSine(89.5f)));
        Assert.True(float.IsInfinity(MathBlockScalar.HyperbolicCosine(89.5f)));
        Assert.True(float.IsInfinity(MathBlockScalar.HyperbolicCosine(1e30f)));
        Assert.Equal(BitConverter.SingleToInt32Bits(-0f), BitConverter.SingleToInt32Bits(MathBlockScalar.HyperbolicSine(-0f)));
    }

    /// <summary>Verifies 34! is finite and valid and 35! is invalid, on the scalar API, the scalar block and the elementwise form with its validity sibling.</summary>
    [Fact]
    public void FactorialOf34IsValidAndOf35IsInvalid()
    {
        Assert.True(float.IsFinite(MathBlockProbability.Factorial(34)));
        Assert.True(float.IsInfinity(MathBlockProbability.Factorial(35)));

        var single34 = Run("combinatorics.factorial@1", [MathBlockValue.Scalar(34f)]);
        Assert.True(single34.IsValid);
        Assert.Equal(MathBlockProbability.Factorial(34), single34.AsScalar());
        foreach (var invalid in new[] { 35f, 36f, 170f, 171f, -1f, 2.5f })
            Assert.False(Run("combinatorics.factorial@1", [MathBlockValue.Scalar(invalid)]).IsValid, $"{invalid} must be invalid");

        var rows = new[] { 0f, 1f, 33f, 34f, 35f, 170f, 171f, 5f };
        var form = Run("elementwise.combinatorics.factorial@1", [MathBlockValue.Vector(rows), MathBlockValue.Scalar(-777f)]);
        Assert.True(form.IsValid);
        var values = form.AsVector();
        Assert.Equal(MathBlockProbability.Factorial(34), values[3]);
        Assert.Equal(MathBlockProbability.Factorial(33), values[2]);
        Assert.Equal(120f, values[7]);
        foreach (var index in new[] { 4, 5, 6 })
            Assert.Equal(-777f, values[index]);

        var validity = Run("elementwise-valid.combinatorics.factorial@1", [MathBlockValue.Vector(rows)]).AsBooleanVector();
        Assert.Equal(new[] { true, true, true, true, false, false, false, true }, validity.ToArray());
    }

    private static MathBlockValue Run(string identity, IReadOnlyList<MathBlockValue> values)
    {
        var (program, inputs) = MathBlockCudaDomainDeviceTests.Build(identity, values);
        return MathBlocksCoreCLRWorker.Shared.Execute(program, inputs)["result"];
    }

    private sealed record SideOutcome(long Checked, int MaxUlp, float? Failing);

    private sealed record SweepOutcome(SideOutcome Sine, SideOutcome Cosine);

    private void VerifyAccuracyAndSymmetry(string name, bool cosine)
    {
        var outcome = CachedSweep.Value;
        var side = cosine ? outcome.Cosine : outcome.Sine;
        if (side.Failing is { } value)
            AssertSweepValue(name, cosine, value);

        Assert.True(side.Checked > 0);
        output.WriteLine($"{name}: {side.Checked} floats within {side.MaxUlp} ULP of reference with exact symmetry (every float of +-[70, {Upper}], every {Stride}th of +-[0, 70]).");
    }

    private static void AssertSweepValue(string name, bool cosine, float value)
    {
        var pos = MathF.Abs(value);
        var neg = -pos;
        var actualPos = cosine ? MathBlockScalar.HyperbolicCosine(pos) : MathBlockScalar.HyperbolicSine(pos);
        var actualNeg = cosine ? MathBlockScalar.HyperbolicCosine(neg) : MathBlockScalar.HyperbolicSine(neg);
        var actualPosBits = BitConverter.SingleToInt32Bits(actualPos);
        var actualNegBits = BitConverter.SingleToInt32Bits(actualNeg);
        var expectedSymmetryBits = cosine ? actualPosBits : actualPosBits ^ int.MinValue;
        Assert.Equal(expectedSymmetryBits, actualNegBits);

        var expected = (float)(cosine ? Math.Cosh(pos) : Math.Sinh(pos));
        var expectedBits = BitConverter.SingleToInt32Bits(expected);
        // The hyperbolic cosine is never below 1.
        Assert.False(cosine && actualPos < 1f, $"{name}({pos:R}) is below 1: {actualPos:R}");
        Assert.True(
            WithinOneUlpNonNegative(actualPosBits, expectedBits, out var ulp),
            $"{name}({pos:R}): actual {actualPos:R} (0x{actualPosBits:X8}), expected {expected:R} (0x{expectedBits:X8}), ulp {ulp}");
    }

    private static bool WithinOneUlpNonNegative(int actualBits, int expectedBits, out int ulp)
    {
        if (expectedBits == 0)
        {
            ulp = actualBits == 0 ? 0 : int.MaxValue;
            return actualBits == 0;
        }

        if (expectedBits == InfinityBits)
        {
            ulp = actualBits == InfinityBits ? 0 : int.MaxValue;
            return actualBits == InfinityBits;
        }

        if (actualBits < 0 || actualBits >= InfinityBits)
        {
            ulp = int.MaxValue;
            return false;
        }

        ulp = Math.Abs(actualBits - expectedBits);
        return ulp <= 1;
    }

    private static void CheckPair(
        int bits, int refSinhBits, int refCoshBits,
        ref long sinhChecked, ref int sinhMaxUlp, ref float? sinhFail,
        ref long coshChecked, ref int coshMaxUlp, ref float? coshFail)
    {
        var xPos = BitConverter.Int32BitsToSingle(bits);
        var xNeg = BitConverter.Int32BitsToSingle(bits | int.MinValue);

        if (sinhFail is null)
        {
            var posBits = BitConverter.SingleToInt32Bits(MathBlockScalar.HyperbolicSine(xPos));
            var negBits = BitConverter.SingleToInt32Bits(MathBlockScalar.HyperbolicSine(xNeg));
            if (negBits == (posBits ^ int.MinValue) && WithinOneUlpNonNegative(posBits, refSinhBits, out var ulp))
            {
                if (ulp > sinhMaxUlp)
                    sinhMaxUlp = ulp;
                sinhChecked += 2;
            }
            else
            {
                sinhFail = xPos;
            }
        }

        if (coshFail is null)
        {
            var posBits = BitConverter.SingleToInt32Bits(MathBlockScalar.HyperbolicCosine(xPos));
            var negBits = BitConverter.SingleToInt32Bits(MathBlockScalar.HyperbolicCosine(xNeg));
            // The hyperbolic cosine is never below 1.
            if (negBits == posBits && BitConverter.Int32BitsToSingle(posBits) >= 1f && WithinOneUlpNonNegative(posBits, refCoshBits, out var ulp))
            {
                if (ulp > coshMaxUlp)
                    coshMaxUlp = ulp;
                coshChecked += 2;
            }
            else
            {
                coshFail = xPos;
            }
        }
    }

    private static void RunAccuracySegment(
        long index, long end, int bits, int step,
        ref long sinhChecked, ref int sinhMaxUlp, ref float? sinhFail,
        ref long coshChecked, ref int coshMaxUlp, ref float? coshFail)
    {
        while (index < end && bits < TinyCutoffBits && (sinhFail is null || coshFail is null))
        {
            CheckPair(bits, bits, OneBits, ref sinhChecked, ref sinhMaxUlp, ref sinhFail, ref coshChecked, ref coshMaxUlp, ref coshFail);
            bits += step;
            index++;
        }

        while (index < end && bits < HalfBits && (sinhFail is null || coshFail is null))
        {
            var xPos = BitConverter.Int32BitsToSingle(bits);
            var refSinhBits = BitConverter.SingleToInt32Bits((float)Math.Sinh(xPos));
            var refCoshBits = BitConverter.SingleToInt32Bits((float)Math.Cosh(xPos));
            CheckPair(bits, refSinhBits, refCoshBits, ref sinhChecked, ref sinhMaxUlp, ref sinhFail, ref coshChecked, ref coshMaxUlp, ref coshFail);
            bits += step;
            index++;
        }

        while (index < end && (sinhFail is null || coshFail is null))
        {
            var xPos = BitConverter.Int32BitsToSingle(bits);
            var expValue = Math.Exp(xPos);
            var invExp = 1.0 / expValue;
            var refSinhBits = BitConverter.SingleToInt32Bits((float)(0.5 * (expValue - invExp)));
            var refCoshBits = BitConverter.SingleToInt32Bits((float)(0.5 * (expValue + invExp)));
            CheckPair(bits, refSinhBits, refCoshBits, ref sinhChecked, ref sinhMaxUlp, ref sinhFail, ref coshChecked, ref coshMaxUlp, ref coshFail);
            bits += step;
            index++;
        }
    }

    private static SweepOutcome RunFusedAccuracySweep()
    {
        var stop = BitConverter.SingleToInt32Bits(Upper);
        var full = BitConverter.SingleToInt32Bits(FullRangeFrom);
        // The floats are every Stride-th from 0 below full, then every float from full through stop inclusive.
        var strided = (full + Stride - 1L) / Stride;
        var count = strided + (stop - full + 1);
        var sinhChunks = new SideOutcome[Chunks];
        var coshChunks = new SideOutcome[Chunks];
        Parallel.For(0, Chunks, Sweep, chunk =>
        {
            long sinhChecked = 0, coshChecked = 0;
            int sinhMaxUlp = 0, coshMaxUlp = 0;
            float? sinhFail = null, coshFail = null;
            var index = count * chunk / Chunks;
            var end = count * (chunk + 1) / Chunks;
            var stridedEnd = Math.Min(end, strided);
            if (index < stridedEnd)
            {
                RunAccuracySegment(index, stridedEnd, (int)(index * Stride), Stride, ref sinhChecked, ref sinhMaxUlp, ref sinhFail, ref coshChecked, ref coshMaxUlp, ref coshFail);
                index = stridedEnd;
            }

            if (index < end && (sinhFail is null || coshFail is null))
            {
                var fullBits = (int)(full + (index - strided));
                RunAccuracySegment(index, end, fullBits, 1, ref sinhChecked, ref sinhMaxUlp, ref sinhFail, ref coshChecked, ref coshMaxUlp, ref coshFail);
            }

            sinhChunks[chunk] = new SideOutcome(sinhChecked, sinhMaxUlp, sinhFail);
            coshChunks[chunk] = new SideOutcome(coshChecked, coshMaxUlp, coshFail);
        });

        static SideOutcome Merge(SideOutcome[] items)
        {
            long totalChecked = 0;
            var maxUlp = 0;
            float? failing = null;
            foreach (var item in items)
            {
                failing ??= item.Failing;
                totalChecked += item.Checked;
                if (item.MaxUlp > maxUlp)
                    maxUlp = item.MaxUlp;
            }

            return new SideOutcome(totalChecked, maxUlp, failing);
        }

        return new SweepOutcome(Merge(sinhChunks), Merge(coshChunks));
    }

    private void VerifyEdgeAccuracy(string name, bool cosine)
    {
        var first = BitConverter.SingleToInt32Bits(88.7f);
        var last = BitConverter.SingleToInt32Bits(89.5f);
        var count = last - first + 1L;
        var bound = 4 * Math.Pow(2, -23);
        var chunks = new (long Finite, long Infinite, double MaxError, float? Failing)[Chunks];
        Parallel.For(0, Chunks, Sweep, chunk =>
        {
            var largestHere = 0d;
            long finiteHere = 0;
            long infiniteHere = 0;
            float? failing = null;
            var end = count * (chunk + 1) / Chunks;
            for (var index = count * chunk / Chunks; index < end && failing is null; index++)
            {
                var bits = (int)(first + index);
                for (var sign = 0; sign < 2 && failing is null; sign++)
                {
                    var value = BitConverter.Int32BitsToSingle(sign == 0 ? bits : bits | int.MinValue);
                    var expected = cosine ? Math.Cosh(value) : Math.Sinh(value);
                    var actual = cosine ? MathBlockScalar.HyperbolicCosine(value) : MathBlockScalar.HyperbolicSine(value);
                    if (Math.Abs(expected) <= float.MaxValue)
                    {
                        var error = Math.Abs(actual - expected) / Math.Abs(expected);
                        if (float.IsFinite(actual) && error <= bound)
                        {
                            largestHere = Math.Max(largestHere, error);
                            finiteHere++;
                        }
                        else
                        {
                            failing = value;
                        }
                    }
                    else if (float.IsInfinity(actual) && Math.Sign(actual) == Math.Sign(expected))
                    {
                        infiniteHere++;
                    }
                    else
                    {
                        failing = value;
                    }
                }
            }

            chunks[chunk] = (finiteHere, infiniteHere, largestHere, failing);
        });

        var maxError = 0d;
        long finiteCount = 0;
        long infiniteCount = 0;
        foreach (var chunk in chunks)
        {
            if (chunk.Failing is { } value)
            {
                var actual = cosine ? MathBlockScalar.HyperbolicCosine(value) : MathBlockScalar.HyperbolicSine(value);
                var expected = cosine ? Math.Cosh(value) : Math.Sinh(value);
                AssertEdgeValue(name, value, actual, expected);
            }
            maxError = Math.Max(maxError, chunk.MaxError);
            finiteCount += chunk.Finite;
            infiniteCount += chunk.Infinite;
        }

        output.WriteLine($"{name}: {finiteCount} finite and {infiniteCount} infinite floats of +-[88.7, 89.5]; max relative error {maxError:R} = {maxError / Math.Pow(2, -23):F3} * 2^-23.");
    }

    private static void AssertEdgeValue(string name, float value, float actual, double expected)
    {
        if (Math.Abs(expected) <= float.MaxValue)
        {
            Assert.True(float.IsFinite(actual), $"{name}({value:R}) must be finite");
            var error = Math.Abs(actual - expected) / Math.Abs(expected);
            Assert.True(error <= 4 * Math.Pow(2, -23), $"{name}({value:R}) error {error:R}");
        }
        else
        {
            Assert.True(float.IsInfinity(actual) && Math.Sign(actual) == Math.Sign(expected), $"{name}({value:R}) must be an infinity of the sign of {expected:R}");
        }
    }
}
