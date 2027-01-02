namespace Supprocom.MathBlocks;

internal static partial class MathBlockVectorMath
{
    /// <summary>Computes the <c>vector.power@1</c> mathematical operation.</summary>
    public static float[] Power(IReadOnlyList<float> values, float exponent)
    {
        ArgumentNullException.ThrowIfNull(values);
        var result = Map(values, static value => value);
        MathBlockSingleElementaryVector.Power(result, exponent, result);
        return result;
    }
}
