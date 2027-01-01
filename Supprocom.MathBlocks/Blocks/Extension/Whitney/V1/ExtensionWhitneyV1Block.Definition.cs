namespace Supprocom.MathBlocks;

internal static partial class AdvancedMathBlocks
{
    internal static readonly MathBlockFeature ExtensionWhitneyV1 = new(
        "extension.whitney@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Advanced, 5,
        () => CreateLipschitzExtension("extension.whitney"));
}
