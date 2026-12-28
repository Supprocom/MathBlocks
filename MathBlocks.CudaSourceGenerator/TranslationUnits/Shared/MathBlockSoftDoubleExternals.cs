using Supprocom.CSharp2CUDA;

namespace Supprocom.MathBlocks;

// Device-side forwarding wrapper for MathBlockSingleElementary.IntegerPower, calling the four
// MathBlockSoftDouble helpers defined later in the Window unit without hardware fp64 intrinsics.
internal static class MathBlockSoftDoubleCalls
{
    [CudaDevice]
    public static ulong FromSingle(uint bits) => cs2cuda_global_namespace_MathBlockSoftDouble_FromSingle_b6df1c6fa35ace59(bits);

    [CudaDevice]
    public static ulong Mul(ulong left, ulong right) => cs2cuda_global_namespace_MathBlockSoftDouble_Mul_1def8519b5034941(left, right);

    [CudaDevice]
    public static ulong Div(ulong left, ulong right) => cs2cuda_global_namespace_MathBlockSoftDouble_Div_e0b15a19922764e8(left, right);

    [CudaDevice]
    public static uint ToSingle(ulong value) => cs2cuda_global_namespace_MathBlockSoftDouble_ToSingle_beb6890c164566a0(value);

    [CudaExternal(IsPure = true)]
    private static ulong cs2cuda_global_namespace_MathBlockSoftDouble_FromSingle_b6df1c6fa35ace59(uint f) => throw new System.NotSupportedException();

    [CudaExternal(IsPure = true)]
    private static ulong cs2cuda_global_namespace_MathBlockSoftDouble_Mul_1def8519b5034941(ulong a, ulong b) => throw new System.NotSupportedException();

    [CudaExternal(IsPure = true)]
    private static ulong cs2cuda_global_namespace_MathBlockSoftDouble_Div_e0b15a19922764e8(ulong a, ulong b) => throw new System.NotSupportedException();

    [CudaExternal(IsPure = true)]
    private static uint cs2cuda_global_namespace_MathBlockSoftDouble_ToSingle_beb6890c164566a0(ulong a) => throw new System.NotSupportedException();
}
