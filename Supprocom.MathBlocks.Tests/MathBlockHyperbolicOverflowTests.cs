using System.Runtime.CompilerServices;
using System.Runtime.Intrinsics;
using System.Runtime.Intrinsics.X86;
using Xunit.Abstractions;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Verifies the hyperbolic sine and cosine stay finite up to |x| of about 89.415 (the exponential overflows at 88.72), that every result that was finite
/// is bit-identical, and the declared domain 0..34 of the factorial.
/// </summary>
public sealed class MathBlockHyperbolicOverflowTests(ITestOutputHelper output)
{
    private const float FullRangeFrom = 70f;
    private const float Upper = 88.8f;
    private const int Stride = 7;

    // A sweep runs its floats in chunks side by side. A chunk stops at its first failing float, and the first failing float of the lowest chunk
    // is then asserted.
    private const int Chunks = 64;

    private static readonly ParallelOptions Sweep = new() { MaxDegreeOfParallelism = Math.Max(1, Environment.ProcessorCount) };

    // Fuses sinh and cosh bit-identity checks into one pass so Exponential(x) and Exponential(-x) are evaluated once per magnitude for both functions and both signs.
    private static readonly Lazy<BitIdentityOutcome> CachedBitIdentity = new(RunFusedBitIdentity, LazyThreadSafetyMode.ExecutionAndPublication);

    /// <summary>
    /// Verifies the hyperbolic sine is bit-identical to the old formula where that was finite: every float of +-[70, 88.8], and every 7th float of
    /// +-[0, 70] (every float would take several minutes).
    /// </summary>
    [Fact]
    public void HyperbolicSineIsBitIdenticalWhereTheFormulaWasFinite() =>
        VerifyBitIdentity("sinh", cosine: false);

    /// <summary>
    /// Verifies the hyperbolic cosine is bit-identical to the old formula where that was finite: every float of +-[70, 88.8], and every 7th float of
    /// +-[0, 70] (every float would take several minutes).
    /// </summary>
    [Fact]
    public void HyperbolicCosineIsBitIdenticalWhereTheFormulaWasFinite() =>
        VerifyBitIdentity("cosh", cosine: true);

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

    private sealed record SideOutcome(long Identical, long Rescued, long Skipped, float? Differing);

    private sealed record BitIdentityOutcome(SideOutcome Sine, SideOutcome Cosine);

    private void VerifyBitIdentity(string name, bool cosine)
    {
        var outcome = CachedBitIdentity.Value;
        var side = cosine ? outcome.Cosine : outcome.Sine;
        if (side.Differing is { } value)
        {
            var expectedBits = BitConverter.SingleToInt32Bits(cosine ? MathBlockTrigonometricOldOracle.HyperbolicCosine(value) : MathBlockTrigonometricOldOracle.HyperbolicSine(value));
            var actualBits = BitConverter.SingleToInt32Bits(cosine ? MathBlockScalar.HyperbolicCosine(value) : MathBlockScalar.HyperbolicSine(value));
            Assert.Equal(expectedBits, actualBits);
        }

        Assert.True(side.Identical > 0);
        output.WriteLine($"{name}: {side.Identical} floats bit-identical where the old result was finite (every float of +-[70, {Upper}], every {Stride}th of +-[0, 70]); {side.Rescued} newly finite; {side.Skipped} still infinite.");
    }

    // Exact IEEE-754 AVX2 evaluation of DeterministicExponential for 8 finite values with normal-to-normal scaling.
    // Returns false if any lane would leave the normal scaling range so the caller falls back to the scalar path.
    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static bool TryEvalExpNormalAvx2(Vector256<float> value, out Vector256<float> result)
    {
        var scaled = Avx.Add(Avx.Multiply(Vector256.Create(1.44269504088896340736f), value), Vector256.Create(0.5f));
        var expVal = Avx.Floor(scaled);
        var expInt = Avx.ConvertToVector256Int32WithTruncation(expVal);
        var reduced = Avx.Subtract(value, Avx.Multiply(expVal, Vector256.Create(0.693359375f)));
        reduced = Avx.Subtract(reduced, Avx.Multiply(expVal, Vector256.Create(-0.000212194440054690582768f)));
        var square = Avx.Multiply(reduced, reduced);
        var numPoly = Avx.Add(Avx.Multiply(Vector256.Create(0.000126177193074810590878f), square), Vector256.Create(0.03029944077074419613f));
        var numerator = Avx.Multiply(reduced, Avx.Add(Avx.Multiply(numPoly, square), Vector256.Create(1f)));
        var denPoly = Avx.Add(Avx.Multiply(Vector256.Create(0.00000300198505138664455042f), square), Vector256.Create(0.00252448340349684104192f));
        denPoly = Avx.Add(Avx.Multiply(denPoly, square), Vector256.Create(0.227265548208155028766f));
        var denominator = Avx.Add(Avx.Multiply(denPoly, square), Vector256.Create(2f));
        var mant = Avx.Add(Vector256.Create(1f), Avx.Divide(Avx.Multiply(Vector256.Create(2f), numerator), Avx.Subtract(denominator, numerator)));
        var mantBits = mant.AsInt32();
        var target = Avx2.Add(Avx2.And(Avx2.ShiftRightLogical(mantBits, 23), Vector256.Create(0xff)), expInt);
        var inRange = Avx2.CompareGreaterThan(target, Vector256.Create(0)) & Avx2.CompareGreaterThan(Vector256.Create(255), target);
        if (Avx2.MoveMask(inRange.AsByte()) != -1)
        {
            result = default;
            return false;
        }

        result = Avx2.Add(mantBits, Avx2.ShiftLeftLogical(expInt, 23)).AsSingle();
        return true;
    }

#pragma warning disable MA0051 // Scalar fallback and fused pass share Exponential(x) and Exponential(-x) across both signs and both hyperbolic functions
    private static void CheckBitIdentityScalar(
        int bits,
        ref long coshSame, ref long coshRescued, ref long coshSkipped, ref float? coshDiff,
        ref long sinhSame, ref long sinhRescued, ref long sinhSkipped, ref float? sinhDiff)
    {
        var xPos = BitConverter.Int32BitsToSingle(bits);
        var xNeg = BitConverter.Int32BitsToSingle(bits | int.MinValue);
        var expPos = MathBlockScalar.Exponential(xPos);
        var expNeg = MathBlockScalar.Exponential(xNeg);

        if (coshDiff is null)
        {
            var oldPos = (expPos + expNeg) / 2f;
            var afterPos = MathBlockScalar.HyperbolicCosine(xPos);
            if (float.IsFinite(oldPos))
            {
                if (BitConverter.SingleToInt32Bits(oldPos) != BitConverter.SingleToInt32Bits(afterPos))
                    coshDiff = xPos;
                coshSame++;
            }
            else if (float.IsFinite(afterPos))
            {
                coshRescued++;
            }
            else
            {
                coshSkipped++;
            }

            if (coshDiff is null)
            {
                var oldNeg = (expNeg + expPos) / 2f;
                var afterNeg = MathBlockScalar.HyperbolicCosine(xNeg);
                if (float.IsFinite(oldNeg))
                {
                    if (BitConverter.SingleToInt32Bits(oldNeg) != BitConverter.SingleToInt32Bits(afterNeg))
                        coshDiff = xNeg;
                    coshSame++;
                }
                else if (float.IsFinite(afterNeg))
                {
                    coshRescued++;
                }
                else
                {
                    coshSkipped++;
                }
            }
        }

        if (sinhDiff is null)
        {
            var oldPos = xPos == 0f ? xPos : (expPos - expNeg) / 2f;
            var afterPos = MathBlockScalar.HyperbolicSine(xPos);
            if (float.IsFinite(oldPos))
            {
                if (BitConverter.SingleToInt32Bits(oldPos) != BitConverter.SingleToInt32Bits(afterPos))
                    sinhDiff = xPos;
                sinhSame++;
            }
            else if (float.IsFinite(afterPos))
            {
                sinhRescued++;
            }
            else
            {
                sinhSkipped++;
            }

            if (sinhDiff is null)
            {
                var oldNeg = xNeg == 0f ? xNeg : (expNeg - expPos) / 2f;
                var afterNeg = MathBlockScalar.HyperbolicSine(xNeg);
                if (float.IsFinite(oldNeg))
                {
                    if (BitConverter.SingleToInt32Bits(oldNeg) != BitConverter.SingleToInt32Bits(afterNeg))
                        sinhDiff = xNeg;
                    sinhSame++;
                }
                else if (float.IsFinite(afterNeg))
                {
                    sinhRescued++;
                }
                else
                {
                    sinhSkipped++;
                }
            }
        }
    }

#pragma warning restore MA0051

    // Processes [index, end) for a constant positive bit stride, using exact IEEE-754 AVX2 exp evaluation up to fastEnd
    // (strictly inside (0, 87.0f), where exp(x), exp(-x), old cosh, and old sinh are all normal and finite) while invoking
    // HyperbolicCosine and HyperbolicSine on every positive and negative float in the segment.
    private static unsafe void RunBitIdentitySegment(
        long index, long end, long fastEnd, int bits, int step, float* pOld,
        ref long coshSame, ref long coshRescued, ref long coshSkipped, ref float? coshDiff,
        ref long sinhSame, ref long sinhRescued, ref long sinhSkipped, ref float? sinhDiff)
    {
        if (Avx2.IsSupported)
        {
            var pOldBits = (uint*)pOld;
            var offsetVec = Vector256.Create(0, step, step * 2, step * 3, step * 4, step * 5, step * 6, step * 7);
            var vHalf = Vector256.Create(0.5f);
            var vNegZero = Vector256.Create(-0f);
            var vSignBit = Vector256.Create(0x8000_0000u);
            while (index + 8 <= fastEnd)
            {
                var xPosVec = Avx2.Add(Vector256.Create(bits), offsetVec).AsSingle();
                var xNegVec = Avx.Xor(xPosVec, vNegZero);
                if (TryEvalExpNormalAvx2(xPosVec, out var expPosVec) && TryEvalExpNormalAvx2(xNegVec, out var expNegVec))
                {
                    var oldCosh = Avx.Multiply(Avx.Add(expPosVec, expNegVec), vHalf);
                    var oldSinhPos = Avx.Multiply(Avx.Subtract(expPosVec, expNegVec), vHalf);
                    var oldSinhPosBits = oldSinhPos.AsUInt32();
                    // IEEE a - a is +0.0f even when a is negated; only non-zero differences negate sign.
                    var eqZero = Avx2.CompareEqual(oldSinhPosBits, Vector256<uint>.Zero);
                    var oldSinhNeg = Avx2.AndNot(eqZero, oldSinhPosBits ^ vSignBit).AsSingle();
                    Avx.Store(pOld, oldCosh);
                    Avx.Store(pOld + 8, oldSinhPos);
                    Avx.Store(pOld + 16, oldSinhNeg);
                    var diff = 0u;
                    var b = bits;
                    for (var lane = 0; lane < 8; lane++, b += step)
                    {
                        var xPos = BitConverter.Int32BitsToSingle(b);
                        var xNeg = BitConverter.Int32BitsToSingle(b | int.MinValue);
                        var cExp = pOldBits[lane];
                        diff |= (BitConverter.SingleToUInt32Bits(MathBlockScalar.HyperbolicCosine(xPos)) ^ cExp)
                            | (BitConverter.SingleToUInt32Bits(MathBlockScalar.HyperbolicCosine(xNeg)) ^ cExp)
                            | (BitConverter.SingleToUInt32Bits(MathBlockScalar.HyperbolicSine(xPos)) ^ pOldBits[lane + 8])
                            | (BitConverter.SingleToUInt32Bits(MathBlockScalar.HyperbolicSine(xNeg)) ^ pOldBits[lane + 16]);
                    }

                    if (diff == 0u)
                    {
                        coshSame += 16;
                        sinhSame += 16;
                        index += 8;
                        bits += step * 8;
                        continue;
                    }
                }

                for (var lane = 0; lane < 8; lane++)
                    CheckBitIdentityScalar(bits + (lane * step), ref coshSame, ref coshRescued, ref coshSkipped, ref coshDiff, ref sinhSame, ref sinhRescued, ref sinhSkipped, ref sinhDiff);
                index += 8;
                bits += step * 8;
                if (coshDiff is not null || sinhDiff is not null)
                    break;
            }
        }

        while (index < end && (coshDiff is null || sinhDiff is null))
        {
            CheckBitIdentityScalar(bits, ref coshSame, ref coshRescued, ref coshSkipped, ref coshDiff, ref sinhSame, ref sinhRescued, ref sinhSkipped, ref sinhDiff);
            bits += step;
            index++;
        }
    }

    private static unsafe BitIdentityOutcome RunFusedBitIdentity()
    {
        var stop = BitConverter.SingleToInt32Bits(Upper);
        var full = BitConverter.SingleToInt32Bits(FullRangeFrom);
        // The floats are every Stride-th from 0 below full, then every float from the first stride step that reaches full.
        var strided = (full + Stride - 1L) / Stride;
        var everyFrom = strided * Stride;
        var count = strided + (stop - everyFrom + 1);
        var sinhChunks = new SideOutcome[Chunks];
        var coshChunks = new SideOutcome[Chunks];
        Parallel.For(0, Chunks, Sweep, chunk =>
        {
            long sinhSame = 0, sinhRescued = 0, sinhSkipped = 0;
            long coshSame = 0, coshRescued = 0, coshSkipped = 0;
            float? sinhDiff = null, coshDiff = null;
            var index = count * chunk / Chunks;
            var end = count * (chunk + 1) / Chunks;
            var pOld = stackalloc float[24];
            var stridedEnd = Math.Min(end, strided);
            if (index < stridedEnd)
            {
                if (index == 0)
                {
                    CheckBitIdentityScalar(0, ref coshSame, ref coshRescued, ref coshSkipped, ref coshDiff, ref sinhSame, ref sinhRescued, ref sinhSkipped, ref sinhDiff);
                    index = 1;
                }

                RunBitIdentitySegment(index, stridedEnd, stridedEnd, (int)(index * Stride), Stride, pOld, ref coshSame, ref coshRescued, ref coshSkipped, ref coshDiff, ref sinhSame, ref sinhRescued, ref sinhSkipped, ref sinhDiff);
                index = stridedEnd;
            }

            if (index < end && (coshDiff is null || sinhDiff is null))
            {
                var fullBits = (int)(everyFrom + (index - strided));
                var fullFastEnd = Math.Min(end, strided + (0x42AE_0000L - everyFrom));
                RunBitIdentitySegment(index, end, fullFastEnd, fullBits, 1, pOld, ref coshSame, ref coshRescued, ref coshSkipped, ref coshDiff, ref sinhSame, ref sinhRescued, ref sinhSkipped, ref sinhDiff);
            }

            sinhChunks[chunk] = new SideOutcome(sinhSame, sinhRescued, sinhSkipped, sinhDiff);
            coshChunks[chunk] = new SideOutcome(coshSame, coshRescued, coshSkipped, coshDiff);
        });

        static SideOutcome Merge(SideOutcome[] items)
        {
            long identical = 0, rescued = 0, skipped = 0;
            float? differing = null;
            foreach (var item in items)
            {
                differing ??= item.Differing;
                identical += item.Identical;
                rescued += item.Rescued;
                skipped += item.Skipped;
            }

            return new SideOutcome(identical, rescued, skipped, differing);
        }

        return new BitIdentityOutcome(Merge(sinhChunks), Merge(coshChunks));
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
