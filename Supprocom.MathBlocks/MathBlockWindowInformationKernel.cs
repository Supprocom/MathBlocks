namespace Supprocom.MathBlocks;

// The kernel of window.information.shannon-entropy, gini-impurity and binary-shannon-entropy. A window that is not a
// distribution by the block's own check gives NaN, which the base turns into the fill of an invalid row.
internal sealed class MathBlockWindowInformationKernel(MathBlockWindowInformationKernel.Form form) : MathBlockWindowSliceKernel
{
    internal enum Form
    {
        ShannonEntropy,
        GiniImpurity,
        BinaryShannonEntropy
    }

    // The products of Dot(p, p), reused across the rows of a thread.
    [ThreadStatic]
    private static float[]? scratch;

    protected override float Evaluate(ReadOnlySpan<float> window)
    {
        if (!ProbabilityMathBlocks.IsDistributionSpan(window))
            return float.NaN;
        switch (form)
        {
            case Form.ShannonEntropy:
                return MathBlockProbability.ShannonEntropySpan(window);
            case Form.GiniImpurity:
                var buffer = scratch;
                if (buffer is null || buffer.Length < window.Length)
                    scratch = buffer = new float[window.Length];
                return 1f - MathBlockVectorMath.DotSelfSpan(window, buffer);
            default:
                return MathBlockProbability.ShannonEntropySpan(window) / Math.Log(2f);
        }
    }
}
