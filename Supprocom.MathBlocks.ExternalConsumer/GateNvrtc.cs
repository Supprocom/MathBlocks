using System.Runtime.InteropServices;
using System.Text;

namespace Supprocom.MathBlocks.ExternalConsumer;

// Compiles a consumer source to PTX for a stated architecture with the NVRTC library the package itself loads. NVRTC needs no CUDA
// device, so the compile can run before the device is taken. The options are those of MathBlockCudaDeviceModule.CompilePtx.
internal static unsafe class GateNvrtc
{
    public static byte[] CompilePtx(string source, string name, string architecture)
    {
        var library = NativeLibrary.Load(MathBlockCudaNvrtcLibrary.Current.Path);
        var create = (delegate* unmanaged[Cdecl]<out IntPtr, byte*, byte*, int, IntPtr, IntPtr, int>)NativeLibrary.GetExport(library, "nvrtcCreateProgram");
        var compile = (delegate* unmanaged[Cdecl]<IntPtr, int, IntPtr*, int>)NativeLibrary.GetExport(library, "nvrtcCompileProgram");
        var ptxSize = (delegate* unmanaged[Cdecl]<IntPtr, out nint, int>)NativeLibrary.GetExport(library, "nvrtcGetPTXSize");
        var ptxGet = (delegate* unmanaged[Cdecl]<IntPtr, byte*, int>)NativeLibrary.GetExport(library, "nvrtcGetPTX");
        var logSize = (delegate* unmanaged[Cdecl]<IntPtr, out nint, int>)NativeLibrary.GetExport(library, "nvrtcGetProgramLogSize");
        var logGet = (delegate* unmanaged[Cdecl]<IntPtr, byte*, int>)NativeLibrary.GetExport(library, "nvrtcGetProgramLog");
        var destroy = (delegate* unmanaged[Cdecl]<IntPtr*, int>)NativeLibrary.GetExport(library, "nvrtcDestroyProgram");

        var sourceBytes = Encoding.UTF8.GetBytes(source + "\0");
        var nameBytes = Encoding.UTF8.GetBytes(name + "\0");
        IntPtr program;
        fixed (byte* sourcePointer = sourceBytes)
        fixed (byte* namePointer = nameBytes)
            Require(create(out program, sourcePointer, namePointer, 0, IntPtr.Zero, IntPtr.Zero), "nvrtcCreateProgram");
        var options = new[] { $"-arch={architecture}", "--fmad=false", "--prec-div=true", "--prec-sqrt=true" };
        var pointers = new IntPtr[options.Length];
        try
        {
            for (var index = 0; index < options.Length; index++)
                pointers[index] = Marshal.StringToCoTaskMemUTF8(options[index]);
            int result;
            fixed (IntPtr* optionPointers = pointers)
                result = compile(program, pointers.Length, optionPointers);
            if (result != 0)
            {
                _ = logSize(program, out var size);
                var log = new byte[size];
                fixed (byte* logPointer = log)
                    _ = logGet(program, logPointer);
                throw new InvalidOperationException($"NVRTC failed with result {result}: {Encoding.UTF8.GetString(log).TrimEnd('\0')}");
            }
            Require(ptxSize(program, out var length), "nvrtcGetPTXSize");
            var ptx = new byte[length];
            fixed (byte* ptxPointer = ptx)
                Require(ptxGet(program, ptxPointer), "nvrtcGetPTX");
            return ptx;
        }
        finally
        {
            foreach (var pointer in pointers)
                if (pointer != IntPtr.Zero)
                    Marshal.FreeCoTaskMem(pointer);
            _ = destroy(&program);
        }
    }

    private static void Require(int result, string operation)
    {
        if (result != 0)
            throw new InvalidOperationException($"{operation} failed with NVRTC result {result}.");
    }
}
