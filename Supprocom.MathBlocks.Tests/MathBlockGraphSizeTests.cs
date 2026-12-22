namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies the graph operations whose working size is the square of the vertex count.</summary>
public sealed class MathBlockGraphSizeTests
{
    /// <summary>Verifies the robustness for a large vertex count.</summary>
    [Fact]
    public void SquareOfTheVertexCountThatLeavesInt32IsAnOverflow()
    {
        // A large vertex count.
        var graph = new MathBlockGraph(65_536, []);

        Assert.Throws<OverflowException>(() => MathBlockGraphMath.UndirectedAdjacencyMatrix(graph));
        Assert.Throws<OverflowException>(() => MathBlockGraphMath.UndirectedLaplacian(graph));
        Assert.Throws<OverflowException>(() => MathBlockStructure.DirectedAdjacencyFromGraph(graph));
        Assert.Throws<OverflowException>(() => MathBlockGraphMath.TriangleCount(graph));
    }
}
