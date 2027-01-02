
namespace Supprocom.MathBlocks;

internal static partial class MathBlockPath
{
    /// <summary>Computes the <c>transform.haar@1</c> mathematical operation.</summary>
    public static float[] HaarTransform(IReadOnlyList<float> values)
    {
        ArgumentNullException.ThrowIfNull(values);
        var result = new float[values.Count];
        HaarTransformSpan(MathBlockSpans.AsSpan(values), new float[values.Count], result);
        return result;
    }

    internal static void HaarTransformSpan(ReadOnlySpan<float> values, Span<float> work, Span<float> output)
    {
        values.CopyTo(output);
        var length = values.Length;
        var scale = 1f / Math.Sqrt(2f);
        while (length > 1)
        {
            var half = length / 2;
            for (var index = 0; index < half; index++)
            {
                work[index] = (output[2 * index] + output[2 * index + 1]) * scale;
                work[half + index] = (output[2 * index] - output[2 * index + 1]) * scale;
            }

            work[..length].CopyTo(output[..length]);
            length = half;
        }
    }
}
