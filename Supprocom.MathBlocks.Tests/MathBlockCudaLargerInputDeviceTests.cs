using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Verifies, for one operation of each family that needs scratch, that a larger input than the one the scratch was planned for gives an invalid
/// result and writes nothing behind the smaller scratch. Everything but the scratch size is planned for the larger input.
/// </summary>
public sealed class MathBlockCudaLargerInputDeviceTests
{
    private const int Small = 4;
    private const int Large = 64;
    private const int GuardBytes = 4096;

    /// <summary>Gets one operation per family that needs scratch.</summary>
    public static TheoryData<string> Identities =>
    [
        "order.majorizes@1", "geometry.discrete-frechet-distance@1", "graph.is-connected@1", "matrix.determinant@1",
        "information.jensen-shannon@1", "path.dynamic-time-warping@1", "statistics.covariance-matrix@1", "transport.uniform-wasserstein@1",
        "vector.geometric-mean@1"
    ];

    /// <summary>Verifies the operations are of different families, and the larger input needs more scratch than the smaller. Needs no device.</summary>
    [Fact]
    public void EachFamilyThatNeedsScratchHasOneOperationThatNeedsMoreForTheLargerInput()
    {
        var families = new HashSet<MathBlockCudaOperationFamily>();
        foreach (var identity in Identities.Cast<object[]>().Select(row => (string)row[0]))
        {
            var contract = MathBlockCudaDeviceModule.GetOperation(identity);
            Assert.True(families.Add(contract.Family), identity);
            var small = contract.PlanCUDA(Inputs(identity, Small)).ScratchBytes;
            var large = contract.PlanCUDA(Inputs(identity, Large)).ScratchBytes;
            Assert.InRange(small, 1, large - 1);
        }

        Assert.Equal(9, families.Count);
    }

    /// <summary>Verifies the larger input is exact with its own plan, and invalid with the scratch of the smaller one, which stays intact.</summary>
    [Theory]
    [Trait("Category", "CudaDevice")]
    [MemberData(nameof(Identities))]
    public void CUDADeviceRefusesALargerInputThanTheScratchWasPlannedFor(string identity)
    {
        ArgumentException.ThrowIfNullOrEmpty(identity);
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var contract = MathBlockCudaDeviceModule.GetOperation(identity);
        var larger = Inputs(identity, Large);
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var nodes = larger.Select((value, index) => builder.Input(Name(index), value.Type)).ToArray();
        var program = builder.Output("result", builder.Apply(contract.Identifier, contract.Version, nodes)).Build();
        var expected = program.Evaluate(Named(larger))["result"];
        Assert.True(expected.IsValid, expected.InvalidReason);

        var planned = MathBlockCudaHarness.Run(program, Named(larger), scratchGuardBytes: GuardBytes);
        Assert.True(MathBlockDomainWiringTests.Same(expected, planned.Outputs["result"]), identity);
        Assert.Empty(planned.NodesThatWrotePastTheirScratch);

        var kept = MathBlockCudaHarness.Run(
            program, Named(larger), scratchGuardBytes: GuardBytes, scratchPlanInputs: Named(Inputs(identity, Small)), readRefusalsAsInvalid: true);
        Assert.False(kept.Outputs["result"].IsValid, identity);
        Assert.Empty(kept.NodesThatWrotePastTheirScratch);
    }

    private static string Name(int index) => string.Create(System.Globalization.CultureInfo.InvariantCulture, $"input-{index}");

    private static Dictionary<string, MathBlockValue> Named(MathBlockValue[] values) =>
        values.Select((value, index) => new KeyValuePair<string, MathBlockValue>(Name(index), value))
            .ToDictionary(item => item.Key, item => item.Value, StringComparer.Ordinal);

    // Valid inputs of the operation whose size is n; the other arguments are those of its first regression case.
    private static MathBlockValue[] Inputs(string identity, int n)
    {
        var sample = MathBlockCudaDeviceModule.GetOperation(identity).RegressionCases[0].Inputs;
        var rising = MathBlockValue.Vector(Enumerable.Range(0, n).Select(index => (float)(index + 1)), sample[0].Type.Unit);
        // n is a power of two, so the entries sum to exactly 1.
        var uniform = MathBlockValue.Vector(Enumerable.Repeat(1f / n, n), sample[0].Type.Unit);
        var points = new MathBlockPointSet(Enumerable.Range(0, n).Select(index => new MathBlockPoint(index, index % 3)));
        return identity switch
        {
            "order.majorizes@1" => [rising, rising],
            "geometry.discrete-frechet-distance@1" =>
                [MathBlockValue.PointSet(points, sample[0].Type.Unit), MathBlockValue.PointSet(points, sample[1].Type.Unit)],
            "graph.is-connected@1" =>
                [MathBlockValue.Graph(new MathBlockGraph(n, Enumerable.Range(1, n - 1).Select(index => new MathBlockGraphEdge(index - 1, index, 1f))), sample[0].Type.Unit)],
            "matrix.determinant@1" => [Matrix(n, n, (row, column) => row == column ? 1f : 0f, sample[0].Type.Unit)],
            "information.jensen-shannon@1" => [uniform, uniform],
            "path.dynamic-time-warping@1" => [rising, rising],
            "statistics.covariance-matrix@1" => [Matrix(8, n, (row, column) => ((row * 3) + column) % 5, sample[0].Type.Unit)],
            "transport.uniform-wasserstein@1" => [rising, rising, sample[2]],
            "vector.geometric-mean@1" => [rising],
            _ => throw new ArgumentOutOfRangeException(nameof(identity), identity, "No inputs for this operation.")
        };
    }

    private static MathBlockValue Matrix(int rows, int columns, Func<int, int, float> element, MathBlockUnit unit) =>
        MathBlockValue.Matrix(
            new MathBlockMatrix(rows, columns, Enumerable.Range(0, rows * columns).Select(index => element(index / columns, index % columns)).ToArray()),
            unit);
}
