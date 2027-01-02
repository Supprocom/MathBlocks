namespace Supprocom.MathBlocks;

internal static partial class MathBlockVectorMath
{
    /// <summary>Computes the <c>vector.cumulative-product@1</c> mathematical operation.</summary>
    public static float[] CumulativeProduct(IReadOnlyList<float> values)
    {
        ArgumentNullException.ThrowIfNull(values);
        var result = new float[values.Count];
        CumulativeProductSpan(MathBlockSpans.AsSpan(values), result);
        return result;
    }

    internal static void CumulativeProductSpan(ReadOnlySpan<float> values, Span<float> output)
    {
        var product = 1f;
        for (var index = 0; index < values.Length; index++)
        {
            product *= values[index];
            output[index] = product;
        }
    }
}
