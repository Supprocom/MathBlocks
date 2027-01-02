using System.Reflection;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies the owned maximum and minimum follow IEEE 754-2019: a NaN operand gives NaN, and -0 is less than +0.</summary>
public sealed class MathBlockMaximumMinimumTests
{
    private static readonly MathBlockOperation MaximumOperation = MathBlockCatalog.Standard.Get("scalar.maximum");
    private static readonly MathBlockOperation MinimumOperation = MathBlockCatalog.Standard.Get("scalar.minimum");
    private static readonly Func<float, float, float> MaximumKernel = GetBinaryKernel(MaximumOperation);
    private static readonly Func<float, float, float> MinimumKernel = GetBinaryKernel(MinimumOperation);

    /// <summary>Gets operand pairs with a NaN on either side.</summary>
    public static TheoryData<float, float> NaNPairs => new()
    {
        { float.NaN, 1f },
        { 1f, float.NaN },
        { float.NaN, float.NaN },
        { float.NaN, 0f },
        { 0f, float.NaN },
        { -0f, float.NaN },
        { float.NaN, -0f },
        { float.NaN, float.PositiveInfinity },
        { float.NegativeInfinity, float.NaN }
    };

    /// <summary>Verifies a NaN operand on either side gives NaN.</summary>
    [Theory]
    [MemberData(nameof(NaNPairs))]
    public void ANaNOperandGivesNaN(float left, float right)
    {
        Assert.True(float.IsNaN(MaximumKernel(left, right)), $"Maximum({left}, {right})");
        Assert.True(float.IsNaN(MinimumKernel(left, right)), $"Minimum({left}, {right})");
    }

    /// <summary>Verifies the order, the equal operands and the signed zeros are unchanged.</summary>
    [Fact]
    public void OrderAndSignedZerosAreUnchanged()
    {
        Assert.Equal(2f, Maximum(1f, 2f));
        Assert.Equal(2f, Maximum(2f, 1f));
        Assert.Equal(1f, Minimum(1f, 2f));
        Assert.Equal(1f, Minimum(2f, 1f));
        Assert.Equal(float.PositiveInfinity, MaximumKernel(float.PositiveInfinity, 1f));
        Assert.Equal(float.NegativeInfinity, MinimumKernel(1f, float.NegativeInfinity));
        Assert.Equal(0L, BitConverter.SingleToInt32Bits(Maximum(-0f, 0f)));
        Assert.Equal(0L, BitConverter.SingleToInt32Bits(Maximum(0f, -0f)));
        Assert.Equal(int.MinValue, BitConverter.SingleToInt32Bits(Minimum(-0f, 0f)));
        Assert.Equal(int.MinValue, BitConverter.SingleToInt32Bits(Minimum(0f, -0f)));
    }

    private static float Maximum(float left, float right) =>
        MaximumOperation.Evaluate([MathBlockValue.Scalar(left), MathBlockValue.Scalar(right)]).AsScalar();

    private static float Minimum(float left, float right) =>
        MinimumOperation.Evaluate([MathBlockValue.Scalar(left), MathBlockValue.Scalar(right)]).AsScalar();

    private static Func<float, float, float> GetBinaryKernel(MathBlockOperation operation) =>
        (Func<float, float, float>)typeof(MathBlockOperation)
            .GetProperty("RowBinaryKernel", BindingFlags.NonPublic | BindingFlags.Instance)!
            .GetValue(operation)!;
}
