namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// An operation whose scratch was planned from smaller shapes than it is launched with gives an invalid result, and no other output changes (eight
/// marked outputs lie before and eight after it).
/// </summary>
[Collection("CudaCard")]
public sealed class MathBlockScratchFollowsInputShapeTests
{
    private const int Neighbours = 8;
    private const int GuardBytes = 4096;

    /// <summary>Verifies graph.algebraic-connectivity planned for 4 vertices is invalid for 100.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void AlgebraicConnectivityPlannedForFourVerticesIsInvalidForAHundred()
    {
        var small = MathBlockValue.Graph(new MathBlockGraph(4, [new MathBlockGraphEdge(0, 1, 1f), new MathBlockGraphEdge(1, 2, 1f), new MathBlockGraphEdge(2, 0, 1f)]));
        // The same number of edges as the small graph: the capacity of a graph input is its edge count.
        var large = MathBlockValue.Graph(new MathBlockGraph(100, [new MathBlockGraphEdge(97, 98, 1f), new MathBlockGraphEdge(98, 99, 1f), new MathBlockGraphEdge(99, 97, 1f)]));
        Run("graph.algebraic-connectivity", MathBlockType.Graph(), small, large);
    }

    /// <summary>Verifies matrix.spectral-norm planned for 4 x 4 is invalid for 1 x 16, which has as many values but more columns.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void SpectralNormPlannedForFourByFourIsInvalidForOneBySixteen()
    {
        var square = MathBlockValue.Matrix(new MathBlockMatrix(4, 4, Enumerable.Range(1, 16).Select(index => (float)index)));
        var wide = MathBlockValue.Matrix(new MathBlockMatrix(1, 16, Enumerable.Range(1, 16).Select(index => (float)index)));
        Run("matrix.spectral-norm", MathBlockType.Matrix(), square, wide, MathBlockValue.Scalar(32));
    }

    private static void Run(string identity, MathBlockType inputType, MathBlockValue planned, MathBlockValue larger, MathBlockValue? count = null)
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var input = builder.Input("x", inputType);
        var vector = builder.Input("v", MathBlockType.Vector());
        for (var index = 0; index < Neighbours; index++)
            builder.Output("before" + index, builder.Apply("vector.reverse", 1, vector));
        builder.Output("result", count is null ? builder.Apply(identity, 1, input) : builder.Apply(identity, 1, input, builder.Input("n", MathBlockType.Scalar())));
        for (var index = 0; index < Neighbours; index++)
            builder.Output("after" + index, builder.Apply("vector.reverse", 1, vector));
        var program = builder.Build();
        var values = Enumerable.Range(0, 64).Select(index => (float)((index * 3) + 1)).ToArray();
        var expected = values.Reverse().Select(BitConverter.SingleToInt32Bits).ToArray();
        Dictionary<string, MathBlockValue> Inputs(MathBlockValue value)
        {
            var map = new Dictionary<string, MathBlockValue>(StringComparer.Ordinal) { ["x"] = value, ["v"] = MathBlockValue.Vector(values) };
            if (count is { } given)
                map["n"] = given;
            return map;
        }

        var first = MathBlockCudaHarness.Run(program, Inputs(planned), scratchGuardBytes: GuardBytes);
        var kept = MathBlockCudaHarness.Run(program, Inputs(larger), scratchGuardBytes: GuardBytes, scratchPlanInputs: Inputs(planned), readRefusalsAsInvalid: true);

        Assert.True(first.Outputs["result"].IsValid, "The planned shape is valid.");
        Assert.False(kept.Outputs["result"].IsValid, "The larger shape needs more scratch than planned; the result must be invalid.");
        Assert.Empty(kept.NodesThatWrotePastTheirScratch);
        for (var index = 0; index < Neighbours; index++)
        {
            Assert.Equal(expected, kept.Outputs["before" + index].AsVector().Select(BitConverter.SingleToInt32Bits));
            Assert.Equal(expected, kept.Outputs["after" + index].AsVector().Select(BitConverter.SingleToInt32Bits));
        }
    }
}
