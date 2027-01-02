namespace Supprocom.MathBlocks;

internal static partial class MathBlockVectorMath
{
    /// <summary>Computes the <c>vector.reverse@1</c> mathematical operation.</summary>
    public static float[] Reverse(IReadOnlyList<float> values)
    {
        ArgumentNullException.ThrowIfNull(values);
        var result = new float[values.Count];
        for (var index = 0; index < values.Count; index++)
            result[index] = values[values.Count - index - 1];
        return result;
    }
}
