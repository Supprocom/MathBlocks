using static Supprocom.MathBlocks.Tests.MathBlockWindowM2TestSupport;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies the window-accurate.* forms against exact window sums and variances.</summary>
public sealed class MathBlockWindowAccurateTests
{
    private const float Sentinel = -7_777.5f;

    /// <summary>Gets the input families of the exactness tests.</summary>
    public static TheoryData<string> Families => ["random", "offset-1e9", "near-constant", "alternating", "random-walk", "spike",
        "bit-patterns", "subnormal", "largest", "zeros-and-ones", "large-value-among-ones"];

    /// <summary>
    /// Verifies every row of the six forms against exact whole-number arithmetic at 3,000 rows and widths 1, 2, 3, 12,
    /// 89, 256 and 2,016: sum, mean and both variances bit for bit, the deviations within one unit in the last place.
    /// </summary>
    [Theory]
    [MemberData(nameof(Families))]
    public void RowsAreTheExactValuesRoundedOnce(string family)
    {
        var x = CreateFamily(family, 3_000, 17);
        var reference = new MathBlockWindowExactReference(x);
        var failures = new List<string>();
        foreach (var width in new[] { 1, 2, 3, 12, 89, 256, 2_016 })
            failures.AddRange(CheckExact(family, x, reference, width));

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures.Take(40)));
    }

    private unsafe delegate void StretchRun(
        float* x, int begin, int end, int width, int statistic, float* rows, byte* computed);

    // MathBlockWindowAccurateSum.Run, the calculation of the six statistics.
    private static StretchRun CreateStretchRun() =>
        typeof(MathBlockOperation).Assembly
            .GetType("Supprocom.MathBlocks.MathBlockWindowAccurateSum", throwOnError: true)!
            .GetMethod("Run", System.Reflection.BindingFlags.Static | System.Reflection.BindingFlags.NonPublic)!
            .CreateDelegate<StretchRun>();

    /// <summary>
    /// Verifies a run over any stretch of rows has the bits of the run over all rows and writes no other row, for the six
    /// statistics.
    /// </summary>
    /// <param name="width">The window width.</param>
    [Theory]
    [InlineData(1)]
    [InlineData(2)]
    [InlineData(12)]
    [InlineData(89)]
    [InlineData(256)]
    public unsafe void StretchesHaveTheBitsOfTheWholeRun(int width)
    {
        var run = CreateStretchRun();
        var count = 3 * width + 100;
        var x = CreateFamily("large-value-among-ones", count, 31);
        var whole = new float[count];
        var stretch = new float[count];
        for (var statistic = 0; statistic < 6; statistic++)
        {
            fixed (float* series = x)
            fixed (float* wholeRows = whole)
            fixed (float* stretchRows = stretch)
            {
                run(series, 0, count, width, statistic, wholeRows, null);
                foreach (var length in new[] { 1, 7, width, width + 5 })
                {
                    for (var begin = 0; begin < count; begin += length)
                    {
                        var end = Math.Min(begin + length, count);
                        Array.Fill(stretch, Sentinel);
                        run(series, begin, end, width, statistic, stretchRows, null);
                        for (var row = 0; row < count; row++)
                        {
                            var expected = row < end - begin ? whole[begin + row] : Sentinel;
                            Assert.True(
                                BitConverter.SingleToInt32Bits(expected) == BitConverter.SingleToInt32Bits(stretch[row]),
                                $"statistic {statistic} stretch {begin}..{end} entry {row}: {stretch[row]:R}, expected {expected:R}");
                        }
                    }
                }
            }
        }
    }

    /// <summary>
    /// Verifies the same window has the same bits at five places of a series, whatever stands before and after it.
    /// </summary>
    [Fact]
    public void TheSameWindowHasTheSameBitsEverywhere()
    {
        var random = new Random(3);
        var values = new float[1_000];
        for (var row = 0; row < values.Length; row++)
            values[row] = (random.NextSingle() - 0.5f) * MathF.Pow(10f, random.Next(-20, 21));
        var window = CreateFamily("random-walk", 89, 5);
        int[] places = [0, 113, 300, 641, 911];
        foreach (var place in places)
            Array.Copy(window, 0, values, place, window.Length);
        var x = MathBlockValue.Vector(values);
        foreach (var name in AccurateNames)
        {
            var result = AccurateForm(name).Evaluate([x, MathBlockValue.Scalar(window.Length), MathBlockValue.Scalar(Sentinel)]).AsVector().ToArray();
            foreach (var place in places)
                Assert.Equal(
                    BitConverter.SingleToInt32Bits(result[window.Length - 1]),
                    BitConverter.SingleToInt32Bits(result[place + window.Length - 1]));
        }
    }

    /// <summary>
    /// Verifies an infinity or a NaN takes the value from the rows whose window holds it and leaves no trace in any other.
    /// A vector value holds finite values only, so this runs the calculation itself, as a caller's kernel does.
    /// </summary>
    /// <param name="value">The value that passes through the window.</param>
    [Theory]
    [InlineData(float.PositiveInfinity)]
    [InlineData(float.NegativeInfinity)]
    [InlineData(float.NaN)]
    public unsafe void AValueThatIsNotFiniteLeavesNoTrace(float value)
    {
        const int width = 12;
        const int place = 30;
        var run = CreateStretchRun();
        var clean = CreateFamily("random-walk", 100, 7);
        var dirty = (float[])clean.Clone();
        dirty[place] = value;
        var expected = new float[clean.Length];
        var actual = new float[clean.Length];
        var computed = new byte[clean.Length];
        for (var statistic = 0; statistic < 6; statistic++)
        {
            fixed (float* cleanSeries = clean)
            fixed (float* dirtySeries = dirty)
            fixed (float* expectedRows = expected)
            fixed (float* actualRows = actual)
            fixed (byte* flags = computed)
            {
                run(cleanSeries, 0, clean.Length, width, statistic, expectedRows, null);
                run(dirtySeries, 0, clean.Length, width, statistic, actualRows, flags);
            }

            for (var row = width - 1; row < clean.Length; row++)
            {
                var inside = row >= place && row < place + width;
                Assert.Equal(inside ? 0 : 1, computed[row]);
                if (inside)
                    Assert.True(float.IsNaN(actual[row]));
                else
                    Assert.Equal(BitConverter.SingleToInt32Bits(expected[row]), BitConverter.SingleToInt32Bits(actual[row]));
            }
        }
    }

    /// <summary>
    /// Verifies a width of 2^20 with the largest pieces a value puts into a chunk: equal values and values of alternating
    /// sign. A chunk holds at most width + 1 pieces below 2^32, below 2^63 for every width an int holds.
    /// </summary>
    [Fact]
    public void AWideWindowOfTheLargestPiecesStaysExact()
    {
        const int width = 1 << 20;
        // A full significand whose lower piece is 0xFFFFFF00.
        var value = BitConverter.Int32BitsToSingle((137 << 23) | 0x7F_FFFF);
        var equal = new float[width + 8];
        var alternating = new float[width + 8];
        for (var row = 0; row < equal.Length; row++)
        {
            equal[row] = value;
            alternating[row] = row % 2 == 0 ? value : -value;
        }

        var w = MathBlockValue.Scalar(width);
        var fill = MathBlockValue.Scalar(Sentinel);
        var square = (double)value * value;
        var cases = new (float[] Values, string Name, double Expected)[]
        {
            (equal, "sum", (double)value * width),
            (equal, "mean", value),
            (equal, "population-variance", 0d),
            (alternating, "sum", 0d),
            (alternating, "population-variance", square),
            (alternating, "sample-variance", square * width / (width - 1))
        };
        foreach (var (values, name, expected) in cases)
        {
            var rows = AccurateForm(name).Evaluate([MathBlockValue.Vector(values), w, fill]).AsVector().ToArray();
            for (var row = width - 1; row < values.Length; row++)
                Assert.Equal(BitConverter.SingleToInt32Bits((float)expected), BitConverter.SingleToInt32Bits(rows[row]));
        }
    }

    /// <summary>
    /// Verifies a window whose values are all equal has variance and standard deviation +0 exactly, also after
    /// varied rows.
    /// </summary>
    [Fact]
    public void WindowsOfEqualValuesHaveExactlyZeroVariance()
    {
        // Runs of 60 equal values with full significands and magnitudes from 1e-50 to 1e50, where the double-double
        // steps alone leave a nonzero M about a third of the time, between varied rows; and a run of signed zeros.
        var random = new Random(5);
        var values = new float[4_000];
        var constant = 0f;
        for (var row = 0; row < values.Length; row++)
        {
            if (row % 80 == 0)
                constant = (random.NextSingle() * 2f - 1f) * MathF.Pow(10f, random.Next(-12, 13));
            values[row] = row % 80 < 60 ? constant : 1_000f + random.NextSingle() * 3f;
        }
        values[160] = -1.0101787042252373e+32f;
        for (var row = 161; row < 220; row++)
            values[row] = values[160];
        for (var row = 300; row < 310; row++)
            values[row] = row == 305 ? 0f : -0f;
        var x = MathBlockValue.Vector(values);
        foreach (var name in new[] { "population-variance", "sample-variance", "population-standard-deviation", "sample-standard-deviation" })
        {
            foreach (var width in new[] { 2, 7, 10, 50 })
            {
                var result = AccurateForm(name).Evaluate([x, MathBlockValue.Scalar(width), MathBlockValue.Scalar(Sentinel)]).AsVector();
                for (var row = width - 1; row < values.Length; row++)
                {
                    var equal = true;
                    for (var index = row - width + 1; index <= row; index++)
                        equal &= values[index] == values[row];
                    if (equal)
                        Assert.True(BitConverter.SingleToInt32Bits(result[row]) == 0L, $"{name} w={width} row {row}: {result[row]:R}");
                }
            }
        }
    }

    /// <summary>
    /// Verifies the sibling marks exactly the computed rows, with the fill set to a sentinel and to a value that also
    /// occurs as a computed result.
    /// </summary>
    [Fact]
    public void SiblingsMarkExactlyTheComputedRows()
    {
        var random = new Random(9);
        var values = new float[64];
        for (var row = 0; row < values.Length; row++)
            values[row] = row is >= 20 and < 30 ? 2f : random.NextSingle() * 10f;
        var x = MathBlockValue.Vector(values);
        foreach (var name in AccurateNames)
        {
            foreach (var width in new[] { 1, 2, 5, 64 })
            {
                var form = AccurateForm(name);
                var unit = form.ResolveOutputType([x.Type, MathBlockType.Scalar(), MathBlockType.Scalar()]).Unit;
                var first = form.Evaluate([x, MathBlockValue.Scalar(width), MathBlockValue.Scalar(Sentinel, unit)]).AsVector().ToArray();
                var valid = AccurateValidity(name).Evaluate([x, MathBlockValue.Scalar(width)]).AsBooleanVector().ToArray();
                var sampleWidthOne = width == 1 && name.StartsWith("sample-", StringComparison.Ordinal);
                for (var row = 0; row < values.Length; row++)
                {
                    Assert.Equal(row >= width - 1 && !sampleWidthOne, valid[row]);
                    if (!valid[row])
                        Assert.Equal(Sentinel, first[row]);
                }
                var computed = Array.FindIndex(valid, flag => flag);
                if (computed < 0)
                    continue;
                var realFill = first[computed];
                var second = form.Evaluate([x, MathBlockValue.Scalar(width), MathBlockValue.Scalar(realFill, unit)]).AsVector().ToArray();
                for (var row = 0; row < values.Length; row++)
                    Assert.Equal(valid[row] ? first[row] : realFill, second[row]);
            }
        }
    }

    /// <summary>
    /// Verifies only a window whose sum overflows holds the fill: the exact sums recover after it, and a window of
    /// huge values with a representable sum is computed.
    /// </summary>
    [Fact]
    public void OnlyWindowsWhoseResultOverflowsHoldTheFill()
    {
        var x = MathBlockValue.Vector([3.16e38f, 3.16e38f, -3.16e38f, 2f, 3f]);
        var sum = AccurateForm("sum").Evaluate([x, MathBlockValue.Scalar(2f), MathBlockValue.Scalar(Sentinel)]).AsVector().ToArray();
        var valid = AccurateValidity("sum").Evaluate([x, MathBlockValue.Scalar(2f)]).AsBooleanVector().ToArray();
        var wide = AccurateForm("sum").Evaluate([x, MathBlockValue.Scalar(3f), MathBlockValue.Scalar(Sentinel)]).AsVector().ToArray();

        Assert.Equal([Sentinel, Sentinel, 0f, -3.16e38f, 5f], sum);
        Assert.Equal([false, false, true, true, true], valid);
        Assert.Equal([Sentinel, Sentinel, 3.16e38f, 3.16e38f - 3.16e38f + 2f, -3.16e38f + 5f], wide);
    }

    /// <summary>
    /// Verifies windows whose squares lie far outside the singles have values: tiny, huge and subnormal values, windows
    /// whose sum of squares is tiny and a window of zeros.
    /// </summary>
    [Fact]
    public void WindowsOfTinyAndHugeValuesHaveValues()
    {
        var cases = new (float[] Values, int Width)[]
        {
            ([1.88e-20f, 2.05e-20f, 2.15e-20f, 2.23e-20f], 2),
            ([1.60e19f, 1.63e19f, 1.66e19f, 1.62e19f], 3),
            ([5.62e18f, 5.69e18f, 5.62e18f, 5.69e18f], 2),
            ([4.69e-13f, 5.11e-13f, 1.0e17f, 1.1e17f], 2),
            ([1.4e-45f, -1.4e-45f, 5.28e-41f, 1.19e-38f, -1.4e-45f, 0f, 1.4e-45f, -1.16e-38f, 3.7e-45f], 3),
            ([5.49e-18f, -5.49e-18f, 1.1e-21f], 3),
            ([0f, 0f, -0f], 2)
        };
        var failures = new List<string>();
        foreach (var (values, width) in cases)
            failures.AddRange(CheckExact("edge", values, new MathBlockWindowExactReference(values), width));

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures));
    }

    /// <summary>
    /// Verifies every form's and sibling's rows depend only on the window: changing every row before row n/2 (also
    /// row 0) leaves every row whose window starts at n/2 or later bit-identical, on the spike, random-walk and
    /// near-constant families.
    /// </summary>
    [Fact]
    public void RowsDependOnlyOnTheirWindow()
    {
        const int count = 4_000;
        var failures = new List<string>();
        foreach (var family in new[] { "spike", "random-walk", "near-constant", "offset-1e9" })
        {
            var first = CreateFamily(family, count, 11);
            var second = CreateFamily(family, count, 12);
            Array.Copy(first, count / 2, second, count / 2, count - count / 2);
            foreach (var width in new[] { 2, 17, 96 })
            {
                foreach (var name in AccurateNames)
                {
                    var a = AccurateForm(name).Evaluate([MathBlockValue.Vector(first), MathBlockValue.Scalar(width), MathBlockValue.Scalar(Sentinel)]).AsVector().ToArray();
                    var b = AccurateForm(name).Evaluate([MathBlockValue.Vector(second), MathBlockValue.Scalar(width), MathBlockValue.Scalar(Sentinel)]).AsVector().ToArray();
                    var va = AccurateValidity(name).Evaluate([MathBlockValue.Vector(first), MathBlockValue.Scalar(width)]).AsBooleanVector().ToArray();
                    var vb = AccurateValidity(name).Evaluate([MathBlockValue.Vector(second), MathBlockValue.Scalar(width)]).AsBooleanVector().ToArray();
                    var changed = 0;
                    for (var row = count / 2 + width - 1; row < count; row++)
                    {
                        if (BitConverter.SingleToInt32Bits(a[row]) != BitConverter.SingleToInt32Bits(b[row]) || va[row] != vb[row])
                            changed++;
                    }
                    if (changed != 0)
                        failures.Add($"{family} {name} w={width}: {changed} rows changed");
                }
            }
        }

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures));
    }

    /// <summary>Verifies M5's causality property check accepts the Trailing label of every form and sibling.</summary>
    [Fact]
    [Trait("Category", "CausalityContract")]
    public void TheCausalityCheckAcceptsTheTrailingLabels()
    {
        var failures = new List<string>();
        foreach (var name in AccurateNames)
        {
            failures.AddRange(MathBlockCausalityChecks.Check(AccurateForm(name)));
            failures.AddRange(MathBlockCausalityChecks.Check(AccurateValidity(name)));
        }

        Assert.True(failures.Count == 0, MathBlockCausalityChecks.Format(failures));
    }

    /// <summary>Verifies the declared types carry the series length and the result unit, and the fill must match it.</summary>
    [Fact]
    public void DeclaredTypesCarryTheResultUnit()
    {
        var unit = MathBlockUnit.Basis0;
        var squared = unit.Pow(new MathRational(2));
        var x = MathBlockValue.Vector([1f, 2f, 4f, 8f], unit);
        var width = MathBlockValue.Scalar(2f);

        Assert.Equal(MathBlockType.Vector(unit, 4), AccurateForm("mean").Evaluate([x, width, MathBlockValue.Scalar(0f, unit)]).Type);
        Assert.Equal(
            MathBlockType.Vector(squared, 4),
            AccurateForm("sample-variance").Evaluate([x, width, MathBlockValue.Scalar(0f, squared)]).Type);
        Assert.Equal(
            MathBlockType.Vector(unit, 4),
            AccurateForm("sample-standard-deviation").Evaluate([x, width, MathBlockValue.Scalar(0f, unit)]).Type);
        Assert.Equal(MathBlockType.BooleanVector(4), AccurateValidity("sum").Evaluate([x, width]).Type);
        Assert.Throws<InvalidOperationException>(() => AccurateForm("population-variance").Evaluate([x, width, MathBlockValue.Scalar(0f, unit)]));
        Assert.False(AccurateForm("sum").Evaluate([x, MathBlockValue.Scalar(5f), MathBlockValue.Scalar(0f, unit)]).IsValid);
        Assert.False(AccurateForm("sum").Evaluate([x, MathBlockValue.Scalar(1.5f), MathBlockValue.Scalar(0f, unit)]).IsValid);
    }

    /// <summary>Verifies every accurate form and sibling is labelled Trailing with the width input.</summary>
    [Fact]
    public void FormsAndSiblingsAreLabelledTrailingWithTheWidthInput()
    {
        foreach (var name in AccurateNames)
        {
            Assert.Equal(MathBlockCausality.Trailing, AccurateForm(name).Causality.Kind);
            Assert.Equal(1, AccurateForm(name).Causality.WidthInputIndex);
            Assert.Equal(MathBlockCausality.Trailing, AccurateValidity(name).Causality.Kind);
            Assert.Equal(1, AccurateValidity(name).Causality.WidthInputIndex);
        }
    }

    // Seeded input families: uniform values; values near 1e9; near-constant values with runs of exactly equal values;
    // alternating values near 3e12 and 5e-13; a random walk near 1e5; standard normal values with one spike of 1e8; the
    // bit patterns of finite singles; subnormals; the largest single with either sign; zeros and ones; ones with a 1e30.
    internal static float[] CreateFamily(string family, int count, int seed)
    {
        var random = new Random(seed);
        var values = new float[count];
        var level = 1e5f;
        for (var row = 0; row < count; row++)
        {
            values[row] = family switch
            {
                "random" => random.NextSingle() * 200f - 100f,
                "offset-1e9" => 1e9f + (random.NextSingle() * 2f - 1f),
                "near-constant" => row / 200 % 3 == 1
                    ? 1e5f + 0.25f * (row / 600)
                    : 1e5f + 1e-7f * (random.NextSingle() * 2f - 1f),
                "alternating" => row % 2 == 0
                    ? (random.Next(2) == 0 ? -1f : 1f) * 3.16e12f * (1f + 1e-3f * random.NextSingle())
                    : 4.69e-13f * (1f + random.NextSingle()),
                "random-walk" => level += 10f * Normal(random),
                "spike" => row == 10 ? 1e8f : Normal(random),
                "bit-patterns" => FiniteBits(random),
                "subnormal" => BitConverter.Int32BitsToSingle(random.Next(0x80_0000) | (random.Next(2) << 31)),
                "largest" => random.Next(2) == 0 ? float.MaxValue : -float.MaxValue,
                "zeros-and-ones" => random.Next(2),
                "large-value-among-ones" => row == count / 3 ? 1e30f : 1f,
                _ => throw new ArgumentOutOfRangeException(nameof(family), family, "Unknown family.")
            };
        }
        return values;
    }

    private static float FiniteBits(Random random)
    {
        while (true)
        {
            var value = BitConverter.Int32BitsToSingle(unchecked((int)random.NextInt64(0, 1L << 32)));
            if (float.IsFinite(value))
                return value;
        }
    }

    // Checks every row of the six forms and siblings at one width against the exact reference: sum, mean and variances
    // bit for bit, deviations within one unit in the last place. A row has a value when its result is finite.
    internal static List<string> CheckExact(string family, float[] x, MathBlockWindowExactReference reference, int width)
    {
        var failures = new List<string>();
        var series = MathBlockValue.Vector(x);
        var widthScalar = MathBlockValue.Scalar(width);
        var values = new float[AccurateNames.Length][];
        var computed = new bool[AccurateNames.Length][];
        for (var form = 0; form < AccurateNames.Length; form++)
        {
            values[form] = AccurateForm(AccurateNames[form]).Evaluate([series, widthScalar, MathBlockValue.Scalar(Sentinel)]).AsVector().ToArray();
            computed[form] = AccurateValidity(AccurateNames[form]).Evaluate([series, widthScalar]).AsBooleanVector().ToArray();
        }

        var population = (System.Numerics.BigInteger)width * width;
        var sample = (System.Numerics.BigInteger)width * (width - 1);
        for (var row = width - 1; row < x.Length; row++)
        {
            var sum = reference.WindowSumValue(row, width);
            var numerator = reference.VarianceNumeratorValue(row, width);
            for (var form = 0; form < AccurateNames.Length; form++)
            {
                var denominator = form is 3 or 5 ? sample : population;
                var where = $"{family} {AccurateNames[form]} w={width} row {row}";
                if (form >= 2 && denominator.IsZero)
                {
                    if (computed[form][row])
                        failures.Add($"{where}: computed, expected none");
                    continue;
                }

                var value = values[form][row];
                var shift = 2 * reference.Scale;
                if (form < 4)
                {
                    var expected = form switch
                    {
                        0 => reference.RoundedSumFromValue(sum),
                        1 => reference.RoundedMeanFromValue(sum, width),
                        _ => MathBlockWindowExactReference.Round(numerator, denominator, shift)
                    };
                    var finite = float.IsFinite(expected);
                    if (computed[form][row] != finite ||
                        BitConverter.SingleToInt32Bits(value) != BitConverter.SingleToInt32Bits(finite ? expected : Sentinel))
                        failures.Add($"{where}: {value:R}, expected {expected:R}");
                }
                else if (!computed[form][row])
                {
                    // No value: the deviation lies beyond the singles.
                    if (reference.CompareSquare(float.MaxValue, numerator, denominator) > 0)
                        failures.Add($"{where}: no value");
                }
                else if (numerator.IsZero
                    ? BitConverter.SingleToInt32Bits(value) != 0
                    : reference.CompareSquare(Math.Max(MathF.BitDecrement(value), 0f), numerator, denominator) > 0 ||
                      (value < float.MaxValue && reference.CompareSquare(MathF.BitIncrement(value), numerator, denominator) < 0))
                {
                    failures.Add($"{where}: {value:R} is not within one unit of the exact deviation");
                }
            }
        }

        return failures;
    }

    private static float Normal(Random random)
    {
        var first = 1f - random.NextSingle();
        var second = random.NextSingle();
        return MathF.Sqrt(-2f * MathF.Log(first)) * MathF.Cos(2f * MathF.PI * second);
    }
}
