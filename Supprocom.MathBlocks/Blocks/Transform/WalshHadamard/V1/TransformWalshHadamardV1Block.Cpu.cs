
namespace Supprocom.MathBlocks;

public static partial class MathBlockAdvanced
{
    /// <summary>Computes the <c>transform.walsh-hadamard@1</c> mathematical operation.</summary>
    public static float[] WalshHadamard(IReadOnlyList<float> values)
    {
        ArgumentNullException.ThrowIfNull(values);
        var result = MathBlockCollectionPrimitives.Copy(values);
        for (var width = 1; width < result.Length; width *= MathBlockSampleSizes.Pair)
        {
            for (var start = 0; start < result.Length; start += MathBlockSampleSizes.Pair * width)
            {
                for (var offset = 0; offset < width; offset++)
                {
                    var left = result[start + offset];
                    var right = result[start + width + offset];
                    result[start + offset] = left + right;
                    result[start + width + offset] = left - right;
                }
            }
        }

        var scale = 1f / Math.Sqrt(result.Length);
        for (var index = 0; index < result.Length; index++)
            result[index] *= scale;
        return result;
    }
}
