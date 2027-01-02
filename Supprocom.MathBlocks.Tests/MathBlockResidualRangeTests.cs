using static Supprocom.MathBlocks.Tests.MathBlockNormRangeTests;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies <c>graph.hodge-residual-norm</c> where the squared residuals leave the float range and the norm does not.</summary>
[Collection("CudaCard")]
public sealed class MathBlockResidualRangeTests
{
    private const string Identity = "graph.hodge-residual-norm@1";

    private static readonly int[] Powers = [-100, -60, -40, -25, 40, 60, 100];
    private static readonly float[] Potential = [0.5f, 3f, -1.25f, 7f];
    private static readonly float[] Weights = [2f, -0.25f, 0.7f, -5.5f, 0.3f];

    /// <summary>Verifies the norm of residuals whose squares underflow or overflow.</summary>
    [Fact]
    public void ResidualsWhoseSquaresLeaveTheRangeGiveTheirNorm()
    {
        foreach (var k in new[] { -80, 70 })
        {
            var one = MathF.ScaleB(1f, k);
            var graph = new MathBlockGraph(3, [new MathBlockGraphEdge(0, 1, 0f), new MathBlockGraphEdge(0, 2, 0f)]);
            float[] potential = [0f, one, one];
            var norm = MathF.ScaleB(MathF.Sqrt(2f), k);
            AssertBits(norm, HodgeResidualNorm(graph, potential));
            AssertBits(norm, Evaluate(Identity, MathBlockValue.Graph(graph), MathBlockValue.Vector(potential)).AsScalar());
        }
    }

    /// <summary>Verifies ordinary residuals keep the bits of the plain formula, and f(x * 2^k) is f(x) * 2^k bit for bit.</summary>
    [Fact]
    public void OrdinaryResidualsKeepThePlainBitsAndScaleByPowersOfTwo()
    {
        var graph = Graph(0);
        var sum = 0f;
        foreach (var edge in graph)
        {
            var residual = Potential[edge.To] - Potential[edge.From] - edge.Weight;
            sum += residual * residual;
        }

        var norm = HodgeResidualNorm(graph, Potential);
        AssertBits(MathF.Sqrt(sum), norm);
        foreach (var k in Powers)
            AssertBits(MathF.ScaleB(norm, k), HodgeResidualNorm(Graph(k), Scale(Potential, k)));
    }

    private static float HodgeResidualNorm(MathBlockGraph graph, float[] potential) =>
        MathBlockCatalog.Standard.Get("graph.hodge-residual-norm").Evaluate([MathBlockValue.Graph(graph), MathBlockValue.Vector(potential)]).AsScalar();

    /// <summary>Verifies the device gives the CoreCLR bits.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void CUDAMatchesCoreCLRAcrossTheRange()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        foreach (var k in (int[])[0, -80, 70, .. Powers])
            AssertDevice(Identity, MathBlockValue.Graph(Graph(k)), MathBlockValue.Vector(Scale(Potential, k)));
    }

    // The same five edges on four vertices, with the weights times 2^exponent.
    private static MathBlockGraph Graph(int exponent)
    {
        var weights = Scale(Weights, exponent);
        return new MathBlockGraph(4,
        [
            new MathBlockGraphEdge(0, 1, weights[0]), new MathBlockGraphEdge(0, 2, weights[1]), new MathBlockGraphEdge(1, 2, weights[2]),
            new MathBlockGraphEdge(1, 3, weights[3]), new MathBlockGraphEdge(2, 3, weights[4])
        ]);
    }
}
