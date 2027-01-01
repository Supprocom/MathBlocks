#pragma warning disable CS0078, CS0649

using Supprocom.CSharp2CUDA;

// The CUDA entry points of the single-precision bit-level primitives (MathBlockBits32). Only the tests transpile this file, next to MathBlockBits32.cs and
// MathBlockBitsSweep.cs, so the CSharp2CUDA attributes never reach Supprocom.MathBlocks.
//
// bits32_checksum folds the checksum of one function (a number of MathBlockBitsSweep.Evaluate32) over the patterns below count; with a count of 2^32 that is
// every single-precision pattern. The thread's partial sum goes to partial[thread]; the host adds them, and a result that equals the CoreCLR checksum of the
// same function is a result that equals the CoreCLR bits for every operand. bits32_probe runs one function over operands the host supplies and stores the
// result bits, to show a mismatch.
[TranspileToCUDA]
internal static unsafe class MathBlockBitsDevice
{
    [CudaGlobal(Name = "bits32_checksum")]
    private static void Checksum32(ulong* partial, ulong count, int function)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        ulong sum = 0ul;
        for (ulong i = index; i < count; i += stride)
        {
            uint operand = (uint)i;
            sum += MathBlockBitsSweep.Mix32(operand, MathBlockBitsSweep.Evaluate32(function, operand));
        }

        partial[index] = sum;
    }

    [CudaGlobal(Name = "bits32_probe")]
    private static void Probe32(uint* operands, uint* results, ulong count, int function)
    {
        ulong index = (ulong)(Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X);
        ulong stride = (ulong)(Cuda.GridDim.X * Cuda.BlockDim.X);
        for (ulong i = index; i < count; i += stride)
            results[i] = MathBlockBitsSweep.Evaluate32(function, operands[i]);
    }
}
