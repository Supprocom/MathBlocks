using System.Runtime.InteropServices;

namespace Supprocom.MathBlocks.Tests.TwinProof;

/// <summary>The driver's event calls, imported under the same library name as the test driver wrapper, whose resolver maps it to the driver library.</summary>
internal static class TwinCudaEvents
{
    [DllImport("nvcuda.dll", CallingConvention = CallingConvention.Cdecl)]
    internal static extern int cuEventCreate(out IntPtr events, uint flags);

    [DllImport("nvcuda.dll", CallingConvention = CallingConvention.Cdecl)]
    internal static extern int cuEventRecord(IntPtr events, IntPtr stream);

    [DllImport("nvcuda.dll", CallingConvention = CallingConvention.Cdecl)]
    internal static extern int cuEventSynchronize(IntPtr events);

    [DllImport("nvcuda.dll", CallingConvention = CallingConvention.Cdecl)]
    internal static extern int cuEventElapsedTime(out float milliseconds, IntPtr start, IntPtr stop);

    [DllImport("nvcuda.dll", EntryPoint = "cuEventDestroy_v2", CallingConvention = CallingConvention.Cdecl)]
    internal static extern int cuEventDestroy(IntPtr events);
}
