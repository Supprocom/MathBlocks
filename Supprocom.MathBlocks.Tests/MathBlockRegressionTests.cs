using System.Diagnostics;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Contains regression tests for Math Block Regression Tests.</summary>
public sealed class MathBlockRegressionTests
{
    /// <summary>Verifies rational units are canonical and support fractional dimensions.</summary>
    [Fact]
    public void RationalUnitsAreCanonicalAndSupportFractionalDimensions()
    {
        Assert.Equal(new MathRational(1, 2), new MathRational(2, 4));
        Assert.Equal(MathBlockUnit.Basis0,
            MathBlockUnit.Basis0.Pow(new MathRational(2)).Pow(new MathRational(1, 2)));
        Assert.True(default(MathBlockUnit).IsDimensionless);
        Assert.Equal(1, default(MathRational).Denominator);
    }

    /// <summary>Verifies scalar vector and matrix identities hold for deterministic samples.</summary>
    [Fact]
    public void ScalarVectorAndMatrixIdentitiesHoldForDeterministicSamples()
    {
        var random = new Random(924_771);
        var scalarAdd = MathBlockCatalog.Standard.Get("scalar.add");
        var scalarSubtract = MathBlockCatalog.Standard.Get("scalar.subtract");
        for (var sample = 0; sample < 500; sample++)
        {
            var left = random.NextSingle() * 20f - 10f;
            var addend = random.NextSingle() * 20f - 10f;
            var sum = scalarAdd.Evaluate([MathBlockValue.Scalar(left), MathBlockValue.Scalar(addend)]);
            Assert.Equal(left, scalarSubtract.Evaluate([sum, MathBlockValue.Scalar(addend)]).AsScalar(), 5);
        }

        var matrix = new MathBlockMatrix(3, 3,
        [
            2f, -1f, 0f,
            1f, 3f, 2f,
            0f, 1f, 4f
        ]);
        var matrixValue = MathBlockValue.Matrix(matrix);
        var inverse = MathBlockCatalog.Standard.Get("matrix.inverse").Evaluate([matrixValue]);
        Assert.True(inverse.IsValid);
        var identity = MathBlockCatalog.Standard.Get("matrix.multiply").Evaluate([matrixValue, inverse]);
        Assert.True(identity.ApproximatelyEquals(
            MathBlockCatalog.Standard.Get("matrix.identity").Evaluate([MathBlockValue.Scalar(3f)]), 1e-5f));
        var eigenvalues = MathBlockCatalog.Standard.Get("matrix.symmetric-eigenvalues").Evaluate([
            MathBlockValue.Matrix(new MathBlockMatrix(3, 3, [2f, 1f, 0f, 1f, 3f, 1f, 0f, 1f, 4f]))]);
        Assert.Equal(
            MathBlockCatalog.Standard.Get("matrix.trace").Evaluate([matrixValue]).AsScalar(),
            MathBlockCatalog.Standard.Get("vector.sum").Evaluate([eigenvalues]).AsScalar(), 9);
    }

    /// <summary>Verifies fourier transform round trip restores the input.</summary>
    [Fact]
    public void FourierTransformRoundTripRestoresTheInput()
    {
        var input = new[] { 0.5f, -2f, 3.5f, 1f, -0.25f };
        var transformed = MathBlockCatalog.Standard.Get("transform.discrete-fourier").Evaluate([MathBlockValue.Vector(input)]);
        var restored = MathBlockCatalog.Standard.Get("transform.inverse-discrete-fourier").Evaluate([transformed]).AsComplexVector();

        for (var index = 0; index < input.Length; index++)
        {
            Assert.Equal(input[index], restored[index].Real, 5);
            Assert.Equal(0f, restored[index].Imaginary, 5);
        }
    }

    /// <summary>Verifies sinkhorn coupling preserves both marginals.</summary>
    [Fact]
    public void SinkhornCouplingPreservesBothMarginals()
    {
        var cost = new MathBlockMatrix(3, 2, [0f, 1f, 1f, 0f, 2f, 1f]);
        var left = new[] { 0.2f, 0.3f, 0.5f };
        var rightMarginal = new[] { 0.4f, 0.6f };
        var coupling = MathBlockCatalog.Standard.Get("transport.sinkhorn-coupling").Evaluate([
            MathBlockValue.Matrix(cost),
            MathBlockValue.Vector(left),
            MathBlockValue.Vector(rightMarginal),
            MathBlockValue.Scalar(0.7f),
            MathBlockValue.Scalar(500f)]).AsMatrix();

        for (var row = 0; row < coupling.Rows; row++)
            Assert.Equal(left[row], Enumerable.Range(0, coupling.Columns).Sum(column => coupling[row, column]), 5);
        for (var column = 0; column < coupling.Columns; column++)
            Assert.Equal(rightMarginal[column], Enumerable.Range(0, coupling.Rows).Sum(row => coupling[row, column]), 5);
    }

    /// <summary>Verifies hodge potential exactly recovers agradient flow.</summary>
    [Fact]
    public void HodgePotentialExactlyRecoversAGradientFlow()
    {
        var graph = new MathBlockGraph(4,
        [
            new(0, 1, 2f),
            new(1, 2, -1f),
            new(0, 3, 5f),
            new(2, 3, 4f)
        ]);

        var graphValue = MathBlockValue.Graph(graph);
        var potential = MathBlockCatalog.Standard.Get("graph.hodge-potential").Evaluate([graphValue]);
        Assert.True(potential.IsValid);
        Assert.Equal([0f, 2f, 1f, 5f], potential.AsVector(), new ApproximateDoubleComparer(1e-5f));
        Assert.Equal(0f, MathBlockCatalog.Standard.Get("graph.hodge-residual-norm").Evaluate([graphValue, potential]).AsScalar(), 5);
    }

    /// <summary>Verifies geometry and path signature match closed form results.</summary>
    [Fact]
    public void GeometryAndPathSignatureMatchClosedFormResults()
    {
        var polygon = new MathBlockPointSet([new(0f, 0f), new(2f, 0f), new(2f, 1f), new(0f, 1f)]);
        var polygonValue = MathBlockValue.PointSet(polygon);
        Assert.Equal(2f, MathBlockCatalog.Standard.Get("geometry.polygon-area").Evaluate([polygonValue]).AsScalar(), 5);
        Assert.Equal(6f, MathBlockCatalog.Standard.Get("geometry.perimeter").Evaluate([polygonValue]).AsScalar(), 5);

        var straightPath = new MathBlockMatrix(2, 2, [0f, 0f, 2f, 3f]);
        var straightPathValue = MathBlockValue.Matrix(straightPath);
        Assert.Equal(
            [2f, 3f],
            MathBlockCatalog.Standard.Get("path.signature-level-one").Evaluate([straightPathValue]).AsVector(),
            new ApproximateDoubleComparer(2e-6f));
        Assert.True(MathBlockCatalog.Standard.Get("path.signature-level-two").Evaluate([straightPathValue]).ApproximatelyEquals(
            MathBlockValue.Matrix(new MathBlockMatrix(2, 2, [2f, 3f, 3f, 4.5f])), 2e-6f));
    }

    private static readonly float[] right = new[] { 3f, 5f, 7f, 9f };

    /// <summary>Verifies statistical and information results match known values.</summary>
    [Fact]
    public void StatisticalAndInformationResultsMatchKnownValues()
    {
        var values = new[] { 1f, 2f, 3f, 4f };
        var valuesVector = MathBlockValue.Vector(values);
        Assert.Equal(1.25f, MathBlockCatalog.Standard.Get("statistics.population-variance").Evaluate([valuesVector]).AsScalar(), 5);
        Assert.Equal(1f, MathBlockCatalog.Standard.Get("statistics.pearson-correlation").Evaluate([valuesVector, MathBlockValue.Vector(right)]).AsScalar(), 5);
        Assert.Equal(MathF.Log(2f), MathBlockCatalog.Standard.Get("information.shannon-entropy").Evaluate([MathBlockValue.Vector([0.5f, 0.5f])]).AsScalar(), 5);
        Assert.Equal(0f, MathBlockCatalog.Standard.Get("information.jensen-shannon").Evaluate([
            MathBlockValue.Vector([0.25f, 0.75f]), MathBlockValue.Vector([0.25f, 0.75f])]).AsScalar(), 12);
    }

    /// <summary>Verifies bulk algorithms complete bounded performance probes.</summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void BulkAlgorithmsCompleteBoundedPerformanceProbes()
    {
        var values = Enumerable.Range(0, 200_000).Select(index => MathF.Sin(index * 0.01f)).ToArray();
        var rollingMean = MathBlockCatalog.Standard.Get("sequence.rolling-mean");
        var valuesVector = MathBlockValue.Vector(values);
        var watch = Stopwatch.StartNew();
        var rolling = rollingMean.Evaluate([valuesVector, MathBlockValue.Scalar(128f)]).AsVector();
        watch.Stop();
        Assert.Equal(values.Length - 127, rolling.Count);
        Assert.True(watch.Elapsed < TimeSpan.FromSeconds(5), $"Rolling mean took {watch.Elapsed}.");

        var matrixValues = Enumerable.Range(0, 64 * 64).Select(index => (index % 17 - 8) / 17f).ToArray();
        var matrixValue = MathBlockValue.Matrix(new MathBlockMatrix(64, 64, matrixValues));
        var transpose = MathBlockCatalog.Standard.Get("matrix.transpose");
        var multiply = MathBlockCatalog.Standard.Get("matrix.multiply");
        watch.Restart();
        var product = multiply.Evaluate([matrixValue, transpose.Evaluate([matrixValue])]).AsMatrix();
        watch.Stop();
        Assert.Equal(64, product.Rows);
        Assert.True(watch.Elapsed < TimeSpan.FromSeconds(5), $"Matrix multiplication took {watch.Elapsed}.");
    }

    private sealed class ApproximateDoubleComparer(float tolerance) : IEqualityComparer<float>
    {
        public bool Equals(float left, float right) =>
            Math.Abs(left - right) <= tolerance * Math.Max(1f, Math.Max(Math.Abs(left), Math.Abs(right)));

        public int GetHashCode(float value) => value.GetHashCode();
    }
}
