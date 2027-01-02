namespace Supprocom.MathBlocks;

internal static partial class MathBlockVectorMath
{
    /// <summary>Computes the <c>vector.geometric-mean@1</c> mathematical operation.</summary>
    public static float GeometricMean(IReadOnlyList<float> values)
    {
        ArgumentNullException.ThrowIfNull(values);
        var logarithms = new float[values.Count];
        for (var index = 0; index < values.Count; index++)
            logarithms[index] = MathBlockScalar.NaturalLogarithm(values[index]);
        return MathBlockScalar.Exponential(Mean(logarithms));
    }
}
