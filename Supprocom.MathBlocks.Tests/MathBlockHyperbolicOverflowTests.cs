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

    private static readonly ParallelOptions Sweep = new() { MaxDegreeOfParallelism = 4 };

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

    private void VerifyBitIdentity(string name, bool cosine)
    {
        var stop = BitConverter.SingleToInt32Bits(Upper);
        var full = BitConverter.SingleToInt32Bits(FullRangeFrom);
        // The floats are every Stride-th from 0 below full, then every float from the first stride step that reaches full.
        var strided = (full + Stride - 1L) / Stride;
        var everyFrom = strided * Stride;
        var count = strided + (stop - everyFrom + 1);
        var chunks = new (long Identical, long Rescued, long Skipped, float? Differing)[Chunks];
        Parallel.For(0, Chunks, Sweep, chunk =>
        {
            long sameHere = 0;
            long rescuedHere = 0;
            long skippedHere = 0;
            float? differing = null;
            var end = count * (chunk + 1) / Chunks;
            if (cosine)
            {
                for (var index = count * chunk / Chunks; index < end && differing is null; index++)
                {
                    var bits = (int)(index < strided ? index * Stride : everyFrom + (index - strided));
                    for (var sign = 0; sign < 2 && differing is null; sign++)
                    {
                        var value = BitConverter.Int32BitsToSingle(sign == 0 ? bits : bits | int.MinValue);
                        var before = MathBlockTrigonometricOldOracle.HyperbolicCosine(value);
                        var after = MathBlockScalar.HyperbolicCosine(value);
                        if (float.IsFinite(before))
                        {
                            if (BitConverter.SingleToInt32Bits(before) != BitConverter.SingleToInt32Bits(after))
                                differing = value;
                            sameHere++;
                        }
                        else if (float.IsFinite(after))
                        {
                            rescuedHere++;
                        }
                        else
                        {
                            skippedHere++;
                        }
                    }
                }
            }
            else
            {
                for (var index = count * chunk / Chunks; index < end && differing is null; index++)
                {
                    var bits = (int)(index < strided ? index * Stride : everyFrom + (index - strided));
                    for (var sign = 0; sign < 2 && differing is null; sign++)
                    {
                        var value = BitConverter.Int32BitsToSingle(sign == 0 ? bits : bits | int.MinValue);
                        var before = MathBlockTrigonometricOldOracle.HyperbolicSine(value);
                        var after = MathBlockScalar.HyperbolicSine(value);
                        if (float.IsFinite(before))
                        {
                            if (BitConverter.SingleToInt32Bits(before) != BitConverter.SingleToInt32Bits(after))
                                differing = value;
                            sameHere++;
                        }
                        else if (float.IsFinite(after))
                        {
                            rescuedHere++;
                        }
                        else
                        {
                            skippedHere++;
                        }
                    }
                }
            }

            chunks[chunk] = (sameHere, rescuedHere, skippedHere, differing);
        });

        long identical = 0;
        long rescued = 0;
        long skipped = 0;
        foreach (var chunk in chunks)
        {
            if (chunk.Differing is { } value)
            {
                var expectedBits = BitConverter.SingleToInt32Bits(cosine ? MathBlockTrigonometricOldOracle.HyperbolicCosine(value) : MathBlockTrigonometricOldOracle.HyperbolicSine(value));
                var actualBits = BitConverter.SingleToInt32Bits(cosine ? MathBlockScalar.HyperbolicCosine(value) : MathBlockScalar.HyperbolicSine(value));
                Assert.Equal(expectedBits, actualBits);
            }
            identical += chunk.Identical;
            rescued += chunk.Rescued;
            skipped += chunk.Skipped;
        }

        Assert.True(identical > 0);
        output.WriteLine($"{name}: {identical} floats bit-identical where the old result was finite (every float of +-[70, {Upper}], every {Stride}th of +-[0, 70]); {rescued} newly finite; {skipped} still infinite.");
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
