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

    /// <summary>Verifies that the public functions refuse shapes that do not fit.</summary>
    [Fact]
    public void ThePublicFunctionsRefuseShapesThatDoNotFit()
    {
        var wide = new MathBlockMatrix(2, 3, new float[6]);
        var square = new MathBlockMatrix(2, 2, new float[4]);
        float[] three = [1f, 2f, 3f];
        Action[] calls =
        [
            () => MathBlockLinearAlgebra.Multiply(wide, wide),
            () => MathBlockLinearAlgebra.Multiply(square, three),
            () => MathBlockLinearAlgebra.Add(wide, square),
            () => MathBlockLinearAlgebra.Subtract(wide, square),
            () => MathBlockLinearAlgebra.HadamardProduct(wide, square),
            () => MathBlockLinearAlgebra.Trace(wide),
            () => MathBlockLinearAlgebra.Determinant(wide),
            () => MathBlockLinearAlgebra.SymmetricEigenvalues(wide),
            () => MathBlockAdvanced.MatrixCommutator(wide, wide),
            () => MathBlockAdvanced.MatrixExponential(wide),
            () => MathBlockAdvanced.MatrixPower(wide, 0),
            () => MathBlockAdvanced.PerronVector(wide, 1),
            () => MathBlockAdvanced.PerronValue(wide, 1),
            () => MathBlockAdvanced.PrincipalMinors(wide),
            () => MathBlockAdvanced.SchurComplement(wide, 1),
            () => MathBlockAdvanced.StationaryDistribution(wide, 1),
            () => MathBlockAdvanced.EntropyProduction(wide, three),
            () => MathBlockAdvanced.EntropyProduction(square, three),
            () => MathBlockAdvanced.MinPlusMultiply(wide, wide),
            () => MathBlockAdvanced.MaxPlusMultiply(wide, wide),
            () => MathBlockStructure.AppendRow(square, three),
            () => MathBlockStructure.DirectedGraphFromAdjacency(wide),
            () => MathBlockTransport.MinimumAssignment(wide),
            () => MathBlockTransport.AssignmentCost(square, three),
            () => MathBlockTransport.CouplingCost(wide, square),
            () => MathBlockLinearAlgebra.TrySolve(wide, [1f, 2f], out _),
            () => MathBlockLinearAlgebra.TryInverse(wide, out _),
            () => MathBlockTransport.SinkhornCoupling(square, three, [0.5f, 0.5f], 1f, 1),
            () => MathBlockTransport.SinkhornCoupling(square, [0.5f, 0.5f], three, 1f, 1),
            () => MathBlockVectorMath.Add(three, [1f]),
            () => MathBlockVectorMath.Subtract([1f], three),
            () => MathBlockVectorMath.Multiply([1f], three),
            () => MathBlockVectorMath.Divide([1f], three),
            () => MathBlockVectorMath.Equal([1f], three),
            () => MathBlockVectorMath.LessThan([1f], three),
            () => MathBlockVectorMath.GreaterThan([1f], three),
            () => MathBlockVectorMath.Dot([1f], three),
            () => MathBlockVectorMath.Select([true], three, [1f]),
            () => MathBlockVectorMath.Select([true], [1f], three),
            () => MathBlockStructure.StackRows([1f], three),
            () => MathBlockStructure.ComplexVector([1f], three),
            () => MathBlockStatistics.PearsonCorrelation([1f], three),
            () => MathBlockStatistics.SpearmanCorrelation([1f], three),
            () => MathBlockStatistics.KendallTauB([1f], three),
            () => MathBlockStatistics.DistanceCorrelation([1f], three),
            () => MathBlockStatistics.PopulationCovariance([1f], three),
            () => MathBlockStatistics.SampleCovariance([1f], three),
            () => MathBlockStatistics.LinearSlope([1f], three),
            () => MathBlockStatistics.LinearIntercept([1f], three),
            () => MathBlockStatistics.LinearRSquared([1f], three),
            () => MathBlockStatistics.TheilSenSlope([1f], three),
            () => MathBlockStatistics.WeightedMean([1f], three),
            () => MathBlockStatistics.WeightedPopulationVariance([1f], three),
            () => MathBlockProbability.BhattacharyyaCoefficient([1f], three),
            () => MathBlockProbability.CrossEntropy([1f], three),
            () => MathBlockProbability.HellingerDistance([1f], three),
            () => MathBlockProbability.JensenShannonDivergence([1f], three),
            () => MathBlockProbability.KullbackLeiblerDivergence([1f], three),
            () => MathBlockProbability.TotalVariationDistance([1f], three),
            () => MathBlockAdvanced.FisherRaoDistance([1f], three),
            () => MathBlockAdvanced.HilbertProjectiveDistance([1f], three),
            () => MathBlockAdvanced.Majorizes([1f], three),
            () => MathBlockAdvanced.ChoquetIntegral([1f], three),
            () => MathBlockAdvanced.McShaneExtension([1f], three, [1f], 1f),
            () => MathBlockAdvanced.WhitneyExtension([1f], three, [1f], 1f),
            () => MathBlockAdvanced.PickMatrix([default], [default, default]),
            () => MathBlockAdvanced.ProductLimitSurvival([1f], three),
            () => MathBlockTransport.OrderedEarthMoverDistance([1f], three),
            () => MathBlockTransport.UniformWasserstein([1f], three, 1f),
            () => MathBlockTransport.WeightedWasserstein1([1f], three, [1f], [1f]),
            () => MathBlockTransport.WeightedWasserstein1([1f], [1f], [1f], three),
            () => MathBlockGraphMath.HodgeResidualNorm(new MathBlockGraph(2, []), three),
            () => MathBlockGraphMath.Conductance(new MathBlockGraph(2, []), [true])
        ];

        foreach (var call in calls)
            _ = Assert.ThrowsAny<ArgumentException>(call);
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
