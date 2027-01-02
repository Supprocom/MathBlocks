
namespace Supprocom.MathBlocks;

internal static partial class MathBlockAdvanced
{
    /// <summary>Computes the <c>order.isotonic-regression@1</c> mathematical operation.</summary>
    public static float[] IsotonicRegression(IReadOnlyList<float> values)
    {
        ArgumentNullException.ThrowIfNull(values);
        var count = values.Count;
        var result = new float[count];
        IsotonicRegressionSpan(MathBlockSpans.AsSpan(values), new float[count], new int[count], new int[count], result);
        return result;
    }

    internal static void IsotonicRegressionSpan(ReadOnlySpan<float> values, Span<float> means, Span<int> weights, Span<int> starts, Span<float> output)
    {
        var blockCount = 0;
        for (var index = 0; index < values.Length; index++)
        {
            means[blockCount] = values[index];
            weights[blockCount] = 1;
            starts[blockCount] = index;
            blockCount++;
            while (blockCount >= MathBlockSampleSizes.Pair && means[blockCount - 2] > means[blockCount - 1])
            {
                var combinedWeight = weights[blockCount - 2] + weights[blockCount - 1];
                means[blockCount - 2] = (means[blockCount - 2] * weights[blockCount - 2] + means[blockCount - 1] * weights[blockCount - 1]) / combinedWeight;
                weights[blockCount - 2] = combinedWeight;
                blockCount--;
            }
        }

        for (var block = 0; block < blockCount; block++)
        {
            // Every block before the last ends where the next block starts; the last block ends with the values.
            var end = block < blockCount - MathBlockSampleSizes.Single ? starts[block + 1] : values.Length;
            output[starts[block]..end].Fill(means[block]);
        }
    }
}
