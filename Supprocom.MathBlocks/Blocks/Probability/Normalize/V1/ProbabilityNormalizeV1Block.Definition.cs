namespace Supprocom.MathBlocks;

internal static partial class ProbabilityMathBlocks
{
    internal static readonly MathBlockFeature ProbabilityNormalizeV1 = new(
        "probability.normalize@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Probability, 24,
        () => CreateVectorUnary("probability.normalize", MathBlockValue.Vector([1f, 3f]), [0.25f, 0.75f]));
}
