namespace Supprocom.MathBlocks.Cuda;

// CUDA driver API device attribute values passed by MathBlocks, with the driver enumeration numbers.
internal enum CudaDeviceAttribute
{
    MaxThreadsPerBlock = 1,
    MaxGridDimX = 5,
    MultiprocessorCount = 16,
    ComputeCapabilityMajor = 75,
    ComputeCapabilityMinor = 76
}
