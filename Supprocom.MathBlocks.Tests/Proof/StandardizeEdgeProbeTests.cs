using System.Globalization;
using System.Text;

namespace Supprocom.MathBlocks.Tests.Proof;

/// <summary>
/// A measurement, not a bar: which value kind of the DomainEdge class makes window.vector.standardize@1 cost more than the Typical class on the device route. Each probe input is Typical data with
/// one kind of the DomainEdge pattern injected at the rows (row modulo 13) and the density that DomainEdge uses; the output is the cost per row, its ratio to Typical, the validity of the result and
/// the count of rows that are not finite in it. Nothing about speed is asserted; each run has to complete.
/// </summary>
public sealed class StandardizeEdgeProbeTests
{
    private const int PatternLength = 13;
    private const int TypicalSeed = 100;
    private const int DomainEdgeSeed = 106;
    private static readonly int[] Widths = [2, 3];

    // The DomainEdge pattern of ProofData.Edges, by position: 0 +0, 1 -0, 2 +1, 3 -1, 4 +4, 5 -4, 6 +2.5, 7 -2.5, 8 +1.03e-37, 9 -1.03e-37, 10 +MaxValue, 11 -MaxValue, 12 +Epsilon.
    private static readonly float[] Edges =
    [
        0f, -0f, 1f, -1f, 4f, -4f, 2.5f, -2.5f, 1.03e-37f, -1.03e-37f, float.MaxValue, -float.MaxValue, float.Epsilon
    ];

    private static readonly (string Name, int[] Positions)[] Kinds =
    [
        ("PlusMaxValueOnly", [10]),
        ("MinusMaxValueOnly", [11]),
        ("MaxValueAlternating", [10, 11]),
        ("SignedZeros", [0, 1]),
        ("Subnormal", [12]),
        ("PlusMinusOne", [2, 3]),
        ("PlusMinusFour", [4, 5]),
        ("PlusMinusTwoPointFive", [6, 7]),
        ("PlusMinusSmallNormal", [8, 9]),
        ("AllKindsButMaxValue", [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 12])
    ];

    /// <summary>Measures window.vector.standardize@1 (whole route) at w=2 and w=3, 262,144 and 1,048,576 rows, on Typical, DomainEdge and one input per DomainEdge value kind.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void StandardizeEdgeValueKindsProbe()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var calls = VectorBlockCalls.All(includeLifted: false);
        var report = new StringBuilder("input\tw\trows\tns_per_row\tratio_to_typical\tresult_valid\tnonfinite_output_rows\n");
        var completed = 0;
        using var device = new VectorBlockDevice();
        for (var rowIndex = 0; rowIndex < VectorBlockCalls.TimingRows.Length; rowIndex++)
        {
            var rows = VectorBlockCalls.TimingRows[rowIndex];
            var inputs = Build(rows);
            for (var widthIndex = 0; widthIndex < Widths.Length; widthIndex++)
            {
                var call = FindCall(calls, Widths[widthIndex]);
                var typical = 0f;
                for (var inputIndex = 0; inputIndex < inputs.Count; inputIndex++)
                {
                    var input = inputs[inputIndex];
                    using var run = device.Prepare(call, VectorBlockCalls.Clean(input.Values), VectorBlockCalls.Clean(input.Values));
                    var nanoseconds = run.NanosecondsPerRow(rows);
                    if (inputIndex == 0)
                        typical = nanoseconds;
                    var output = run.Execute()[0];
                    var nonFinite = output.IsValid ? CountNonFinite(output.AsVector().ToArray()).ToString(CultureInfo.InvariantCulture) : "-";
                    var line = string.Create(CultureInfo.InvariantCulture, $"{input.Name}\t{Widths[widthIndex]}\t{rows}\t{nanoseconds:F3}\t{nanoseconds / typical:F2}\t{output.IsValid}\t{nonFinite}");
                    Console.WriteLine(line);
                    report.Append(line).Append('\n');
                    completed++;
                }
            }
        }

        _ = ProofReport.WriteText("standardize-edge-probe.tsv", report.ToString());
        Assert.Equal(VectorBlockCalls.TimingRows.Length * Widths.Length * (Kinds.Length + 2), completed);
    }

    private static VectorBlockCall FindCall(List<VectorBlockCall> calls, int width)
    {
        for (var index = 0; index < calls.Count; index++)
        {
            if (calls[index].IsWindow && calls[index].Width == width && string.Equals(calls[index].Route, VectorBlockCalls.Whole, StringComparison.Ordinal))
                return calls[index];
        }

        throw new InvalidOperationException(string.Create(CultureInfo.InvariantCulture, $"No whole-route standardize call for w={width}."));
    }

    private static int CountNonFinite(float[] values)
    {
        var count = 0;
        for (var row = 0; row < values.Length; row++)
        {
            if (!float.IsFinite(values[row]))
                count++;
        }

        return count;
    }

    // Typical is first (the ratios use it), then DomainEdge, then one input per kind. The seeds are those of ProofSets.ForRows (Typical 100, DomainEdge 106), operand 0.
    private static List<(string Name, float[] Values)> Build(int rows)
    {
        var inputs = new List<(string Name, float[] Values)>
        {
            (nameof(ProofClass.Typical), ProofData.Series(ProofClass.Typical, rows, TypicalSeed, 0, true)),
            (nameof(ProofClass.DomainEdge), ProofData.Series(ProofClass.DomainEdge, rows, DomainEdgeSeed, 0, true))
        };
        for (var kindIndex = 0; kindIndex < Kinds.Length; kindIndex++)
        {
            var values = ProofData.Series(ProofClass.Typical, rows, TypicalSeed, 0, true);
            var positions = Kinds[kindIndex].Positions;
            for (var row = 0; row < values.Length; row++)
            {
                var position = row % PatternLength;
                if (Array.IndexOf(positions, position) >= 0)
                    values[row] = Edges[position];
            }

            inputs.Add((Kinds[kindIndex].Name, values));
        }

        return inputs;
    }
}
