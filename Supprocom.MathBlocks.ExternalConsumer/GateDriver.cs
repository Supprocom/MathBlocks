using System.Runtime.InteropServices;

namespace Supprocom.MathBlocks.ExternalConsumer;

// The consumer's own CUDA driver calls; MathBlocks supplies none of them.
internal static class GateDriver
{
    static GateDriver()
    {
        if (!OperatingSystem.IsWindows())
        {
            NativeLibrary.SetDllImportResolver(
                typeof(GateDriver).Assembly,
                static (name, _, _) =>
                    string.Equals(name, "nvcuda.dll", StringComparison.Ordinal)
                        ? LoadCuda()
                        : IntPtr.Zero);
        }
    }

    // The compute capability of device 0 as an NVRTC architecture name.
    public static string Initialize()
    {
        Require(cuInit(0), "cuInit");
        Require(cuDeviceGet(out var device, 0), "cuDeviceGet");
        Require(cuDevicePrimaryCtxRetain(out var context, device), "cuDevicePrimaryCtxRetain");
        Require(cuCtxSetCurrent(context), "cuCtxSetCurrent");
        Require(cuDeviceGetAttribute(out var major, 75, device), "cuDeviceGetAttribute(major)");
        Require(cuDeviceGetAttribute(out var minor, 76, device), "cuDeviceGetAttribute(minor)");
        return $"compute_{major}{minor}";
    }

    public static void Require(int result, string operation)
    {
        if (result != 0)
            throw new InvalidOperationException($"{operation} failed with CUDA result {result}.");
    }

    private static IntPtr LoadCuda()
    {
        if (NativeLibrary.TryLoad("libcuda.so.1", out var handle))
            return handle;
        return NativeLibrary.TryLoad("libcuda.so", out handle) ? handle : IntPtr.Zero;
    }

    [DllImport("nvcuda.dll", CallingConvention = CallingConvention.Cdecl)]
    public static extern int cuInit(uint flags);

    [DllImport("nvcuda.dll", CallingConvention = CallingConvention.Cdecl)]
    public static extern int cuDeviceGet(out int device, int ordinal);

    [DllImport("nvcuda.dll", CallingConvention = CallingConvention.Cdecl)]
    public static extern int cuDeviceGetAttribute(out int value, int attribute, int device);

    [DllImport("nvcuda.dll", CallingConvention = CallingConvention.Cdecl)]
    public static extern int cuDevicePrimaryCtxRetain(out IntPtr context, int device);

    [DllImport("nvcuda.dll", CallingConvention = CallingConvention.Cdecl)]
    public static extern int cuCtxSetCurrent(IntPtr context);

    [DllImport("nvcuda.dll", CallingConvention = CallingConvention.Cdecl)]
    public static extern int cuModuleLoadData(out IntPtr module, byte[] image);

    [DllImport("nvcuda.dll", CallingConvention = CallingConvention.Cdecl, CharSet = CharSet.Ansi,
        BestFitMapping = false, ThrowOnUnmappableChar = true)]
    public static extern int cuModuleGetFunction(
        out IntPtr function,
        IntPtr module,
        [MarshalAs(UnmanagedType.LPUTF8Str)] string name);

    [DllImport("nvcuda.dll", CallingConvention = CallingConvention.Cdecl)]
    public static extern int cuModuleUnload(IntPtr module);

    [DllImport("nvcuda.dll", EntryPoint = "cuMemAlloc_v2", CallingConvention = CallingConvention.Cdecl)]
    public static extern int cuMemAlloc(out ulong devicePointer, UIntPtr bytes);

    [DllImport("nvcuda.dll", EntryPoint = "cuMemFree_v2", CallingConvention = CallingConvention.Cdecl)]
    public static extern int cuMemFree(ulong devicePointer);

    [DllImport("nvcuda.dll", EntryPoint = "cuMemcpyHtoD_v2", CallingConvention = CallingConvention.Cdecl)]
    public static extern int cuMemcpyHtoD(ulong destination, IntPtr source, UIntPtr bytes);

    [DllImport("nvcuda.dll", EntryPoint = "cuMemcpyDtoH_v2", CallingConvention = CallingConvention.Cdecl)]
    public static extern int cuMemcpyDtoH(IntPtr destination, ulong source, UIntPtr bytes);

    [DllImport("nvcuda.dll", CallingConvention = CallingConvention.Cdecl)]
    public static extern int cuStreamCreate(out IntPtr stream, uint flags);

    [DllImport("nvcuda.dll", EntryPoint = "cuStreamDestroy_v2", CallingConvention = CallingConvention.Cdecl)]
    public static extern int cuStreamDestroy(IntPtr stream);

    [DllImport("nvcuda.dll", CallingConvention = CallingConvention.Cdecl)]
    public static extern int cuStreamSynchronize(IntPtr stream);

    [DllImport("nvcuda.dll", CallingConvention = CallingConvention.Cdecl)]
    public static extern int cuLaunchKernel(
        IntPtr function,
        uint gridX,
        uint gridY,
        uint gridZ,
        uint blockX,
        uint blockY,
        uint blockZ,
        uint sharedMemoryBytes,
        IntPtr stream,
        IntPtr kernelParameters,
        IntPtr extra);
}
