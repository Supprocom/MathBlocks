
namespace Supprocom.MathBlocks;

/// <summary>Defines the Math Block Path contract.</summary>
internal static partial class MathBlockPath
{
    /// <summary>Computes the <c>path.cumulative-deviation@1</c> mathematical operation.</summary>
    public static float[] CumulativeDeviation(IReadOnlyList<float> values, float reference)
    {
        ArgumentNullException.ThrowIfNull(values);
        var result = new float[values.Count];
        CumulativeDeviationSpan(MathBlockSpans.AsSpan(values), reference, result);
        return result;
    }

    internal static void CumulativeDeviationSpan(ReadOnlySpan<float> values, float reference, Span<float> output)
    {
        var sum = 0f;
        for (var index = 0; index < values.Length; index++)
        {
            sum += values[index] - reference;
            output[index] = sum;
        }
    }
}
