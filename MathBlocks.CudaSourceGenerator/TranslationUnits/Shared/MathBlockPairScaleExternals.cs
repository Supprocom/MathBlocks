global using CudaReadOnlyAttribute = Supprocom.CSharp2CUDA.CudaReadOnlyAttribute;
using Supprocom.CSharp2CUDA;

namespace Supprocom.MathBlocks;

// Device-side forwarding wrapper for MathBlockPairMoments, calling the scaling functions of the Vector unit and the scaled
// variance of the Statistics unit.
internal static unsafe class MathBlockPairScale
{
    [CudaDevice]
    public static float Of(float largest) => mathblocks_square_scale(largest, 16);

    [CudaDevice]
    public static float Of(float largest, int highExponent) => mathblocks_square_scale(largest, highExponent);

    [CudaDevice]
    public static float ScaleByPowerOfTwo(float value, int power) => mathblocks_scale_power(value, power);

    [CudaDevice]
    public static float ScaledSum([CudaReadOnly] float* values, int count, float scale) => mathblocks_scaled_sum(values, count, scale);

    [CudaDevice]
    public static float ScaledVariance([CudaReadOnly] float* values, int count, float scale) =>
        mathblocks_statistics_scaled_variance(values, count, scale);

    [CudaDevice]
    public static int ILogB(float value) => mathblocks_binary_exponent(value);

    [CudaDevice]
    public static float Sqrt(float value) => mathblocks_square_root(value);

    [CudaExternal(IsPure = true)]
    private static float mathblocks_square_scale(float largest, int high_exponent) => throw new System.NotSupportedException();

    [CudaExternal(IsPure = true)]
    private static float mathblocks_scale_power(float value, int power) => throw new System.NotSupportedException();

    [CudaExternal(IsPure = true)]
    private static float mathblocks_scaled_sum([CudaReadOnly] float* values, int count, float scale) => throw new System.NotSupportedException();

    [CudaExternal(IsPure = true)]
    private static float mathblocks_statistics_scaled_variance([CudaReadOnly] float* values, int count, float scale) =>
        throw new System.NotSupportedException();

    [CudaExternal(IsPure = true)]
    private static int mathblocks_binary_exponent(float value) => throw new System.NotSupportedException();

    [CudaExternal(IsPure = true)]
    private static float mathblocks_square_root(float value) => throw new System.NotSupportedException();
}
