using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// A program compiled with a small prototype and executed with larger inputs: the result of graph.degree needs more room than the compiled program planned for it.
/// The result is invalid, and no other output of the same program changes. Eight copies of a marked vector sit before and eight after the small output in the plan, so
/// the check does not depend on which buffer lies next to which: whatever the kernel writes outside its output lands on a marked area, and the failure names the changed values.
/// </summary>
public sealed class ResultSizeReachTests
{
    private const int Neighbours = 8;

    /// <summary>Verifies the result that does not fit is invalid and the marked outputs around it keep every value.</summary>
    [Fact]
    public void AResultThatDoesNotFitIsInvalidAndChangesNoOtherOutput()
    {
        Assert.True(MathBlocksCUDAWorker.IsAvailable, "A CUDA device is required.");
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var graph = builder.Input("g", MathBlockType.Graph());
        var vector = builder.Input("v", MathBlockType.Vector());
        for (var index = 0; index < Neighbours; index++)
            builder.Output("before" + index, builder.Apply("vector.reverse", 1, vector));
        builder.Output("degree", builder.Apply("graph.degree", 1, graph));
        for (var index = 0; index < Neighbours; index++)
            builder.Output("after" + index, builder.Apply("vector.reverse", 1, vector));
        var program = builder.Build();
        var values = Enumerable.Range(0, 64).Select(index => (double)(index * 3 + 1)).ToArray();
        var expected = values.Reverse().ToArray();
        var small = new MathBlockGraph(4, [new MathBlockGraphEdge(0, 1, 1d), new MathBlockGraphEdge(1, 2, 1d), new MathBlockGraphEdge(2, 3, 1d)]);
        // The same number of edges as the small graph: the capacity of a graph input is its edge count.
        var edges = new[] { new MathBlockGraphEdge(997, 998, 1d), new MathBlockGraphEdge(998, 999, 1d), new MathBlockGraphEdge(999, 997, 1d) };
        var prototype = new Dictionary<string, MathBlockValue>(StringComparer.Ordinal) { ["g"] = MathBlockValue.Graph(small), ["v"] = MathBlockValue.Vector(values) };
        var actual = new Dictionary<string, MathBlockValue>(StringComparer.Ordinal) { ["g"] = MathBlockValue.Graph(new MathBlockGraph(1_000, edges)), ["v"] = MathBlockValue.Vector(values) };

        using var compiled = new MathBlocksCUDAWorker().Compile(program, prototype);
        var result = compiled.Execute(actual);

        var changed = new List<string>();
        foreach (var name in result.Keys.Where(name => !string.Equals(name, "degree", StringComparison.Ordinal)).Order(StringComparer.Ordinal))
        {
            if (!result[name].IsValid)
            {
                changed.Add($"{name}: invalid");
                continue;
            }

            var found = result[name].AsVector().ToArray();
            var differing = Enumerable.Range(0, Math.Min(found.Length, expected.Length))
                .Where(index => BitConverter.DoubleToInt64Bits(found[index]) != BitConverter.DoubleToInt64Bits(expected[index])).ToArray();
            if (differing.Length > 0 || found.Length != expected.Length)
                changed.Add($"{name}: {differing.Length} of {expected.Length} values changed (length {found.Length}); " +
                    string.Join(", ", differing.Take(4).Select(index => $"[{index}] 0x{BitConverter.DoubleToInt64Bits(expected[index]):X16} -> 0x{BitConverter.DoubleToInt64Bits(found[index]):X16}")));
        }

        Assert.False(result["degree"].IsValid, "The degree result needs 1000 values and the program planned 4; it must be invalid.");
        Assert.True(changed.Count == 0, "Outputs changed outside the result that did not fit:\n" + string.Join('\n', changed));
    }
}
