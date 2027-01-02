
namespace Supprocom.MathBlocks;

internal static partial class MathBlockAdvanced
{
    /// <summary>Computes the <c>complex-matrix.pick@1</c> mathematical operation. Inputs whose lengths do not fit are an <see cref="ArgumentException"/>.</summary>
    public static MathBlockComplexMatrix PickMatrix(IReadOnlyList<Complex> nodes, IReadOnlyList<Complex> values)
    {
        ArgumentNullException.ThrowIfNull(nodes);
        ArgumentNullException.ThrowIfNull(values);
        MathBlockGuard.RequireAtLeast(values.Count, nodes.Count, nameof(values));
        var result = new Complex[nodes.Count * nodes.Count];
        for (var row = 0; row < nodes.Count; row++)
            for (var column = 0; column < nodes.Count; column++)
            {
                var numerator = MathBlockComplex.Subtract(new Complex(1f, 0f), MathBlockComplex.Multiply(values[row], MathBlockComplex.Conjugate(values[column])));
                var denominator = MathBlockComplex.Subtract(new Complex(1f, 0f), MathBlockComplex.Multiply(nodes[row], MathBlockComplex.Conjugate(nodes[column])));
                result[row * nodes.Count + column] = MathBlockComplex.Divide(numerator, denominator);
            }

        return new MathBlockComplexMatrix(nodes.Count, nodes.Count, result, true);
    }
}
