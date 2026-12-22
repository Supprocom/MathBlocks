using System.Globalization;
using System.Numerics;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies e-notation and rational numbers, hexadecimal and spaced OpenMath integers, and radix numbers with an empty integer or fraction part.</summary>
public sealed class MathBlockFormulaImportNumberFormTests
{
    private const string MathMl = "http://www.w3.org/1998/Math/MathML";
    private const string OpenMath = "http://www.openmath.org/OpenMath";

    private static float Cn(string attributes, string content)
    {
        var source = $"<math xmlns=\"{MathMl}\"><cn{attributes}>{content}</cn></math>";
        var imported = MathBlockFormulaInterchange.Import(source, MathBlockFormulaFormat.ContentMathMl, new Dictionary<string, MathBlockType>(StringComparer.Ordinal), "result");
        return imported.Program.Evaluate(new Dictionary<string, MathBlockValue>(StringComparer.Ordinal))["result"].AsScalar();
    }

    private static float Omi(string content)
    {
        var source = $"<OMOBJ xmlns=\"{OpenMath}\" version=\"2.0\"><OMI>{content}</OMI></OMOBJ>";
        var imported = MathBlockFormulaInterchange.Import(source, MathBlockFormulaFormat.OpenMath, new Dictionary<string, MathBlockType>(StringComparer.Ordinal), "result");
        return imported.Program.Evaluate(new Dictionary<string, MathBlockValue>(StringComparer.Ordinal))["result"].AsScalar();
    }

    private static int Bits(float value) => BitConverter.SingleToInt32Bits(value);

    /// <summary>Verifies that any white space around an OpenMath integer, such as a non-breaking space, is trimmed.</summary>
    [Theory]
    [InlineData("&#160;5", 5f)]
    [InlineData("5&#160;", 5f)]
    [InlineData("&#8195;-12&#8232;", -12f)]
    public void OpenMathIntegerIsTrimmedOfAnyWhiteSpace(string content, float expected) =>
        Assert.Equal(Bits(expected), Bits(Omi(content)));

    /// <summary>Verifies e-notation: significand and exponent, rounded once, with signs and spaces around the parts.</summary>
    [Theory]
    [InlineData("12.3", "5", "12.3e5")]
    [InlineData("1", "-2", "1e-2")]
    [InlineData("1", "0", "1")]
    [InlineData("1.5", "3", "1.5e3")]
    [InlineData("-1.5", "+3", "-1.5e3")]
    [InlineData("16777217", "0", "16777217")]
    [InlineData("16777217", "1", "16777217e1")]
    [InlineData("1.00000017881393432617187500001", "0", "1.00000017881393432617187500001")]
    [InlineData("12345678901234567890123456789", "-20", "12345678901234567890123456789e-20")]
    [InlineData(" 12.3 ", " 5 ", "12.3e5")]
    [InlineData("5.", "1", "50")]
    [InlineData(".5", "1", "5")]
    [InlineData("1", "-60", "1e-60")]
    [InlineData("1", "-46", "1e-46")]
    [InlineData("1", "-45", "1e-45")]
    [InlineData("3.4028235", "38", "3.4028235e38")]
    public void ENotationIsTheExactValueRoundedOnce(string significand, string exponent, string reference)
    {
        var expected = float.Parse(reference, NumberStyles.Float, CultureInfo.InvariantCulture);
        Assert.Equal(Bits(expected), Bits(Cn(" type=\"e-notation\"", $"{significand}<sep/>{exponent}")));
    }

    /// <summary>Verifies that malformed e-notation, a base other than 10 and an out-of-range value are refused with a message.</summary>
    [Theory]
    [InlineData(" type=\"e-notation\"", "12.3", "sep")]
    [InlineData(" type=\"e-notation\"", "1<sep/>2<sep/>3", "sep")]
    [InlineData(" type=\"e-notation\"", "1<sep/>1.5", "exponent")]
    [InlineData(" type=\"e-notation\"", "x<sep/>1", "significand")]
    [InlineData(" type=\"e-notation\"", "1<sep/>", "exponent")]
    [InlineData(" type=\"e-notation\"", "<sep/>1", "significand")]
    [InlineData(" type=\"e-notation\" base=\"16\"", "1<sep/>2", "base")]
    [InlineData(" type=\"e-notation\"", "1<sep/>39", "too large")]
    [InlineData(" type=\"e-notation\"", "1<sep/>1000000000000", "too large")]
    [InlineData(" type=\"real\"", "1<sep/>2", "sep")]
    [InlineData(" type=\"integer\"", "1<sep/>2", "sep")]
    [InlineData(" type=\"double\"", "1<sep/>2", "sep")]
    [InlineData("", "1<sep/>2", "sep")]
    [InlineData(" type=\"integer\" base=\"16\"", "1<sep/>2", "sep")]
    [InlineData(" base=\"16\"", "1<sep/>2", "sep")]
    public void MalformedENotationIsRefused(string attributes, string content, string expectedText)
    {
        var failure = Assert.Throws<FormatException>(() => Cn(attributes, content));
        Assert.Contains(expectedText, failure.Message, StringComparison.OrdinalIgnoreCase);
    }

    /// <summary>Verifies rational numbers: the exact quotient rounded once, signs, and a tie.</summary>
    [Theory]
    [InlineData("22", "7", 22.0 / 7.0)]
    [InlineData("1", "3", 1.0 / 3.0)]
    [InlineData("-1", "2", -0.5)]
    [InlineData("1", "-2", -0.5)]
    [InlineData("-1", "-4", 0.25)]
    [InlineData("0", "5", 0.0)]
    [InlineData("16777217", "1", 16777216.0)]
    [InlineData("33554434", "2", 16777216.0)]
    [InlineData(" 7 ", " 2 ", 3.5)]
    [InlineData("1", "1000000", 1e-6)]
    public void RationalIsTheExactQuotientRoundedOnce(string numerator, string denominator, double expected)
    {
        Assert.Equal(Bits((float)expected), Bits(Cn(" type=\"rational\"", $"{numerator}<sep/>{denominator}")));
    }

    /// <summary>Verifies rationals against an independent exact computation.</summary>
    [Fact]
    public void RandomRationalsMatchAnIndependentExactRounding()
    {
        var random = new Random(31);
        for (var round = 0; round < 1500; round++)
        {
            var numerator = RandomDigits(random, random.Next(1, 40));
            var denominator = RandomDigits(random, random.Next(1, 40));
            if (denominator == BigInteger.Zero)
                continue;
            var expected = MathBlockFormulaImportNumberBaseTests.ExactNearestRatio(numerator, denominator);
            if (expected is null)
            {
                Assert.Throws<FormatException>(() => Cn(" type=\"rational\"", $"{numerator}<sep/>{denominator}"));
                continue;
            }
            Assert.Equal(expected.Value, Bits(Cn(" type=\"rational\"", $"{numerator}<sep/>{denominator}")));
        }
    }

    private static BigInteger RandomDigits(Random random, int count)
    {
        var value = BigInteger.Zero;
        for (var index = 0; index < count; index++)
            value = (value * 10) + random.Next(10);
        return value;
    }

    /// <summary>Verifies the refusals for rationals.</summary>
    [Theory]
    [InlineData("1<sep/>0", "denominator")]
    [InlineData("0<sep/>0", "denominator")]
    [InlineData("1<sep/>2.5", "integer")]
    [InlineData("1.5<sep/>2", "integer")]
    [InlineData("22", "sep")]
    [InlineData("1<sep/>2<sep/>3", "parts")]
    [InlineData("a<sep/>2", "integer")]
    [InlineData("1<sep/>", "integer")]
    [InlineData("1000000000000000000000000000000000000000<sep/>1", "too large")]
    public void MalformedRationalIsRefused(string content, string expectedText)
    {
        var failure = Assert.Throws<FormatException>(() => Cn(" type=\"rational\"", content));
        Assert.Contains(expectedText, failure.Message, StringComparison.OrdinalIgnoreCase);
    }

    /// <summary>Verifies that a rational or e-notation number with a base other than 10 is refused and with base 10 imports.</summary>
    [Fact]
    public void RationalWithABaseOtherThanTenIsRefused()
    {
        Assert.Equal(Bits(0.5f), Bits(Cn(" type=\"rational\" base=\"10\"", "1<sep/>2")));
        var failure = Assert.Throws<FormatException>(() => Cn(" type=\"rational\" base=\"16\"", "A<sep/>2"));
        Assert.Contains("'16'", failure.Message, StringComparison.Ordinal);
    }

    /// <summary>Verifies the hexadecimal OpenMath integers and spaces between digits that the OpenMath schema allows.</summary>
    [Theory]
    [InlineData("x1F", 31f)]
    [InlineData("-x1F", -31f)]
    [InlineData("x 1 F", 31f)]
    [InlineData("  x1F  ", 31f)]
    [InlineData("-x 1 F", -31f)]
    [InlineData("x0", 0f)]
    [InlineData("-x0", 0f)]
    [InlineData("xFFFFFFFF", 4294967295f)]
    [InlineData("x1000001", 16777216f)]
    [InlineData("x1000003", 16777220f)]
    [InlineData("1 2", 12f)]
    [InlineData(" 1 2 3 ", 123f)]
    [InlineData("-1 2", -12f)]
    [InlineData("16", 16f)]
    public void OpenMathIntegerReadsHexadecimalAndSpacedDigits(string content, float expected)
    {
        Assert.Equal(Bits(expected), Bits(Omi(content)));
    }

    /// <summary>Verifies the refusals the schema asks for: lower-case hexadecimal digits, a missing digit, a prefix other than x.</summary>
    [Theory]
    [InlineData("x1f")]
    [InlineData("X1F")]
    [InlineData("x")]
    [InlineData("-")]
    [InlineData("")]
    [InlineData("0x1F")]
    [InlineData("x1G")]
    [InlineData("1x1")]
    [InlineData("1.5")]
    [InlineData("1e3")]
    [InlineData("xFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF")]
    public void OpenMathIntegerRefusesWhatTheSchemaDoesNot(string content)
    {
        var failure = Assert.Throws<FormatException>(() => Omi(content));
        Assert.Contains("integer", failure.Message, StringComparison.OrdinalIgnoreCase);
    }

    /// <summary>Verifies radix numbers with an empty integer or fraction part, and the refusal of a point alone.</summary>
    [Theory]
    [InlineData(" base=\"16\"", ".8", 0.5f)]
    [InlineData(" base=\"16\"", "8.", 8f)]
    [InlineData(" base=\"2\"", "-.1", -0.5f)]
    [InlineData(" type=\"real\" base=\"36\"", "z.", 35f)]
    [InlineData(" type=\"real\" base=\"10\"", ".5", 0.5f)]
    [InlineData("", "5.", 5f)]
    public void RadixNumbersMayLeaveOutTheIntegerOrTheFractionPart(string attributes, string content, float expected)
    {
        Assert.Equal(Bits(expected), Bits(Cn(attributes, content)));
    }

    /// <summary>Verifies that a point alone and an integer with a point are refused.</summary>
    [Theory]
    [InlineData(" type=\"real\" base=\"16\"", ".")]
    [InlineData(" type=\"real\" base=\"16\"", "-.")]
    [InlineData(" type=\"real\" base=\"16\"", "1.8.8")]
    [InlineData(" type=\"integer\" base=\"16\"", "8.")]
    [InlineData(" type=\"integer\" base=\"16\"", ".8")]
    public void PointAloneAndPointsInIntegersAreRefused(string attributes, string content)
    {
        var failure = Assert.Throws<FormatException>(() => Cn(attributes, content));
        Assert.Contains(content, failure.Message, StringComparison.Ordinal);
    }
}
