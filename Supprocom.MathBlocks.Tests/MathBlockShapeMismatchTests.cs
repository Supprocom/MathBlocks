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
            () => MathBlockTransport.AssignmentCost(wide, [0f, 1f]),
            () => MathBlockTransport.AssignmentCost(square, three),
            () => MathBlockTransport.CouplingCost(wide, square)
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
