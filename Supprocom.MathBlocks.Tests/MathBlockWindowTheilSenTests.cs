using System.Reflection;
using static Supprocom.MathBlocks.Tests.MathBlockWindowTestSupport;

namespace Supprocom.MathBlocks.Tests;

/// <summary>window.statistics.theil-sen-slope slides one state over the rows; every row is the exact median of its window.</summary>
public sealed class MathBlockWindowTheilSenTests
{
    private const string Source = "statistics.theil-sen-slope";

    private static readonly int[] Widths = [1, 2, 3, 12, 89, 256];

    /// <summary>Checks every row of the slid form, bit for bit, against every pair of its window.</summary>
    [Theory]
    [InlineData(0)]
    [InlineData(1)]
    [InlineData(2)]
    [InlineData(3)]
    [InlineData(4)]
    [InlineData(5)]
    [InlineData(6)]
    [InlineData(7)]
    [InlineData(8)]
    [InlineData(9)]
    [InlineData(10)]
    public void RowsHaveTheBitsOfTheExactReference(int kind)
    {
        foreach (var width in Widths)
        {
            var (x, y) = Data(kind, width + (width < 90 ? 1_500 : 400), 29 + width);
            MathBlockValue[] inputs = [MathBlockValue.Vector(x), MathBlockValue.Vector(y), MathBlockValue.Scalar(width)];
            var values = Form(Source).Evaluate([.. inputs, MathBlockValue.Scalar(-7f)]).AsVector();
            var valid = Validity(Source).Evaluate(inputs).AsBooleanVector();
            for (var row = width - 1; row < x.Length; row++)
            {
                var exact = MathBlockTheilSenReference.Window(x.AsSpan(row - width + 1, width), y.AsSpan(row - width + 1, width));
                var expected = exact.Valid ? exact.Value : -7f;
                Assert.True(
                    exact.Valid == valid[row] && BitConverter.SingleToInt32Bits(expected) == BitConverter.SingleToInt32Bits(values[row]),
                    $"data {kind} w={width} row {row}: {values[row]:G9} {valid[row]}, exact {expected:G9} {exact.Valid}.");
            }
        }
    }

    /// <summary>
    /// Checks slopes that differ by less than any float, below a midpoint between two floats, on it and above it: from
    /// (-tiny, -c) to (2^24, 2^24) the slope is (2^24 + c) / (2^24 + tiny), and with c = 1 or 3 it is at a midpoint below
    /// an even float or below an odd one.
    /// </summary>
    [Fact]
    public void SlopesAroundAMidpointRoundOnce()
    {
        const float Far = 16_777_216f;
        float[] tiny = [0f, 0.0625f, 0.03125f, -0.0625f];
        foreach (var width in new[] { 2, 3, 12, 89 })
        {
            foreach (var sign in new[] { 1f, -1f })
            {
                var random = new Random(5 + width);
                var x = new float[width + 600];
                var y = new float[x.Length];
                for (var row = 0; row < x.Length; row++)
                {
                    var far = random.Next(2) == 0;
                    x[row] = (far ? Far : 0f) - tiny[random.Next(tiny.Length)];
                    y[row] = sign * ((far ? Far : -(1 + (2 * random.Next(2)))) - tiny[random.Next(tiny.Length)]);
                }

                MathBlockValue[] inputs = [MathBlockValue.Vector(x), MathBlockValue.Vector(y), MathBlockValue.Scalar(width)];
                var values = Form(Source).Evaluate([.. inputs, MathBlockValue.Scalar(-7f)]).AsVector();
                for (var row = width - 1; row < x.Length; row++)
                {
                    var exact = MathBlockTheilSenReference.Window(x.AsSpan(row - width + 1, width), y.AsSpan(row - width + 1, width));
                    Assert.Equal(
                        BitConverter.SingleToInt32Bits(exact.Valid ? exact.Value : -7f),
                        BitConverter.SingleToInt32Bits(values[row]));
                }
            }
        }
    }

    /// <summary>
    /// Checks windows with slopes that round to infinity: they are invalid, and the rows after such a pair has left are not.
    /// </summary>
    [Fact]
    public void ASlopeThatRoundsToInfinityInvalidatesItsWindows()
    {
        foreach (var width in new[] { 2, 3, 12, 89 })
        {
            var x = new float[width + 300];
            var y = new float[x.Length];
            for (var row = 0; row < x.Length; row++)
            {
                x[row] = row;
                y[row] = row % 7;
            }

            // One run of 2^-100 under a rise of 2^100, far above the largest float.
            x[width + 100] = 0f;
            x[width + 101] = MathF.ScaleB(1f, -100);
            y[width + 101] = MathF.ScaleB(1f, 100);
            MathBlockValue[] inputs = [MathBlockValue.Vector(x), MathBlockValue.Vector(y), MathBlockValue.Scalar(width)];
            var values = Form(Source).Evaluate([.. inputs, MathBlockValue.Scalar(-7f)]).AsVector();
            var invalid = 0;
            for (var row = width - 1; row < x.Length; row++)
            {
                var exact = MathBlockTheilSenReference.Window(x.AsSpan(row - width + 1, width), y.AsSpan(row - width + 1, width));
                invalid += exact.Valid ? 0 : 1;
                Assert.Equal(
                    BitConverter.SingleToInt32Bits(exact.Valid ? exact.Value : -7f),
                    BitConverter.SingleToInt32Bits(values[row]));
            }

            Assert.InRange(invalid, 1, width);
        }
    }

    /// <summary>
    /// Checks the sort's work where the median jumps between two tied slopes: the slopes are 0 and 1, so it crosses about an
    /// eighth of width squared pairs, and no sort takes width * ceil(log2 width) comparisons and moves. At an odd width it
    /// jumps every row, at an even one every second row.
    /// </summary>
    [Theory]
    [InlineData(89, 89 * 7)]
    [InlineData(256, 256 * 8)]
    public unsafe void ASortThatCrossesTiedSlopesStaysBelowWidthLogWidth(int width, long bound)
    {
        var x = new float[width + 200];
        var y = new float[x.Length];
        var half = width / 2;
        for (var row = 0; row < x.Length; row++)
        {
            x[row] = row % 2;
            y[row] = row % 2 != 0 ? (row / 2 % 2) ^ ((width % 2 == 0 ? row / 2 / half : 0) % 2) : 0;
        }

        var (method, words) = Core();
        var state = new long[words(width)];
        var value = new float[1];
        var changes = 0;
        var previous = float.NaN;
        fixed (float* first = x)
        fixed (float* second = y)
        fixed (long* kept = state)
        fixed (float* result = value)
        {
            for (var end = width - 1; end < x.Length; end++)
            {
                var computed = (bool)method.Invoke(
                    null, [(IntPtr)first, (IntPtr)second, end, width, (IntPtr)kept, (IntPtr)result])!;
                var exact = MathBlockTheilSenReference.Window(x.AsSpan(end - width + 1, width), y.AsSpan(end - width + 1, width));
                Assert.Equal(exact.Valid, computed);
                Assert.Equal(BitConverter.SingleToInt32Bits(exact.Value), BitConverter.SingleToInt32Bits(value[0]));
                changes += value[0] != previous ? 1 : 0;
                previous = value[0];
            }
        }

        Assert.InRange(changes, 90, x.Length);
        // The state's ninth word is the most comparisons and moves one sort took.
        Assert.InRange(state[8], width, bound - 1);
    }

    private static (MethodInfo Row, Func<int, long> Words) Core()
    {
        var core = typeof(MathBlockOperation).Assembly.GetType("Supprocom.MathBlocks.MathBlockTheilSen", throwOnError: true)!;
        var words = core.GetMethod("StateWords", BindingFlags.Static | BindingFlags.NonPublic)!;
        return (core.GetMethod("Row", BindingFlags.Static | BindingFlags.Public)!, width => (long)words.Invoke(null, [(long)width])!);
    }

    /// <summary>
    /// Checks NaN and infinity entering and leaving the core's state. A MathBlockValue holds finite numbers only, so this
    /// calls the core itself.
    /// </summary>
    [Fact]
    public unsafe void NonFiniteValuesEnterAndLeaveTheSlidState()
    {
        const int Width = 12;
        var (x, y) = Data(0, 200, 7);
        x[40] = float.NaN;
        y[80] = float.PositiveInfinity;
        x[120] = float.NegativeInfinity;
        y[121] = float.NaN;
        var (method, words) = Core();
        var state = new long[words(Width)];
        var value = new float[1];
        fixed (float* first = x)
        fixed (float* second = y)
        fixed (long* kept = state)
        fixed (float* result = value)
        {
            for (var end = Width - 1; end < x.Length; end++)
            {
                var computed = (bool)method.Invoke(
                    null, [(IntPtr)first, (IntPtr)second, end, Width, (IntPtr)kept, (IntPtr)result])!;
                var windowX = x.AsSpan(end - Width + 1, Width);
                var windowY = y.AsSpan(end - Width + 1, Width);
                var finite = true;
                foreach (var item in windowX)
                    finite &= float.IsFinite(item);
                foreach (var item in windowY)
                    finite &= float.IsFinite(item);
                Assert.Equal(finite, computed);
                if (finite)
                {
                    Assert.Equal(
                        BitConverter.SingleToInt32Bits(MathBlockTheilSenReference.Window(windowX, windowY).Value),
                        BitConverter.SingleToInt32Bits(value[0]));
                }
            }
        }
    }

    // Pairs of series: noise, a trend, ties, all slopes equal, two different slopes, slopes that differ in the last bit,
    // magnitudes further apart than the grid holds, and huge values.
    private static (float[] X, float[] Y) Data(int kind, int count, int seed)
    {
        var random = new Random(seed);
        var x = new float[count];
        var y = new float[count];
        for (var row = 0; row < count; row++)
        {
            (x[row], y[row]) = kind switch
            {
                0 => (random.NextSingle() - 0.5f, random.NextSingle() - 0.5f),
                1 => (row + random.NextSingle(), (0.5f * row) + (3f * random.NextSingle())),
                2 => (random.Next(4), random.Next(4)),
                3 => (row, 2f * row),
                4 => (row, row < count / 2 ? row : (3f * row) - count),
                5 => (row, random.Next(2) == 0 ? row : MathF.BitIncrement(row)),
                6 => (random.Next(3) == 0 ? random.NextSingle() * 1e30f : random.NextSingle() * 1e-30f,
                    random.Next(3) == 0 ? random.NextSingle() * 1e-35f : random.NextSingle()),
                // Two values only, and slopes 0 and 1 in turns of equal weight, so that the median jumps between them.
                8 => (row, random.Next(2)),
                9 => (random.Next(2), random.Next(2)),
                10 => (row % 2, row % 2 != 0 ? row / 2 % 2 : 0),
                _ => (random.Next(4) switch { 0 => float.MaxValue, 1 => -float.MaxValue, _ => random.NextSingle() * 1e38f },
                    random.NextSingle() * 3e38f)
            };
        }

        return (x, y);
    }
}
