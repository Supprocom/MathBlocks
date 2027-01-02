namespace Supprocom.MathBlocks;

internal static partial class MathBlockGeometry
{
    /// <summary>Computes the <c>topology.zero-dimensional-persistence@1</c> mathematical operation.</summary>
    public static float[] ZeroDimensionalPersistence(IReadOnlyList<MathBlockPoint> points)
    {
        ArgumentNullException.ThrowIfNull(points);
        if (points.Count <= MathBlockSampleSizes.Single)
            return [];
        var edges = new List<MathBlockGraphEdge>(points.Count * (points.Count - 1) / 2);
        for (var left = 0; left < points.Count; left++)
            for (var right = left + 1; right < points.Count; right++)
                edges.Add(new MathBlockGraphEdge(left, right, Distance(points[left], points[right])));
        // The pairs are not validated as a graph: a non-finite distance outside the forest leaves the result
        // finite, and one inside it is returned as a non-finite weight.
        var forest = MathBlockGraphMath.MinimumSpanningEdges(points.Count, edges);
        var weights = new float[forest.Count];
        for (var index = 0; index < forest.Count; index++)
            weights[index] = forest[index].Weight;
        MathBlockCollectionPrimitives.StableMergeSort(
            weights,
            MathBlockCollectionPrimitives.CompareDoubleAscending);
        return weights;
    }
}
