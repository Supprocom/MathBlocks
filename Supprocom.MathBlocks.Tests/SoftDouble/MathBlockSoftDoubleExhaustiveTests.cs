using System.Diagnostics;
using System.Globalization;
using Xunit.Abstractions;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// The long soft-double proofs: 10^8 stratified random cases and the edge lists per operation and candidate, and every float for the conversions, against the hardware double.
/// Each result line (counts and minutes) goes to the test output and, when MATHBLOCKS_SOFTDOUBLE_PROOF_LOG names a file, is appended to it.
/// </summary>
public sealed class MathBlockSoftDoubleExhaustiveTests(ITestOutputHelper output)
{
    private const long Cases = 100_000_000;
    private static readonly int Threads = Math.Max(1, Environment.ProcessorCount);

    private static readonly Lazy<Dictionary<SoftDoubleProof.Op, SoftDoubleProof.Outcome>> CachedUnary =
        new(() => SoftDoubleProof.RunFusedUnary(Cases, 1, Threads), LazyThreadSafetyMode.ExecutionAndPublication);

    private static readonly Lazy<(SoftDoubleProof.Outcome Add, SoftDoubleProof.Outcome Sub, SoftDoubleProof.Outcome CopySign)> CachedAddSubCopySign =
        new(() => SoftDoubleProof.RunFusedAddSubCopySign(Cases, 1, Threads), LazyThreadSafetyMode.ExecutionAndPublication);

    private static readonly Lazy<(SoftDoubleProof.Outcome Fma, SoftDoubleProof.Outcome FmaWords)> CachedFma =
        new(() => SoftDoubleProof.RunFusedFma(Cases, 1, Threads), LazyThreadSafetyMode.ExecutionAndPublication);

    private static readonly Lazy<(SoftDoubleBitProof.Outcome Classification, SoftDoubleBitProof.Outcome Comparisons, SoftDoubleBitProof.Outcome ExponentExtraction)> CachedBitOps =
        new(() => SoftDoubleProof.RunFusedClassCmpExpFast(Cases, 15, Threads), LazyThreadSafetyMode.ExecutionAndPublication);

    private static readonly Lazy<(SoftDoubleBitProof.Outcome Single, SoftDoubleBitProof.Outcome Int32)> CachedExhaustive32 =
        new(() => SoftDoubleProof.RunFusedExhaustiveSingleAndInt32Fast(Threads), LazyThreadSafetyMode.ExecutionAndPublication);

    private void Record(string line)
    {
        output.WriteLine(line);
        var path = Environment.GetEnvironmentVariable("MATHBLOCKS_SOFTDOUBLE_PROOF_LOG");
        if (!string.IsNullOrEmpty(path))
            File.AppendAllText(path, line + Environment.NewLine);
    }

    private void Arithmetic(SoftDoubleProof.Op op)
    {
        var clock = Stopwatch.StartNew();
        var outcome = op switch
        {
            SoftDoubleProof.Op.Floor or SoftDoubleProof.Op.Ceiling or SoftDoubleProof.Op.Truncate or
            SoftDoubleProof.Op.RoundHalfEven or SoftDoubleProof.Op.RoundHalfAway or SoftDoubleProof.Op.Neg or SoftDoubleProof.Op.Abs
                => CachedUnary.Value[op],
            SoftDoubleProof.Op.Add => CachedAddSubCopySign.Value.Add,
            SoftDoubleProof.Op.Sub => CachedAddSubCopySign.Value.Sub,
            SoftDoubleProof.Op.Fma => CachedFma.Value.Fma,
            SoftDoubleProof.Op.FmaWords => CachedFma.Value.FmaWords,
            SoftDoubleProof.Op.Mul => SoftDoubleProof.RunMul(Cases, 1, Threads),
            SoftDoubleProof.Op.Div => SoftDoubleProof.RunDiv(Cases, 1, Threads),
            SoftDoubleProof.Op.Sqrt => SoftDoubleProof.RunSqrt(Cases, 1, Threads),
            SoftDoubleProof.Op.CopySign => CachedAddSubCopySign.Value.CopySign,
            _ => SoftDoubleProof.RunArithmetic(op, Cases, 1, Threads),
        };
        Record(string.Create(CultureInfo.InvariantCulture, $"{outcome} minutes={clock.Elapsed.TotalMinutes:F2}"));
        Assert.True(outcome.Mismatches == 0, outcome.ToString());
    }

    private void Bits(Func<SoftDoubleBitProof.Outcome> run)
    {
        var clock = Stopwatch.StartNew();
        var outcome = run();
        Record(string.Create(CultureInfo.InvariantCulture, $"{outcome} minutes={clock.Elapsed.TotalMinutes:F2}"));
        Assert.True(outcome.Mismatches == 0, outcome.ToString());
    }

    /// <summary>Verifies 10^8 stratified cases of add.</summary>
    [Fact]
    [Trait("Category", "Exhaustive")]
    public void AddOverOneHundredMillionCases() => Arithmetic(SoftDoubleProof.Op.Add);

    /// <summary>Verifies 10^8 stratified cases of sub.</summary>
    [Fact]
    [Trait("Category", "Exhaustive")]
    public void SubOverOneHundredMillionCases() => Arithmetic(SoftDoubleProof.Op.Sub);

    /// <summary>Verifies 10^8 stratified cases of mul, the uint-word partial products.</summary>
    [Fact]
    [Trait("Category", "Exhaustive")]
    public void MulOverOneHundredMillionCases() => Arithmetic(SoftDoubleProof.Op.Mul);

    /// <summary>Verifies 10^8 stratified cases of div, the Newton reciprocal.</summary>
    [Fact]
    [Trait("Category", "Exhaustive")]
    public void DivOverOneHundredMillionCases() => Arithmetic(SoftDoubleProof.Op.Div);

    /// <summary>Verifies 10^8 stratified cases of sqrt, the Newton reciprocal square root.</summary>
    [Fact]
    [Trait("Category", "Exhaustive")]
    public void SqrtOverOneHundredMillionCases() => Arithmetic(SoftDoubleProof.Op.Sqrt);

    /// <summary>Verifies 10^8 stratified triples of fma, candidate (a), including the exact cancellations and the tiny addends.</summary>
    [Fact]
    [Trait("Category", "Exhaustive")]
    public void FmaOverOneHundredMillionTriples() => Arithmetic(SoftDoubleProof.Op.Fma);

    /// <summary>Verifies 10^8 stratified triples of fma, candidate (b), the uint-word partial products.</summary>
    [Fact]
    [Trait("Category", "Exhaustive")]
    public void FmaWordsOverOneHundredMillionTriples() => Arithmetic(SoftDoubleProof.Op.FmaWords);

    /// <summary>Verifies 10^8 stratified cases of floor.</summary>
    [Fact]
    [Trait("Category", "Exhaustive")]
    public void FloorOverOneHundredMillionCases() => Arithmetic(SoftDoubleProof.Op.Floor);

    /// <summary>Verifies 10^8 stratified cases of ceiling.</summary>
    [Fact]
    [Trait("Category", "Exhaustive")]
    public void CeilingOverOneHundredMillionCases() => Arithmetic(SoftDoubleProof.Op.Ceiling);

    /// <summary>Verifies 10^8 stratified cases of truncate.</summary>
    [Fact]
    [Trait("Category", "Exhaustive")]
    public void TruncateOverOneHundredMillionCases() => Arithmetic(SoftDoubleProof.Op.Truncate);

    /// <summary>Verifies 10^8 stratified cases of round half to even.</summary>
    [Fact]
    [Trait("Category", "Exhaustive")]
    public void RoundHalfEvenOverOneHundredMillionCases() => Arithmetic(SoftDoubleProof.Op.RoundHalfEven);

    /// <summary>Verifies 10^8 stratified cases of round half away from zero.</summary>
    [Fact]
    [Trait("Category", "Exhaustive")]
    public void RoundHalfAwayOverOneHundredMillionCases() => Arithmetic(SoftDoubleProof.Op.RoundHalfAway);

    /// <summary>Verifies 10^8 cases each of neg and abs, and of copysign.</summary>
    [Fact]
    [Trait("Category", "Exhaustive")]
    public void NegAbsAndCopySignOverOneHundredMillionCases()
    {
        Arithmetic(SoftDoubleProof.Op.Neg);
        Arithmetic(SoftDoubleProof.Op.Abs);
        Arithmetic(SoftDoubleProof.Op.CopySign);
    }

    /// <summary>Verifies float to double and back over all 2^32 floats.</summary>
    [Fact]
    [Trait("Category", "Exhaustive")]
    public void FloatToDoubleAndBackOverAllFloats() => Bits(() => CachedExhaustive32.Value.Single);

    /// <summary>Verifies int32 to double over all 2^32 ints.</summary>
    [Fact]
    [Trait("Category", "Exhaustive")]
    public void Int32ToDoubleOverAllInts() => Bits(() => CachedExhaustive32.Value.Int32);

    /// <summary>Verifies double to float against the hardware cast over 10^8 doubles, many at the float rounding boundaries.</summary>
    [Fact]
    [Trait("Category", "Exhaustive")]
    public void DoubleToFloatOverOneHundredMillionCases() => Bits(() => SoftDoubleProof.RunToSingleFast(Cases, 11, Threads));

    /// <summary>Verifies int64 to double over 10^8 values.</summary>
    [Fact]
    [Trait("Category", "Exhaustive")]
    public void Int64ToDoubleOverOneHundredMillionCases() => Bits(() => SoftDoubleProof.RunFromInt64Fast(Cases, 12, Threads));

    /// <summary>Verifies double to int32 and int64 over 10^8 values.</summary>
    [Fact]
    [Trait("Category", "Exhaustive")]
    public void DoubleToIntegersOverOneHundredMillionCases() => Bits(() => SoftDoubleProof.RunToIntegersFast(Cases, 13, Threads));

    /// <summary>Verifies the comparisons and the total order key over 10^8 pairs.</summary>
    [Fact]
    [Trait("Category", "Exhaustive")]
    public void ComparisonsOverOneHundredMillionPairs() => Bits(() => CachedBitOps.Value.Comparisons);

    /// <summary>Verifies classification, neg, abs and copysign over 10^8 values.</summary>
    [Fact]
    [Trait("Category", "Exhaustive")]
    public void ClassificationOverOneHundredMillionCases() => Bits(() => CachedBitOps.Value.Classification);

    /// <summary>Verifies ScaleB over 10^8 value and exponent pairs.</summary>
    [Fact]
    [Trait("Category", "Exhaustive")]
    public void ScaleBOverOneHundredMillionCases() => Bits(() => SoftDoubleProof.RunScaleBFast(Cases, 16, Threads));

    /// <summary>Verifies ILogB and FrExp over 10^8 values.</summary>
    [Fact]
    [Trait("Category", "Exhaustive")]
    public void ExponentExtractionOverOneHundredMillionCases() => Bits(() => CachedBitOps.Value.ExponentExtraction);
}
