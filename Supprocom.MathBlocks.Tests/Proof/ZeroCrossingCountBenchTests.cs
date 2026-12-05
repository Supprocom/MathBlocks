using System.Diagnostics;
using System.Globalization;
using System.Text;
using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests.Proof;

/// <summary>
/// A micro-benchmark of the CoreCLR window kernel of window.path.zero-crossing-count@1 (a probe, report only). The kernel runs ZeroCrossingCountSpan once per window, O(w) per output row. Four variants
/// count the same sign changes: V0 is the library route (the operation's span EvaluateCoreCLR, as the window kernel runs it; ZeroCrossingCountSpan is internal and the assembly has no InternalsVisibleTo, so
/// the route is the nearest public entry and its time includes the slice kernel's row loop); V1 is an exact copy of the ZeroCrossingCountSpan loop (Math.Sign, branches); V2 is branch-free integer code on the
/// float bits; V3 is V1 with direct comparisons in place of Math.Sign. Every window of every class and width must give V0's count in V1, V2 and V3, and the NaN cases must throw ArithmeticException in all
/// three. Timing: classes Typical, Extreme, Mixed, Subnormal and Spoof (CoreCLRWindowClassCostTests' columns), widths 21 and 89, 262,144 rows; one warm-up pass, then 7 rounds with the variants interleaved,
/// and the median per (variant, class, width). The TSV (variant, class, width, ns_per_row, ratio_to_typical) goes to the test output and to the file in <c>MATHBLOCKS_ZC_BENCH_TSV</c> when set. No timing assert.
/// </summary>
public sealed class ZeroCrossingCountBenchTests
{
    private const string TsvVariable = "MATHBLOCKS_ZC_BENCH_TSV";
    private const string Identity = "window.path.zero-crossing-count@1";
    private const int Rows = 262_144;
    private const int Rounds = 7;
    private const int VariantCount = 4;
    private const int MagnitudeMask = 0x7FFFFFFF;
    private const int InfinityBits = 0x7F800000;

    private delegate int Counter(ReadOnlySpan<float> values);

    private static readonly string[] Classes = ["Typical", "Extreme", "Mixed", "Subnormal", "Spoof"];
    private static readonly int[] Widths = [21, 89];
    private static readonly string[] VariantNames = ["V0", "V1", "V2", "V3"];

    /// <summary>Compares V1, V2 and V3 with V0 on every window of every class and width and on the NaN cases (asserting 0 mismatches), then reports the ns per output row of each variant, class and width.</summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void ZeroCrossingCountBranchFreeMicroBenchmark()
    {
        var operation = MathBlockCudaDeviceModule.GetOperation(Identity);
        var domain = new MathBlockDomainOptions();
        var output = new float[Rows];
        var columns = new float[Classes.Length][];
        var values = new MathBlockValue[Classes.Length];
        for (var classIndex = 0; classIndex < Classes.Length; classIndex++)
        {
            values[classIndex] = CoreCLRWindowClassCostTests.ClassColumn(Classes[classIndex], Rows);
            columns[classIndex] = values[classIndex].AsVector().ToArray();
        }

        var mismatches = CountMismatches(operation, domain, output, values, columns, out var checkedWindows);
        var nanMismatches = CheckNonFiniteCases();
        Say(string.Create(CultureInfo.InvariantCulture, $"zero-crossing bench: {checkedWindows} windows compared with V0, {mismatches} count mismatches, {nanMismatches} special-case mismatches"));
        Assert.Equal(0, mismatches);
        Assert.Equal(0, nanMismatches);

        var text = TimeVariants(operation, domain, output, values, columns, out var sink);
        Say(text);
        Say(string.Create(CultureInfo.InvariantCulture, $"checksum {sink}"));
        var path = Environment.GetEnvironmentVariable(TsvVariable);
        if (!string.IsNullOrEmpty(path))
        {
            var folder = Path.GetDirectoryName(Path.GetFullPath(path));
            if (!string.IsNullOrEmpty(folder))
                Directory.CreateDirectory(folder);
            File.WriteAllText(path, text);
        }
    }

    // The number of windows whose count in V1, V2 or V3 differs from V0's output row.
    private static int CountMismatches(MathBlockCudaOperationContract operation, MathBlockDomainOptions domain, float[] output, MathBlockValue[] values, float[][] columns, out long checkedWindows)
    {
        var mismatches = 0;
        checkedWindows = 0;
        for (var classIndex = 0; classIndex < Classes.Length; classIndex++)
        {
            for (var widthIndex = 0; widthIndex < Widths.Length; widthIndex++)
            {
                var width = Widths[widthIndex];
                MathBlockValue[] inputs = [values[classIndex], MathBlockValue.Scalar(width), MathBlockValue.Scalar(VectorBlockCalls.Fill)];
                Assert.True(operation.EvaluateCoreCLR(inputs, output, domain).IsValid);
                var series = columns[classIndex];
                for (var end = width - 1; end < Rows; end++)
                {
                    var window = new ReadOnlySpan<float>(series, end - width + 1, width);
                    var expected = output[end];
                    if (V1(window) != expected || V2(window) != expected || V3(window) != expected)
                        mismatches++;
                    checkedWindows++;
                }
            }
        }

        return mismatches;
    }

    // One warm-up pass, then Rounds rounds with the variants interleaved (the first variant of a round rotates); returns the TSV.
    private static string TimeVariants(MathBlockCudaOperationContract operation, MathBlockDomainOptions domain, float[] output, MathBlockValue[] values, float[][] columns, out long sink)
    {
        sink = 0;
        var times = new double[VariantCount][][];
        for (var variant = 0; variant < VariantCount; variant++)
        {
            times[variant] = new double[Classes.Length * Widths.Length][];
            for (var cell = 0; cell < times[variant].Length; cell++)
                times[variant][cell] = new double[Rounds];
        }

        for (var round = -1; round < Rounds; round++)
        {
            for (var classIndex = 0; classIndex < Classes.Length; classIndex++)
            {
                for (var widthIndex = 0; widthIndex < Widths.Length; widthIndex++)
                {
                    MathBlockValue[] inputs = [values[classIndex], MathBlockValue.Scalar(Widths[widthIndex]), MathBlockValue.Scalar(VectorBlockCalls.Fill)];
                    for (var step = 0; step < VariantCount; step++)
                    {
                        var variant = (Math.Max(round, 0) + step) % VariantCount;
                        sink += Run(variant, operation, inputs, output, domain, columns[classIndex], Widths[widthIndex], out var nanoseconds);
                        if (round >= 0)
                            times[variant][(classIndex * Widths.Length) + widthIndex][round] = nanoseconds;
                    }
                }
            }
        }

        var table = new StringBuilder("variant\tclass\twidth\tns_per_row\tratio_to_typical\n");
        for (var variant = 0; variant < VariantCount; variant++)
        {
            for (var classIndex = 0; classIndex < Classes.Length; classIndex++)
            {
                for (var widthIndex = 0; widthIndex < Widths.Length; widthIndex++)
                {
                    var value = Median(times[variant][(classIndex * Widths.Length) + widthIndex]) / Rows;
                    var typical = Median(times[variant][widthIndex]) / Rows;
                    table.Append(string.Create(CultureInfo.InvariantCulture, $"{VariantNames[variant]}\t{Classes[classIndex]}\t{Widths[widthIndex]}\t{value:F3}\t{value / typical:F2}\n"));
                }
            }
        }

        return table.ToString();
    }

    private static void Say(string line) => Console.WriteLine(line);

    private static double Median(double[] samples)
    {
        var copy = (double[])samples.Clone();
        Array.Sort(copy);
        return copy[copy.Length / 2];
    }

    // One timed pass of a variant over every window of the series; returns the sum of the counts.
    private static long Run(int variant, MathBlockCudaOperationContract operation, MathBlockValue[] inputs, float[] output, MathBlockDomainOptions domain, float[] series, int width, out double nanoseconds)
    {
        var sum = 0L;
        var start = Stopwatch.GetTimestamp();
        switch (variant)
        {
            case 0:
                sum += operation.EvaluateCoreCLR(inputs, output, domain).IsValid ? 1 : 0;
                break;
            case 1:
                for (var end = width - 1; end < series.Length; end++)
                    sum += V1(new ReadOnlySpan<float>(series, end - width + 1, width));
                break;
            case 2:
                for (var end = width - 1; end < series.Length; end++)
                    sum += V2(new ReadOnlySpan<float>(series, end - width + 1, width));
                break;
            default:
                for (var end = width - 1; end < series.Length; end++)
                    sum += V3(new ReadOnlySpan<float>(series, end - width + 1, width));
                break;
        }

        nanoseconds = Stopwatch.GetElapsedTime(start).TotalNanoseconds;
        return sum;
    }

    // V1: an exact copy of MathBlockPath.ZeroCrossingCountSpan.
    private static int V1(ReadOnlySpan<float> values)
    {
        var count = 0;
        var previous = 0;
        for (var index = 0; index < values.Length; index++)
        {
            var current = Math.Sign(values[index]);
            if (current == 0)
                continue;
            if (previous != 0 && current != previous)
                count++;
            previous = current;
        }

        return count;
    }

    // V2: no data-dependent branch in the loop; every step is integer arithmetic on the float bits.
    // mag is the bits without the sign; (uint)(-mag) >> 31 is 1 exactly when mag != 0 (mag <= 0x7F800000 for a non-NaN value, so -mag has its top bit set for every non-zero mag);
    // (bits >> 31) | 1 is -1 for a set sign bit and +1 otherwise, so s is the sign of v with +0 and -0 both 0 (subnormals count as non-zero, as in Math.Sign). A crossing is
    // exactly s * previous == -1, whose sign bit is the 1 that is added. previous keeps its value when s is 0 and takes s otherwise, by the mask. A NaN has mag above 0x7F800000, which sets the top bit of
    // 0x7F800000 - mag; the flag is read after the loop, so a NaN anywhere in the window throws the exception Math.Sign throws.
    private static int V2(ReadOnlySpan<float> values)
    {
        var count = 0;
        var previous = 0;
        var nan = 0;
        for (var index = 0; index < values.Length; index++)
        {
            var bits = BitConverter.SingleToInt32Bits(values[index]);
            var magnitude = bits & MagnitudeMask;
            nan |= InfinityBits - magnitude;
            var nonZero = (int)((uint)-magnitude >> 31);
            var sign = ((bits >> 31) | 1) & -nonZero;
            count += (int)((uint)(sign * previous) >> 31);
            var keep = nonZero - 1;
            previous = (sign & ~keep) | (previous & keep);
        }

        if (nan < 0)
            throw new ArithmeticException();
        return count;
    }

    // V3: V1 with direct comparisons in place of Math.Sign; a value that is neither above, below nor equal to zero is NaN and throws as Math.Sign does.
    private static int V3(ReadOnlySpan<float> values)
    {
        var count = 0;
        var previous = 0;
        for (var index = 0; index < values.Length; index++)
        {
            var value = values[index];
            int current;
            if (value > 0f)
                current = 1;
            else if (value < 0f)
                current = -1;
            else if (value == 0f)
                continue;
            else
                throw new ArithmeticException();
            if (previous != 0 && current != previous)
                count++;
            previous = current;
        }

        return count;
    }

    // NaN windows must throw ArithmeticException in V1, V2 and V3 alike; the other special values (infinities, both zeros, subnormals) must agree with V1. Returns the number of cases that differ.
    private static int CheckNonFiniteCases()
    {
        float[][] nan =
        [
            [float.NaN],
            [1f, float.NaN, -1f],
            [1f, -1f, float.NaN],
            [float.NaN, float.NaN],
            [0f, 0f, -float.NaN, 1f],
            [1f, -1f, 1f, -1f, 1f, -1f, 1f, -1f, 1f, -1f, 1f, -1f, 1f, -1f, 1f, -1f, 1f, -1f, 1f, -1f, float.NaN]
        ];
        float[][] special =
        [
            [float.PositiveInfinity, float.NegativeInfinity, float.PositiveInfinity],
            [0f, -0f, 1f, -0f, -1f, 0f, 1f],
            [float.Epsilon, -float.Epsilon, 0f, float.Epsilon],
            [-float.Epsilon, 0f, -0f, -1f, float.NegativeInfinity, 1f, float.MaxValue, -float.MaxValue],
            []
        ];
        var different = 0;
        for (var index = 0; index < nan.Length; index++)
        {
            different += Throws(V1, nan[index]) ? 0 : 1;
            different += Throws(V2, nan[index]) ? 0 : 1;
            different += Throws(V3, nan[index]) ? 0 : 1;
        }

        for (var index = 0; index < special.Length; index++)
        {
            var expected = V1(special[index]);
            if (V2(special[index]) != expected || V3(special[index]) != expected)
                different++;
        }

        return different;
    }

    private static bool Throws(Counter variant, float[] window)
    {
        try
        {
            _ = variant(window);
        }
        catch (ArithmeticException)
        {
            return true;
        }

        return false;
    }
}
