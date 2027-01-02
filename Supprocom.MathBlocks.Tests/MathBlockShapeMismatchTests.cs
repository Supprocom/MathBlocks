using System.Globalization;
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

    /// <summary>Verifies that assignment cost refuses a rectangular matrix and computes the cost for a square matrix.</summary>
    [Fact]
    public void AnAssignmentOverARectangularMatrixHasItsCost()
    {
        AssertRefused(
            "transport.assignment-cost@1",
            MathBlockValue.Matrix(new MathBlockMatrix(2, 3, [1f, 2f, 3f, 4f, 5f, 6f])),
            MathBlockValue.Vector([1f, 2f]));
        Assert.Equal(
            6f,
            Evaluate(
                "transport.assignment-cost@1",
                MathBlockValue.Matrix(new MathBlockMatrix(2, 2, [1f, 2f, 4f, 5f])),
                MathBlockValue.Vector([1f, 0f])).AsScalar());
    }

    /// <summary>Verifies an operation of two vectors beside an empty vector.</summary>
    [Fact]
    public void AnEmptyVectorBesideALongerOneIsInvalid() =>
        Assert.False(Evaluate("vector.dot@1", MathBlockValue.Vector([]), MathBlockValue.Vector([1f, 2f, 3f])).IsValid);

    /// <summary>Verifies that more values than a capacity can cover are refused, also where a shift of the count would wrap to 1.</summary>
    [Fact]
    public void TooManyValuesForACapacityAreRefused() =>
        AssertRefused("capacity.choquet-integral@1", MathBlockValue.Vector(new float[64]), MathBlockValue.Vector([0f]));

    /// <summary>Verifies that a missing input list is reported before any element is read.</summary>
    [Fact]
    public void AMissingInputIsReportedBeforeItsLength()
    {
        string[] identifiers =
        [
            "order.majorizes",
            "statistics.linear-slope",
            "statistics.pearson-correlation",
            "transport.uniform-wasserstein"
        ];

        foreach (var identifier in identifiers)
        {
            var operation = MathBlockCatalog.Standard.Get(identifier);
            _ = Assert.Throws<ArgumentNullException>(() => operation.Evaluate((IReadOnlyList<MathBlockValue>)null!));
        }
    }

    /// <summary>Verifies that the catalog operations refuse shapes that do not fit.</summary>
    [Fact]
    public void ThePublicFunctionsRefuseShapesThatDoNotFit()
    {
        var wide = MathBlockValue.Matrix(new MathBlockMatrix(2, 3, [1f, 0f, 5f, 0f, 1f, 5f]));
        var tall = MathBlockValue.Matrix(new MathBlockMatrix(3, 2, new float[6]));
        var square = MathBlockValue.Matrix(new MathBlockMatrix(2, 2, new float[4]));
        var one = MathBlockValue.Vector([1f]);
        var two = MathBlockValue.Vector([1f, 2f]);
        var three = MathBlockValue.Vector([1f, 2f, 3f]);
        var edge = MathBlockValue.Graph(new MathBlockGraph(2, [new(0, 1, 1f)]));
        var sOne = MathBlockValue.Scalar(1f);
        var sTwo = MathBlockValue.Scalar(2f);
        (string Identity, MathBlockValue[] Inputs)[] cases =
        [
            ("matrix.multiply@1", [wide, wide]),
            ("matrix.multiply-vector@1", [square, one]),
            ("matrix.add@1", [wide, square]),
            ("matrix.subtract@1", [wide, square]),
            ("matrix.hadamard-product@1", [wide, square]),
            ("matrix.trace@1", [tall]),
            ("matrix.determinant@1", [tall]),
            ("matrix.symmetric-eigenvalues@1", [tall]),
            ("matrix.commutator@1", [wide, wide]),
            ("matrix.exponential@1", [wide]),
            ("matrix.integer-power@1", [wide, sTwo]),
            ("matrix.perron-vector@1", [wide, sOne]),
            ("matrix.perron-value@1", [wide, sOne]),
            ("matrix.principal-minors@1", [tall]),
            ("matrix.schur-complement@1", [wide, sOne]),
            ("markov.stationary-distribution@1", [wide, sOne]),
            ("markov.entropy-production@1", [wide, three]),
            ("markov.entropy-production@1", [square, one]),
            ("tropical.min-plus-multiply@1", [wide, wide]),
            ("tropical.max-plus-multiply@1", [wide, wide]),
            ("matrix.append-row@1", [square, one]),
            ("graph.from-directed-adjacency@1", [wide]),
            ("transport.minimum-assignment@2", [tall]),
            ("transport.assignment-cost@1", [square, MathBlockValue.Vector([0f])]),
            ("transport.coupling-cost@1", [wide, square]),
            ("matrix.solve@1", [tall, three]),
            ("matrix.solve@1", [square, one]),
            ("matrix.inverse@1", [tall]),
            ("transport.sinkhorn-coupling@1", [square, one, two, sOne, sOne]),
            ("transport.sinkhorn-coupling@1", [square, two, one, sOne, sOne]),
            ("vector.add@1", [three, one]),
            ("statistics.pearson-correlation@1", [three, two]),
            ("statistics.spearman-correlation@1", [three, two]),
            ("statistics.distance-correlation@1", [three, two]),
            ("statistics.distance-correlation@1", [one, three]),
            ("statistics.population-covariance@1", [three, two]),
            ("statistics.sample-covariance@1", [three, two]),
            ("statistics.linear-slope@1", [three, two]),
            ("statistics.linear-intercept@1", [three, two]),
            ("statistics.linear-r-squared@1", [three, two]),
            ("statistics.theil-sen-slope@1", [three, two]),
            ("statistics.weighted-population-variance@1", [three, two]),
            ("capacity.choquet-integral@1", [two, two]),
            ("extension.mcshane@1", [two, one, one, sOne]),
            ("extension.whitney@1", [two, one, one, sOne]),
            ("transport.ordered-earth-mover@1", [three, one]),
            ("transport.weighted-wasserstein-1@1", [two, one, one, two]),
            ("transport.weighted-wasserstein-1@1", [one, two, two, one]),
            ("graph.hodge-residual-norm@1", [edge, one]),
            ("graph.conductance@1", [edge, MathBlockValue.BooleanVector([true])])
        ];

        foreach (var (identity, inputs) in cases)
            AssertRefused(identity, inputs);
    }

    /// <summary>Verifies that catalog operations strictly refuse mismatched lengths and accept matching shapes.</summary>
    [Fact]
    public void ThePublicFunctionsAcceptWhatTheEarlierReleaseAccepted()
    {
        var wide = MathBlockValue.Matrix(new MathBlockMatrix(2, 3, [1f, 0f, 5f, 0f, 1f, 5f]));
        var square = MathBlockValue.Matrix(new MathBlockMatrix(2, 2, [1f, 0f, 0f, 1f]));
        var one = MathBlockValue.Vector([1f]);
        var two = MathBlockValue.Vector([1f, 2f]);
        var three = MathBlockValue.Vector([1f, 2f, 9f]);
        var sOne = MathBlockValue.Scalar(1f);

        (string Identity, MathBlockValue[] Inputs)[] refused =
        [
            ("matrix.multiply-vector@1", [square, three]),
            ("matrix.trace@1", [wide]),
            ("matrix.solve@1", [wide, three]),
            ("matrix.append-row@1", [square, three]),
            ("matrix.integer-power@1", [wide, MathBlockValue.Scalar(0f)]),
            ("statistics.population-covariance@1", [two, three]),
            ("statistics.sample-covariance@1", [two, three]),
            ("statistics.linear-slope@1", [two, three]),
            ("statistics.linear-intercept@1", [two, three]),
            ("statistics.pearson-correlation@1", [two, three]),
            ("statistics.theil-sen-slope@1", [two, three]),
            ("statistics.theil-sen-slope@1", [two, MathBlockValue.Vector([])]),
            ("statistics.theil-sen-slope@1", [MathBlockValue.Invalid(MathBlockType.Vector(), "non-finite"), MathBlockValue.Vector([])]),
            ("transport.ordered-earth-mover@1", [one, three]),
            ("transport.weighted-wasserstein-1@1", [two, one, MathBlockValue.Vector([3f]), MathBlockValue.Vector([0.5f])]),
            ("capacity.choquet-integral@1", [one, MathBlockValue.Vector([0f, 1f, 9f])]),
            ("extension.mcshane@1", [one, three, one, sOne]),
            ("extension.whitney@1", [one, three, one, sOne]),
            ("graph.hodge-residual-norm@1", [MathBlockValue.Graph(new MathBlockGraph(2, [])), three])
        ];
        foreach (var (identity, inputs) in refused)
            AssertRefused(identity, inputs);
        _ = Assert.Throws<ArgumentException>(() => MathBlockValue.Vector([float.NaN, 1f]));

        Assert.Equal([1f, 2f], Evaluate("matrix.multiply-vector@1", square, two).AsVector().ToArray());
        Assert.Equal(2f, Evaluate("matrix.trace@1", square).AsScalar());
        Assert.Equal(3, Evaluate("matrix.append-row@1", square, two).AsMatrix().Rows);
        Assert.Equal(0f, Evaluate("graph.hodge-residual-norm@1", MathBlockValue.Graph(new MathBlockGraph(2, [])), two).AsScalar());
    }

    /// <summary>Verifies that an operation refuses a longer capacity vector.</summary>
    [Fact]
    public void AnOperationRefusesALongerCapacity() =>
        Assert.False(Evaluate(
            "capacity.choquet-integral@1",
            MathBlockValue.Vector([1f, 2f]),
            MathBlockValue.Vector([0f, 0.4f, 0.6f, 1f, 9f])).IsValid);

    /// <summary>Verifies that catalog operations refuse a longer second vector and evaluate matching lengths.</summary>
    [Fact]
    public void TheExtraValuesOfALongerSecondArgumentAreIgnored()
    {
        var one = MathBlockValue.Vector([1f]);
        var three = MathBlockValue.Vector([1f, 2f, 3f]);
        var flag = MathBlockValue.BooleanVector([true]);

        AssertRefused("vector.add@1", one, three);
        AssertRefused("vector.equal@1", one, three);
        AssertRefused("vector.select@1", flag, three, one);
        AssertRefused("vector.dot@1", one, three);
        AssertRefused("information.total-variation-distance@1", one, three);
        AssertRefused("information.bhattacharyya-coefficient@1", one, three);

        Assert.Equal([2f], Evaluate("vector.add@1", one, one).AsVector().ToArray());
        Assert.Equal([true], Evaluate("vector.equal@1", one, one).AsBooleanVector().ToArray());
        Assert.Equal([1f], Evaluate("vector.select@1", flag, one, MathBlockValue.Vector([2f])).AsVector().ToArray());
        Assert.Equal(1f, Evaluate("vector.dot@1", one, one).AsScalar());
        Assert.Equal(0f, Evaluate("information.total-variation-distance@1", one, one).AsScalar());
        Assert.Equal(1f, Evaluate("information.bhattacharyya-coefficient@1", one, one).AsScalar());
    }

    private static void AssertRefused(string identity, params MathBlockValue[] values)
    {
        var contract = MathBlockCudaDeviceModule.GetOperation(identity);
        var operation = MathBlockCatalog.Standard.Get(contract.Identifier, contract.Version);
        var result = default(MathBlockValue);
        var refusal = Record.Exception(() => result = operation.Evaluate(values));
        if (refusal is null)
            Assert.False(result.IsValid, $"{identity}: expected refusal but got valid {result.Type}.");
        else
            Assert.True(refusal is InvalidOperationException or ArgumentException, $"{identity}: unexpected {refusal.GetType().Name}.");
    }

    private static MathBlockValue Matrix(int rows, int columns) =>
        MathBlockCatalog.Standard.Get("matrix.outer-product").Evaluate([
            MathBlockValue.Vector(new float[rows]),
            MathBlockValue.Vector(new float[columns])]);

    private static MathBlockValue Evaluate(string identity, params MathBlockValue[] values)
    {
        var contract = MathBlockCudaDeviceModule.GetOperation(identity);
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var inputs = new Dictionary<string, MathBlockValue>(StringComparer.Ordinal);
        var nodes = new int[values.Length];
        for (var index = 0; index < values.Length; index++)
        {
            var name = string.Create(CultureInfo.InvariantCulture, $"input{index}");
            inputs.Add(name, values[index]);
            nodes[index] = builder.Input(name, values[index].Type);
        }

        _ = builder.Output("result", builder.Apply(contract.Identifier, contract.Version, nodes));
        return builder.Build().Evaluate(inputs)["result"];
    }
}
