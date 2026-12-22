
namespace Supprocom.MathBlocks;

public static partial class MathBlockStructure
{
    /// <summary>Computes the <c>graph.from-directed-adjacency@1</c> mathematical operation. A matrix that is not square is an <see cref="ArgumentException"/>.</summary>
    public static MathBlockGraph DirectedGraphFromAdjacency(MathBlockMatrix adjacency)
    {
        ArgumentNullException.ThrowIfNull(adjacency);
        MathBlockGuard.RequireSquare(adjacency, nameof(adjacency));
        var edges = new List<MathBlockGraphEdge>();
        for (var row = 0; row < adjacency.Rows; row++)
            for (var column = 0; column < adjacency.Columns; column++)
                if (row != column && adjacency[row, column] != 0f)
                    edges.Add(new MathBlockGraphEdge(row, column, adjacency[row, column]));
        return new MathBlockGraph(adjacency.Rows, edges);
    }
}
