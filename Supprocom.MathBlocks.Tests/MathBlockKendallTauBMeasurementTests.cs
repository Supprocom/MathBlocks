using System.Diagnostics;
using System.Globalization;
using System.Reflection;
using Xunit.Abstractions;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Compares the two Kendall tau-b algorithms on the series lengths where the pairwise one is used. The answer it
/// gives: whether the general algorithm is slower there, and whether both give the same bits. Time a Release build.
/// </summary>
public sealed class MathBlockKendallTauBMeasurementTests(ITestOutputHelper output)
{
    private const int Series = 1_000;
    private const int Rounds = 21;
    private const int Repeats = 50;

    // The lengths up to the switch at 24, and a few above it to show where the general algorithm would cross over.
    private static readonly int[] Lengths =
        [2, 3, 4, 6, 8, 10, 12, 14, 16, 18, 20, 22, 23, 24, 25, 28, 32, 48, 64];

    private delegate float Pairwise(ReadOnlySpan<float> left, ReadOnlySpan<float> right);

    private delegate float General(
        ReadOnlySpan<float> left,
        ReadOnlySpan<float> right,
        Span<int> indices,
        Span<int> indexWork,
        Span<float> yValues,
        Span<float> yWork);

    private static readonly Pairwise pairwise = Method("KendallTauBSmallSpan").CreateDelegate<Pairwise>();
    private static readonly General general = Method("KendallTauBSpan").CreateDelegate<General>();

    /// <summary>Verifies both algorithms give the same bits on finite series with ties and signed zeros.</summary>
    [Fact]
    public void BothAlgorithmsGiveTheSameBitsOnFiniteSeries() => AssertSameBits([-2f, -1f, -0f, 0f, 1f, 2f, 3.5f]);

    /// <summary>Verifies both algorithms give the same bits on series that hold NaN and infinities.</summary>
    [Fact]
    public void BothAlgorithmsGiveTheSameBitsOnNonfiniteSeries() =>
        AssertSameBits([float.NaN, float.NegativeInfinity, float.PositiveInfinity, -1f, 0f, 1f]);

    /// <summary>Writes the time per call of both algorithms for each length.</summary>
    [Fact]
    public void MeasurePairwiseAndGeneral()
    {
        var random = new Random(20261222);
        output.WriteLine("length\tpairwise ns (min/median/max)\tgeneral ns (min/median/max)");
        foreach (var length in Lengths)
        {
            var left = Create(random, length * Series);
            var right = Create(random, length * Series);
            var pairwiseTimes = new double[Rounds];
            var generalTimes = new double[Rounds];
            // The first pass of each is the warm-up and is overwritten; the order alternates between rounds.
            for (var round = -1; round < Rounds; round++)
            {
                var slot = Math.Max(round, 0);
                if ((round & 1) == 0)
                {
                    pairwiseTimes[slot] = TimePairwise(left, right, length);
                    generalTimes[slot] = TimeGeneral(left, right, length);
                }
                else
                {
                    generalTimes[slot] = TimeGeneral(left, right, length);
                    pairwiseTimes[slot] = TimePairwise(left, right, length);
                }
            }

            output.WriteLine(string.Create(CultureInfo.InvariantCulture, $"{length}\t{Spread(pairwiseTimes)}\t{Spread(generalTimes)}"));
        }
    }

    private static MethodInfo Method(string name) =>
        typeof(MathBlockStatistics).GetMethod(name, BindingFlags.Static | BindingFlags.NonPublic)!;

    private static void AssertSameBits(float[] values)
    {
        var random = new Random(20261222);
        foreach (var length in Lengths)
        {
            var left = new float[length];
            var right = new float[length];
            for (var trial = 0; trial < Series; trial++)
            {
                for (var index = 0; index < length; index++)
                {
                    left[index] = values[random.Next(values.Length)];
                    right[index] = values[random.Next(values.Length)];
                }

                var expected = BitConverter.SingleToInt32Bits(pairwise(left, right));
                var actual = BitConverter.SingleToInt32Bits(
                    general(left, right, new int[length], new int[length], new float[length], new float[length]));
                Assert.True(
                    expected == actual,
                    $"length {length}: left [{string.Join(", ", left)}], right [{string.Join(", ", right)}]");
            }
        }
    }

    private static float[] Create(Random random, int count)
    {
        var values = new float[count];
        for (var index = 0; index < count; index++)
            values[index] = random.Next(-50, 50);
        return values;
    }

    private static double TimePairwise(float[] left, float[] right, int length)
    {
        var sink = 0f;
        var watch = Stopwatch.StartNew();
        for (var repeat = 0; repeat < Repeats; repeat++)
            for (var start = 0; start < left.Length; start += length)
                sink += pairwise(left.AsSpan(start, length), right.AsSpan(start, length));
        watch.Stop();
        GC.KeepAlive(sink);
        return watch.Elapsed.TotalNanoseconds / (Repeats * Series);
    }

    private static double TimeGeneral(float[] left, float[] right, int length)
    {
        var sink = 0f;
        var watch = Stopwatch.StartNew();
        for (var repeat = 0; repeat < Repeats; repeat++)
            for (var start = 0; start < left.Length; start += length)
                sink += GeneralWithBuffers(left.AsSpan(start, length), right.AsSpan(start, length));
        watch.Stop();
        GC.KeepAlive(sink);
        return watch.Elapsed.TotalNanoseconds / (Repeats * Series);
    }

    // As the public method runs it: the four working arrays are taken from the stack on every call.
    private static float GeneralWithBuffers(ReadOnlySpan<float> left, ReadOnlySpan<float> right) =>
        general(
            left,
            right,
            stackalloc int[left.Length],
            stackalloc int[left.Length],
            stackalloc float[left.Length],
            stackalloc float[left.Length]);

    private static string Spread(double[] times)
    {
        Array.Sort(times);
        return string.Create(CultureInfo.InvariantCulture, $"{times[0]:F1}/{times[times.Length / 2]:F1}/{times[^1]:F1}");
    }
}
