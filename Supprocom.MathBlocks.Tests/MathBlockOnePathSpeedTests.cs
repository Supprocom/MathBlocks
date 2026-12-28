using System.Diagnostics;
using System.Globalization;
using Supprocom.MathBlocks.Cuda;
using Xunit.Abstractions;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Times the value evaluation and the evaluation into a caller's span of five operations, small and large, taking
/// turns in one run. It prints the times and asserts only that both ways give a valid result.
/// </summary>
public sealed class MathBlockOnePathSpeedTests(ITestOutputHelper log)
{
    private const int Rounds = 15;

    /// <summary>Lists the operations and row counts that are timed.</summary>
    public static TheoryData<string, int> Cases
    {
        get
        {
            var data = new TheoryData<string, int>();
            foreach (var identity in new[]
                     {
                         "vector.add@1", "vector.exponential@1", "vector.sort@1", "matrix.multiply-vector@1",
                         "sequence.rolling-mean@1"
                     })
            {
                data.Add(identity, 16);
                data.Add(identity, identity.StartsWith("matrix.", StringComparison.Ordinal) ? 1_000 : 100_000);
            }

            return data;
        }
    }

    /// <summary>Prints the median and the range of the time per call of both ways.</summary>
    [Theory]
    [MemberData(nameof(Cases))]
    public void BothWaysAreTimed(string identity, int rows)
    {
        ArgumentNullException.ThrowIfNull(identity);
        var contract = MathBlockCudaDeviceModule.GetOperation(identity);
        var inputs = Inputs(identity, rows);
        var output = new float[rows];
        var calls = Math.Max(1, 200_000 / (identity.StartsWith("matrix.", StringComparison.Ordinal) ? rows * rows : rows));
        var byValue = new double[Rounds];
        var bySpan = new double[Rounds];
        // The first round warms both ways up and is not kept.
        for (var round = -1; round < Rounds; round++)
        {
            var watch = Stopwatch.StartNew();
            for (var call = 0; call < calls; call++)
                Assert.True(contract.EvaluateCoreCLR(inputs).IsValid);
            var value = watch.Elapsed.TotalMicroseconds / calls;
            watch.Restart();
            for (var call = 0; call < calls; call++)
                Assert.True(contract.EvaluateCoreCLR(inputs, output, MathBlockDomainOptions.Default).IsValid);
            var span = watch.Elapsed.TotalMicroseconds / calls;
            if (round < 0)
                continue;
            byValue[round] = value;
            bySpan[round] = span;
        }

        Array.Sort(byValue);
        Array.Sort(bySpan);
        log.WriteLine(string.Create(
            CultureInfo.InvariantCulture,
            $"{identity} rows {rows}: value {byValue[Rounds / 2]:F3} us ({byValue[0]:F3}..{byValue[^1]:F3}), span {bySpan[Rounds / 2]:F3} us ({bySpan[0]:F3}..{bySpan[^1]:F3})"));
    }

    private static MathBlockValue[] Inputs(string identity, int rows)
    {
        var series = MathBlockValue.Vector(Enumerable.Range(0, rows).Select(static index => ((index * 37) % 101) / 101f));
        return identity switch
        {
            "vector.add@1" => [series, series],
            "vector.exponential@1" or "vector.sort@1" => [series],
            "matrix.multiply-vector@1" =>
                [MathBlockValue.Matrix(new MathBlockMatrix(rows, rows, Enumerable.Repeat(0.5f, rows * rows))), series],
            _ => [series, MathBlockValue.Scalar(rows < 20 ? 4f : 20f)]
        };
    }
}
