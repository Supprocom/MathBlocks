namespace Supprocom.MathBlocks;

internal static partial class AdvancedMathBlocks
{
    internal static readonly MathBlockFeature TransformWalshHadamardV1 = new(
        "transform.walsh-hadamard@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.SequencePath, 12,
        () => CreateVectorUnary("transform.walsh-hadamard", MathBlockValue.Vector([1f, 1f]), [Math.Sqrt(2f), 0f], SameVector));
}
