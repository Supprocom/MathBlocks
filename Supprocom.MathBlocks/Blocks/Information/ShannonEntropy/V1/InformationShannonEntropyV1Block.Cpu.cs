namespace Supprocom.MathBlocks;

public static partial class MathBlockProbability
{
    /// <summary>Computes the <c>information.shannon-entropy@1</c> mathematical operation.</summary>
    public static float ShannonEntropy(IReadOnlyList<float> probabilities)
    {
        ArgumentNullException.ThrowIfNull(probabilities);
        if (MathBlockSpans.TryGet(probabilities, out var span))
            return ShannonEntropySpan(span);

        var entropy = 0f;
        for (var index = 0; index < probabilities.Count; index++)
            if (probabilities[index] > 0f)
                entropy -= probabilities[index] * MathBlockScalar.NaturalLogarithm(probabilities[index]);
        return entropy;
    }

    // The span form of ShannonEntropy, shared with the window kernels: the same accumulation in the same order.
    internal static float ShannonEntropySpan(ReadOnlySpan<float> probabilities)
    {
        var entropy = 0f;
        for (var index = 0; index < probabilities.Length; index++)
            if (probabilities[index] > 0f)
                entropy -= probabilities[index] * MathBlockScalar.NaturalLogarithm(probabilities[index]);
        return entropy;
    }

    // The span form of ShannonEntropy, shared with the window kernels: the same accumulation in the same order.
    internal static float ShannonEntropySpan(ReadOnlySpan<float> probabilities)
    {
        var entropy = 0f;
        for (var index = 0; index < probabilities.Length; index++)
            if (probabilities[index] > 0f)
                entropy -= probabilities[index] * Math.Log(probabilities[index]);
        return entropy;
    }
}
