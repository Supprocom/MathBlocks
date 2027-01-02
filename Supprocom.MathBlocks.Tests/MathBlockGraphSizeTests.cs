namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies the graph operations whose working size is the square of the vertex count.</summary>
public sealed class MathBlockGraphSizeTests
{
    private static readonly MathBlockOperation TriangleCountOperation = MathBlockCatalog.Standard.Get("graph.triangle-count");

    private static float TriangleCount(MathBlockGraph graph) =>
        TriangleCountOperation.Evaluate([MathBlockValue.Graph(graph)]).AsScalar();

    /// <summary>Verifies that a vertex count whose square leaves the int32 range is refused as invalid, not wrapped to an empty matrix.</summary>
    [Fact]
    public void SquareOfTheVertexCountThatLeavesInt32IsAnOverflow()
    {
        // 65,536 squared is 0 in int32 arithmetic.
        var graph = MathBlockValue.Graph(new MathBlockGraph(65_536, []));

        Assert.False(MathBlockCatalog.Standard.Get("graph.undirected-adjacency-matrix").Evaluate([graph]).IsValid);
        Assert.False(MathBlockCatalog.Standard.Get("graph.undirected-laplacian").Evaluate([graph]).IsValid);
        Assert.False(MathBlockCatalog.Standard.Get("graph.to-directed-adjacency").Evaluate([graph]).IsValid);
    }

    /// <summary>Verifies that the triangle count costs what the edges cost: vertices without an edge cost nothing.</summary>
    [Fact]
    public void TriangleCountDoesNotDependOnTheVertexCount()
    {
        Assert.Equal(0f, TriangleCount(new MathBlockGraph(65_536, [])));
        var last = int.MaxValue - 1;
        var graph = new MathBlockGraph(int.MaxValue, [new(0, last, 1f), new(last, last - 1, 1f), new(last - 1, 0, 1f)]);
        Assert.Equal(1f, TriangleCount(graph));
    }

    /// <summary>Verifies the count over the edges against the count over all triples, on random graphs with repeats, loops and both directions.</summary>
    [Fact]
    public void TriangleCountMatchesTheCountOverAllTriples()
    {
        var random = new Random(20261222);
        for (var round = 0; round < 3000; round++)
        {
            var vertexCount = random.Next(1, 24);
            var edges = new MathBlockGraphEdge[random.Next(0, (vertexCount * vertexCount) + 4)];
            for (var index = 0; index < edges.Length; index++)
                edges[index] = new MathBlockGraphEdge(random.Next(vertexCount), random.Next(vertexCount), random.Next(-1, 2));
            var graph = new MathBlockGraph(vertexCount, edges);

            Assert.Equal((float)CountOverAllTriples(graph), TriangleCount(graph));
        }
    }

    private static int CountOverAllTriples(MathBlockGraph graph)
    {
        var size = graph.VertexCount;
        var adjacency = new bool[size * size];
        foreach (var edge in graph)
            adjacency[(edge.From * size) + edge.To] = adjacency[(edge.To * size) + edge.From] = true;
        var count = 0;
        for (var first = 0; first < size; first++)
            for (var second = first + 1; second < size; second++)
                for (var third = second + 1; third < size; third++)
                    if (adjacency[(first * size) + second] && adjacency[(first * size) + third] && adjacency[(second * size) + third])
                        count++;
        return count;
    }
}
