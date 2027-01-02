namespace Supprocom.MathBlocks;

/// <summary>Defines the Math Block Vector Math contract.</summary>
internal static partial class MathBlockVectorMath
{
    /// <summary>Computes the <c>sequence.convolution@1</c> mathematical operation.</summary>
    public static float[] Convolution(IReadOnlyList<float> left, IReadOnlyList<float> right)
    {
        ArgumentNullException.ThrowIfNull(left);
        ArgumentNullException.ThrowIfNull(right);
        var result = new float[left.Count + right.Count - 1];
        ConvolutionSpan(MathBlockSpans.AsSpan(left), MathBlockSpans.AsSpanSecond(right), result);
        return result;
    }

    // Adds the products of the two series to an output that the caller has cleared.
    internal static void ConvolutionSpan(ReadOnlySpan<float> left, ReadOnlySpan<float> right, Span<float> output)
    {
        for (var leftIndex = 0; leftIndex < left.Length; leftIndex++)
        {
            var leftValue = left[leftIndex];
            for (var rightIndex = 0; rightIndex < right.Length; rightIndex++)
                output[leftIndex + rightIndex] += leftValue * right[rightIndex];
        }
    }
}
