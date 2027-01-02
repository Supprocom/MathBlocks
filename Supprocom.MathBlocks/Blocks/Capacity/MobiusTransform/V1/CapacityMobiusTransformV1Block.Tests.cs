namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies the cases of <c>capacity.mobius-transform@1</c> that go beyond the shared operation contract.</summary>
public sealed class CapacityMobiusTransformV1BlockTests
{
    /// <summary>Checks that a set function whose length is not a power of two gives an invalid value of the declared type.</summary>
    [Fact]
    public void NonPowerOfTwoLengthIsInvalidWithTheDeclaredType()
    {
        var operation = MathBlockCatalog.Standard.Get("capacity.mobius-transform");
        var input = MathBlockValue.Vector([0f, 0.4f, 0.6f, 1f, 0.2f]);

        var result = operation.Evaluate([input]);

        Assert.False(result.IsValid);
        Assert.Equal(operation.ResolveOutputType([input.Type]), result.Type);
        Assert.Equal(5, result.Type.Rows);
    }
}
