using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// A program compiled with small inputs and executed with larger ones: an operation whose scratch was planned from the small shapes gives an invalid result, and no other
/// output changes (eight marked outputs lie before and eight after it). The same program executed again with small inputs is valid again.
/// </summary>
[Collection("CudaCard")]
public sealed class MathBlockScratchFollowsInputShapeTests
{
    private const int Neighbours = 8;

    /// <summary>Verifies graph.algebraic-connectivity planned for 4 vertices is invalid for 1000 and valid again for 4.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void AlgebraicConnectivityPlannedForFourVerticesIsInvalidForAThousandAndValidAgain()
    {
        var small = MathBlockValue.Graph(new MathBlockGraph(4, [new MathBlockGraphEdge(0, 1, 1f), new MathBlockGraphEdge(1, 2, 1f), new MathBlockGraphEdge(2, 0, 1f)]));
        // The same number of edges as the small graph: the capacity of a graph input is its edge count.
        var edges = new[] { new MathBlockGraphEdge(997, 998, 1f), new MathBlockGraphEdge(998, 999, 1f), new MathBlockGraphEdge(999, 997, 1f) };
        var large = MathBlockValue.Graph(new MathBlockGraph(1_000, edges));
        Run("graph.algebraic-connectivity", MathBlockType.Graph(), small, large);
    }

    /// <summary>Verifies matrix.spectral-norm planned for 4 x 4 is invalid for 1 x 16, which has as many values but more columns, and valid again for 4 x 4.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void SpectralNormPlannedForFourByFourIsInvalidForOneBySixteenAndValidAgain()
    {
        var square = MathBlockValue.Matrix(new MathBlockMatrix(4, 4, Enumerable.Range(1, 16).Select(index => (float)index)));
        var wide = MathBlockValue.Matrix(new MathBlockMatrix(1, 16, Enumerable.Range(1, 16).Select(index => (float)index)));
        Run("matrix.spectral-norm", MathBlockType.Matrix(), square, wide, MathBlockValue.Scalar(32));
    }

    /// <summary>Verifies an upload that fails partway leaves nothing to execute.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void AFailedUploadLeavesNothingToExecute()
    {
        Assert.True(MathBlocksCUDAWorker.IsAvailable, "A CUDA device is required.");
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var graph = builder.Input("g", MathBlockType.Graph());
        var vector = builder.Input("v", MathBlockType.Vector());
        builder.Output("triangles", builder.Apply("graph.triangle-count", 1, graph));
        builder.Output("reversed", builder.Apply("vector.reverse", 1, vector));
        var small = MathBlockValue.Graph(new MathBlockGraph(4, [new MathBlockGraphEdge(0, 1, 1f), new MathBlockGraphEdge(1, 2, 1f), new MathBlockGraphEdge(2, 0, 1f)]));
        var larger = MathBlockValue.Graph(new MathBlockGraph(1_000, [new MathBlockGraphEdge(0, 1, 1f), new MathBlockGraphEdge(1, 2, 1f), new MathBlockGraphEdge(2, 0, 1f)]));
        var planned = MathBlockValue.Vector(new float[16]);
        var tooLong = MathBlockValue.Vector(new float[64]);
        Dictionary<string, MathBlockValue> Inputs(MathBlockValue g, MathBlockValue v) => new(StringComparer.Ordinal) { ["g"] = g, ["v"] = v };

        using var compiled = new MathBlocksCUDAWorker().Compile(builder.Build(), Inputs(small, planned));
        compiled.UploadInputs(Inputs(small, planned));

        // The first input has its new slot, the second does not fit: the program must not run on the mixture.
        Assert.ThrowsAny<Exception>(() => compiled.UploadInputs(Inputs(larger, tooLong)));
        Assert.Throws<InvalidOperationException>(compiled.ExecuteResident);
    }

    /// <summary>
    /// Verifies that sizes too large for one operation leave the others alone: beside an algebraic connectivity planned for 4 vertices and executed with 50000, a sort and a
    /// definiteness test of their own small inputs stay valid and exact to the bit.
    /// </summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void AnOperationThatCannotBePlannedLeavesTheOthersValid()
    {
        Assert.True(MathBlocksCUDAWorker.IsAvailable, "A CUDA device is required.");
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var graph = builder.Input("g", MathBlockType.Graph());
        var vector = builder.Input("v", MathBlockType.Vector());
        var matrix = builder.Input("m", MathBlockType.Matrix());
        builder.Output("connectivity", builder.Apply("graph.algebraic-connectivity", 1, graph));
        builder.Output("sorted", builder.Apply("vector.sort", 1, vector));
        builder.Output("definite", builder.Apply("matrix.is-positive-definite", 1, matrix));

        // The same edges, so the same capacity of the graph input.
        var edges = new[] { new MathBlockGraphEdge(0, 1, 1f), new MathBlockGraphEdge(1, 2, 1f), new MathBlockGraphEdge(2, 0, 1f) };
        var values = MathBlockValue.Vector([3f, 1f, 2f]);
        var identity = MathBlockValue.Matrix(new MathBlockMatrix(2, 2, [1f, 0f, 0f, 1f]));
        Dictionary<string, MathBlockValue> Inputs(int vertices) => new(StringComparer.Ordinal)
        {
            ["g"] = MathBlockValue.Graph(new MathBlockGraph(vertices, edges)),
            ["v"] = values,
            ["m"] = identity,
        };
        var expected = new[] { 1f, 2f, 3f }.Select(BitConverter.SingleToInt32Bits).ToArray();

        using var compiled = new MathBlocksCUDAWorker().Compile(builder.Build(), Inputs(4));
        var first = compiled.Execute(Inputs(4));
        var large = compiled.Execute(Inputs(50_000));
        var again = compiled.Execute(Inputs(4));

        Assert.True(first["connectivity"].IsValid);
        Assert.False(large["connectivity"].IsValid, "50000 vertices need more scratch than planned.");
        Assert.True(again["connectivity"].IsValid);
        Assert.Equal(first["connectivity"].AsScalar(), again["connectivity"].AsScalar());
        foreach (var run in new[] { first, large, again })
        {
            Assert.True(run["sorted"].IsValid, "The sort has its planned sizes.");
            Assert.Equal(expected, run["sorted"].AsVector().ToArray().Select(BitConverter.SingleToInt32Bits));
            Assert.True(run["definite"].IsValid && run["definite"].AsBoolean(), "The identity is positive definite.");
        }
    }

    /// <summary>Verifies an invalid input after a good compile is accepted by the upload, and only what depends on it is invalid.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void AnInvalidInputIsAcceptedAndOnlyItsConsumersAreInvalid()
    {
        Assert.True(MathBlocksCUDAWorker.IsAvailable, "A CUDA device is required.");
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var vector = builder.Input("v", MathBlockType.Vector());
        var matrix = builder.Input("m", MathBlockType.Matrix());
        builder.Output("sorted", builder.Apply("vector.sort", 1, vector));
        builder.Output("definite", builder.Apply("matrix.is-positive-definite", 1, matrix));

        var values = MathBlockValue.Vector([3f, 1f, 2f]);
        var identity = MathBlockValue.Matrix(new MathBlockMatrix(2, 2, [1f, 0f, 0f, 1f]));
        Dictionary<string, MathBlockValue> Inputs(MathBlockValue v) => new(StringComparer.Ordinal) { ["v"] = v, ["m"] = identity };

        using var compiled = new MathBlocksCUDAWorker().Compile(builder.Build(), Inputs(values));
        var without = compiled.Execute(Inputs(MathBlockValue.Invalid(MathBlockType.Vector(), "No value.")));
        var again = compiled.Execute(Inputs(values));

        Assert.False(without["sorted"].IsValid);
        Assert.True(without["definite"].IsValid && without["definite"].AsBoolean());
        Assert.True(again["sorted"].IsValid);
        Assert.True(again["definite"].IsValid && again["definite"].AsBoolean());
    }

    private static void Run(string identity, MathBlockType inputType, MathBlockValue planned, MathBlockValue larger, MathBlockValue? count = null)
    {
        Assert.True(MathBlocksCUDAWorker.IsAvailable, "A CUDA device is required.");
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var input = builder.Input("x", inputType);
        var vector = builder.Input("v", MathBlockType.Vector());
        for (var index = 0; index < Neighbours; index++)
            builder.Output("before" + index, builder.Apply("vector.reverse", 1, vector));
        builder.Output("result", count is null ? builder.Apply(identity, 1, input) : builder.Apply(identity, 1, input, builder.Input("n", MathBlockType.Scalar())));
        for (var index = 0; index < Neighbours; index++)
            builder.Output("after" + index, builder.Apply("vector.reverse", 1, vector));
        var program = builder.Build();
        var values = Enumerable.Range(0, 64).Select(index => (float)(index * 3 + 1)).ToArray();
        var expected = values.Reverse().ToArray();
        Dictionary<string, MathBlockValue> Inputs(MathBlockValue value)
        {
            var map = new Dictionary<string, MathBlockValue>(StringComparer.Ordinal) { ["x"] = value, ["v"] = MathBlockValue.Vector(values) };
            if (count is { } given)
                map["n"] = given;
            return map;
        }

        using var compiled = new MathBlocksCUDAWorker().Compile(program, Inputs(planned));
        var first = compiled.Execute(Inputs(planned));
        var large = compiled.Execute(Inputs(larger));
        var again = compiled.Execute(Inputs(planned));

        Assert.True(first["result"].IsValid, "The planned shape is valid.");
        Assert.False(large["result"].IsValid, "The larger shape needs more scratch than planned; the result must be invalid.");
        Assert.True(again["result"].IsValid, "Planned shapes again: valid again.");
        Assert.Equal(first["result"].AsScalar(), again["result"].AsScalar());
        foreach (var run in new[] { first, large, again })
            foreach (var name in run.Keys.Where(name => name.StartsWith("before", StringComparison.Ordinal) || name.StartsWith("after", StringComparison.Ordinal)).Order(StringComparer.Ordinal))
            {
                var found = run[name].AsVector().ToArray();
                var differing = Enumerable.Range(0, Math.Min(found.Length, expected.Length))
                    .Where(index => BitConverter.SingleToInt32Bits(found[index]) != BitConverter.SingleToInt32Bits(expected[index])).ToArray();
                Assert.True(differing.Length == 0 && found.Length == expected.Length,
                    $"{name}: {differing.Length} values changed; " + string.Join(", ", differing.Take(4).Select(index => $"[{index}] 0x{BitConverter.SingleToInt32Bits(expected[index]):X8} -> 0x{BitConverter.SingleToInt32Bits(found[index]):X8}")));
            }
    }
}
