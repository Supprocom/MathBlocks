namespace Supprocom.MathBlocks.Cuda;

// CUDA driver API stream flags passed by MathBlocks, with the driver enumeration values.
internal enum CudaStreamFlags : uint
{
    Default,
    NonBlocking
}
