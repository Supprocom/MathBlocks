using System.Runtime.InteropServices;
using System.Text;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Compiles CUDA source to PTX with NVRTC and the compiler options the caller names, as a customer's build does. The library's own compile call fixes
/// its options, so the tests that vary an option (--prec-sqrt, --ftz, --use_fast_math) go through this one.
/// </summary>
internal static class MathBlockNvrtcWithOptions
{
    internal const string LibraryName = "mathblocks-test-nvrtc";

    /// <summary>The result of one compilation: the return code, the compiler log and the PTX (empty when the compilation failed).</summary>
    internal readonly record struct Result(int Code, string Log, byte[] Ptx);

    /// <summary>Compiles the source with the given options and returns the code, the log and the PTX.</summary>
    internal static Result Compile(string source, params string[] options)
    {
        MathBlockCudaTestDriverResolver.Register();
        Check(nvrtcCreateProgram(out var program, source, "mathblocks-test.cu", 0, IntPtr.Zero, IntPtr.Zero), "nvrtcCreateProgram");
        var pointers = new IntPtr[options.Length];
        try
        {
            for (var index = 0; index < options.Length; index++)
                pointers[index] = Marshal.StringToCoTaskMemUTF8(options[index]);
            var code = nvrtcCompileProgram(program, pointers.Length, pointers);
            Check(nvrtcGetProgramLogSize(program, out var logSize), "nvrtcGetProgramLogSize");
            var logBytes = new byte[logSize];
            Check(nvrtcGetProgramLog(program, logBytes), "nvrtcGetProgramLog");
            var log = Encoding.UTF8.GetString(logBytes).TrimEnd('\0');
            if (code != 0)
                return new Result(code, log, []);
            Check(nvrtcGetPTXSize(program, out var ptxSize), "nvrtcGetPTXSize");
            var ptx = new byte[ptxSize];
            Check(nvrtcGetPTX(program, ptx), "nvrtcGetPTX");
            return new Result(0, log, ptx);
        }
        finally
        {
            foreach (var pointer in pointers)
                if (pointer != IntPtr.Zero)
                    Marshal.FreeCoTaskMem(pointer);
            _ = nvrtcDestroyProgram(ref program);
        }
    }

    private static void Check(int code, string operation)
    {
        if (code != 0)
            throw new InvalidOperationException($"{operation} failed with NVRTC result {code}.");
    }

    [DllImport(LibraryName, CallingConvention = CallingConvention.Cdecl, CharSet = CharSet.Ansi, BestFitMapping = false, ThrowOnUnmappableChar = true)]
    private static extern int nvrtcCreateProgram(
        out IntPtr program,
        [MarshalAs(UnmanagedType.LPUTF8Str)] string source,
        [MarshalAs(UnmanagedType.LPUTF8Str)] string name,
        int headerCount,
        IntPtr headers,
        IntPtr includeNames);

    [DllImport(LibraryName, CallingConvention = CallingConvention.Cdecl)]
    private static extern int nvrtcCompileProgram(IntPtr program, int optionCount, IntPtr[] options);

    [DllImport(LibraryName, CallingConvention = CallingConvention.Cdecl)]
    private static extern int nvrtcGetProgramLogSize(IntPtr program, out nint size);

    [DllImport(LibraryName, CallingConvention = CallingConvention.Cdecl)]
    private static extern int nvrtcGetProgramLog(IntPtr program, byte[] log);

    [DllImport(LibraryName, CallingConvention = CallingConvention.Cdecl)]
    private static extern int nvrtcGetPTXSize(IntPtr program, out nint size);

    [DllImport(LibraryName, CallingConvention = CallingConvention.Cdecl)]
    private static extern int nvrtcGetPTX(IntPtr program, byte[] ptx);

    [DllImport(LibraryName, CallingConvention = CallingConvention.Cdecl)]
    private static extern int nvrtcDestroyProgram(ref IntPtr program);
}
