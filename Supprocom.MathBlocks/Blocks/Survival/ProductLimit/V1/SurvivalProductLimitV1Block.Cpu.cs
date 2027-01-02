
namespace Supprocom.MathBlocks;

internal static partial class MathBlockAdvanced
{
    /// <summary>Computes the <c>survival.product-limit@1</c> mathematical operation. Inputs whose lengths do not fit are an <see cref="ArgumentException"/>.</summary>
    public static float[] ProductLimitSurvival(IReadOnlyList<float> occurrences, IReadOnlyList<float> atRisk)
    {
        ArgumentNullException.ThrowIfNull(atRisk);
        ArgumentNullException.ThrowIfNull(occurrences);
        MathBlockGuard.RequireAtLeast(atRisk.Count, occurrences.Count, nameof(atRisk));
        var result = new float[occurrences.Count];
        ProductLimitSurvivalSpan(MathBlockSpans.AsSpan(occurrences), MathBlockSpans.AsSpanSecond(atRisk), result);
        return result;
    }

    internal static void ProductLimitSurvivalSpan(ReadOnlySpan<float> occurrences, ReadOnlySpan<float> atRisk, Span<float> output)
    {
        var survival = 1f;
        for (var index = 0; index < output.Length; index++)
        {
            survival *= 1f - occurrences[index] / atRisk[index];
            output[index] = survival;
        }
    }
}
