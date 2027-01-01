using Soft = MathBlockSoftDouble;

namespace Supprocom.MathBlocks.Tests;

/// <summary>The fast, deterministic subset of the soft-double proof: about 10^5 stratified cases per operation against the hardware double, and the fixed points of the semantics. The long proofs are in <see cref="MathBlockSoftDoubleExhaustiveTests"/>.</summary>
public sealed class MathBlockSoftDoubleTests
{
    private const long Cases = 120_000;

    /// <summary>Verifies each arithmetic operation and candidate is bit-identical to the hardware double, with NaN as the canonical pattern.</summary>
    [Theory]
    [InlineData("Add")]
    [InlineData("Sub")]
    [InlineData("Mul")]
    [InlineData("Div")]
    [InlineData("Sqrt")]
    [InlineData("Fma")]
    [InlineData("FmaWords")]
    [InlineData("Floor")]
    [InlineData("Ceiling")]
    [InlineData("Truncate")]
    [InlineData("RoundHalfEven")]
    [InlineData("RoundHalfAway")]
    [InlineData("Neg")]
    [InlineData("Abs")]
    [InlineData("CopySign")]
    public void OperationMatchesTheHardwareBitForBit(string name)
    {
        var op = Enum.Parse<SoftDoubleProof.Op>(name);
        var outcome = SoftDoubleProof.RunArithmetic(op, Cases, 20261130, 2);
        Assert.True(outcome.Mismatches == 0, outcome.ToString());
        Assert.True(outcome.Count >= Cases);
    }

    /// <summary>Verifies conversions, comparisons, classification, scaling and exponent extraction against the hardware.</summary>
    [Fact]
    public void BitLevelOperationsMatchTheHardware()
    {
        var outcomes = new[]
        {
            SoftDoubleBitProof.ToSingleAgainstHardware(Cases, 3, 2),
            SoftDoubleBitProof.FromInt64AgainstHardware(Cases, 4, 2),
            SoftDoubleBitProof.ToIntegersAgainstHardware(Cases, 5, 2),
            SoftDoubleBitProof.ComparisonsAgainstHardware(Cases, 6, 2),
            SoftDoubleBitProof.ClassificationAgainstHardware(Cases, 7, 2),
            SoftDoubleBitProof.ScaleBAgainstHardware(Cases, 8, 2),
            SoftDoubleBitProof.ExponentExtractionAgainstHardware(Cases, 9, 2)
        };
        foreach (var outcome in outcomes)
            Assert.True(outcome.Mismatches == 0, outcome.ToString());
    }

    /// <summary>
    /// Verifies the conversions from float, with the round trip back, and from int over a sample of the 32-bit patterns and the
    /// special patterns.
    /// </summary>
    [Fact]
    public void ConversionsFromSingleAndInt32MatchTheHardwareOverASampleOfThePatterns()
    {
        // A large odd step over the patterns: it meets every exponent of both signs with many mantissas.
        var outcomes = new[] { SoftDoubleBitProof.SingleRoundTrip(4_099, 2), SoftDoubleBitProof.FromInt32(4_099, 2) };
        foreach (var outcome in outcomes)
            Assert.True(outcome.Mismatches == 0, outcome.ToString());
    }

    /// <summary>Verifies the canonical NaN is the positive quiet NaN, as MathBlockPrimitives.NaN is for float, and that every NaN-returning operation gives exactly it.</summary>
    [Fact]
    public void EveryNaNResultIsTheCanonicalPattern()
    {
        Assert.Equal(0x7FF8000000000000UL, Soft.CanonicalNaN);
        Assert.Equal(0x7FC00000U, Soft.CanonicalNaNSingle);
        ulong[] nans = [0x7FF8000000000000UL, 0xFFF8000000000000UL, 0x7FF0000000000001UL, 0xFFFFFFFFFFFFFFFFUL, 0x7FFFFFFFFFFFFFFFUL];
        const ulong one = 0x3FF0000000000000UL;
        const ulong inf = 0x7FF0000000000000UL;
        foreach (var n in nans)
        {
            Assert.Equal(Soft.CanonicalNaN, Soft.Add(n, one));
            Assert.Equal(Soft.CanonicalNaN, Soft.Add(one, n));
            Assert.Equal(Soft.CanonicalNaN, Soft.Sub(n, n));
            Assert.Equal(Soft.CanonicalNaN, Soft.Mul(n, one));
            Assert.Equal(Soft.CanonicalNaN, Soft.Div(one, n));
            Assert.Equal(Soft.CanonicalNaN, Soft.Sqrt(n));
            Assert.Equal(Soft.CanonicalNaN, Soft.Fma(one, one, n));
            Assert.Equal(Soft.CanonicalNaN, Soft.Neg(n));
            Assert.Equal(Soft.CanonicalNaN, Soft.Abs(n));
            Assert.Equal(Soft.CanonicalNaN, Soft.CopySign(n, one));
            Assert.Equal(Soft.CanonicalNaN, Soft.Floor(n));
            Assert.Equal(Soft.CanonicalNaN, Soft.RoundHalfEven(n));
            Assert.Equal(Soft.CanonicalNaN, Soft.ScaleB(n, 3));
            Assert.Equal(Soft.CanonicalNaN, Soft.FromSingle(0x7FC00001U));
            Assert.Equal(Soft.CanonicalNaNSingle, Soft.ToSingle(n));
            Assert.Equal(0L, Soft.ToInt64(n));
            Assert.Equal(0, Soft.ToInt32(n));
        }

        Assert.Equal(Soft.CanonicalNaN, Soft.Sub(inf, inf));
        Assert.Equal(Soft.CanonicalNaN, Soft.Add(inf, inf ^ (1UL << 63)));
        Assert.Equal(Soft.CanonicalNaN, Soft.Mul(inf, 0UL));
        Assert.Equal(Soft.CanonicalNaN, Soft.Div(0UL, 0UL));
        Assert.Equal(Soft.CanonicalNaN, Soft.Div(inf, inf));
        Assert.Equal(Soft.CanonicalNaN, Soft.Sqrt(0xBFF0000000000000UL));
        Assert.Equal(Soft.CanonicalNaN, Soft.Fma(inf, 0UL, one));
        Assert.Equal(Soft.CanonicalNaN, Soft.Fma(one, inf, inf ^ (1UL << 63)));
    }

    /// <summary>Verifies the saturating, truncating conversion to integers that .NET 9 and later give on x64, and the conversion boundaries.</summary>
    [Fact]
    public void ConversionsToIntegersSaturateAndTruncateAsTheRuntimeDoes()
    {
        double[] values = [0.0, -0.0, 0.5, -0.5, 1.9999999999999998, -1.9999999999999998, 2147483647.5, 2147483648.0, -2147483648.0, -2147483648.5, -2147483649.0, 4294967296.0, 9.2233720368547748e18, 9.2233720368547758e18, -9.2233720368547758e18, -9.3e18, 1e300, -1e300, double.PositiveInfinity, double.NegativeInfinity, double.NaN, double.Epsilon];
        foreach (var v in values)
        {
            var bits = SoftDoubleProof.Bits(v);
            Assert.Equal((long)v, Soft.ToInt64(bits));
            Assert.Equal((int)v, Soft.ToInt32(bits));
        }

        Assert.Equal(int.MaxValue, Soft.ToInt32(SoftDoubleProof.Bits(1e10)));
        Assert.Equal(int.MinValue, Soft.ToInt32(SoftDoubleProof.Bits(-1e10)));
        Assert.Equal(long.MaxValue, Soft.ToInt64(SoftDoubleProof.Bits(1e30)));
        Assert.Equal(long.MinValue, Soft.ToInt64(SoftDoubleProof.Bits(-1e30)));
        Assert.Equal(0, Soft.ToInt32(SoftDoubleProof.Bits(double.NaN)));
    }

    /// <summary>Verifies the rounding of halfway cases of the integer conversions and ScaleB into the subnormals, the cases that double rounding gets wrong.</summary>
    [Fact]
    public void HalfwayCasesRoundToNearestEvenOnce()
    {
        Assert.Equal(SoftDoubleProof.Bits(9007199254740992.0), Soft.FromInt64(9007199254740993L));
        Assert.Equal(SoftDoubleProof.Bits(9007199254740996.0), Soft.FromInt64(9007199254740995L));
        Assert.Equal(SoftDoubleProof.Bits(-9223372036854775808.0), Soft.FromInt64(long.MinValue));
        Assert.Equal(SoftDoubleProof.Bits(9223372036854775808.0), Soft.FromInt64(long.MaxValue));
        // 1.5 * 2^-1074 is a tie between 1 and 2 units of the smallest subnormal and rounds to 2 (even); 2^-1075 rounds to 0.
        Assert.Equal(2UL, Soft.ScaleB(0x3FF8000000000000UL, -1074));
        Assert.Equal(0UL, Soft.ScaleB(0x3FF0000000000000UL, -1075));
        Assert.Equal(1UL, Soft.ScaleB(0x3FF0000000000001UL, -1075));
        Assert.Equal(0x7FF0000000000000UL, Soft.ScaleB(0x3FF0000000000000UL, 1024));
        Assert.Equal(0x7FF0000000000000UL, Soft.ScaleB(0x3FF0000000000000UL, int.MaxValue));
        Assert.Equal(0UL, Soft.ScaleB(0x3FF0000000000000UL, int.MinValue));
        Assert.Equal(0x8000000000000000UL, Soft.ScaleB(0xBFF0000000000000UL, int.MinValue));
    }

    /// <summary>Verifies the signed-zero rules of the arithmetic: round-to-nearest gives +0 for an exact cancellation and keeps -0 only when both operands are -0.</summary>
    [Fact]
    public void SignedZerosFollowRoundToNearest()
    {
        const ulong negZero = 1UL << 63;
        const ulong one = 0x3FF0000000000000UL;
        Assert.Equal(0UL, Soft.Add(negZero, 0UL));
        Assert.Equal(negZero, Soft.Add(negZero, negZero));
        Assert.Equal(0UL, Soft.Sub(one, one));
        Assert.Equal(negZero, Soft.Sub(negZero, 0UL));
        Assert.Equal(negZero, Soft.Mul(negZero, one));
        Assert.Equal(negZero, Soft.Div(negZero, one));
        Assert.Equal(negZero, Soft.Sqrt(negZero));
        Assert.Equal(0UL, Soft.Fma(one, one, one ^ (1UL << 63)));
        Assert.Equal(negZero, Soft.Fma(negZero, one, negZero));
        Assert.Equal(0UL, Soft.Fma(negZero, one, 0UL));
        Assert.Equal(negZero, Soft.Floor(negZero));
        Assert.Equal(negZero, Soft.Ceiling(0xBFE0000000000000UL));
        Assert.Equal(0xBFF0000000000000UL, Soft.Floor(0xBFE0000000000000UL));
    }

    /// <summary>Verifies on the CPU, with the inputs and the comparison of the device parity test, that the soft ToSingle (slot 15) and ScaleB (slot 18) results differ from the hardware only in the NaN payload.</summary>
    [Fact]
    public void DeviceParityComparisonAcceptsOnlyNaNPayloadDifferencesForToSingleAndScaleB()
    {
        var (a, b, c) = MathBlockSoftDoubleDeviceTests.ParityInputs();
        long nanOnly15 = 0, nanOnly18 = 0;
        for (var row = 0; row < MathBlockSoftDoubleDeviceTests.ParityRows; row++)
        {
            var got15 = Soft.ToSingle(a[row]);
            var got18 = Soft.ScaleB(a[row], (int)(b[row] >> 53) - 512);
            var v15 = MathBlockSoftDoubleDeviceTests.ParityVerdict(15, MathBlockSoftDoubleDeviceTests.Expected(15, a[row], b[row], c[row]), got15, native: false);
            var v18 = MathBlockSoftDoubleDeviceTests.ParityVerdict(18, MathBlockSoftDoubleDeviceTests.Expected(18, a[row], b[row], c[row]), got18, native: false);
            Assert.True(v15 != 2, $"slot 15 row {row} a=0x{a[row]:X16} got=0x{got15:X8}");
            Assert.True(v18 != 2, $"slot 18 row {row} a=0x{a[row]:X16} b=0x{b[row]:X16} got=0x{got18:X16}");
            nanOnly15 += v15;
            nanOnly18 += v18;
        }

        Assert.True(nanOnly15 > 0 && nanOnly18 > 0);
    }
}
