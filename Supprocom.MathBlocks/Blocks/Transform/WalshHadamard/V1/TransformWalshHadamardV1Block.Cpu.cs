
namespace Supprocom.MathBlocks;

internal static partial class MathBlockAdvanced
{
    /// <summary>Computes the <c>transform.walsh-hadamard@1</c> mathematical operation.</summary>
    public static float[] WalshHadamard(IReadOnlyList<float> values)
    {
        ArgumentNullException.ThrowIfNull(values);
        var result = new float[values.Count];
        WalshHadamardSpan(MathBlockSpans.AsSpan(values), result);
        return result;
    }

    internal static void WalshHadamardSpan(ReadOnlySpan<float> values, Span<float> output)
    {
        values.CopyTo(output);
        for (var width = 1; width < output.Length; width *= MathBlockSampleSizes.Pair)
        {
            for (var start = 0; start < output.Length; start += MathBlockSampleSizes.Pair * width)
            {
                for (var offset = 0; offset < width; offset++)
                {
                    var left = output[start + offset];
                    var right = output[start + width + offset];
                    output[start + offset] = left + right;
                    output[start + width + offset] = left - right;
                }
            }
        }

        var scale = 1f / Math.Sqrt(output.Length);
        for (var index = 0; index < output.Length; index++)
            output[index] *= scale;
    }
}
