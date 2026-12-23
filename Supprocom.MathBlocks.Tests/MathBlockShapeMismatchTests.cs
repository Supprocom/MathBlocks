using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies that shapes which do not fit are invalid where an empty matrix passes the type rule.</summary>
public sealed class MathBlockShapeMismatchTests
{
    /// <summary>Verifies the operations of two matrices.</summary>
    [Theory]
    [InlineData("matrix.multiply@1", 3, 0, 2, 2)]
    [InlineData("matrix.multiply@1", 0, 3, 0, 3)]
    [InlineData("transport.coupling-cost@1", 0, 0, 2, 2)]
    public void TwoMatricesThatDoNotFitAreInvalid(string identity, int rows, int columns, int otherRows, int otherColumns) =>
        Assert.False(Evaluate(identity, Matrix(rows, columns), Matrix(otherRows, otherColumns)).IsValid);

    /// <summary>Verifies the trace of a matrix that is not square.</summary>
    [Fact]
    public void TheTraceOfAMatrixThatIsNotSquareIsInvalid() =>
        Assert.False(Evaluate("matrix.trace@1", Matrix(0, 3)).IsValid);

    /// <summary>Verifies a power of a matrix that is not square.</summary>
    [Fact]
    public void APowerOfAMatrixThatIsNotSquareIsInvalid() =>
        Assert.False(Evaluate("matrix.integer-power@1", Matrix(3, 0), MathBlockValue.Scalar(0f)).IsValid);

    /// <summary>Verifies an assignment over a matrix that is not square.</summary>
    [Fact]
    public void AnAssignmentOverAMatrixThatIsNotSquareIsInvalid() =>
        Assert.False(Evaluate("transport.assignment-cost@1", Matrix(0, 3), MathBlockValue.Vector([])).IsValid);

    /// <summary>Verifies a product with a vector whose length is not the number of columns, in both evaluation forms.</summary>
    [Fact]
    public void AVectorThatDoesNotFitIsInvalid()
    {
        MathBlockValue[] inputs = [Matrix(3, 0), MathBlockValue.Vector([1f, 2f])];

        Assert.False(Evaluate("matrix.multiply-vector@1", inputs).IsValid);
        var operation = MathBlockCudaDeviceModule.GetOperation("matrix.multiply-vector@1");
        Assert.False(operation.EvaluateCoreCLR(inputs, new float[3], MathBlockDomainOptions.Default).IsValid);
    }

    /// <summary>Verifies that the assignment cost function takes a rectangular matrix with one column index per row.</summary>
    [Fact]
    public void AnAssignmentOverARectangularMatrixHasItsCost() =>
        Assert.Equal(8f, MathBlockTransport.AssignmentCost(new MathBlockMatrix(2, 3, [1f, 2f, 3f, 4f, 5f, 6f]), [1f, 2f]));

    /// <summary>Verifies an operation of two vectors beside an empty vector.</summary>
    [Fact]
    public void AnEmptyVectorBesideALongerOneIsInvalid() =>
        Assert.False(Evaluate("vector.dot@1", MathBlockValue.Vector([]), MathBlockValue.Vector([1f, 2f, 3f])).IsValid);

    /// <summary>Verifies that more values than a capacity can cover are refused, also where a shift of the count would wrap to 1.</summary>
    [Fact]
    public void TooManyValuesForACapacityAreRefused() =>
        _ = Assert.ThrowsAny<ArgumentException>(() => MathBlockAdvanced.ChoquetIntegral(new float[64], [0f]));

    /// <summary>Verifies that a missing input is reported before its length is read.</summary>
    [Fact]
    public void AMissingInputIsReportedBeforeItsLength()
    {
        float[] one = [1f];
        Action[] calls =
        [
            () => MathBlockAdvanced.Majorizes(one, null!),
            () => MathBlockStatistics.LinearSlope(null!, one),
            () => MathBlockStatistics.PearsonCorrelation(one, null!),
            () => MathBlockTransport.UniformWasserstein(null!, one, 1f)
        ];

        foreach (var call in calls)
            _ = Assert.Throws<ArgumentNullException>(call);
    }

    /// <summary>Verifies that the public functions refuse the shapes that 0.7.4 refused.</summary>
    [Fact]
    public void ThePublicFunctionsRefuseShapesThatDoNotFit()
    {
        var wide = new MathBlockMatrix(2, 3, [1f, 0f, 5f, 0f, 1f, 5f]);
        var tall = new MathBlockMatrix(3, 2, new float[6]);
        var square = new MathBlockMatrix(2, 2, new float[4]);
        float[] one = [1f];
        float[] two = [1f, 2f];
        float[] three = [1f, 2f, 3f];
        var edge = new MathBlockGraph(2, [new(0, 1, 1f)]);
        Action[] calls =
        [
            () => MathBlockLinearAlgebra.Multiply(wide, wide),
            () => MathBlockLinearAlgebra.Multiply(square, one),
            () => MathBlockLinearAlgebra.Add(wide, square),
            () => MathBlockLinearAlgebra.Subtract(wide, square),
            () => MathBlockLinearAlgebra.HadamardProduct(wide, square),
            () => MathBlockLinearAlgebra.Trace(tall),
            () => MathBlockLinearAlgebra.Determinant(tall),
            () => MathBlockLinearAlgebra.SymmetricEigenvalues(tall),
            () => MathBlockAdvanced.MatrixCommutator(wide, wide),
            () => MathBlockAdvanced.MatrixExponential(wide),
            () => MathBlockAdvanced.MatrixPower(wide, 2),
            () => MathBlockAdvanced.PerronVector(wide, 1),
            () => MathBlockAdvanced.PerronValue(wide, 1),
            () => MathBlockAdvanced.PrincipalMinors(tall),
            () => MathBlockAdvanced.SchurComplement(wide, 1),
            () => MathBlockAdvanced.StationaryDistribution(wide, 1),
            () => MathBlockAdvanced.EntropyProduction(wide, three),
            () => MathBlockAdvanced.EntropyProduction(square, one),
            () => MathBlockAdvanced.MinPlusMultiply(wide, wide),
            () => MathBlockAdvanced.MaxPlusMultiply(wide, wide),
            () => MathBlockStructure.AppendRow(square, one),
            () => MathBlockStructure.DirectedGraphFromAdjacency(wide),
            () => MathBlockTransport.MinimumAssignment(tall),
            () => MathBlockTransport.AssignmentCost(square, [0f]),
            () => MathBlockTransport.CouplingCost(wide, square),
            () => MathBlockLinearAlgebra.TrySolve(tall, three, out _),
            () => MathBlockLinearAlgebra.TrySolve(square, one, out _),
            () => MathBlockLinearAlgebra.TryInverse(tall, out _),
            () => MathBlockTransport.SinkhornCoupling(square, one, two, 1f, 1),
            () => MathBlockTransport.SinkhornCoupling(square, two, one, 1f, 1),
            () => MathBlockVectorMath.Add(three, one),
            () => MathBlockStatistics.PearsonCorrelation(three, two),
            () => MathBlockStatistics.SpearmanCorrelation(three, two),
            () => MathBlockStatistics.DistanceCorrelation(three, two),
            () => MathBlockStatistics.DistanceCorrelation(one, three),
            () => MathBlockStatistics.PopulationCovariance(three, two),
            () => MathBlockStatistics.SampleCovariance(three, two),
            () => MathBlockStatistics.LinearSlope(three, two),
            () => MathBlockStatistics.LinearIntercept(three, two),
            () => MathBlockStatistics.LinearRSquared(three, two),
            () => MathBlockStatistics.TheilSenSlope(three, two),
            () => MathBlockStatistics.WeightedPopulationVariance(three, two),
            () => MathBlockAdvanced.ChoquetIntegral(two, two),
            () => MathBlockAdvanced.McShaneExtension(two, one, one, 1f),
            () => MathBlockAdvanced.WhitneyExtension(two, one, one, 1f),
            () => MathBlockTransport.OrderedEarthMoverDistance(three, one),
            () => MathBlockTransport.WeightedWasserstein1(two, one, one, two),
            () => MathBlockTransport.WeightedWasserstein1(one, two, two, one),
            () => MathBlockGraphMath.HodgeResidualNorm(edge, one),
            () => MathBlockGraphMath.Conductance(edge, [true])
        ];

        // The exception is that of the guard, of the bounds check that refuses, or of the graph the entries name.
        for (var index = 0; index < calls.Length; index++)
        {
            var refusal = Record.Exception(calls[index]);
            Assert.True(refusal is ArgumentException or IndexOutOfRangeException or InvalidDataException, $"call {index}: {refusal?.GetType().Name ?? "no exception"}");
        }
    }

    /// <summary>Verifies that the public functions return for the shapes that 0.7.4 returned for.</summary>
    [Fact]
    public void ThePublicFunctionsAcceptWhatTheEarlierReleaseAccepted()
    {
        var wide = new MathBlockMatrix(2, 3, [1f, 0f, 5f, 0f, 1f, 5f]);
        var square = new MathBlockMatrix(2, 2, [1f, 0f, 0f, 1f]);
        float[] one = [1f];
        float[] two = [1f, 2f];
        float[] three = [1f, 2f, 9f];

        Assert.Equal(new[] { 1f, 2f }, MathBlockLinearAlgebra.Multiply(square, three));
        Assert.Equal(2f, MathBlockLinearAlgebra.Trace(wide));
        Assert.True(MathBlockLinearAlgebra.TrySolve(wide, three, out var solution));
        Assert.Equal(two, solution);
        Assert.Equal(3, MathBlockStructure.AppendRow(square, three).Rows);
        Assert.Equal(square.ToArray(), MathBlockAdvanced.MatrixPower(wide, 0).ToArray());

        // A longer second argument: its mean, and in a correlation its variance, is that of all of it.
        Assert.Equal(0.25f, MathBlockStatistics.PopulationCovariance(two, three));
        Assert.Equal(0.5f, MathBlockStatistics.SampleCovariance(two, three));
        Assert.Equal(1f, MathBlockStatistics.LinearSlope(two, three));
        Assert.Equal(2.5f, MathBlockStatistics.LinearIntercept(two, three));
        Assert.Equal(0.140488f, MathBlockStatistics.PearsonCorrelation(two, three), 5);
        Assert.Equal(1f, MathBlockStatistics.TheilSenSlope(two, three));
        Assert.True(float.IsNaN(MathBlockStatistics.TheilSenSlope([float.NaN, 1f], [])));

        Assert.Equal(0f, MathBlockTransport.OrderedEarthMoverDistance(one, three));
        Assert.Equal(1f, MathBlockTransport.WeightedWasserstein1(two, one, [3f], [0.5f]));
        Assert.Equal(1f, MathBlockAdvanced.ChoquetIntegral(one, [0f, 1f, 9f]));
        Assert.Equal(one, MathBlockAdvanced.McShaneExtension(one, three, one, 1f));
        Assert.Equal(one, MathBlockAdvanced.WhitneyExtension(one, three, one, 1f));
        Assert.Equal(0f, MathBlockGraphMath.HodgeResidualNorm(new MathBlockGraph(2, []), three));
    }

    /// <summary>Verifies that an operation refuses a longer argument that its public function accepts.</summary>
    [Fact]
    public void AnOperationRefusesALongerCapacity() =>
        Assert.False(Evaluate(
            "capacity.choquet-integral@1",
            MathBlockValue.Vector([1f, 2f]),
            MathBlockValue.Vector([0f, 0.4f, 0.6f, 1f, 9f])).IsValid);

    /// <summary>Verifies that the extra values of a longer second argument are ignored.</summary>
    [Fact]
    public void TheExtraValuesOfALongerSecondArgumentAreIgnored()
    {
        float[] three = [1f, 2f, 3f];

        Assert.Equal(new[] { 2f }, MathBlockVectorMath.Add([1f], three));
        Assert.Equal(new[] { true }, MathBlockVectorMath.Equal([1f], three));
        Assert.Equal(new[] { 1f }, MathBlockVectorMath.Select([true], three, [1f]));
        Assert.Equal(1f, MathBlockVectorMath.Dot([1f], three));
        Assert.Equal(0f, MathBlockProbability.TotalVariationDistance([1f], three));
        Assert.Equal(1f, MathBlockProbability.BhattacharyyaCoefficient([1f], three));
    }

    private static MathBlockValue Matrix(int rows, int columns) =>
        MathBlockValue.Matrix(MathBlockLinearAlgebra.OuterProduct(new float[rows], new float[columns]));

    private static MathBlockValue Evaluate(string identity, params MathBlockValue[] values)
    {
        var contract = MathBlockCudaDeviceModule.GetOperation(identity);
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var inputs = new Dictionary<string, MathBlockValue>(StringComparer.Ordinal);
        var nodes = new int[values.Length];
        for (var index = 0; index < values.Length; index++)
        {
            var name = index == 0 ? "first" : "second";
            inputs.Add(name, values[index]);
            nodes[index] = builder.Input(name, values[index].Type);
        }

        _ = builder.Output("result", builder.Apply(contract.Identifier, contract.Version, nodes));
        return builder.Build().Evaluate(inputs)["result"];
    }
}
