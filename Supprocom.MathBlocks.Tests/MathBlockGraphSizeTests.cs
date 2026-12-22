namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies the graph operations whose working size is the square of the vertex count.</summary>
public sealed class MathBlockGraphSizeTests
{
    /// <summary>Verifies that a vertex count whose square leaves the int32 range is refused, not wrapped to an empty matrix.</summary>
    [Fact]
    public void SquareOfTheVertexCountThatLeavesInt32IsAnOverflow()
    {
        // 65,536 squared is 0 in int32 arithmetic.
        var graph = new MathBlockGraph(65_536, []);

        Assert.Throws<OverflowException>(() => MathBlockGraphMath.UndirectedAdjacencyMatrix(graph));
        Assert.Throws<OverflowException>(() => MathBlockGraphMath.UndirectedLaplacian(graph));
        Assert.Throws<OverflowException>(() => MathBlockStructure.DirectedAdjacencyFromGraph(graph));
        Assert.Throws<OverflowException>(() => MathBlockGraphMath.TriangleCount(graph));
    }
}
