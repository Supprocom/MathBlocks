
namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Verifies <c>vector.l2-norm</c>, <c>matrix.frobenius-norm</c>, <c>statistics.root-mean-square</c>, <c>vector.normalize-l2</c> and their window
/// forms where the squares of the values leave the float range and the result does not.
/// </summary>
[Collection("CudaCard")]
public sealed class MathBlockNormRangeTests
{
    private static readonly int[] Powers = [-100, -60, -40, -25, 40, 60, 100];
    private static readonly float[] Ordinary = [3f, -1.25f, 0.3f, 7f, -5.5f, 0.7f, 2f, -0.25f];
    private static readonly int[] Widths = [1, 3, 6];

    private static float L2Norm(float[] values) =>
        MathBlockCatalog.Standard.Get("vector.l2-norm").Evaluate([MathBlockValue.Vector(values)]).AsScalar();

    private static float RootMeanSquare(float[] values) =>
        MathBlockCatalog.Standard.Get("statistics.root-mean-square").Evaluate([MathBlockValue.Vector(values)]).AsScalar();

    /// <summary>Verifies norms of values whose squares underflow or overflow.</summary>
    [Fact]
    public void ValuesWhoseSquaresLeaveTheRangeGiveTheirNorm()
    {
        foreach (var k in new[] { -80, 70 })
        {
            float[] values = [MathF.ScaleB(1f, k), MathF.ScaleB(1f, k)];
            var norm = MathF.ScaleB(MathF.Sqrt(2f), k);
            AssertBits(norm, L2Norm(values));
            AssertBits(norm, Evaluate("vector.l2-norm@1", MathBlockValue.Vector(values)).AsScalar());
            AssertBits(norm, Evaluate("matrix.frobenius-norm@1", MathBlockValue.Matrix(new MathBlockMatrix(2, 2, [values[0], 0f, 0f, values[1]]))).AsScalar());
            AssertBits(norm, Evaluate("matrix.frobenius-norm@1", MathBlockValue.Matrix(new MathBlockMatrix(1, 2, values))).AsScalar());
            AssertBits(norm, Evaluate("matrix.frobenius-norm@1", MathBlockValue.Matrix(new MathBlockMatrix(2, 1, values))).AsScalar());
            AssertBits(norm, Evaluate("matrix.frobenius-norm@1", MathBlockValue.Matrix(new MathBlockMatrix(2, 3, [values[0], 0f, 0f, 0f, values[1], 0f]))).AsScalar());
            AssertBits(norm, Evaluate("matrix.frobenius-norm@1", MathBlockValue.Matrix(new MathBlockMatrix(3, 2, [values[0], 0f, 0f, values[1], 0f, 0f]))).AsScalar());
            AssertBits(MathF.ScaleB(1f, k), RootMeanSquare(values));
            AssertBits(MathF.ScaleB(1f, k), Evaluate("statistics.root-mean-square@1", MathBlockValue.Vector(values)).AsScalar());
        }
    }

    /// <summary>Verifies the norm of zeros is +0.</summary>
    [Fact]
    public void ZerosGivePositiveZero()
    {
        AssertBits(0f, L2Norm([-0f, 0f]));
        AssertBits(0f, RootMeanSquare([-0f, -0f]));
        AssertBits(0f, L2Norm([]));
    }

    /// <summary>Verifies nonfinite values are rejected on construction and invalid vectors propagate as invalid.</summary>
    [Fact]
    public void NonFiniteValuesRunThroughTheFormula()
    {
        Assert.Throws<ArgumentException>(() => MathBlockValue.Vector([float.PositiveInfinity, 1f]));
        Assert.Throws<ArgumentException>(() => MathBlockValue.Vector([float.NaN, 1f]));
        Assert.Throws<ArgumentException>(() => MathBlockValue.Vector([float.NegativeInfinity]));
        var invalid = MathBlockValue.Invalid(MathBlockType.Vector(), "Non-finite element.");
        Assert.False(Evaluate("vector.l2-norm@1", invalid).IsValid);
        Assert.False(Evaluate("statistics.root-mean-square@1", invalid).IsValid);
    }

    /// <summary>Verifies ordinary values keep the bits of the plain formula.</summary>
    [Fact]
    public void OrdinaryValuesKeepThePlainBits()
    {
        var random = new Random(20_261_222);
        for (var trial = 0; trial < 200; trial++)
        {
            var values = new float[1 + random.Next(40)];
            for (var index = 0; index < values.Length; index++)
                values[index] = (random.NextSingle() - 0.5f) * 2000f;
            var squares = CompensatedSum([.. values.Select(value => value * value)]);
            AssertBits(MathF.Sqrt(squares), L2Norm(values));
            AssertBits(MathF.Sqrt(squares / values.Length), RootMeanSquare(values));
        }
    }

    /// <summary>Verifies f(x * 2^k) is f(x) * 2^k bit for bit.</summary>
    [Fact]
    public void ScalingTheValuesByAPowerOfTwoScalesTheNorm()
    {
        foreach (var k in Powers)
        {
            var scaled = Scale(Ordinary, k);
            AssertBits(MathF.ScaleB(L2Norm(Ordinary), k), L2Norm(scaled));
            AssertBits(MathF.ScaleB(RootMeanSquare(Ordinary), k), RootMeanSquare(scaled));
        }
    }

    /// <summary>Verifies each window of a series whose magnitude jumps takes its own scale.</summary>
    [Theory]
    [InlineData("vector.l2-norm")]
    [InlineData("statistics.root-mean-square")]
    public void WindowsOfASeriesWithAJumpGiveTheBlocksBits(string source)
    {
        var series = Jump();
        foreach (var width in Widths)
        {
            var result = Evaluate($"window.{source}@1", WindowInputs(series, width));
            Assert.True(Evaluate($"window-valid.{source}@1", MathBlockValue.Vector(series), MathBlockValue.Scalar(width)).IsValid);
            Assert.True(result.IsValid);
            for (var end = width - 1; end < series.Length; end++)
            {
                var window = Evaluate($"{source}@1", MathBlockValue.Vector(series[(end - width + 1)..(end + 1)]));
                AssertBits(window.AsScalar(), result.AsVector()[end]);
                Assert.True(result.AsVector()[end] > 0f);
            }
        }
    }

    /// <summary>Verifies the device gives the CoreCLR bits.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void CUDAMatchesCoreCLRAcrossTheRange()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        float[][] inputs =
        [
            [MathF.ScaleB(1f, -80), MathF.ScaleB(1f, -80)], [MathF.ScaleB(1f, 70), MathF.ScaleB(1f, 70)], [-0f, 0f], Ordinary, Jump(),
            .. Powers.Select(k => Scale(Ordinary, k))
        ];
        foreach (var values in inputs)
        {
            AssertDevice("vector.l2-norm@1", MathBlockValue.Vector(values));
            AssertDevice("vector.normalize-l2@1", MathBlockValue.Vector(values));
            AssertDevice("statistics.root-mean-square@1", MathBlockValue.Vector(values));
            AssertDevice("matrix.frobenius-norm@1", Diagonal(values));
        }

        foreach (var width in Widths)
        {
            AssertDevice("window.vector.l2-norm@1", WindowInputs(Jump(), width));
            AssertDevice("window.statistics.root-mean-square@1", WindowInputs(Jump(), width));
        }
    }

    // The square matrix with the values on its diagonal: its Frobenius norm is the values' L2 norm.
    private static MathBlockValue Diagonal(float[] values)
    {
        var cells = new float[values.Length * values.Length];
        for (var index = 0; index < values.Length; index++)
            cells[index * values.Length + index] = values[index];
        return MathBlockValue.Matrix(new MathBlockMatrix(values.Length, values.Length, cells));
    }

    internal static MathBlockValue Evaluate(string identity, params MathBlockValue[] values)
    {
        var (program, inputs) = MathBlockCudaDomainDeviceTests.Build(identity, values);
        return new MathBlocksCoreCLRWorker().Execute(program, inputs).Outputs["result"];
    }

    internal static void AssertDevice(string identity, params MathBlockValue[] values)
    {
        var (program, inputs) = MathBlockCudaDomainDeviceTests.Build(identity, values);
        var coreclr = Evaluate(identity, values);
        var cuda = MathBlockCudaHarness.Execute(program, inputs)["result"];
        Assert.True(MathBlockDomainWiringTests.Same(coreclr, cuda), $"{identity}: CoreCLR valid={coreclr.IsValid}, CUDA valid={cuda.IsValid}");
    }

    internal static void AssertBits(float expected, float actual) =>
        Assert.Equal(BitConverter.SingleToInt32Bits(expected), BitConverter.SingleToInt32Bits(actual));

    internal static void AssertBits(IReadOnlyList<float> expected, IReadOnlyList<float> actual) =>
        Assert.Equal(expected.Select(BitConverter.SingleToInt32Bits), actual.Select(BitConverter.SingleToInt32Bits));

    internal static float[] Scale(float[] values, int exponent) => [.. values.Select(value => MathF.ScaleB(value, exponent))];

    // Six values near 2^-80, then six near 2^60.
    internal static float[] Jump() => [.. Scale(Ordinary[..6], -80), .. Scale(Ordinary[..6], 60)];

    internal static MathBlockValue[] WindowInputs(float[] series, int width) =>
        [MathBlockValue.Vector(series), MathBlockValue.Scalar(width), MathBlockValue.Scalar(0f)];

    internal static float CompensatedSum(float[] values)
    {
        var sum = 0f;
        var correction = 0f;
        foreach (var value in values)
        {
            var next = sum + value;
            correction += MathF.Abs(sum) >= MathF.Abs(value) ? sum - next + value : value - next + sum;
            sum = next;
        }

        return sum + correction;
    }
}
