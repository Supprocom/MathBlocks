using System.Globalization;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Operations whose input shapes do not fit: CoreCLR gives an invalid value, as CUDA does.</summary>
public sealed class MathBlockShapeRowsTests
{
    /// <summary>A pair is the operation, the matrix, and the further arguments: a matrix, a vector by its length (v) or a scalar (s).</summary>
    [Theory]
    [InlineData("matrix.trace@1 0x3")]
    [InlineData("matrix.determinant@1 3x0")]
    [InlineData("matrix.trace@1 3x0")]
    [InlineData("matrix.inverse@1 3x0")]
    [InlineData("matrix.principal-minors@1 3x0")]
    [InlineData("transport.minimum-assignment@2 3x0")]
    [InlineData("matrix.largest-symmetric-eigenvalue@1 0x3")]
    [InlineData("matrix.largest-symmetric-eigenvalue@1 3x0")]
    [InlineData("matrix.smallest-symmetric-eigenvalue@1 0x3")]
    [InlineData("matrix.smallest-symmetric-eigenvalue@1 3x0")]
    [InlineData("graph.from-directed-adjacency@1 0x3")]
    [InlineData("graph.from-directed-adjacency@1 3x0")]
    [InlineData("matrix.exponential@1 0x3")]
    [InlineData("matrix.inverse@1 0x3")]
    [InlineData("matrix.principal-minors@1 0x3")]
    [InlineData("transport.minimum-assignment@2 0x3")]
    [InlineData("matrix.commutator@1 0x3 0x3")]
    [InlineData("matrix.commutator@1 3x0 3x0")]
    [InlineData("matrix.multiply@1 0x0 2x2")]
    [InlineData("matrix.multiply@1 0x3 0x3")]
    [InlineData("matrix.multiply@1 3x0 3x0")]
    [InlineData("matrix.multiply@1 3x0 2x2")]
    [InlineData("tropical.max-plus-multiply@1 0x0 2x2")]
    [InlineData("tropical.max-plus-multiply@1 0x3 0x3")]
    [InlineData("tropical.max-plus-multiply@1 3x0 3x0")]
    [InlineData("tropical.min-plus-multiply@1 0x0 2x2")]
    [InlineData("tropical.min-plus-multiply@1 0x3 0x3")]
    [InlineData("tropical.min-plus-multiply@1 3x0 3x0")]
    [InlineData("transport.coupling-cost@1 0x0 2x2")]
    [InlineData("matrix.append-row@1 0x0 v2")]
    [InlineData("matrix.append-row@1 3x0 v3")]
    [InlineData("matrix.append-row@1 3x0 v2")]
    [InlineData("matrix.multiply-vector@1 0x0 v2")]
    [InlineData("matrix.multiply-vector@1 0x3 v0")]
    [InlineData("matrix.multiply-vector@1 3x0 v3")]
    [InlineData("matrix.multiply-vector@1 3x0 v2")]
    [InlineData("matrix.solve@1 0x0 v2")]
    [InlineData("matrix.solve@1 0x3 v0")]
    [InlineData("matrix.solve@1 0x3 v3")]
    [InlineData("matrix.solve@1 0x3 v2")]
    [InlineData("transport.assignment-cost@1 0x3 v0")]
    [InlineData("transport.assignment-cost@1 0x3 v3")]
    [InlineData("transport.assignment-cost@1 0x3 v2")]
    [InlineData("markov.entropy-production@1 0x0 v2")]
    [InlineData("matrix.integer-power@1 0x3 s0")]
    [InlineData("matrix.integer-power@1 0x3 s2")]
    [InlineData("matrix.integer-power@1 3x0 s0")]
    [InlineData("matrix.integer-power@1 3x0 s2")]
    [InlineData("matrix.perron-value@1 3x0 s2")]
    [InlineData("matrix.perron-vector@1 0x3 s2")]
    [InlineData("matrix.perron-vector@1 3x0 s2")]
    public void CoreClrRefusesAShapeThatDoesNotFit(string pair)
    {
        ArgumentNullException.ThrowIfNull(pair);
        var parts = pair.Split(' ');
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var inputs = new Dictionary<string, MathBlockValue>(StringComparer.Ordinal);
        var nodes = new int[parts.Length - 1];
        for (var index = 0; index < nodes.Length; index++)
        {
            var name = string.Create(CultureInfo.InvariantCulture, $"input{index}");
            var value = Value(parts[index + 1]);
            inputs.Add(name, value);
            nodes[index] = builder.Input(name, value.Type);
        }

        var identity = parts[0].Split('@');
        _ = builder.Output("result", builder.Apply(identity[0], int.Parse(identity[1], CultureInfo.InvariantCulture), nodes));

        var result = builder.Build().Evaluate(inputs)["result"];

        Assert.False(result.IsValid);
    }

    private static MathBlockValue Value(string shape)
    {
        if (shape[0] == 's')
            return MathBlockValue.Scalar(float.Parse(shape[1..], CultureInfo.InvariantCulture));
        if (shape[0] == 'v')
            return MathBlockValue.Vector(Enumerable.Range(0, int.Parse(shape[1..], CultureInfo.InvariantCulture)).Select(position => (float)position));
        var size = shape.Split('x').Select(part => int.Parse(part, CultureInfo.InvariantCulture)).ToArray();
        return MathBlockCatalog.Standard.Get("matrix.outer-product").Evaluate([
            MathBlockValue.Vector(Enumerable.Repeat(1f, size[0])),
            MathBlockValue.Vector(Enumerable.Repeat(1f, size[1]))]);
    }
}
