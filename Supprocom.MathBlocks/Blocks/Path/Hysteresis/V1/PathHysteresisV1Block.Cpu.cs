
namespace Supprocom.MathBlocks;

internal static partial class MathBlockPath
{
    /// <summary>Computes the <c>path.hysteresis@1</c> mathematical operation.</summary>
    public static float[] Hysteresis(IReadOnlyList<float> values, float lower, float upper)
    {
        ArgumentNullException.ThrowIfNull(values);
        var result = new float[values.Count];
        HysteresisSpan(MathBlockSpans.AsSpan(values), lower, upper, result);
        return result;
    }

    internal static void HysteresisSpan(ReadOnlySpan<float> values, float lower, float upper, Span<float> output)
    {
        var state = 0f;
        for (var index = 0; index < values.Length; index++)
        {
            if (values[index] >= upper)
                state = 1f;
            else if (values[index] <= lower)
                state = -1f;
            output[index] = state;
        }
    }
}
