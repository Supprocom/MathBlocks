namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Verifies on the device, for each operation whose working memory the shared requirement sizes, that the planned scratch gives the CoreCLR result,
/// that a slot holding one byte less gives an invalid result, and that neither run writes behind the planned scratch.
/// </summary>
public sealed class MathBlockCudaScratchSizeDeviceTests
{
    private const int GuardBytes = 4096;

    /// <summary>Gets the operations.</summary>
    public static TheoryData<string> Identities =>
    [
        "capacity.choquet-integral@1", "inequality.lorenz-curve@1", "markov.stationary-distribution@1", "order.isotonic-regression@1",
        "order.majorizes@1", "shape.greatest-convex-minorant@1", "shape.is-completely-monotone@1", "shape.least-concave-majorant@1",
        "geometry.convex-hull@1", "geometry.delaunay-graph@1", "geometry.discrete-frechet-distance@1", "topology.zero-dimensional-persistence@1",
        "graph.algebraic-connectivity@1", "graph.connected-component-count@1", "graph.hodge-potential@1", "graph.is-connected@1",
        "graph.minimum-spanning-forest@1", "graph.page-rank@1", "graph.triangle-count@1", "graph.undirected-shortest-paths@1",
        "matrix.determinant@1", "matrix.exponential@1", "matrix.integer-power@1", "matrix.inverse@1", "matrix.is-positive-definite@1",
        "matrix.is-totally-nonnegative@1", "matrix.largest-symmetric-eigenvalue@1", "matrix.maximal-minors@1", "matrix.perron-value@1",
        "matrix.perron-vector@1", "matrix.principal-minors@1", "matrix.rank@1", "matrix.schur-complement@1",
        "matrix.smallest-symmetric-eigenvalue@1", "matrix.solve@1", "matrix.spectral-norm@1", "matrix.symmetric-eigenvalues@1",
        "information.conditional-mutual-information@1", "information.jensen-shannon@1", "information.mutual-information@1",
        "polynomial.elementary-symmetric@1", "path.dynamic-time-warping@1", "path.signature-level-three@1", "path.signature-level-two@1",
        "sequence.exponential-moving-average-masked@1", "sequence.exponential-moving-average-masked-valid@1", "transform.haar@1",
        "statistics.covariance-matrix@1", "transport.minimum-assignment@2", "transport.sinkhorn-coupling@1",
        "transport.uniform-wasserstein@1", "transport.weighted-wasserstein-1@1", "vector.geometric-mean@1", "vector.sort@1"
    ];

    /// <summary>Verifies every regression case of the operation that plans scratch.</summary>
    [Theory]
    [Trait("Category", "CudaDevice")]
    [MemberData(nameof(Identities))]
    public void CUDADeviceScratchOfThePlannedSizeIsEnoughAndOneByteLessIsNot(string identity)
    {
        ArgumentException.ThrowIfNullOrEmpty(identity);
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var separator = identity.LastIndexOf('@');
        var operation = MathBlockCatalog.Standard.Get(
            identity[..separator],
            int.Parse(identity[(separator + 1)..], System.Globalization.CultureInfo.InvariantCulture));
        var checkedCases = 0;
        foreach (var regression in operation.RegressionCases)
        {
            var coreclr = operation.Evaluate(regression.Inputs);
            if (!coreclr.IsValid)
                continue;
            var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
            var nodes = regression.Inputs.Select((input, index) => builder.Input($"input-{index}", input.Type)).ToArray();
            var program = builder.Output("result", builder.Apply(operation.Identifier, operation.Version, nodes)).Build();
            var inputs = regression.Inputs
                .Select((input, index) => new KeyValuePair<string, MathBlockValue>($"input-{index}", input))
                .ToDictionary(item => item.Key, item => item.Value, StringComparer.Ordinal);

            var exact = MathBlockCudaHarness.Run(program, inputs, scratchGuardBytes: GuardBytes);
            Assert.True(MathBlockDomainWiringTests.Same(coreclr, exact.Outputs["result"]), $"{identity}/{regression.Name}: planned scratch");
            Assert.Empty(exact.NodesThatWrotePastTheirScratch);
            var scratch = MathBlockCudaHarness.Plan(
                program, inputs, MathBlockDomainOptions.Default, Supprocom.MathBlocks.Cuda.MathBlockCudaDeviceModule.DispatcherBlockSize).ScratchBytes.Max();
            if (scratch == 0)
                continue;

            var shorter = MathBlockCudaHarness.Run(program, inputs, scratchGuardBytes: GuardBytes, scratchShortBytes: 1, readRefusalsAsInvalid: true);
            Assert.False(shorter.Outputs["result"].IsValid, $"{identity}/{regression.Name}: one byte less");
            Assert.Empty(shorter.NodesThatWrotePastTheirScratch);
            checkedCases++;
        }

        Assert.True(checkedCases > 0, $"{identity}: no regression case planned scratch.");
    }
}
