namespace Supprocom.MathBlocks;

public static partial class MathBlockVectorMath
{
    /// <summary>Computes the <c>sequence.rolling-standard-deviation@1</c> mathematical operation.</summary>
    public static float[] RollingStandardDeviation(IReadOnlyList<float> values, int width)
    {
        ArgumentNullException.ThrowIfNull(values);
        var result = new float[values.Count - width + 1];
        for (var start = 0; start < result.Length; start++)
        {
            var largest = 0f;
            for (var index = 0; index < width; index++)
                largest = MathBlockSquareScale.Larger(largest, values[start + index]);
            var scale = MathBlockSquareScale.Of(largest);
            var mean = 0f;
            for (var index = 0; index < width; index++)
                mean += values[start + index] * scale;
            mean /= width;
            var sumSquares = 0f;
            for (var index = 0; index < width; index++)
            {
                var difference = values[start + index] * scale - mean;
                sumSquares += difference * difference;
            }

            result[start] = Math.Sqrt(sumSquares / width) / scale;
        }

        return result;
    }
}
