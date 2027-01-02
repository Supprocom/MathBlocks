using System.Reflection;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies the zero-copy owned vector factory.</summary>
public sealed class MathBlockValueOwnedVectorTests
{
    private static float[] Backing(MathBlockValue value) =>
        (float[])typeof(MathBlockVector)
            .GetField("values", BindingFlags.Instance | BindingFlags.NonPublic)!
            .GetValue(value.AsVector())!;

    /// <summary>The value keeps the caller's array.</summary>
    [Fact]
    public void VectorOwnedKeepsTheCallersArray()
    {
        var array = new[] { 1f, 2f, 3f };
        var owned = MathBlockValue.VectorOwned(array, default);
        Assert.Same(array, Backing(owned));
        Assert.NotSame(array, Backing(MathBlockValue.Vector(array)));
        Assert.Equal(owned.Type, MathBlockValue.Vector(array).Type);
    }

    /// <summary>Nonfinite elements are rejected exactly as by the copying path.</summary>
    [Theory]
    [InlineData(float.NaN)]
    [InlineData(float.PositiveInfinity)]
    [InlineData(float.NegativeInfinity)]
    public void VectorOwnedRejectsNonfiniteLikeTheCopyingPath(float bad)
    {
        var copying = Assert.Throws<ArgumentException>(() => MathBlockValue.Vector([1f, bad, 2f]));
        var owned = Assert.Throws<ArgumentException>(() => MathBlockValue.VectorOwned([1f, bad, 2f], default));
        Assert.Equal(copying.Message, owned.Message);
        Assert.Equal(copying.ParamName, owned.ParamName);
    }

    /// <summary>A null array throws.</summary>
    [Fact]
    public void VectorOwnedRejectsNull() =>
        Assert.Throws<ArgumentNullException>(() => MathBlockValue.VectorOwned(null!, default));

    /// <summary>Catalog results match the copying path bit for bit.</summary>
    [Fact]
    public void VectorOwnedGivesBitIdenticalResults()
    {
        float[] data = [0.1f, -2.5f, 3.75f, 1e-3f, 7f, -0.3f, 11.5f, 2f];
        float[] other = [1f, 2.5f, -1f, 4f, 0.5f, 9f, -3f, 6f];
        foreach (var identifier in new[] { "vector.sum", "vector.mean" })
        {
            var operation = MathBlockCatalog.Standard.Get(identifier);
            var expected = operation.Evaluate([MathBlockValue.Vector(data)]);
            var actual = operation.Evaluate([MathBlockValue.VectorOwned((float[])data.Clone(), default)]);
            Assert.Equal(expected.IsValid, actual.IsValid);
            Assert.Equal(BitConverter.SingleToInt32Bits(expected.AsScalar()), BitConverter.SingleToInt32Bits(actual.AsScalar()));
        }

        var pearson = MathBlockCatalog.Standard.Get("statistics.pearson-correlation");
        var left = pearson.Evaluate([MathBlockValue.Vector(data), MathBlockValue.Vector(other)]);
        var right = pearson.Evaluate([MathBlockValue.VectorOwned((float[])data.Clone(), default), MathBlockValue.VectorOwned((float[])other.Clone(), default)]);
        Assert.Equal(BitConverter.SingleToInt32Bits(left.AsScalar()), BitConverter.SingleToInt32Bits(right.AsScalar()));
    }

    /// <summary>An empty array behaves as the copying path does.</summary>
    [Fact]
    public void VectorOwnedAcceptsAnEmptyArrayLikeTheCopyingPath()
    {
        var copying = MathBlockValue.Vector([]);
        var owned = MathBlockValue.VectorOwned([], default);
        Assert.Equal(copying.IsValid, owned.IsValid);
        Assert.Equal(copying.Type, owned.Type);
        Assert.Empty(owned.AsVector());
    }
}
