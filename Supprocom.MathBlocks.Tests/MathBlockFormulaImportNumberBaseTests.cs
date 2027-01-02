using System.Globalization;
using System.Numerics;
using System.Reflection;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies that a Content MathML number written in a base is read in that base and rounded once to a 32-bit float.</summary>
public sealed class MathBlockFormulaImportNumberBaseTests
{
    private const string MathMlNamespace = "http://www.w3.org/1998/Math/MathML";

    private static float ImportNumber(string cnAttributes, string text)
    {
        var source = $"<math xmlns=\"{MathMlNamespace}\"><cn{cnAttributes}>{text}</cn></math>";
        var imported = MathBlockFormulaInterchange.Import(
            source,
            new MathBlockFormulaInterchangeOptions
            {
                InputTypes = new Dictionary<string, MathBlockType>(StringComparer.Ordinal),
                OutputName = "result"
            });
        return imported.Evaluate(new Dictionary<string, MathBlockValue>(StringComparer.Ordinal))["result"].AsScalar();
    }

    private static FormatException Refused(string cnAttributes, string text) =>
        Assert.Throws<FormatException>(() => ImportNumber(cnAttributes, text));

    /// <summary>Verifies numbers whose value the standard gives by example or by digits.</summary>
    [Theory]
    [InlineData(" type=\"integer\" base=\"16\"", "7FE0", 32736f)]
    [InlineData(" base=\"16\"", "7FE0", 32736f)]
    [InlineData(" type=\"integer\" base=\"16\"", "7fe0", 32736f)]
    [InlineData(" type=\"integer\" base=\"16\"", "-7fe0", -32736f)]
    [InlineData(" type=\"integer\" base=\"16\"", "+7Fe0", 32736f)]
    [InlineData(" type=\"integer\" base=\"16\"", "  7FE0\n", 32736f)]
    [InlineData(" type=\"integer\" base=\" 16 \"", "10", 16f)]
    [InlineData(" type=\"integer\" base=\"2\"", "101", 5f)]
    [InlineData(" type=\"integer\" base=\"8\"", "777", 511f)]
    [InlineData(" type=\"integer\" base=\"36\"", "zz", 1295f)]
    [InlineData(" type=\"integer\" base=\"36\"", "ZZ", 1295f)]
    [InlineData(" type=\"integer\" base=\"010\"", "12", 12f)]
    [InlineData(" type=\"real\" base=\"2\"", "1.1", 1.5f)]
    [InlineData(" type=\"real\" base=\"16\"", "A.8", 10.5f)]
    [InlineData(" base=\"2\"", "0.1", 0.5f)]
    [InlineData(" base=\"2\"", "-0.01", -0.25f)]
    [InlineData(" type=\"real\" base=\"36\"", "10", 36f)]
    [InlineData(" type=\"integer\" base=\"2\"", "-0", 0f)]
    public void NumberIsReadInTheBaseItNames(string attributes, string text, float expected)
    {
        var value = ImportNumber(attributes, text);
        Assert.Equal(BitConverter.SingleToInt32Bits(expected), BitConverter.SingleToInt32Bits(value));
    }

    /// <summary>Verifies that an explicit base 10 and no base read as before.</summary>
    [Theory]
    [InlineData("", "10", 10f)]
    [InlineData(" base=\"10\"", "10", 10f)]
    [InlineData(" type=\"integer\" base=\"10\"", "12", 12f)]
    [InlineData(" type=\"real\" base=\"10\"", "0.1", 0.1f)]
    [InlineData(" type=\"double\" base=\"10\"", "1.5E2", 150f)]
    [InlineData(" type=\"hexdouble\" base=\"10\"", "3FF0000000000000", 1f)]
    [InlineData("", "1e2", 100f)]
    public void BaseTenAndNoBaseAreUnchanged(string attributes, string text, float expected)
    {
        Assert.Equal(expected, ImportNumber(attributes, text));
    }

    /// <summary>Verifies that a base or a digit that cannot be read is refused and the message shows both.</summary>
    [Theory]
    [InlineData(" type=\"integer\" base=\"0\"", "10")]
    [InlineData(" type=\"integer\" base=\"1\"", "10")]
    [InlineData(" type=\"integer\" base=\"37\"", "10")]
    [InlineData(" type=\"integer\" base=\"1000\"", "10F")]
    [InlineData(" type=\"integer\" base=\"x\"", "10")]
    [InlineData(" type=\"integer\" base=\"\"", "10")]
    [InlineData(" type=\"integer\" base=\"-2\"", "10")]
    [InlineData(" type=\"integer\" base=\"+16\"", "10")]
    [InlineData(" type=\"integer\" base=\"1.0\"", "10")]
    [InlineData(" type=\"real\" base=\"0\"", "0.1")]
    [InlineData(" base=\"37\"", "0.1")]
    [InlineData(" type=\"integer\" base=\"2\"", "102")]
    [InlineData(" type=\"integer\" base=\"16\"", "7FG0")]
    [InlineData(" type=\"integer\" base=\"16\"", "1.5")]
    [InlineData(" type=\"integer\" base=\"16\"", "")]
    [InlineData(" type=\"integer\" base=\"16\"", "-")]
    [InlineData(" type=\"real\" base=\"16\"", "1.8.8")]
    [InlineData(" type=\"real\" base=\"16\"", "1e2z")]
    [InlineData(" type=\"double\" base=\"16\"", "1.5")]
    [InlineData(" type=\"hexdouble\" base=\"2\"", "3FF0000000000000")]
    [InlineData(" type=\"rational\" base=\"16\"", "1")]
    [InlineData(" type=\"e-notation\" base=\"16\"", "1")]
    public void UnreadableBaseOrDigitIsRefusedWithBaseAndText(string attributes, string text)
    {
        ArgumentNullException.ThrowIfNull(attributes);
        ArgumentNullException.ThrowIfNull(text);
        var failure = Refused(attributes, text);
        var baseStart = attributes.IndexOf("base=\"", StringComparison.Ordinal) + 6;
        var baseText = attributes[baseStart..attributes.IndexOf('"', baseStart)];
        Assert.Contains($"'{baseText}'", failure.Message, StringComparison.Ordinal);
        if (text.Length != 0)
            Assert.Contains($"'{text}'", failure.Message, StringComparison.Ordinal);
    }

    /// <summary>Verifies the rounding of exact values: ties, the largest float, subnormals, and a decision that needs digits far past the first 64.</summary>
    [Theory]
    [InlineData(16, "1000000", 16777216f)]
    [InlineData(16, "1000001", 16777216f)]
    [InlineData(16, "1000002", 16777218f)]
    [InlineData(16, "1000003", 16777220f)]
    [InlineData(2, "1000000000000000000000001", 16777216f)]
    [InlineData(2, "1000000000000000000000011", 16777220f)]
    [InlineData(16, "FFFFFF7FFFFFFFFFFFFFFFFFFFFFFFFF", float.MaxValue)]
    public void ExactValueIsRoundedOnceToNearestEven(int radix, string text, float expected)
    {
        ArgumentNullException.ThrowIfNull(text);
        var value = ImportNumber($" type=\"{(text.Contains('.', StringComparison.Ordinal) ? "real" : "integer")}\" base=\"{radix}\"", text);
        Assert.Equal(BitConverter.SingleToInt32Bits(expected), BitConverter.SingleToInt32Bits(value));
    }

    /// <summary>Verifies fractions at the midpoint and around it in base 2.</summary>
    [Fact]
    public void FractionMidpointsRoundToEven()
    {
        Assert.Equal(1f, ImportNumber(" type=\"real\" base=\"2\"", "1." + new string('0', 23) + "1"));
        Assert.Equal(1.00000012f, ImportNumber(" type=\"real\" base=\"2\"", "1." + new string('0', 23) + "11"));
        Assert.Equal(1.00000024f, ImportNumber(" type=\"real\" base=\"2\"", "1." + new string('0', 22) + "11"));
    }

    /// <summary>Verifies the tail beyond 64 digits decides a tie, and the smallest values.</summary>
    [Fact]
    public void DigitsFarPastTheFirstSixtyFourDecideATie()
    {
        var tie = "1." + new string('0', 23) + "1";
        Assert.Equal(1f, ImportNumber(" type=\"real\" base=\"2\"", tie));
        Assert.Equal(1.00000012f, ImportNumber(" type=\"real\" base=\"2\"", tie + new string('0', 200) + "1"));
        Assert.Equal(1f, ImportNumber(" type=\"real\" base=\"2\"", tie + new string('0', 200)));
        Assert.Equal(0x00000001, BitConverter.SingleToInt32Bits(ImportNumber(" type=\"real\" base=\"2\"", "0." + new string('0', 148) + "1")));
        Assert.Equal(0, BitConverter.SingleToInt32Bits(ImportNumber(" type=\"real\" base=\"2\"", "0." + new string('0', 149) + "1")));
        Assert.Equal(1, BitConverter.SingleToInt32Bits(ImportNumber(" type=\"real\" base=\"2\"", "0." + new string('0', 149) + "1" + new string('0', 300) + "1")));
        Assert.Equal(0, BitConverter.SingleToInt32Bits(ImportNumber(" type=\"real\" base=\"2\"", "0." + new string('0', 2000) + "1")));
        Assert.Equal(0x7F7FFFFF, BitConverter.SingleToInt32Bits(ImportNumber(" type=\"integer\" base=\"2\"", new string('1', 24) + new string('0', 104))));
    }

    /// <summary>Verifies that a number whose first 64 digits plus one round past the largest float, but whose exact value fits, is read in full.</summary>
    [Fact]
    public void ExactValueThatFitsIsNotRefusedBecauseTheUpperBoundOverflows()
    {
        // 2^128 - 2^103 - 1: the first 64 digits plus one are exactly 2^128 - 2^103, a tie that rounds out of range.
        var digits = new string('1', 24) + "0" + new string('1', 103);
        Assert.Equal(0x7F7FFFFF, BitConverter.SingleToInt32Bits(ImportNumber(" type=\"integer\" base=\"2\"", digits)));
        Assert.Equal(unchecked((int)0xFF7FFFFF), BitConverter.SingleToInt32Bits(ImportNumber(" type=\"integer\" base=\"2\"", "-" + digits)));
        // the same with a fraction part of more than 64 digits
        var withFraction = digits + "." + new string('1', 70);
        Assert.Equal(0x7F7FFFFF, BitConverter.SingleToInt32Bits(ImportNumber(" type=\"real\" base=\"2\"", withFraction)));
        Assert.Equal(unchecked((int)0xFF7FFFFF), BitConverter.SingleToInt32Bits(ImportNumber(" type=\"real\" base=\"2\"", "-" + withFraction)));
        // exactly the midpoint, and a digit past it, are out of range
        var midpoint = new string('1', 24) + "1" + new string('0', 103);
        Assert.Throws<FormatException>(() => ImportNumber(" type=\"integer\" base=\"2\"", midpoint));
        Assert.Throws<FormatException>(() => ImportNumber(" type=\"real\" base=\"2\"", midpoint + "." + new string('0', 70) + "1"));
        // the base 16 value of the same shape
        Assert.Equal(0x7F7FFFFF, BitConverter.SingleToInt32Bits(ImportNumber(" type=\"integer\" base=\"16\"", "FFFFFF7" + new string('F', 25))));
    }

    /// <summary>Verifies that a value at or beyond half a unit above the largest float is refused.</summary>
    [Theory]
    [InlineData(" type=\"integer\" base=\"16\"", "FFFFFF80000000000000000000000000")]
    [InlineData(" type=\"integer\" base=\"16\"", "100000000000000000000000000000000")]
    [InlineData(" type=\"integer\" base=\"36\"", "zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz")]
    public void ValueBeyondTheLargestFloatIsRefused(string attributes, string text)
    {
        var failure = Refused(attributes, text);
        Assert.Contains(text, failure.Message, StringComparison.Ordinal);
    }

    /// <summary>Verifies against an independent exact computation on seeded random numbers in every base from 2 to 36.</summary>
    [Fact]
    public void RandomNumbersMatchAnIndependentExactRounding()
    {
        var random = new Random(20261222);
        for (var round = 0; round < 3000; round++)
        {
            var radix = 2 + (round % 35);
            var integerDigits = random.Next(1, 40);
            var fractionDigits = random.Next(0, 40);
            var text = new System.Text.StringBuilder();
            for (var index = 0; index < integerDigits; index++)
                text.Append("0123456789abcdefghijklmnopqrstuvwxyz"[random.Next(radix)]);
            if (fractionDigits > 0)
            {
                text.Append('.');
                for (var index = 0; index < fractionDigits; index++)
                    text.Append("0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ"[random.Next(radix)]);
            }
            var expected = ExactNearestSingle(text.ToString(), radix);
            var type = fractionDigits > 0 ? "real" : "integer";
            if (expected is null)
            {
                Assert.Throws<FormatException>(() => ImportNumber($" type=\"{type}\" base=\"{radix}\"", text.ToString()));
                continue;
            }
            var value = ImportNumber($" type=\"{type}\" base=\"{radix}\"", text.ToString());
            Assert.True(
                expected.Value == BitConverter.SingleToInt32Bits(value),
                $"base {radix} text '{text}': expected {BitConverter.Int32BitsToSingle(expected.Value):R}, imported {value:R}");
        }
    }

    /// <summary>Verifies the tie and near-tie texts of a long-digit random family against the same exact computation.</summary>
    [Fact]
    public void RandomTiesAndNeighboursMatchAnIndependentExactRounding()
    {
        var random = new Random(7);
        for (var round = 0; round < 600; round++)
        {
            // a number with a 25-bit significand ending in 1 is the midpoint of two floats; write it in base 2 and perturb it
            var bits = new System.Text.StringBuilder("1");
            for (var index = 0; index < 23; index++)
                bits.Append(random.Next(2));
            bits.Append('1');
            var shift = random.Next(0, 40);
            var text = bits.ToString() + new string('0', shift);
            var variant = random.Next(4);
            if (variant == 1)
                text += "." + new string('0', random.Next(0, 80)) + "1";
            else if (variant == 2)
                text += "." + new string('0', random.Next(1, 80));
            else if (variant == 3)
                text = bits + "." + new string('0', random.Next(1, 100)) + "1";
            var type = text.Contains('.', StringComparison.Ordinal) ? "real" : "integer";
            var expected = ExactNearestSingle(text, 2);
            var value = ImportNumber($" type=\"{type}\" base=\"2\"", text);
            Assert.True(
                expected!.Value == BitConverter.SingleToInt32Bits(value),
                $"text '{text}': expected {BitConverter.Int32BitsToSingle(expected.Value):R}, imported {value:R}");
        }
    }

    /// <summary>
    /// Verifies a number of a million digits at and next to a half-way point, in a base where the point ends and in one where it
    /// does not. The time limit is wide; it only separates one pass over the digits from work that grows with their square.
    /// </summary>
    [Fact]
    public void AMillionDigitsAtAHalfwayPointAreReadInOnePass()
    {
        const int length = 1_000_000;
        // 1 + 2^-24, half way between 1 and the next float
        var sixteen = "1.000001" + new string('0', length);
        var three = new System.Text.StringBuilder("1.");
        var remainder = 1L;
        for (var index = 0; index < length; index++)
        {
            remainder *= 3;
            three.Append((char)('0' + (remainder >> 24)));
            remainder &= (1L << 24) - 1;
        }
        var below = three.ToString();
        var last = below.Length - 1;
        while (below[last] == '2')
            last--;
        var above = below[..last] + (char)(below[last] + 1) + new string('0', below.Length - last - 1);
        var watch = System.Diagnostics.Stopwatch.StartNew();
        Assert.Equal(1f, ImportNumber(" type=\"real\" base=\"16\"", sixteen));
        Assert.Equal(1.00000012f, ImportNumber(" type=\"real\" base=\"16\"", sixteen + "1"));
        Assert.Equal(1f, ImportNumber(" type=\"real\" base=\"3\"", below));
        Assert.Equal(1.00000012f, ImportNumber(" type=\"real\" base=\"3\"", above));
        Assert.True(watch.Elapsed < TimeSpan.FromSeconds(30), $"Reading took {watch.Elapsed}.");
    }

    /// <summary>
    /// Verifies texts longer than 64 digits at, just below and just above half-way points of random floats, against the
    /// independent exact computation.
    /// </summary>
    [Fact]
    public void LongTextsNextToRandomHalfwayPointsMatchAnIndependentExactRounding()
    {
        var random = new Random(20261223);
        int[] radixes = [2, 3, 5, 6, 7, 12, 16, 35, 36];
        for (var round = 0; round < 3000; round++)
        {
            var radix = radixes[round % radixes.Length];
            // zero, subnormals, ordinary values and the largest float all occur
            var bits = (round % 5) switch
            {
                0 => random.Next(0, 3),
                1 => random.Next(0, 0x01000000),
                2 => 0x7F7FFFFF - random.Next(0, 3),
                _ => random.Next(0, 0x7F7FFFFF)
            };
            var (numerator, denominator) = ExactRatio(BitConverter.Int32BitsToSingle(bits));
            var upper = bits == 0x7F7FFFFF
                ? (Numerator: BigInteger.One << 128, Denominator: BigInteger.One)
                : ExactRatio(BitConverter.Int32BitsToSingle(bits + 1));
            var halfwayNumerator = (numerator * upper.Denominator) + (upper.Numerator * denominator);
            var halfwayDenominator = 2 * denominator * upper.Denominator;
            var (text, ends) = Digits(halfwayNumerator, halfwayDenominator, radix, 70 + random.Next(150));
            var variant = random.Next(3);
            if (variant == 1)
                text = AddOneInTheLastPlace(text, radix);
            else if (variant == 2 && ends)
                text += new string('0', random.Next(0, 80)) + "1";
            var expected = ExactNearestSingle(text, radix);
            if (expected is null)
            {
                Assert.Throws<FormatException>(() => ImportNumber($" type=\"real\" base=\"{radix}\"", text));
                continue;
            }
            var value = ImportNumber($" type=\"real\" base=\"{radix}\"", text);
            Assert.True(
                expected.Value == BitConverter.SingleToInt32Bits(value),
                $"base {radix} text '{text}': expected {BitConverter.Int32BitsToSingle(expected.Value):R}, imported {value:R}");
        }
    }

    // Base 10 does not go through the number reader for bases, so the reader is called directly and compared with float.Parse.
    private static readonly Func<string, int, bool, string, float> ReadInBase = typeof(MathBlockFormulaInterchange)
        .GetMethod("ParseFormulaRadixNumber", BindingFlags.NonPublic | BindingFlags.Static)!
        .CreateDelegate<Func<string, int, bool, string, float>>();

    private static void AssertReadsAsFloatParse(string text)
    {
        var expected = float.Parse(text, NumberStyles.Float, CultureInfo.InvariantCulture);
        if (!float.IsFinite(expected))
        {
            _ = Assert.Throws<FormatException>(() => ReadInBase(text, 10, true, "10"));
            return;
        }
        var value = ReadInBase(text, 10, true, "10");
        Assert.True(
            BitConverter.SingleToInt32Bits(expected) == BitConverter.SingleToInt32Bits(value),
            $"text '{text}': expected {expected:R}, read {value:R}");
    }

    private static string RandomDigits(Random random, int radix, int length)
    {
        var text = new char[length];
        for (var index = 0; index < length; index++)
            text[index] = DigitCharacters[random.Next(radix)];
        return new string(text);
    }

    // The exact digits of the half-way point above the float of these bits; above the largest float it is half way to 2^128.
    private static string HalfwayText(int bits, int radix, int significant)
    {
        var (numerator, denominator) = ExactRatio(BitConverter.Int32BitsToSingle(bits));
        var upper = bits == 0x7F7FFFFF
            ? (Numerator: BigInteger.One << 128, Denominator: BigInteger.One)
            : ExactRatio(BitConverter.Int32BitsToSingle(bits + 1));
        var (text, ends) = Digits(
            (numerator * upper.Denominator) + (upper.Numerator * denominator), 2 * denominator * upper.Denominator, radix, significant);
        if (!ends)
            return text;
        var exact = text.TrimEnd('0');
        return exact[^1] == '.' ? exact + "0" : exact;
    }

    /// <summary>Verifies the number reader in base 10 against float.Parse, which rounds a text of any length correctly.</summary>
    [Fact]
    public void BaseTenReadingMatchesFloatParse()
    {
        var random = new Random(20261224);
        for (var round = 0; round < 3000; round++)
        {
            var text = RandomDigits(random, 10, random.Next(1, 45));
            if (round % 3 != 0)
                text += "." + new string('0', random.Next(0, 50)) + RandomDigits(random, 10, random.Next(1, 90));
            AssertReadsAsFloatParse(text);
        }
        // 0 gives half the smallest subnormal and 1 the next half-way point; the last gives half a unit above the largest float
        int[] ends = [0, 1, 2, 0x007FFFFF, 0x00800000, 0x3F800000, 0x4B7FFFFF, 0x7F7FFFFE, 0x7F7FFFFF];
        for (var round = 0; round < 600; round++)
        {
            var bits = round < ends.Length ? ends[round] : random.Next(0, 0x7F7FFFFF);
            var exact = HalfwayText(bits, 10, 400);
            AssertReadsAsFloatParse(exact);
            AssertReadsAsFloatParse(exact + "1");
            AssertReadsAsFloatParse(exact + new string('0', 500) + "1");
            AssertReadsAsFloatParse(exact + new string('0', 500));
            var shortened = exact.TrimEnd('0');
            if (shortened[^1] != '.')
                AssertReadsAsFloatParse(shortened[..^1].TrimEnd('.'));
        }
        // the largest float, the values around half a unit above it, and 2^128
        AssertReadsAsFloatParse("340282346638528859811704183484516925440");
        AssertReadsAsFloatParse("340282356779733661637539395458142568447");
        AssertReadsAsFloatParse("340282356779733661637539395458142568448");
        AssertReadsAsFloatParse("340282366920938463463374607431768211456");
    }

    /// <summary>Verifies texts of 100,000 digits in bases 2, 10, 16 and 36, at and just above a half-way point and with random digits.</summary>
    [Fact]
    public void TextsOfAHundredThousandDigitsAreRoundedExactly()
    {
        const int length = 100_000;
        var random = new Random(20261225);
        var tie = HalfwayText(0x3F800000, 10, 40);
        AssertReadsAsFloatParse(tie + new string('0', length));
        AssertReadsAsFloatParse(tie + new string('0', length) + "1");
        AssertReadsAsFloatParse("1." + RandomDigits(random, 10, length));
        foreach (var radix in new[] { 2, 16, 36 })
        {
            var exact = HalfwayText(0x3F800000, radix, 40).TrimEnd('0');
            foreach (var text in new[]
            {
                exact + new string('0', length),
                exact + new string('0', length) + "1",
                "1." + RandomDigits(random, radix, length)
            })
            {
                var expected = ExactNearestSingle(text, radix);
                var value = ImportNumber($" type=\"real\" base=\"{radix}\"", text);
                Assert.Equal(expected!.Value, BitConverter.SingleToInt32Bits(value));
            }
        }
    }

    private const string DigitCharacters = "0123456789abcdefghijklmnopqrstuvwxyz";

    /// <summary>Writes a positive ratio in a base, cut after the requested number of significant digits, and says whether it ends there.</summary>
    private static (string Text, bool Ends) Digits(BigInteger numerator, BigInteger denominator, int radix, int significant)
    {
        var integer = BigInteger.DivRem(numerator, denominator, out var remainder);
        var text = new System.Text.StringBuilder();
        do
        {
            text.Insert(0, DigitCharacters[(int)(integer % radix)]);
            integer /= radix;
        }
        while (!integer.IsZero);
        var written = numerator >= denominator ? text.Length : 0;
        text.Append('.');
        do
        {
            var digit = (int)BigInteger.DivRem(remainder * radix, denominator, out remainder);
            text.Append(DigitCharacters[digit]);
            if (written > 0 || digit != 0)
                written++;
        }
        while (written < significant);
        return (text.ToString(), remainder.IsZero);
    }

    private static string AddOneInTheLastPlace(string text, int radix)
    {
        var characters = text.ToCharArray();
        for (var index = characters.Length - 1; index >= 0; index--)
        {
            if (characters[index] == '.')
                continue;
            var digit = DigitCharacters.IndexOf(characters[index], StringComparison.Ordinal);
            if (digit < radix - 1)
            {
                characters[index] = DigitCharacters[digit + 1];
                return new string(characters);
            }
            characters[index] = '0';
        }
        return "1" + new string(characters);
    }

    /// <summary>Verifies that a base written by hand and the library's own hexdouble round trip keep the bits of negative zero and of a subnormal.</summary>
    [Fact]
    public void ExportedValuesStillRoundTripBitForBit()
    {
        foreach (var bits in new[] { unchecked((int)0x80000000), 0x00000001, 0x00800000, 0x7F7FFFFF, 0x3EAAAAAB })
        {
            var value = BitConverter.Int32BitsToSingle(bits);
            var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
            var constant = builder.Constant(MathBlockValue.Scalar(value));
            var program = builder.Output("result", constant).Build();
            foreach (var format in new[] { MathBlockFormulaFormat.OpenMath, MathBlockFormulaFormat.ContentMathMl })
            {
                var source = MathBlockFormulaInterchange.Export(program, format, "result");
                var imported = MathBlockFormulaInterchange.Import(source);
                var back = imported.Evaluate(new Dictionary<string, MathBlockValue>(StringComparer.Ordinal))["result"].AsScalar();
                Assert.Equal(bits, BitConverter.SingleToInt32Bits(back));
                Assert.Equal(program.Fingerprint, imported.Fingerprint);
            }
        }
    }

    /// <summary>Returns the bits of the 32-bit float nearest to the exact value (ties to the even significand), or null if it rounds beyond the largest float. Independent of the library: exact dyadic bracket and midpoint comparisons locate the nearest float.</summary>
    private static int? ExactNearestSingle(string text, int radix)
    {
        var span = text.AsSpan();
        var point = span.IndexOf('.');
        var integerDigits = point < 0 ? span : span[..point];
        var fractionDigits = point < 0 ? ReadOnlySpan<char>.Empty : span[(point + 1)..].TrimEnd('0');
        var integerValue = ParseBigIntegerInRadix(integerDigits, radix);
        if (fractionDigits.IsEmpty)
            return ExactNearestRatio(integerValue, BigInteger.One);
        var denominator = RadixPow(radix, fractionDigits.Length);
        var fractionValue = ParseBigIntegerInRadix(fractionDigits, radix);
        var numerator = integerValue.IsZero
            ? fractionValue
            : integerValue.IsOne
                ? denominator + fractionValue
                : (integerValue * denominator) + fractionValue;
        return ExactNearestRatio(numerator, denominator);
    }

    internal static BigInteger ParseBigIntegerInRadix(ReadOnlySpan<char> digits, int radix)
    {
        var trimmed = digits.TrimStart('0');
        if (trimmed.IsEmpty)
            return BigInteger.Zero;
        if (radix == 2)
            return ParseBinaryBigInteger(trimmed);
        if (radix == 16)
            return ParseHexBigInteger(trimmed);
        var chunkSize = radix <= 10 ? 18 : 12;
        if (trimmed.Length <= chunkSize)
            return ParseSmallChunk(trimmed, radix);
        var count = (trimmed.Length + chunkSize - 1) / chunkSize;
        var values = new BigInteger[count];
        var end = trimmed.Length;
        for (var index = 0; index < count; index++)
        {
            var start = Math.Max(0, end - chunkSize);
            values[index] = ParseSmallChunk(trimmed[start..end], radix);
            end = start;
        }
        var power = BigInteger.Pow(radix, chunkSize);
        while (count > 1)
        {
            var pairs = count >> 1;
            for (var index = 0; index < pairs; index++)
            {
                var low = values[2 * index];
                var high = values[(2 * index) + 1];
                values[index] = high.IsZero
                    ? low
                    : low.IsZero
                        ? high * power
                        : low + (high * power);
            }
            if ((count & 1) != 0)
                values[pairs] = values[count - 1];
            count = (count + 1) >> 1;
            if (count > 1)
                power *= power;
        }
        return values[0];
    }

    private static BigInteger ParseBinaryBigInteger(ReadOnlySpan<char> digits)
    {
        var byteCount = (digits.Length + 7) >> 3;
        var bytes = new byte[byteCount];
        var bitIndex = (8 - (digits.Length & 7)) & 7;
        var byteIndex = 0;
        var current = 0;
        foreach (ref readonly var character in digits)
        {
            current = (current << 1) | (character - '0');
            bitIndex++;
            if (bitIndex == 8)
            {
                bytes[byteIndex++] = (byte)current;
                current = 0;
                bitIndex = 0;
            }
        }
        return new BigInteger(bytes, isUnsigned: true, isBigEndian: true);
    }

    private static BigInteger ParseHexBigInteger(ReadOnlySpan<char> digits)
    {
        var byteCount = (digits.Length + 1) >> 1;
        var bytes = new byte[byteCount];
        var digitIndex = 0;
        var byteIndex = 0;
        if ((digits.Length & 1) != 0)
            bytes[byteIndex++] = (byte)DigitValue(digits[digitIndex++]);
        while (digitIndex < digits.Length)
        {
            bytes[byteIndex++] = (byte)((DigitValue(digits[digitIndex]) << 4) | DigitValue(digits[digitIndex + 1]));
            digitIndex += 2;
        }
        return new BigInteger(bytes, isUnsigned: true, isBigEndian: true);
    }

    private static ulong ParseSmallChunk(ReadOnlySpan<char> digits, int radix)
    {
        var value = 0UL;
        var factor = (ulong)radix;
        foreach (ref readonly var character in digits)
            value = (value * factor) + (ulong)DigitValue(character);
        return value;
    }

    private static int DigitValue(char character) =>
        character switch
        {
            >= '0' and <= '9' => character - '0',
            >= 'a' and <= 'z' => character - 'a' + 10,
            _ => character - 'A' + 10
        };

    private static BigInteger RadixPow(int radix, int exponent)
    {
        if (exponent == 0)
            return BigInteger.One;
        var twos = BitOperations.TrailingZeroCount(radix);
        var odd = radix >> twos;
        var power = odd == 1 ? BigInteger.One : BigInteger.Pow(odd, exponent);
        return twos == 0 ? power : power << (exponent * twos);
    }

    /// <summary>Returns the bits of the 32-bit float nearest to the positive ratio (ties to the even significand), or null if it rounds beyond the largest float.</summary>
    internal static int? ExactNearestRatio(BigInteger numerator, BigInteger denominator)
    {
        const int maxFiniteBits = 0x7F7FFFFF;
        if (numerator.IsZero)
            return 0;
        var bitDiff = numerator.GetBitLength() - denominator.GetBitLength();
        if (bitDiff > 128)
            return null;
        if (bitDiff < -150)
            return 0;
        if (bitDiff >= 127 && CompareRatioToMidpoint(numerator, denominator, maxFiniteBits) >= 0)
            return null;
        var bits = Math.Min(BitConverter.SingleToInt32Bits(ApproximateSingle(numerator, denominator)), maxFiniteBits);
        var movedDown = false;
        while (bits > 0 && CompareRatioToFloat(numerator, denominator, bits) < 0)
        {
            bits--;
            movedDown = true;
        }
        if (!movedDown)
        {
            while (bits < maxFiniteBits && CompareRatioToFloat(numerator, denominator, bits + 1) >= 0)
                bits++;
        }
        if (bits == maxFiniteBits)
            return maxFiniteBits;
        var compare = CompareRatioToMidpoint(numerator, denominator, bits);
        if (compare < 0)
            return bits;
        if (compare > 0)
            return bits + 1;
        return (bits & 1) == 0 ? bits : bits + 1;
    }

    private static int CompareRatioToFloat(BigInteger numerator, BigInteger denominator, int bits)
    {
        var exponentField = bits >> 23;
        var significand = exponentField == 0 ? bits : (bits & 0x7FFFFF) | 0x800000;
        var power = Math.Max(exponentField, 1) - 150;
        return CompareRatioToDyadic(numerator, denominator, significand, power);
    }

    private static int CompareRatioToMidpoint(BigInteger numerator, BigInteger denominator, int bits)
    {
        var exponentField = bits >> 23;
        var significand = exponentField == 0 ? bits : (bits & 0x7FFFFF) | 0x800000;
        var power = Math.Max(exponentField, 1) - 151;
        return CompareRatioToDyadic(numerator, denominator, (2 * significand) + 1, power);
    }

    private static int CompareRatioToDyadic(BigInteger numerator, BigInteger denominator, int factor, int power)
    {
        if (factor == 0)
            return numerator.Sign;
        var scaledDenominator = denominator * factor;
        if (power > 0)
            return numerator.CompareTo(scaledDenominator << power);
        if (power < 0)
            return (numerator << -power).CompareTo(scaledDenominator);
        return numerator.CompareTo(scaledDenominator);
    }

    private static float ApproximateSingle(BigInteger numerator, BigInteger denominator)
    {
        var numeratorShift = (int)Math.Max(0L, numerator.GetBitLength() - 60);
        var denominatorShift = (int)Math.Max(0L, denominator.GetBitLength() - 60);
        var numeratorTop = (ulong)(numerator >> numeratorShift);
        var denominatorTop = (ulong)(denominator >> denominatorShift);
        var value = Math.ScaleB((double)numeratorTop / denominatorTop, numeratorShift - denominatorShift);
        return (float)value;
    }

    private static (BigInteger Numerator, BigInteger Denominator) ExactRatio(float value)
    {
        var bits = BitConverter.SingleToInt32Bits(value);
        var exponent = (bits >> 23) & 0xFF;
        var mantissa = bits & 0x7FFFFF;
        if (exponent == 0)
            return (mantissa, BigInteger.One << 149);
        var significand = (BigInteger)(mantissa | 0x800000);
        var power = exponent - 150;
        return power >= 0 ? (significand << power, BigInteger.One) : (significand, BigInteger.One << -power);
    }
}
