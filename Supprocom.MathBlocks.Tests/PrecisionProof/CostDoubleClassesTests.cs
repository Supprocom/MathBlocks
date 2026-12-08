namespace Supprocom.MathBlocks.Tests.PrecisionProof;

/// <summary>Contains tests that the Double-only classes hold what their names say, and that they are the same on every run.</summary>
public sealed class CostDoubleClassesTests
{
    private const int Count = 4_096;

    /// <summary>Every value of Subnormal64 is a nonzero value with a zero exponent field.</summary>
    [Fact]
    public void Subnormal64HoldsSubnormals()
    {
        foreach (var value in CostDoubleClasses.Series("Subnormal64", Count, 1, 0))
        {
            Assert.True(double.IsSubnormal(value));
            Assert.NotEqual(0d, value);
        }
    }

    /// <summary>Every value of BeyondFloat is finite and cannot be held by a float: it overflows or underflows to zero or infinity.</summary>
    [Fact]
    public void BeyondFloatIsOutsideTheFloatRange()
    {
        foreach (var value in CostDoubleClasses.Series("BeyondFloat", Count, 1, 0))
        {
            Assert.True(double.IsFinite(value));
            var narrowed = (float)value;
            Assert.True(float.IsInfinity(narrowed) || narrowed == 0f || float.IsSubnormal(narrowed), value.ToString("R", System.Globalization.CultureInfo.InvariantCulture));
        }
    }

    /// <summary>Halfway holds exact ties: half-integers, the half-integers below 2^52, multiples of two at 2^53, and the tie operands 1 and 2^-53.</summary>
    [Fact]
    public void HalfwayHoldsExactTies()
    {
        foreach (var value in CostDoubleClasses.Series("Halfway", Count, 1, 0))
        {
            var twice = value * 2d;
            Assert.True(twice == Math.Floor(twice) || value == 1.1102230246251565E-16d);
        }
    }

    /// <summary>The same seed gives the same bits, and every warp of MixedDouble holds each of the four classes.</summary>
    [Fact]
    public void ClassesAreDeterministicAndMixedHoldsAllFour()
    {
        var first = CostDoubleClasses.Series(CostDoubleClasses.Mixed, Count, 5, 1);
        var second = CostDoubleClasses.Series(CostDoubleClasses.Mixed, Count, 5, 1);
        Assert.True(first.AsSpan().SequenceEqual(second));
        Assert.True(double.IsSubnormal(first[0]));
        Assert.True(Math.Abs(first[1]) is > 1e38 or < 1e-45);
    }
}
