namespace Supprocom.MathBlocks;

public static partial class MathBlockVectorMath
{
    /// <summary>Computes the <c>sequence.rolling-standard-deviation@1</c> mathematical operation.</summary>
    public static float[] RollingStandardDeviation(IReadOnlyList<float> values, int width)
    {
        ArgumentNullException.ThrowIfNull(values);
        var result = new float[values.Count - width + 1];
        RollingStandardDeviationSpan(MathBlockSpans.AsSpan(values), width, result);
        return result;
    }

    // One deviation per row of the output: that of the width values from the row on.
    internal static void RollingStandardDeviationSpan(ReadOnlySpan<float> values, int width, Span<float> output)
    {
        for (var start = 0; start < output.Length; start++)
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

            output[start] = Math.Sqrt(sumSquares / width) / scale;
        }
    }
}
