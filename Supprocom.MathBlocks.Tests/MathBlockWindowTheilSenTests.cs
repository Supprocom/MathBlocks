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
        var core = typeof(MathBlockOperation).Assembly.GetType("Supprocom.MathBlocks.MathBlockTheilSen", throwOnError: true)!;
        var method = core.GetMethod("Row", BindingFlags.Static | BindingFlags.Public)!;
        var state = new double[8 + (2 * Width) + ((Width + 1) / 2)];
        var value = new float[1];
        fixed (float* first = x)
        fixed (float* second = y)
        fixed (double* kept = state)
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
                _ => (random.Next(4) switch { 0 => float.MaxValue, 1 => -float.MaxValue, _ => random.NextSingle() * 1e38f },
                    random.NextSingle() * 3e38f)
            };
        }

        return (x, y);
    }
}
