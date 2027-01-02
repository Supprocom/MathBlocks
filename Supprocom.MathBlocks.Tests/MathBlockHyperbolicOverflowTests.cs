using Supprocom.MathBlocks.Cuda;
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
    private const int BatchPairs = 2048;

    private static readonly MathBlockOperation HyperbolicSineOperation = MathBlockCatalog.Standard.Get("scalar.hyperbolic-sine");
    private static readonly MathBlockOperation HyperbolicCosineOperation = MathBlockCatalog.Standard.Get("scalar.hyperbolic-cosine");
    private static readonly MathBlockOperation FactorialOperation = MathBlockCatalog.Standard.Get("combinatorics.factorial");
    private static readonly MathBlockCudaOperationContract ElementwiseSineContract = MathBlockCudaDeviceModule.GetOperation("elementwise.scalar.hyperbolic-sine@1");
    private static readonly MathBlockCudaOperationContract ElementwiseCosineContract = MathBlockCudaDeviceModule.GetOperation("elementwise.scalar.hyperbolic-cosine@1");
    private static readonly MathBlockValue FillValue = MathBlockValue.Scalar(0f);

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

    /// <summary>Verifies NaN and infinities are invalid and the signs are right beyond the old overflow.</summary>
    [Fact]
    public void HyperbolicSineAndCosineKeepNaNAndSignsAtTheEdges()
    {
        Assert.False(HyperbolicSineOperation.Evaluate([MathBlockValue.Scalar(float.NaN)]).IsValid);
        Assert.False(HyperbolicCosineOperation.Evaluate([MathBlockValue.Scalar(float.NaN)]).IsValid);
        Assert.False(HyperbolicSineOperation.Evaluate([MathBlockValue.Scalar(float.PositiveInfinity)]).IsValid);
        Assert.False(HyperbolicSineOperation.Evaluate([MathBlockValue.Scalar(float.NegativeInfinity)]).IsValid);
        Assert.False(HyperbolicCosineOperation.Evaluate([MathBlockValue.Scalar(float.NegativeInfinity)]).IsValid);
        var pos89 = HyperbolicSineOperation.Evaluate([MathBlockValue.Scalar(89f)]);
        var neg89 = HyperbolicSineOperation.Evaluate([MathBlockValue.Scalar(-89f)]);
        Assert.True(pos89.IsValid && pos89.AsScalar() > 0f);
        Assert.True(neg89.IsValid && neg89.AsScalar() < 0f);
        Assert.False(HyperbolicSineOperation.Evaluate([MathBlockValue.Scalar(89.5f)]).IsValid);
        Assert.False(HyperbolicCosineOperation.Evaluate([MathBlockValue.Scalar(89.5f)]).IsValid);
        Assert.False(HyperbolicCosineOperation.Evaluate([MathBlockValue.Scalar(1e30f)]).IsValid);
        Assert.Equal(
            BitConverter.SingleToInt32Bits(-0f),
            BitConverter.SingleToInt32Bits(HyperbolicSineOperation.Evaluate([MathBlockValue.Scalar(-0f)]).AsScalar()));
    }

    /// <summary>Verifies 34! is finite and valid and 35! is invalid, on the scalar block and the elementwise form with its validity sibling.</summary>
    [Fact]
    public void FactorialOf34IsValidAndOf35IsInvalid()
    {
        var fact34 = FactorialOperation.Evaluate([MathBlockValue.Scalar(34f)]);
        var fact33 = FactorialOperation.Evaluate([MathBlockValue.Scalar(33f)]);
        Assert.True(fact34.IsValid && float.IsFinite(fact34.AsScalar()));
        Assert.True(fact33.IsValid && float.IsFinite(fact33.AsScalar()));
        Assert.False(FactorialOperation.Evaluate([MathBlockValue.Scalar(35f)]).IsValid);

        var single34 = Run("combinatorics.factorial@1", [MathBlockValue.Scalar(34f)]);
        Assert.True(single34.IsValid);
        Assert.Equal(fact34.AsScalar(), single34.AsScalar());
        foreach (var invalid in new[] { 35f, 36f, 170f, 171f, -1f, 2.5f })
            Assert.False(Run("combinatorics.factorial@1", [MathBlockValue.Scalar(invalid)]).IsValid, $"{invalid} must be invalid");

        var rows = new[] { 0f, 1f, 33f, 34f, 35f, 170f, 171f, 5f };
        var form = Run("elementwise.combinatorics.factorial@1", [MathBlockValue.Vector(rows), MathBlockValue.Scalar(-777f)]);
        Assert.True(form.IsValid);
        var values = form.AsVector();
        Assert.Equal(fact34.AsScalar(), values[3]);
        Assert.Equal(fact33.AsScalar(), values[2]);
        Assert.Equal(120f, values[7]);
        foreach (var index in new[] { 4, 5, 6 })
            Assert.Equal(-777f, values[index]);

        var validity = Run("elementwise-valid.combinatorics.factorial@1", [MathBlockValue.Vector(rows)]).AsBooleanVector();
        Assert.Equal(new[] { true, true, true, true, false, false, false, true }, validity.ToArray());
    }

    private static MathBlockValue Run(string identity, IReadOnlyList<MathBlockValue> values)
    {
        var (program, inputs) = MathBlockCudaDomainDeviceTests.Build(identity, values);
        return new MathBlocksCoreCLRWorker().Execute(program, inputs).Outputs["result"];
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
        var operation = cosine ? HyperbolicCosineOperation : HyperbolicSineOperation;
        var actualPos = operation.Evaluate([MathBlockValue.Scalar(pos)]).AsScalar();
        var actualNeg = operation.Evaluate([MathBlockValue.Scalar(neg)]).AsScalar();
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

    private static (int RefSinhBits, int RefCoshBits) ReferenceBits(int bits)
    {
        if (bits < TinyCutoffBits)
            return (bits, OneBits);
        var xPos = BitConverter.Int32BitsToSingle(bits);
        if (bits < HalfBits)
            return (BitConverter.SingleToInt32Bits((float)Math.Sinh(xPos)), BitConverter.SingleToInt32Bits((float)Math.Cosh(xPos)));
        var expValue = Math.Exp(xPos);
        var invExp = 1.0 / expValue;
        return (
            BitConverter.SingleToInt32Bits((float)(0.5 * (expValue - invExp))),
            BitConverter.SingleToInt32Bits((float)(0.5 * (expValue + invExp))));
    }

    private static void CheckBatch(
        int startBits, int step, int pairs,
        float[] sinhOut, bool[] sinhValid,
        float[] coshOut, bool[] coshValid,
        ref long sinhChecked, ref int sinhMaxUlp, ref float? sinhFail,
        ref long coshChecked, ref int coshMaxUlp, ref float? coshFail)
    {
        var count = pairs * 2;
        var batch = new float[count];
        for (var i = 0; i < pairs; i++)
        {
            var bits = startBits + (i * step);
            batch[2 * i] = BitConverter.Int32BitsToSingle(bits);
            batch[(2 * i) + 1] = BitConverter.Int32BitsToSingle(bits | int.MinValue);
        }

        var input = MathBlockValue.VectorOwned(batch, default);
        if (sinhFail is null)
            _ = ElementwiseSineContract.EvaluateCoreCLR([input, FillValue], sinhOut.AsSpan(0, count), sinhValid.AsSpan(0, count), MathBlockDomainOptions.Default);
        if (coshFail is null)
            _ = ElementwiseCosineContract.EvaluateCoreCLR([input, FillValue], coshOut.AsSpan(0, count), coshValid.AsSpan(0, count), MathBlockDomainOptions.Default);

        for (var i = 0; i < pairs && (sinhFail is null || coshFail is null); i++)
        {
            var bits = startBits + (i * step);
            var (refSinhBits, refCoshBits) = ReferenceBits(bits);
            var even = 2 * i;
            if (sinhFail is null)
            {
                var posBits = BitConverter.SingleToInt32Bits(sinhOut[even]);
                var negBits = BitConverter.SingleToInt32Bits(sinhOut[even + 1]);
                if (sinhValid[even] && sinhValid[even + 1] && negBits == (posBits ^ int.MinValue) && WithinOneUlpNonNegative(posBits, refSinhBits, out var ulp))
                {
                    if (ulp > sinhMaxUlp)
                        sinhMaxUlp = ulp;
                    sinhChecked += 2;
                }
                else
                {
                    sinhFail = batch[even];
                }
            }

            if (coshFail is null)
            {
                var posBits = BitConverter.SingleToInt32Bits(coshOut[even]);
                var negBits = BitConverter.SingleToInt32Bits(coshOut[even + 1]);
                // The hyperbolic cosine is never below 1.
                if (coshValid[even] && coshValid[even + 1] && negBits == posBits && coshOut[even] >= 1f && WithinOneUlpNonNegative(posBits, refCoshBits, out var ulp))
                {
                    if (ulp > coshMaxUlp)
                        coshMaxUlp = ulp;
                    coshChecked += 2;
                }
                else
                {
                    coshFail = batch[even];
                }
            }
        }
    }

    private static void RunAccuracySegment(
        long index, long end, int bits, int step,
        float[] sinhOut, bool[] sinhValid,
        float[] coshOut, bool[] coshValid,
        ref long sinhChecked, ref int sinhMaxUlp, ref float? sinhFail,
        ref long coshChecked, ref int coshMaxUlp, ref float? coshFail)
    {
        while (index < end && (sinhFail is null || coshFail is null))
        {
            var pairs = (int)Math.Min(BatchPairs, end - index);
            CheckBatch(bits, step, pairs, sinhOut, sinhValid, coshOut, coshValid, ref sinhChecked, ref sinhMaxUlp, ref sinhFail, ref coshChecked, ref coshMaxUlp, ref coshFail);
            bits += pairs * step;
            index += pairs;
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
            var sinhOut = new float[BatchPairs * 2];
            var coshOut = new float[BatchPairs * 2];
            var sinhValid = new bool[BatchPairs * 2];
            var coshValid = new bool[BatchPairs * 2];
            var index = count * chunk / Chunks;
            var end = count * (chunk + 1) / Chunks;
            var stridedEnd = Math.Min(end, strided);
            if (index < stridedEnd)
            {
                RunAccuracySegment(index, stridedEnd, (int)(index * Stride), Stride, sinhOut, sinhValid, coshOut, coshValid, ref sinhChecked, ref sinhMaxUlp, ref sinhFail, ref coshChecked, ref coshMaxUlp, ref coshFail);
                index = stridedEnd;
            }

            if (index < end && (sinhFail is null || coshFail is null))
            {
                var fullBits = (int)(full + (index - strided));
                RunAccuracySegment(index, end, fullBits, 1, sinhOut, sinhValid, coshOut, coshValid, ref sinhChecked, ref sinhMaxUlp, ref sinhFail, ref coshChecked, ref coshMaxUlp, ref coshFail);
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

    private static (long Finite, long Infinite, double MaxError, float? Failing) VerifyEdgeChunk(
        int first, long start, long end, double bound, bool cosine, MathBlockCudaOperationContract contract)
    {
        var largestHere = 0d;
        long finiteHere = 0;
        long infiniteHere = 0;
        float? failing = null;
        var outValues = new float[BatchPairs * 2];
        var outValid = new bool[BatchPairs * 2];
        for (var index = start; index < end && failing is null;)
        {
            var pairs = (int)Math.Min(BatchPairs, end - index);
            var batch = new float[pairs * 2];
            for (var i = 0; i < pairs; i++)
            {
                var bits = (int)(first + index + i);
                batch[2 * i] = BitConverter.Int32BitsToSingle(bits);
                batch[(2 * i) + 1] = BitConverter.Int32BitsToSingle(bits | int.MinValue);
            }

            var input = MathBlockValue.VectorOwned(batch, default);
            _ = contract.EvaluateCoreCLR([input, FillValue], outValues.AsSpan(0, batch.Length), outValid.AsSpan(0, batch.Length), MathBlockDomainOptions.Default);
            for (var j = 0; j < batch.Length && failing is null; j++)
            {
                var value = batch[j];
                var expected = cosine ? Math.Cosh(value) : Math.Sinh(value);
                if (Math.Abs(expected) <= float.MaxValue)
                {
                    var actual = outValues[j];
                    var error = Math.Abs(actual - expected) / Math.Abs(expected);
                    if (outValid[j] && float.IsFinite(actual) && error <= bound)
                    {
                        largestHere = Math.Max(largestHere, error);
                        finiteHere++;
                    }
                    else
                    {
                        failing = value;
                    }
                }
                else if (!outValid[j])
                {
                    infiniteHere++;
                }
                else
                {
                    failing = value;
                }
            }

            index += pairs;
        }

        return (finiteHere, infiniteHere, largestHere, failing);
    }

    private void VerifyEdgeAccuracy(string name, bool cosine)
    {
        var first = BitConverter.SingleToInt32Bits(88.7f);
        var last = BitConverter.SingleToInt32Bits(89.5f);
        var count = last - first + 1L;
        var bound = 4 * Math.Pow(2, -23);
        var contract = cosine ? ElementwiseCosineContract : ElementwiseSineContract;
        var operation = cosine ? HyperbolicCosineOperation : HyperbolicSineOperation;
        var chunks = new (long Finite, long Infinite, double MaxError, float? Failing)[Chunks];
        Parallel.For(0, Chunks, Sweep, chunk =>
        {
            chunks[chunk] = VerifyEdgeChunk(first, count * chunk / Chunks, count * (chunk + 1) / Chunks, bound, cosine, contract);
        });

        var maxError = 0d;
        long finiteCount = 0;
        long infiniteCount = 0;
        foreach (var chunk in chunks)
        {
            if (chunk.Failing is { } value)
            {
                var actual = operation.Evaluate([MathBlockValue.Scalar(value)]);
                var expected = cosine ? Math.Cosh(value) : Math.Sinh(value);
                AssertEdgeValue(name, value, actual, expected);
            }
            maxError = Math.Max(maxError, chunk.MaxError);
            finiteCount += chunk.Finite;
            infiniteCount += chunk.Infinite;
        }

        output.WriteLine($"{name}: {finiteCount} finite and {infiniteCount} infinite floats of +-[88.7, 89.5]; max relative error {maxError:R} = {maxError / Math.Pow(2, -23):F3} * 2^-23.");
    }

    private static void AssertEdgeValue(string name, float value, MathBlockValue actual, double expected)
    {
        if (Math.Abs(expected) <= float.MaxValue)
        {
            Assert.True(actual.IsValid && float.IsFinite(actual.AsScalar()), $"{name}({value:R}) must be finite");
            var error = Math.Abs(actual.AsScalar() - expected) / Math.Abs(expected);
            Assert.True(error <= 4 * Math.Pow(2, -23), $"{name}({value:R}) error {error:R}");
        }
        else
        {
            Assert.False(actual.IsValid, $"{name}({value:R}) must be invalid (overflows float)");
        }
    }
}
