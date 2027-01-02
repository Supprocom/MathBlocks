namespace Supprocom.MathBlocks.Tests;

/// <summary>Contains regression tests for Math Block Primitive Tests.</summary>
public sealed class MathBlockPrimitiveTests
{
    private static readonly MathBlockOperation SquareRootOperation = MathBlockCatalog.Standard.Get("scalar.square-root");
    private static readonly MathBlockOperation RoundOperation = MathBlockCatalog.Standard.Get("scalar.round");
    private static readonly MathBlockOperation MinimumOperation = MathBlockCatalog.Standard.Get("scalar.minimum");
    private static readonly MathBlockOperation MaximumOperation = MathBlockCatalog.Standard.Get("scalar.maximum");
    private static readonly MathBlockOperation TruncateOperation = MathBlockCatalog.Standard.Get("scalar.truncate");

    /// <summary>Verifies square root has the correctly rounded bits.</summary>
    [Theory]
    [InlineData(0.125f, 0x3eb504f3)]
    [InlineData(0.5f, 0x3f3504f3)]
    [InlineData(1f, 0x3f800000)]
    [InlineData(2.5f, 0x3fca62c2)]
    public void SquareRootHasStableOwnedBits(float input, long expectedBits) =>
        Assert.Equal(expectedBits, BitConverter.SingleToInt32Bits(SquareRootOperation.Evaluate([MathBlockValue.Scalar(input)]).AsScalar()));

    /// <summary>Verifies round uses stable ties to even.</summary>
    [Theory]
    [InlineData(2.5f, 2f)]
    [InlineData(3.5f, 4f)]
    [InlineData(-2.5f, -2f)]
    [InlineData(-3.5f, -4f)]
    public void RoundUsesStableTiesToEven(float input, float expected) =>
        Assert.Equal(
            BitConverter.SingleToInt32Bits(expected),
            BitConverter.SingleToInt32Bits(RoundOperation.Evaluate([MathBlockValue.Scalar(input)]).AsScalar()));

    /// <summary>Verifies signed zero behavior is stable.</summary>
    [Fact]
    public void SignedZeroBehaviorIsStable()
    {
        var negativeZero = BitConverter.Int32BitsToSingle(unchecked((int)0x80000000u));

        Assert.Equal(int.MinValue,
            BitConverter.SingleToInt32Bits(MinimumOperation.Evaluate([MathBlockValue.Scalar(0f), MathBlockValue.Scalar(negativeZero)]).AsScalar()));
        Assert.Equal(0, BitConverter.SingleToInt32Bits(MaximumOperation.Evaluate([MathBlockValue.Scalar(0f), MathBlockValue.Scalar(negativeZero)]).AsScalar()));
        Assert.Equal(int.MinValue,
            BitConverter.SingleToInt32Bits(TruncateOperation.Evaluate([MathBlockValue.Scalar(-0.75f)]).AsScalar()));
    }
}
