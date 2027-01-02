using System.Runtime.InteropServices;
using System.Text;

namespace Supprocom.MathBlocks.ExternalConsumer;

/// <summary>Compiles CUDA source to PTX with the NVRTC of the installed CUDA Toolkit. MathBlocks supplies the source and the options.</summary>
internal static class Nvrtc
{
    internal const string LibraryName = "nvrtc";

    /// <summary>Loads the first NVRTC the system library loader finds, or returns zero.</summary>
    internal static IntPtr Load()
    {
        string[] names = OperatingSystem.IsWindows()
            ? ["nvrtc64_130_0.dll", "nvrtc64_120_0.dll"]
            : ["libnvrtc.so.13", "libnvrtc.so.12", "libnvrtc.so"];
        foreach (var name in names)
            if (NativeLibrary.TryLoad(name, out var handle))
                return handle;
        return IntPtr.Zero;
    }

    internal static byte[] Compile(string source, string sourceName, IReadOnlyList<string> options)
    {
        Require(nvrtcCreateProgram(out var program, source, sourceName, 0, IntPtr.Zero, IntPtr.Zero), "nvrtcCreateProgram");
        var pointers = new IntPtr[options.Count];
        try
        {
            for (var index = 0; index < pointers.Length; index++)
                pointers[index] = Marshal.StringToCoTaskMemUTF8(options[index]);
            var result = nvrtcCompileProgram(program, pointers.Length, pointers);
            if (result != 0)
            {
                Require(nvrtcGetProgramLogSize(program, out var logSize), "nvrtcGetProgramLogSize");
                var log = new byte[logSize];
                Require(nvrtcGetProgramLog(program, log), "nvrtcGetProgramLog");
                throw new InvalidOperationException($"NVRTC failed with result {result}. {Encoding.UTF8.GetString(log).TrimEnd('\0')}");
            }

            Require(nvrtcGetPTXSize(program, out var size), "nvrtcGetPTXSize");
            var ptx = new byte[size];
            Require(nvrtcGetPTX(program, ptx), "nvrtcGetPTX");
            return ptx;
        }
        finally
        {
            foreach (var pointer in pointers)
                if (pointer != IntPtr.Zero)
                    Marshal.FreeCoTaskMem(pointer);
            _ = nvrtcDestroyProgram(ref program);
        }
    }

    /// <summary>Gets the version of the loaded NVRTC, such as <c>12.8</c>.</summary>
    internal static string Version()
    {
        Require(nvrtcVersion(out var major, out var minor), "nvrtcVersion");
        return string.Create(System.Globalization.CultureInfo.InvariantCulture, $"{major}.{minor}");
    }

    private static void Require(int result, string operation)
    {
        if (result != 0)
            throw new InvalidOperationException($"{operation} failed with NVRTC result {result}.");
    }

    [DllImport(LibraryName, CallingConvention = CallingConvention.Cdecl)]
    private static extern int nvrtcVersion(out int major, out int minor);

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
