using System.Runtime.InteropServices;

namespace Supprocom.MathBlocks.Cuda;

// The limits of the CUDA device that bound the launch options and size multiprocessor-resident grids:
// CU_DEVICE_ATTRIBUTE_MAX_THREADS_PER_BLOCK, CU_DEVICE_ATTRIBUTE_MAX_GRID_DIM_X and CU_DEVICE_ATTRIBUTE_MULTIPROCESSOR_COUNT.
[StructLayout(LayoutKind.Sequential)]
internal readonly record struct MathBlockCudaDeviceLimits(int MaximumThreadsPerBlock, int MaximumGridX, int MultiprocessorCount)
{
    public MathBlockCudaDeviceLimits(int maximumThreadsPerBlock, int maximumGridX)
        : this(maximumThreadsPerBlock, maximumGridX, 0)
    {
    }
}
