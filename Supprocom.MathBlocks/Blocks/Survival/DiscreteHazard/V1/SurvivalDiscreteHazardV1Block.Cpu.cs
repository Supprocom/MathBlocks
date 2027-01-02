
namespace Supprocom.MathBlocks;

internal static partial class MathBlockAdvanced
{
    /// <summary>Computes the <c>survival.discrete-hazard@1</c> mathematical operation.</summary>
    public static float[] DiscreteHazard(IReadOnlyList<float> probabilities)
    {
        ArgumentNullException.ThrowIfNull(probabilities);
        var result = new float[probabilities.Count];
        DiscreteHazardSpan(MathBlockSpans.AsSpan(probabilities), result);
        return result;
    }

    internal static void DiscreteHazardSpan(ReadOnlySpan<float> probabilities, Span<float> output)
    {
        var survival = 1f;
        for (var index = 0; index < probabilities.Length; index++)
        {
            output[index] = probabilities[index] / survival;
            survival -= probabilities[index];
        }
    }
}
