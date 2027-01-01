namespace Supprocom.MathBlocks;

// Host-side forwarding wrapper so MathBlockPairMoments can call the scaling that one-series statistics use as well, on
// CoreCLR, while the Statistics CUDA unit links to Shared/MathBlockPairScaleExternals.cs.
internal static unsafe class MathBlockPairScale
{
    public static float Of(float largest) => MathBlockSquareScale.Of(largest);

    public static float Of(float largest, int highExponent) => MathBlockSquareScale.Of(largest, highExponent);

    public static float ScaleByPowerOfTwo(float value, int power) => MathBlockSquareScale.ScaleByPowerOfTwo(value, power);

    public static float ScaledSum([CudaReadOnly] float* values, int count, float scale) =>
        MathBlockSquareScale.ScaledSum(new ReadOnlySpan<float>(values, count), scale);

    public static float ScaledVariance([CudaReadOnly] float* values, int count, float scale) =>
        MathBlockStatistics.ScaledPopulationVariance(new ReadOnlySpan<float>(values, count), scale);

    public static int ILogB(float value) => MathBlockBits32.ILogB(value);

    public static float Sqrt(float value) => Math.Sqrt(value);
}

// Marks a pointer parameter that is only read. The device translation reads the CSharp2CUDA attribute of this name in its
// place (Shared/MathBlockPairScaleExternals.cs).
[AttributeUsage(AttributeTargets.Parameter)]
internal sealed class CudaReadOnlyAttribute : Attribute;
