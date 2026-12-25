using System.Globalization;
using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests.Proof;

/// <summary>
/// Operations whose inputs are empty, or of different lengths one of which is empty, on CUDA and on CoreCLR. The CoreCLR side is the registered block evaluated as a program, so the type rules
/// apply: a pair such as 2 against 4 elements is refused when the program is built, and an empty vector passes the type rule against any length. For every pair of lengths (0,0), (0,n), (n,0),
/// (2,4) and (4,2) the validity and the bits of CUDA equal those of CoreCLR; where CoreCLR is valid, planning for the same inputs succeeds.
/// </summary>
[Collection("CudaCard")]
public sealed class EmptyInputPairsTests
{
    private static readonly (int First, int Second)[] Pairs = [(0, 0), (0, 3), (3, 0), (2, 4), (4, 2)];

    private static readonly string[] OneVector =
    [
        "vector.arg-maximum@1", "vector.arg-minimum@1", "vector.standardize@1", "shape.is-completely-monotone@1",
        "path.turning-point-count@1", "path.zero-crossing-count@1"
    ];

    private static readonly string[] TwoVectors =
    [
        "vector.dot@1", "statistics.weighted-mean@1", "statistics.weighted-population-variance@1", "order.majorizes@1",
        "matrix.outer-product@1", "matrix.stack-rows@1", "vector.concatenate@1"
    ];

    private static readonly string[] OneGraph =
    [
        "graph.algebraic-connectivity@1", "graph.connected-component-count@1", "graph.degree@1", "graph.is-connected@1",
        "graph.minimum-spanning-forest@1", "graph.page-rank@1", "graph.to-directed-adjacency@1", "graph.triangle-count@1",
        "graph.undirected-adjacency-matrix@1", "graph.undirected-laplacian@1", "graph.weighted-degree@1"
    ];

    private static readonly (int Rows, int Columns)[] EmptyShapes = [(0, 0), (0, 3), (3, 0)];

    private static readonly string[] OneMatrix =
    [
        "matrix.column-sums@1", "matrix.row-sums@1", "matrix.diagonal@1", "matrix.flatten@1", "matrix.frobenius-norm@1", "matrix.gram@1",
        "matrix.transpose@1", "matrix.trace@1", "matrix.determinant@1", "matrix.exponential@1", "matrix.inverse@1", "matrix.is-positive-definite@1",
        "matrix.is-symmetric@1", "matrix.is-totally-nonnegative@1", "matrix.maximal-minors@1", "matrix.principal-minors@1", "matrix.rank@1",
        "matrix.symmetric-eigenvalues@1", "matrix.smallest-symmetric-eigenvalue@1", "matrix.largest-symmetric-eigenvalue@1",
        "transport.minimum-assignment@1", "path.signature-level-one@1", "path.signature-level-two@1", "path.signature-level-three@1",
        "statistics.covariance-matrix@1", "information.mutual-information@1", "point-set.from-matrix@1", "graph.from-directed-adjacency@1"
    ];

    private static readonly string[] TwoEqualMatrices = ["matrix.add@1", "matrix.subtract@1", "matrix.hadamard-product@1", "matrix.commutator@1"];

    private static readonly string[] MatrixProducts = ["matrix.multiply@1", "tropical.max-plus-multiply@1", "tropical.min-plus-multiply@1"];

    private static readonly string[] MatrixAndVector =
    [
        "matrix.append-row@1", "matrix.multiply-vector@1", "matrix.solve@1", "transport.assignment-cost@1", "markov.entropy-production@1"
    ];

    private static readonly string[] MatrixAndScalar =
    [
        "matrix.column@1", "matrix.row@1", "matrix.scale@1", "matrix.integer-power@1", "matrix.perron-value@1", "matrix.perron-vector@1",
        "matrix.spectral-norm@1", "markov.stationary-distribution@1"
    ];

    /// <summary>One vector of 0 or 3 elements.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void OneVectorOperationsAgreeOnAnEmptyVector()
    {
        var failures = new List<string>();
        foreach (var identity in OneVector)
        {
            foreach (var length in new[] { 0, 3 })
                Check(identity, [Vector(identity, 0, length)], failures);
        }

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures));
    }

    /// <summary>Two vectors of the lengths (0,0), (0,3), (3,0), (2,4) and (4,2).</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void TwoVectorOperationsAgreeOnEmptyAndMismatchedPairs()
    {
        var failures = new List<string>();
        foreach (var identity in TwoVectors)
        {
            foreach (var (first, second) in Pairs)
                Check(identity, [Vector(identity, 0, first), Vector(identity, 1, second)], failures);
        }

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures));
    }

    /// <summary>A graph without vertices, and without edges, with every other argument as in the regression case.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void GraphOperationsAgreeOnAnEmptyGraph()
    {
        var failures = new List<string>();
        foreach (var identity in OneGraph)
        {
            var inputs = MathBlockCudaDeviceModule.GetOperation(identity).RegressionCases[0].Inputs.ToArray();
            inputs[0] = MathBlockValue.Graph(new MathBlockGraph(0, []), inputs[0].Type.Unit);
            Check(identity, inputs, failures);
        }

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures));
    }

    /// <summary>The graph and the vector of hodge-residual-norm: vertices, with and without edges, against vectors of 0, 2 and the vertex count.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void HodgeResidualNormAgreesOnEmptyAndMismatchedPairs()
    {
        var failures = new List<string>();
        MathBlockGraphEdge[] edges = [new(0, 1, 1f), new(1, 2, 2f)];
        foreach (var vertices in new[] { 0, 3, 5 })
        {
            foreach (var withEdges in new[] { false, true })
            {
                if (vertices < 3 && withEdges)
                    continue;
                foreach (var length in new[] { 0, 2, 3, 4 })
                {
                    var graph = MathBlockValue.Graph(new MathBlockGraph(vertices, withEdges ? edges : []));
                    var vector = MathBlockValue.Vector(Enumerable.Range(0, length).Select(index => (float)(index * index)));
                    Check("graph.hodge-residual-norm@1", [graph, vector], failures);
                }
            }
        }

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures));
    }

    /// <summary>One vertex with two self-loops, and the regression graph: the potential is 0 for one vertex.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void HodgePotentialAgreesOnOneVertex()
    {
        var failures = new List<string>();
        Check("graph.hodge-potential@1", [MathBlockValue.Graph(new MathBlockGraph(1, [new(0, 0, 1f), new(0, 0, 2f)]))], failures);
        Check("graph.hodge-potential@1", [MathBlockValue.Graph(new MathBlockGraph(1, []))], failures);
        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures));
    }

    /// <summary>Every operation that takes a matrix, on the shapes 0 x 0, 0 x 3 and 3 x 0.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void MatrixOperationsAgreeOnAnEmptyMatrix()
    {
        var failures = new List<string>();
        foreach (var (rows, columns) in EmptyShapes)
        {
            var matrix = Matrix(rows, columns);
            var transposed = Matrix(columns, rows);
            foreach (var identity in OneMatrix)
                Check(identity, [matrix], failures);
            foreach (var identity in TwoEqualMatrices)
                Check(identity, [matrix, matrix], failures);
            foreach (var identity in MatrixProducts)
            {
                Check(identity, [matrix, transposed], failures);
                Check(identity, [matrix, matrix], failures);
                Check(identity, [matrix, Matrix(2, 2)], failures);
            }

            Check("matrix.kronecker-product@1", [matrix, matrix], failures);
            Check("matrix.kronecker-product@1", [matrix, Matrix(2, 2)], failures);
            Check("matrix.kronecker-product@1", [Matrix(2, 2), matrix], failures);
            Check("transport.coupling-cost@1", [matrix, matrix], failures);
            Check("transport.coupling-cost@1", [matrix, Matrix(2, 2)], failures);
            foreach (var length in new[] { 0, rows, columns, 2 }.Distinct())
            {
                foreach (var identity in MatrixAndVector)
                    Check(identity, [matrix, Values(length)], failures);
            }

            foreach (var scalar in new[] { 0f, 2f })
            {
                foreach (var identity in MatrixAndScalar)
                    Check(identity, [matrix, MathBlockValue.Scalar(scalar)], failures);
            }
        }

        // A matrix of two columns and no rows is the empty point set.
        Check("point-set.from-matrix@1", [Matrix(0, 2)], failures);
        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures));
    }

    /// <summary>A path without points does not move, so its signatures are zeros of the declared shape.</summary>
    [Fact]
    public void TheSignaturesOfAPathWithoutPointsAreZero()
    {
        foreach (var (identifier, length) in new[] { ("path.signature-level-one", 3), ("path.signature-level-two", 9), ("path.signature-level-three", 27) })
        {
            var signature = MathBlockCatalog.Standard.Get(identifier).Evaluate(Matrix(0, 3));
            Assert.True(signature.IsValid);
            var values = identifier.EndsWith("two", StringComparison.Ordinal) ? signature.AsMatrix().ToArray() : signature.AsVector().ToArray();
            Assert.Equal(new float[length], values);
        }
    }

    /// <summary>Rows without columns hold no points: invalid, with the declared shape and without an exception.</summary>
    [Fact]
    public void RowsWithoutColumnsAreNoPointSet()
    {
        var points = MathBlockCatalog.Standard.Get("point-set.from-matrix").Evaluate(Matrix(3, 0));
        Assert.False(points.IsValid);
        Assert.Equal(3, points.Type.Rows);
    }

    /// <summary>vector.repeat with a count that is not a whole number, or does not fit.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void VectorRepeatAgreesOnUnfittingCounts()
    {
        var failures = new List<string>();
        foreach (var count in new[] { 0f, 3f, -1f, 1.5f })
            Check("vector.repeat@1", [MathBlockValue.Scalar(2f), MathBlockValue.Scalar(count)], failures);

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures));
    }

    /// <summary>vector.linspace with a count that is not a whole number, or does not fit.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void VectorLinspaceAgreesOnUnfittingCounts()
    {
        var failures = new List<string>();
        foreach (var count in new[] { 0f, 3f, -1f, 1.5f })
            Check("vector.linspace@1", [MathBlockValue.Scalar(0f), MathBlockValue.Scalar(1f), MathBlockValue.Scalar(count)], failures);

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures));
    }

    /// <summary>vector.slice: an empty vector, a slice of no elements of a filled one, and a start or a count that does not fit.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void VectorSliceAgreesOnEmptyAndUnfittingSlices()
    {
        var failures = new List<string>();
        (int Length, float Start, float Count)[] cases =
        [
            (0, 0f, 0f), (4, 0f, 0f), (4, 2f, 0f), (4, 4f, 0f), (4, 1f, 2f),
            (0, 0f, 1f), (0, 1f, 0f), (4, 5f, 0f), (4, 2f, 3f), (4, -1f, 1f), (4, 1f, -1f), (4, 0.5f, 1f), (4, 1f, 1.5f)
        ];
        foreach (var (length, start, count) in cases)
        {
            var values = MathBlockValue.Vector(Enumerable.Range(0, length).Select(position => (float)(position + 1)));
            Check("vector.slice@1", [values, MathBlockValue.Scalar(start), MathBlockValue.Scalar(count)], failures);
        }

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures));
    }

    /// <summary>A matrix without rows has one maximal minor, the determinant of the empty matrix.</summary>
    [Theory]
    [InlineData(0)]
    [InlineData(3)]
    [Trait("Category", "CudaDevice")]
    public void TheMaximalMinorOfAMatrixWithoutRowsIsOne(int columns)
    {
        var failures = new List<string>();
        var actual = Required("matrix.maximal-minors@1", [Matrix(0, columns)], failures);

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures));
        Assert.True(actual.IsValid);
        Assert.Equal([1f], actual.AsVector().ToArray());
    }

    /// <summary>The integral of no values over a capacity of one entry is 0.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void TheChoquetIntegralOfNoValuesIsZero()
    {
        var failures = new List<string>();
        var actual = Required("capacity.choquet-integral@1", [MathBlockValue.Vector([]), MathBlockValue.Vector([0f])], failures);

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures));
        Assert.True(actual.IsValid);
        Assert.Equal(0f, actual.AsScalar());
    }

    /// <summary>A plan made for an empty input refuses a larger input when it is uploaded, and nothing is written.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void APlanForAnEmptyInputRefusesALargerInput()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var empty = MathBlockValue.Vector([]);
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var input = builder.Input("x", empty.Type);
        _ = builder.Output("result", builder.Apply("vector.standardize", 1, input));
        var program = builder.Build();
        var inputs = new Dictionary<string, MathBlockValue>(StringComparer.Ordinal) { ["x"] = empty };
        using var compiled = new MathBlocksCUDAWorker().Compile(program, inputs);
        var larger = new Dictionary<string, MathBlockValue>(StringComparer.Ordinal) { ["x"] = MathBlockValue.Vector([1f, 2f, 3f]) };
        _ = Assert.ThrowsAny<Exception>(() => compiled.UploadInputs(larger));
    }

    private static MathBlockValue Matrix(int rows, int columns) =>
        MathBlockValue.Matrix(MathBlockLinearAlgebra.OuterProduct(Ones(rows), Ones(columns)));

    private static float[] Ones(int length) => [.. Enumerable.Repeat(1f, length)];

    private static MathBlockValue Values(int length) =>
        MathBlockValue.Vector(Enumerable.Range(0, length).Select(position => (float)position));

    private static MathBlockValue Vector(string identity, int index, int length)
    {
        var template = MathBlockCudaDeviceModule.GetOperation(identity).RegressionCases[0].Inputs[index];
        var values = Enumerable.Range(0, length).Select(position => (float)(position + 1) + (position * 0.5f));
        // Strictly decreasing values for the shape test (a completely monotone sequence), positive for the weights and the paths.
        return MathBlockValue.Vector(string.Equals(identity, "shape.is-completely-monotone@1", StringComparison.Ordinal) ? values.Reverse() : values, template.Type.Unit);
    }

    // The CUDA result of a pair that has one; the test fails with the operation's name where there is none.
    private static MathBlockValue Required(string identity, MathBlockValue[] values, List<string> failures)
    {
        var actual = Check(identity, values, failures);
        Assert.True(actual.HasValue, $"{identity}: no CUDA result. {string.Join(Environment.NewLine, failures)}");
        return actual.Value;
    }

    // The registered block as a program on CoreCLR against the same program on CUDA. Returns what CUDA gave.
    private static MathBlockValue? Check(string identity, MathBlockValue[] values, List<string> failures)
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var contract = MathBlockCudaDeviceModule.GetOperation(identity);
        var label = $"{identity} ({string.Join("; ", values.Select(Shape))})";
        var inputs = new Dictionary<string, MathBlockValue>(StringComparer.Ordinal);
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var nodes = new int[values.Length];
        try
        {
            for (var index = 0; index < values.Length; index++)
            {
                var name = string.Create(CultureInfo.InvariantCulture, $"input{index}");
                inputs.Add(name, values[index]);
                nodes[index] = builder.Input(name, values[index].Type);
            }

            _ = builder.Output("result", builder.Apply(contract.Identifier, contract.Version, nodes));
        }
        catch (InvalidOperationException)
        {
            // The type rule refuses this pair on CoreCLR; there is nothing to compare.
            return null;
        }

        var program = builder.Build();
        MathBlockValue? expected = null;
        try
        {
            expected = program.Evaluate(inputs)["result"];
        }
        catch (InvalidOperationException exception)
        {
            failures.Add($"{label}: CoreCLR threw: {exception.Message}");
        }

        MathBlockValue actual;
        try
        {
            using var holder = new MathBlocksCUDAWorker().Compile(program, inputs);
            holder.UploadInputs(inputs);
            holder.ExecuteResident();
            actual = holder.ReadOutputs()["result"];
        }
#pragma warning disable CA1031 // any exception CUDA throws is a finding of this test
        catch (Exception exception)
#pragma warning restore CA1031
        {
            // Whatever CoreCLR gives, a result or an invalid value, CUDA gives a value too.
            if (expected is not null)
                failures.Add($"{label}: CUDA threw {exception.GetType().Name}: {exception.Message}");
            return null;
        }

        if (expected is not null && (expected.Value.IsValid != actual.IsValid || (expected.Value.IsValid && !Same(expected.Value, actual))))
            failures.Add($"{label}: CoreCLR {Describe(expected.Value)}; CUDA {Describe(actual)}");

        return actual;
    }

    private static string Shape(MathBlockValue value) => value.Type.Kind == MathBlockValueKind.Graph
        ? string.Create(CultureInfo.InvariantCulture, $"graph {value.AsGraph().VertexCount} vertices {value.AsGraph().Count} edges")
        : value.Type.Kind == MathBlockValueKind.Vector
            ? string.Create(CultureInfo.InvariantCulture, $"vector {value.AsVector().Count}")
            : value.Type.ToString();

    private static bool Same(MathBlockValue expected, MathBlockValue actual) =>
        expected.Type.Kind == actual.Type.Kind && Bits(expected).SequenceEqual(Bits(actual));

    private static IEnumerable<long> Bits(MathBlockValue value) => value.Type.Kind switch
    {
        MathBlockValueKind.Scalar => [BitConverter.SingleToInt32Bits(value.AsScalar())],
        MathBlockValueKind.Boolean => [value.AsBoolean() ? 1 : 0],
        MathBlockValueKind.Vector => value.AsVector().ToArray().Select(item => (long)BitConverter.SingleToInt32Bits(item)),
        MathBlockValueKind.Matrix => new long[] { value.AsMatrix().Rows, value.AsMatrix().Columns }
            .Concat(value.AsMatrix().ToArray().Select(item => (long)BitConverter.SingleToInt32Bits(item))),
        MathBlockValueKind.PointSet => [value.AsPointSet().Count],
        MathBlockValueKind.Graph => new long[] { value.AsGraph().VertexCount }
            .Concat(value.AsGraph().SelectMany(edge => new long[] { edge.From, edge.To, BitConverter.SingleToInt32Bits(edge.Weight) })),
        _ => [(long)value.Type.Kind]
    };

    private static string Describe(MathBlockValue value) => value.IsValid ? $"valid {Shape(value)} {string.Join(',', Bits(value).Take(8))}" : "invalid";
}
