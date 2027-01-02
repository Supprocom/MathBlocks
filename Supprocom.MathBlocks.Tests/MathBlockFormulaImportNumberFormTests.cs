using System.Globalization;
using System.Numerics;
using Xunit.Abstractions;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies e-notation and rational numbers, hexadecimal and spaced OpenMath integers, and radix numbers with an empty integer or fraction part.</summary>
public sealed class MathBlockFormulaImportNumberFormTests(ITestOutputHelper output)
{
    private const string MathMl = "http://www.w3.org/1998/Math/MathML";
    private const string OpenMath = "http://www.openmath.org/OpenMath";

    private static float Cn(string attributes, string content)
    {
        var source = $"<math xmlns=\"{MathMl}\"><cn{attributes}>{content}</cn></math>";
        var imported = MathBlockFormulaInterchange.Import(source, new MathBlockFormulaInterchangeOptions { InputTypes = new Dictionary<string, MathBlockType>(StringComparer.Ordinal), OutputName = "result" });
        return imported.Evaluate(new Dictionary<string, MathBlockValue>(StringComparer.Ordinal))["result"].AsScalar();
    }

    private static float Omi(string content)
    {
        var source = $"<OMOBJ xmlns=\"{OpenMath}\" version=\"2.0\"><OMI>{content}</OMI></OMOBJ>";
        var imported = MathBlockFormulaInterchange.Import(source, new MathBlockFormulaInterchangeOptions { InputTypes = new Dictionary<string, MathBlockType>(StringComparer.Ordinal), OutputName = "result" });
        return imported.Evaluate(new Dictionary<string, MathBlockValue>(StringComparer.Ordinal))["result"].AsScalar();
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

    /// <summary>
    /// Verifies e-notation and rational numbers of a million digits at and next to a half-way point. The time limit is wide.
    /// </summary>
    [Fact]
    public void AMillionDigitsInTheTwoPartNumbersAreReadInOnePass()
    {
        const int length = 1_000_000;
        // 1 + 2^-24, half way between 1 and the next float
        var significand = "1.000000059604644775390625" + new string('0', length);
        var common = new string('7', length);
        var numerator = Times(common, 16_777_217);
        var denominator = Times(common, 16_777_216);
        var watch = System.Diagnostics.Stopwatch.StartNew();
        Assert.Equal(1f, Cn(" type=\"e-notation\"", $"{significand}<sep/>0"));
        Assert.Equal(1.00000012f, Cn(" type=\"e-notation\"", $"{significand}1<sep/>0"));
        Assert.Equal(0f, Cn(" type=\"e-notation\"", $"1<sep/>-{common}"));
        Assert.Equal(100f, Cn(" type=\"e-notation\"", $"1<sep/>{new string('0', length)}2"));
        Assert.Equal(1f, Cn(" type=\"rational\"", $"{numerator}<sep/>{denominator}"));
        Assert.Equal(1.00000012f, Cn(" type=\"rational\"", $"{numerator}1<sep/>{denominator}0"));
        Assert.True(watch.Elapsed < TimeSpan.FromSeconds(30), $"Reading took {watch.Elapsed}.");
    }

    /// <summary>Verifies long rational and e-notation numbers at, just below and just above half-way points of random floats.</summary>
    [Fact]
    public void LongTwoPartNumbersNextToRandomHalfwayPointsRoundToTheRightSide()
    {
        var random = new Random(20261224);
        for (var round = 0; round < 1500; round++)
        {
            var bits = (round % 3) switch
            {
                0 => random.Next(0, 3),
                1 => random.Next(0, 0x01000000),
                _ => random.Next(0, 0x7F7FFFFF)
            };
            var side = random.Next(-1, 2);
            var expected = side < 0 || (side == 0 && (bits & 1) == 0) ? bits : bits + 1;
            var field = bits >> 23;
            var mantissa = field == 0 ? bits : (bits & 0x7FFFFF) | 0x800000;
            var exponent = Math.Max(field, 1) - 151;
            var halfway = (BigInteger)((2 * mantissa) + 1);
            var numerator = exponent >= 0 ? halfway << exponent : halfway;
            var denominator = exponent >= 0 ? BigInteger.One : BigInteger.One << -exponent;
            var factor = BigInteger.Pow(10, 70 + random.Next(100)) + random.Next(1, 1000);
            Assert.Equal(
                expected,
                Bits(Cn(" type=\"rational\"", $"{(numerator * factor) + side}<sep/>{denominator * factor}")));

            // the same point in decimal, which ends: halfway * 2^exponent = halfway * 5^-exponent / 10^-exponent
            var places = Math.Max(0, -exponent);
            var scaled = exponent >= 0 ? numerator : halfway * BigInteger.Pow(5, places);
            var padding = 70 + random.Next(100);
            var decimalValue = (scaled * BigInteger.Pow(10, padding)) + side;
            Assert.Equal(expected, Bits(Cn(" type=\"e-notation\"", $"{decimalValue}<sep/>-{places + padding}")));
        }
    }

    // The import of one rational against the exact quotient formed with BigInteger, its time written out.
    private void AssertRationalIsExact(string name, BigInteger numerator, BigInteger denominator) =>
        AssertRationalIsExact(name, numerator, denominator, $"{numerator}<sep/>{denominator}");

    private void AssertRationalIsExact(string name, BigInteger numerator, BigInteger denominator, string content)
    {
        var expected = MathBlockFormulaImportNumberBaseTests.ExactNearestRatio(numerator, denominator);
        var watch = System.Diagnostics.Stopwatch.StartNew();
        if (expected is null)
        {
            _ = Assert.Throws<FormatException>(() => Cn(" type=\"rational\"", content));
            return;
        }
        var actual = Bits(Cn(" type=\"rational\"", content));
        watch.Stop();
        Assert.Equal(expected.Value, actual);
        if (name.Length != 0)
            output.WriteLine($"{name}: {watch.Elapsed.TotalMilliseconds.ToString("F1", CultureInfo.InvariantCulture)} ms");
    }

    /// <summary>Verifies rationals at, just above and just below the half-way points at both ends of the floats, and beyond the largest.</summary>
    [Fact]
    public void RationalsAtTheEndsOfTheRangeMatchAnIndependentExactRounding()
    {
        var half = BigInteger.One << 150; // the reciprocal of half the smallest subnormal
        var beyond = (BigInteger.One << 128) - (BigInteger.One << 103); // half way from the largest float to 2^128
        foreach (var scale in new[] { BigInteger.One, BigInteger.Pow(10, 90) + 7 })
        {
            foreach (var side in new[] { -1, 0, 1 })
            {
                AssertRationalIsExact(string.Empty, scale + side, half * scale);
                AssertRationalIsExact(string.Empty, (3 * scale) + side, half * scale);
                AssertRationalIsExact(string.Empty, (beyond * scale) + side, scale);
            }
            AssertRationalIsExact(string.Empty, (BigInteger.One << 128) * scale, scale);
        }
    }

    /// <summary>Verifies rationals with 100,000 digits above and below, at and next to a half-way point and with random digits.</summary>
    [Fact]
    public void RationalsOfAHundredThousandDigitsAreRoundedExactly()
    {
        var common = BigInteger.Pow(10, 99_992) * 7;
        common += common / 9;
        var commonText = new string('7', 99_993);
        var numerator = common * 16_777_217;
        var denominator = common * 16_777_216;
        var numeratorText = Times(commonText, 16_777_217);
        var denominatorText = Times(commonText, 16_777_216);
        AssertRationalIsExact("half-way", numerator, denominator, $"{numeratorText}<sep/>{denominatorText}");
        AssertRationalIsExact("just above", numerator + 1, denominator, $"{IncrementDecimal(numeratorText)}<sep/>{denominatorText}");
        AssertRationalIsExact("just below", numerator - 1, denominator, $"{DecrementDecimal(numeratorText)}<sep/>{denominatorText}");
        var random = new Random(20261226);
        var digits = new char[200_000];
        for (var index = 0; index < digits.Length; index++)
            digits[index] = (char)('0' + random.Next(index % 100_000 == 0 ? 1 : 0, 10));
        var randomNumeratorText = new string(digits, 0, 100_000);
        var randomDenominatorText = new string(digits, 100_000, 100_000);
        AssertRationalIsExact(
            "random",
            MathBlockFormulaImportNumberBaseTests.ParseBigIntegerInRadix(randomNumeratorText, 10),
            MathBlockFormulaImportNumberBaseTests.ParseBigIntegerInRadix(randomDenominatorText, 10),
            $"{randomNumeratorText}<sep/>{randomDenominatorText}");
    }

    private static string IncrementDecimal(string digits)
    {
        var result = digits.ToCharArray();
        for (var index = result.Length - 1; index >= 0; index--)
        {
            if (result[index] < '9')
            {
                result[index]++;
                return new string(result);
            }
            result[index] = '0';
        }
        var grown = new char[result.Length + 1];
        grown[0] = '1';
        result.AsSpan().CopyTo(grown.AsSpan(1));
        return new string(grown);
    }

    private static string DecrementDecimal(string digits)
    {
        var result = digits.ToCharArray();
        for (var index = result.Length - 1; index >= 0; index--)
        {
            if (result[index] > '0')
            {
                result[index]--;
                return result[0] == '0' && result.Length > 1 ? new string(result, 1, result.Length - 1) : new string(result);
            }
            result[index] = '9';
        }
        return "0";
    }

    private static string Times(string digits, int factor)
    {
        var result = new char[digits.Length + 10];
        var position = result.Length;
        var carry = 0L;
        for (var index = digits.Length - 1; index >= 0; index--)
        {
            carry += (long)(digits[index] - '0') * factor;
            result[--position] = (char)('0' + (carry % 10));
            carry /= 10;
        }
        for (; carry != 0; carry /= 10)
            result[--position] = (char)('0' + (carry % 10));
        return new string(result, position, result.Length - position);
    }

    /// <summary>Verifies the sign of a zero: a negative value that rounds to zero keeps its sign, a rational with numerator zero has none.</summary>
    [Theory]
    [InlineData(" type=\"e-notation\"", "-1<sep/>-60", int.MinValue)]
    [InlineData(" type=\"e-notation\"", "-1<sep/>-1000000000000", int.MinValue)]
    [InlineData(" type=\"e-notation\"", "-0<sep/>5", int.MinValue)]
    [InlineData(" type=\"rational\"", "-1<sep/>1000000000000000000000000000000000000000000000000000000000000", int.MinValue)]
    [InlineData(" type=\"rational\"", "0<sep/>-5", 0)]
    [InlineData(" type=\"rational\"", "-0<sep/>5", 0)]
    [InlineData(" base=\"16\"", "-0.00000000000000000000000000000000000000001", int.MinValue)]
    public void ZeroKeepsTheSignItsFormGivesIt(string attributes, string content, int expected) =>
        Assert.Equal(expected, Bits(Cn(attributes, content)));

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
