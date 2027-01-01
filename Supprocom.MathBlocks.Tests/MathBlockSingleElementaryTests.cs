namespace Supprocom.MathBlocks.Tests;

/// <summary>Known inputs of the elementary functions with their correctly rounded 32-bit results (computed with 64-bit-significand references).</summary>
public sealed class MathBlockSingleElementaryTests
{
    /// <summary>Each row failed with the formula in 32-bit arithmetic: cancellation, an overflowing square or a short argument reduction.</summary>
    [Theory]
    [InlineData("tanh", 0x3300d959u, 0x3300d959u)]
    [InlineData("tanh", 0x3ad1b717u, 0x3ad1b70bu)]
    [InlineData("sinh", 0x3300d959u, 0x3300d959u)]
    [InlineData("sinh", 0x3ad1b717u, 0x3ad1b71du)]
    [InlineData("cosh", 0x3eb1758eu, 0x3f87c405u)]
    [InlineData("asinh", 0xb380d959u, 0xb380d959u)]
    [InlineData("asinh", 0x5fd02ab5u, 0x423629dbu)]
    [InlineData("asinh", 0xfe967699u, 0xc2b061fdu)]
    [InlineData("acosh", 0x3f8020c5u, 0x3d372aefu)]
    [InlineData("acosh", 0x5fd02ab5u, 0x423629dbu)]
    [InlineData("atanh", 0x3300d959u, 0x3300d959u)]
    [InlineData("atanh", 0x3a83126fu, 0x3a831272u)]
    [InlineData("sin", 0x40490fdbu, 0xb3bbbd2eu)]
    [InlineData("sin", 0x43b18000u, 0xb7fcde82u)]
    [InlineData("cos", 0x3fc90fdbu, 0xb33bbd2eu)]
    [InlineData("cos", 0x4096cbe4u, 0x324cde2eu)]
    [InlineData("tan", 0x3fc90fdbu, 0xcbae8a4au)]
    [InlineData("tan", 0x43b18000u, 0x37fcde82u)]
    [InlineData("logit", 0x3effffffu, 0xb4000000u)]
    [InlineData("logit", 0x3f000002u, 0x35000000u)]
    [InlineData("logistic", 0xbff9ed33u, 0x3dfe841fu)]
    [InlineData("softplus", 0xc08e9a74u, 0x3c3d08f3u)]
    [InlineData("log1p", 0xb3c0043cu, 0xb3c0043du)]
    public void OneArgumentFunctionGivesTheRoundedValue(string function, uint argument, uint expected)
    {
        Func<float, float> evaluate = function switch
        {
            "tanh" => MathBlockScalar.HyperbolicTangent,
            "sinh" => MathBlockScalar.HyperbolicSine,
            "cosh" => MathBlockScalar.HyperbolicCosine,
            "asinh" => MathBlockScalar.InverseHyperbolicSine,
            "acosh" => MathBlockScalar.InverseHyperbolicCosine,
            "atanh" => MathBlockScalar.InverseHyperbolicTangent,
            "sin" => MathBlockScalar.Sine,
            "cos" => MathBlockScalar.Cosine,
            "tan" => MathBlockScalar.Tangent,
            "logit" => MathBlockScalar.Logit,
            "logistic" => MathBlockScalar.Logistic,
            "softplus" => MathBlockScalar.Softplus,
            "log1p" => MathBlockScalar.LogOnePlus,
            _ => throw new ArgumentOutOfRangeException(nameof(function))
        };

        Assert.Equal(expected, BitConverter.SingleToUInt32Bits(evaluate(BitConverter.UInt32BitsToSingle(argument))));
    }

    /// <summary>Powers that repeated multiplication or a 32-bit logarithm get wrong by up to thousands of units.</summary>
    [Theory]
    [InlineData(0x3f800347u, 0x461c4000u, 0x402dfd7eu)]
    [InlineData(0x3f8147aeu, 0xc42f0000u, 0x3a7780deu)]
    [InlineData(0x3f7fff58u, 0x47f12000u, 0x3e94b8f3u)]
    [InlineData(0x3f8ccccdu, 0x44612000u, 0x7d62471eu)]
    [InlineData(0x41200000u, 0xc2160000u, 0x012c2bb8u)]
    [InlineData(0x3f800001u, 0x4cbebc20u, 0x4812db49u)]
    public void PowerGivesTheRoundedValue(uint value, uint exponent, uint expected) =>
        Assert.Equal(expected, BitConverter.SingleToUInt32Bits(MathBlockScalar.Power(BitConverter.UInt32BitsToSingle(value), BitConverter.UInt32BitsToSingle(exponent))));

    /// <summary>An integer power of a NaN with a payload is the one NaN 0x7FC00000, in the first and in the last rows of a list.</summary>
    [Fact]
    public void IntegerPowerOfAPayloadNaNIsTheCanonicalNaN()
    {
        var nan = BitConverter.UInt32BitsToSingle(0x7fc01234u);

        var powers = MathBlockVectorMath.Power([nan, 1f, 2f, 3f, nan], 3f);

        Assert.Equal(0x7fc00000u, BitConverter.SingleToUInt32Bits(powers[0]));
        Assert.Equal(0x7fc00000u, BitConverter.SingleToUInt32Bits(powers[4]));
    }

    /// <summary>CoreCLR evaluates these rows on whole vectors; every row has the scalar function's bits, special arguments included.</summary>
    [Fact]
    public void WholeVectorsGiveTheScalarBits()
    {
        (string Name, Func<float, float> Scalar)[] functions =
        [
            ("hyperbolic-tangent", MathBlockScalar.HyperbolicTangent),
            ("hyperbolic-sine", MathBlockScalar.HyperbolicSine),
            ("inverse-hyperbolic-sine", MathBlockScalar.InverseHyperbolicSine),
            ("inverse-hyperbolic-cosine", MathBlockScalar.InverseHyperbolicCosine),
            ("inverse-hyperbolic-tangent", MathBlockScalar.InverseHyperbolicTangent),
            ("log-one-plus", MathBlockScalar.LogOnePlus),
            ("logit", MathBlockScalar.Logit),
            ("logistic", MathBlockScalar.Logistic),
            ("softplus", MathBlockScalar.Softplus)
        ];
        var allValues = Arguments();
        var finiteValues = allValues.Where(float.IsFinite).ToArray();
        var vector = MathBlockValue.Vector(finiteValues);
        const float Fill = -123f;
        foreach (var (name, scalar) in functions)
            Compare(finiteValues.Select(scalar), Elementwise($"elementwise.scalar.{name}@1", vector, MathBlockValue.Scalar(Fill)));

        float[] exponents = [0f, 1f, 2f, 3f, -1f, -7f, 100000f, 0.5f, -0.5f, 1.7f, -3.25f, 16777216f];
        foreach (var exponent in exponents)
        {
            var expected = finiteValues.Select(value => MathBlockScalar.Power(value, exponent)).ToArray();
            Compare(expected, Elementwise("elementwise.scalar.power@1", vector, MathBlockValue.Scalar(exponent), MathBlockValue.Scalar(Fill)));
            Compare(expected, Elementwise("elementwise.scalar.power@1", vector, MathBlockValue.Vector(Enumerable.Repeat(exponent, finiteValues.Length)), MathBlockValue.Scalar(Fill)));
            var direct = MathBlockVectorMath.Power(allValues, exponent);
            for (var index = 0; index < allValues.Length; index++)
                Assert.Equal(BitConverter.SingleToUInt32Bits(MathBlockScalar.Power(allValues[index], exponent)), BitConverter.SingleToUInt32Bits(direct[index]));
        }

        static void Compare(IEnumerable<float> scalar, MathBlockVector rows)
        {
            var index = 0;
            foreach (var value in scalar)
                Assert.Equal(BitConverter.SingleToUInt32Bits(float.IsFinite(value) ? value : Fill), BitConverter.SingleToUInt32Bits(rows[index++]));
        }
    }

    private static MathBlockVector Elementwise(string identity, params MathBlockValue[] inputs) =>
        MathBlockCatalog.Standard.Operations.Single(operation => string.Equals(operation.Identity, identity, StringComparison.Ordinal)).Evaluate(inputs).AsVector();

    // Every exponent of both signs with a few significands, the special values and ordinary values.
    private static float[] Arguments()
    {
        var values = new List<float>();
        for (var high = 0u; high < 0x200; high++)
        {
            foreach (var significand in (uint[])[0, 1, 0x1234, 0x3504f3, 0x400000, 0x7fffff])
                values.Add(BitConverter.UInt32BitsToSingle(high << 23 | significand));
        }

        for (var step = -600; step <= 600; step++)
            values.Add(step / 64f);
        return [.. values];
    }
}
