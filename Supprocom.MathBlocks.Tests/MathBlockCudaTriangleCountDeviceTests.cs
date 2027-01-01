using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Contains the CUDA device tests of the triangle count against CoreCLR. They need a CUDA device.</summary>
[Collection("CudaCard")]
public sealed class MathBlockCudaTriangleCountDeviceTests
{
    private const string Identity = "graph.triangle-count@1";

    /// <summary>Verifies the device and CoreCLR agree on random graphs with repeats, loops and both directions.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void CUDAMatchesCoreCLROnRandomGraphs()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var random = new Random(20261222);
        var (program, prototype) = Build(RandomGraph(random));
        using var compiled = new MathBlocksCUDAWorker().Compile(program, prototype);

        for (var round = 0; round < 500; round++)
        {
            var inputs = Build(RandomGraph(random)).Inputs;
            Assert.True(
                MathBlockDomainWiringTests.Same(program.Evaluate(inputs)["result"], compiled.Execute(inputs)["result"]),
                $"Round {round} differs.");
        }
    }

    /// <summary>Verifies the count of a graph with many more vertices than edges.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void CUDACountsAGraphWithManyVerticesAndFewEdges()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        const int last = 99_999;
        var graph = new MathBlockGraph(last + 1,
        [
            new(0, last, 1f), new(last, last - 1, 1f), new(last - 1, 0, 1f), new(0, last - 1, 1f), new(7, 7, 1f),
            new(50_000, 46_341, 1f), new(46_341, 70_000, 1f), new(70_000, 50_000, 1f), new(70_000, 3, 1f)
        ]);

        var (coreclr, cuda) = Run(graph);

        Assert.Equal(2f, coreclr.AsScalar());
        Assert.True(MathBlockDomainWiringTests.Same(coreclr, cuda));
    }

    /// <summary>Verifies a large count, that of the complete graph on 1,000 vertices.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void CUDACountsTheTrianglesOfACompleteGraph()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");

        var (coreclr, cuda) = Run(CompleteGraph(1000));

        Assert.Equal(166_167_000f, coreclr.AsScalar());
        Assert.True(MathBlockDomainWiringTests.Same(coreclr, cuda));
    }

    /// <summary>Verifies the first complete graph whose count does not fit int, which has a value. It takes billions of steps on one device thread, so it is also in a category of its own.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    [Trait("Category", "CudaDeviceOnce")]
    public void CUDAMatchesCoreCLRAboveTheCountRange()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");

        var (coreclr, cuda) = Run(CompleteGraph(2346));

        // 2346 choose 3.
        Assert.Equal((float)2_149_201_880L, coreclr.AsScalar());
        Assert.True(MathBlockDomainWiringTests.Same(coreclr, cuda));
    }

    private static MathBlockGraph CompleteGraph(int vertexCount)
    {
        var edges = new MathBlockGraphEdge[vertexCount * (vertexCount - 1) / 2];
        var index = 0;
        for (var first = 0; first < vertexCount; first++)
            for (var second = first + 1; second < vertexCount; second++)
                edges[index++] = new MathBlockGraphEdge(first, second, 1f);
        return new MathBlockGraph(vertexCount, edges);
    }

    private static (MathBlockProgram Program, Dictionary<string, MathBlockValue> Inputs) Build(MathBlockGraph graph) =>
        MathBlockCudaDomainDeviceTests.Build(Identity, [MathBlockValue.Graph(graph)]);

    private static (MathBlockValue CoreCLR, MathBlockValue Cuda) Run(MathBlockGraph graph)
    {
        var (program, inputs) = Build(graph);
        using var compiled = new MathBlocksCUDAWorker().Compile(program, inputs);
        return (program.Evaluate(inputs)["result"], compiled.Execute(inputs)["result"]);
    }

    // Every graph has the same vertex and edge counts, so one compiled program takes them all.
    private static MathBlockGraph RandomGraph(Random random)
    {
        const int vertexCount = 40;
        var used = random.Next(1, vertexCount + 1);
        var edges = new MathBlockGraphEdge[300];
        for (var index = 0; index < edges.Length; index++)
            edges[index] = new MathBlockGraphEdge(random.Next(used), random.Next(used), random.Next(-1, 2));
        return new MathBlockGraph(vertexCount, edges);
    }
}
