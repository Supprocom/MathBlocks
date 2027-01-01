namespace Supprocom.MathBlocks.Tests;

/// <summary>Contains the CoreCLR tests of the incomplete-beta and Jacobi non-convergence options, policies and counters.</summary>
public sealed class MathBlockNonConvergenceTests
{
    private const float Large = 1e6f;

    private static MathBlockProgram Program(string identifier, params MathBlockType[] inputTypes)
    {
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var inputs = inputTypes.Select((type, index) => builder.Input($"input{index}", type)).ToArray();
        return builder.Output("result", builder.Apply(identifier, 1, inputs)).Build();
    }

    private static Dictionary<string, MathBlockValue> Named(params MathBlockValue[] values) =>
        values.Select((value, index) => (Name: $"input{index}", Value: value)).ToDictionary(item => item.Name, item => item.Value, StringComparer.Ordinal);

    /// <summary>Verifies the incomplete beta function counts no evaluation and gives the same value under every incomplete-beta option.</summary>
    [Theory]
    [InlineData("elementwise")]
    [InlineData("scalar")]
    public void TheIncompleteBetaDoesNotReadTheConvergenceOptions(string form)
    {
        var scalar = string.Equals(form, "scalar", StringComparison.Ordinal);
        var program = scalar
            ? Program("special.regularized-incomplete-beta", MathBlockType.Scalar(), MathBlockType.Scalar(), MathBlockType.Scalar())
            : Program("elementwise.special.regularized-incomplete-beta", MathBlockType.Vector(length: 1), MathBlockType.Scalar(), MathBlockType.Scalar(), MathBlockType.Scalar());
        var x = scalar ? MathBlockValue.Scalar(0.5f) : MathBlockValue.Vector([0.5f]);
        MathBlockValue[] values = scalar
            ? [x, MathBlockValue.Scalar(Large), MathBlockValue.Scalar(Large)]
            : [x, MathBlockValue.Scalar(Large), MathBlockValue.Scalar(Large), MathBlockValue.Scalar(-1f)];
        MathBlockDomainOptions[] optionSets =
        [
            MathBlockDomainOptions.Default,
            new MathBlockDomainOptions { IncompleteBetaMaximumIterations = 1, IncompleteBetaTolerance = 0f, IncompleteBetaNonConvergence = MathBlockNonConvergencePolicy.Invalid }
        ];

        foreach (var options in optionSets)
        {
            var result = MathBlocksCoreCLRWorker.Create(options).ExecuteWithDiagnostics(program, Named(values));

            Assert.Empty(result.NonConvergedEvaluations);
            Assert.True(result.Outputs["result"].IsValid);
        }
    }

    private static MathBlockMatrix Dense(int size)
    {
        var values = new float[size * size];
        for (var row = 0; row < size; row++)
        {
            for (var column = row; column < size; column++)
            {
                var value = MathF.Sin(1f + row * 7 + column * 3) + 2f;
                values[row * size + column] = value;
                values[column * size + row] = value;
            }
        }

        return new MathBlockMatrix(size, size, values);
    }

    private static MathBlockExecutionResult Jacobi(string identifier, MathBlockMatrix matrix, MathBlockDomainOptions options)
    {
        var scalar = string.Equals(identifier, "matrix.spectral-norm", StringComparison.Ordinal);
        var program = scalar
            ? Program(identifier, MathBlockType.Matrix(rows: matrix.Rows, columns: matrix.Columns), MathBlockType.Scalar())
            : Program(identifier, MathBlockType.Matrix(rows: matrix.Rows, columns: matrix.Columns));
        var inputs = scalar
            ? Named(MathBlockValue.Matrix(matrix), MathBlockValue.Scalar(10f))
            : Named(MathBlockValue.Matrix(matrix));
        return MathBlocksCoreCLRWorker.Create(options).ExecuteWithDiagnostics(program, inputs);
    }

    /// <summary>Verifies a Jacobi sweep that ends at its rotation budget with off-diagonal entries left is counted per operation.</summary>
    [Theory]
    [InlineData("matrix.symmetric-eigenvalues")]
    [InlineData("matrix.largest-symmetric-eigenvalue")]
    [InlineData("matrix.smallest-symmetric-eigenvalue")]
    [InlineData("matrix.spectral-norm")]
    public void JacobiCountsTheEvaluationThatEndsAtItsBudget(string identifier)
    {
        var estimate = Jacobi(identifier, Dense(6), new MathBlockDomainOptions { JacobiRotationMultiplier = 1 });
        var invalid = Jacobi(
            identifier,
            Dense(6),
            new MathBlockDomainOptions { JacobiRotationMultiplier = 1, JacobiNonConvergence = MathBlockNonConvergencePolicy.Invalid });

        Assert.True(estimate.Outputs["result"].IsValid);
        Assert.Equal(1L, Assert.Single(estimate.NonConvergedEvaluations, pair => string.Equals(pair.Key, identifier + "@1", StringComparison.Ordinal)).Value);
        Assert.False(invalid.Outputs["result"].IsValid);
        Assert.Equal(1L, Assert.Single(invalid.NonConvergedEvaluations, pair => string.Equals(pair.Key, identifier + "@1", StringComparison.Ordinal)).Value);
    }

    /// <summary>Verifies a matrix one rotation diagonalizes converges within the budget of one rotation per entry.</summary>
    [Fact]
    public void JacobiDoesNotCountAnEvaluationThatConverges()
    {
        var result = Jacobi("matrix.symmetric-eigenvalues", new MathBlockMatrix(2, 2, [2f, 1f, 1f, 2f]), new MathBlockDomainOptions { JacobiRotationMultiplier = 1 });

        Assert.Empty(result.NonConvergedEvaluations);
        Assert.Equal([1f, 3f], result.Outputs["result"].AsVector().Select(value => MathF.Round(value, 5, MidpointRounding.ToEven)).ToArray());
    }

    /// <summary>Verifies the rotation budget is the multiplier times n times n, in 64 bits: a larger multiplier converges the matrix a small one does not.</summary>
    [Fact]
    public void ALargerRotationMultiplierConverges()
    {
        var small = Jacobi("matrix.symmetric-eigenvalues", Dense(6), new MathBlockDomainOptions { JacobiRotationMultiplier = 1 });
        var large = Jacobi("matrix.symmetric-eigenvalues", Dense(6), new MathBlockDomainOptions { JacobiRotationMultiplier = 1_000_000 });

        Assert.NotEmpty(small.NonConvergedEvaluations);
        Assert.Empty(large.NonConvergedEvaluations);
        Assert.True(large.Outputs["result"].IsValid);
    }

    /// <summary>Verifies the algebraic connectivity of a graph counts under its own identity.</summary>
    [Fact]
    public void TheAlgebraicConnectivityCountsItsJacobiEvaluation()
    {
        var edges = new List<MathBlockGraphEdge>();
        for (var from = 0; from < 6; from++)
        {
            for (var to = from + 1; to < 6; to++)
                edges.Add(new(from, to, 1f + (from * 7 + to * 3) % 5));
        }

        var program = Program("graph.algebraic-connectivity", MathBlockType.Graph());
        var graph = Named(MathBlockValue.Graph(new MathBlockGraph(6, edges)));

        var estimate = MathBlocksCoreCLRWorker.Create(new MathBlockDomainOptions { JacobiRotationMultiplier = 1 }).ExecuteWithDiagnostics(program, graph);
        var invalid = MathBlocksCoreCLRWorker.Create(new MathBlockDomainOptions { JacobiRotationMultiplier = 1, JacobiNonConvergence = MathBlockNonConvergencePolicy.Invalid }).ExecuteWithDiagnostics(program, graph);

        Assert.Equal(1L, estimate.NonConvergedEvaluations["graph.algebraic-connectivity@1"]);
        Assert.True(estimate.Outputs["result"].IsValid);
        Assert.False(invalid.Outputs["result"].IsValid);
    }

    /// <summary>Verifies an execution without a non-converged evaluation reports an empty dictionary, and the shared worker counts under the defaults.</summary>
    [Fact]
    public void ADefaultExecutionWithoutNonConvergenceReportsNothing()
    {
        var program = Program("special.regularized-incomplete-beta", MathBlockType.Scalar(), MathBlockType.Scalar(), MathBlockType.Scalar());

        var result = MathBlocksCoreCLRWorker.Shared.ExecuteWithDiagnostics(
            program,
            Named(MathBlockValue.Scalar(0.5f), MathBlockValue.Scalar(2f), MathBlockValue.Scalar(3f)));

        Assert.Empty(result.NonConvergedEvaluations);
        Assert.True(result.Outputs["result"].IsValid);
    }
}
