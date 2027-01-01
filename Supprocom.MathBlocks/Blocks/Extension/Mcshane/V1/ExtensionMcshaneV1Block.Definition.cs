namespace Supprocom.MathBlocks;

internal static partial class AdvancedMathBlocks
{
    internal static readonly MathBlockFeature ExtensionMcshaneV1 = new(
        "extension.mcshane@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Advanced, 4,
        () => CreateLipschitzExtension("extension.mcshane"));
}
