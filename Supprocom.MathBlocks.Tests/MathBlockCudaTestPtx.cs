using System.Collections.Concurrent;
using System.Reflection;
using System.Runtime.InteropServices;
using System.Text;
using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Compiles a consumer source after the device module once per distinct compile input, preferring direct CUBIN output for the current device SM architecture
/// and falling back to PTX when CUBIN extraction is unavailable, and shares compiled binaries across test processes through a disk cache.
/// When <c>MATHBLOCKS_TEST_PTX_CACHE</c> is set it names the cache directory; otherwise <c>%TEMP%/mathblocks-test-cuda-cache</c> is used.
/// <c>MATHBLOCKS_TEST_COMPILE_FOR</c>, a compute capability such as 8.6, makes the device tests only compile: each module goes into the cache
/// for that architecture without a device, and the test then ends with an error that says so.
/// The file has no test-framework dependency.
/// </summary>
internal static class MathBlockCudaTestPtx
{
    private const string DirectoryVariable = "MATHBLOCKS_TEST_PTX_CACHE";
    private const string CompileForVariable = "MATHBLOCKS_TEST_COMPILE_FOR";
    private const string DefaultDirectoryName = "mathblocks-test-cuda-cache";
    private const int ComputeCapabilityMajorAttribute = 75;
    private const int ComputeCapabilityMinorAttribute = 76;
    private const string UnitSeparator = "#ifndef CSHARP2CUDA_INTEGER_SEMANTICS_0_1";

    private static readonly string[] RunnerEntryPoints =
    [
        "mathblocks_advanced",
        "mathblocks_complex",
        "mathblocks_elementwise",
        "mathblocks_geometry",
        "mathblocks_graph",
        "mathblocks_matrix",
        "mathblocks_probability",
        "mathblocks_scalar",
        "mathblocks_sequence_path",
        "mathblocks_statistics",
        "mathblocks_transport",
        "mathblocks_vector",
        "mathblocks_vector_split",
        "mathblocks_window",
        "mathblocks_window_head"
    ];

    private static readonly ConcurrentDictionary<string, SourceEntry> Compiled = new(StringComparer.Ordinal);
    private static readonly Lazy<CompilerTarget> Target = new(ResolveTarget, LazyThreadSafetyMode.ExecutionAndPublication);

    /// <summary>Gets the unmodified full device module PTX compiled for <c>compute_86</c> with <c>--fmad=false</c>, shared across tests in this process.</summary>
    internal static readonly Lazy<string> DefaultUnmodifiedCompute86Ptx = new(CompileDefaultUnmodifiedCompute86Ptx, LazyThreadSafetyMode.ExecutionAndPublication);

    /// <summary>Gets a value indicating whether the modules are only compiled and no device is used.</summary>
    internal static bool CompilesOnly => !string.IsNullOrEmpty(Environment.GetEnvironmentVariable(CompileForVariable));

    /// <summary>Resolves the NVRTC exports and device SM architecture on the calling thread before parallel compilation.</summary>
    internal static void PrepareTarget() => _ = Target.Value;

    /// <summary>Gets the compiled device binary (CUBIN when supported, otherwise PTX) for the default domain options and <c>--fmad=false</c>. Needs a device.</summary>
    internal static byte[] Compile(string consumerSource, string sourceName) =>
        Compile(consumerSource, sourceName, MathBlockDomainOptions.Default, fusedMultiplyAdd: false);

    /// <summary>Gets the compiled device binary (CUBIN when supported, otherwise PTX) for the given domain options and contraction setting. Needs a device.</summary>
    internal static byte[] Compile(
        string consumerSource,
        string sourceName,
        MathBlockDomainOptions domainOptions,
        bool fusedMultiplyAdd = false,
        IReadOnlySet<string>? keepGlobalKernels = null,
        bool pruneToElementwiseFused = false)
    {
        ArgumentNullException.ThrowIfNull(consumerSource);
        ArgumentException.ThrowIfNullOrWhiteSpace(sourceName);
        ArgumentNullException.ThrowIfNull(domainOptions);

        var target = Target.Value;
        var baseSource = MathBlockCudaDeviceModule.GetSource(domainOptions);
        if (pruneToElementwiseFused)
            baseSource = PruneToElementwiseFusedUnits(baseSource);
        var composedSource = DemoteRunnerEntryPoints(
            baseSource + "\n" + consumerSource,
            keepGlobalKernels);
        var fmadOption = fusedMultiplyAdd ? "--fmad=true" : "--fmad=false";
        string[] keyOptions =
        [
            $"nvrtc={target.NvrtcMajor}.{target.NvrtcMinor}",
            $"architecture={target.Architecture}",
            $"extension={target.Extension}",
            fmadOption,
            "--prec-div=true",
            "--prec-sqrt=true",
            pruneToElementwiseFused ? "units=ew-fused" : "units=all"
        ];
        var key = MathBlockCudaTestModuleCache.Key(composedSource, sourceName, keyOptions);
        var entry = Compiled.GetOrAdd(
            key,
            static (name, state) => new SourceEntry(name, state.target, state.composedSource, state.sourceName, state.fmadOption),
            (target, composedSource, sourceName, fmadOption));
        try
        {
            var binary = entry.Value;
            return CompilesOnly ? throw new InvalidOperationException($"{CompileForVariable} is set: {sourceName} is compiled and not run.") : binary;
        }
        catch
        {
            // A failed compile is not kept: the next caller compiles again.
            _ = Compiled.TryRemove(new KeyValuePair<string, SourceEntry>(key, entry));
            throw;
        }
    }

    private sealed class SourceEntry
    {
        private readonly string key;
        private readonly CompilerTarget target;
        private readonly string composedSource;
        private readonly string sourceName;
        private readonly string fmadOption;
        private readonly Lazy<byte[]> compiled;

        public SourceEntry(string key, CompilerTarget target, string composedSource, string sourceName, string fmadOption)
        {
            this.key = key;
            this.target = target;
            this.composedSource = composedSource;
            this.sourceName = sourceName;
            this.fmadOption = fmadOption;
            compiled = new Lazy<byte[]>(Load, LazyThreadSafetyMode.ExecutionAndPublication);
        }

        public byte[] Value => compiled.Value;

        private byte[] Load() => ReadOrCompile(key, target.Extension, () => target.Compile(composedSource, sourceName, fmadOption));
    }

    private static byte[] ReadOrCompile(string key, string extension, Func<byte[]> compile)
    {
        var directory = Environment.GetEnvironmentVariable(DirectoryVariable);
        if (string.IsNullOrEmpty(directory))
            directory = Path.Combine(Path.GetTempPath(), DefaultDirectoryName);

        _ = Directory.CreateDirectory(directory);
        var path = Path.Combine(directory, key + extension);
        using var held = FileLock.Acquire(Path.Combine(directory, key + ".lock"));
        if (File.Exists(path))
            return File.ReadAllBytes(path);

        var binary = compile();
        var temporary = Path.Combine(directory, key + "." + Guid.NewGuid().ToString("N") + ".tmp");
        try
        {
            File.WriteAllBytes(temporary, binary);
            File.Move(temporary, path, overwrite: true);
        }
        finally
        {
            if (File.Exists(temporary))
                File.Delete(temporary);
        }

        return binary;
    }

    private static CompilerTarget ResolveTarget()
    {
        var library = MathBlockCudaNvrtcLibrary.Current;
        var assembly = typeof(MathBlockCatalog).Assembly;
        var loader = assembly.GetType("Supprocom.MathBlocks.Cuda.MathBlocksNvrtcLoader", throwOnError: true)!;
        var tryGetHandle = loader.GetMethod("TryGetHandle", BindingFlags.Static | BindingFlags.Public | BindingFlags.NonPublic)!;
        object?[] handleArguments = [IntPtr.Zero];
        if (tryGetHandle.Invoke(null, handleArguments) is not true || handleArguments[0] is not IntPtr handle || handle == IntPtr.Zero)
            throw new InvalidOperationException($"Failed to retrieve the loaded NVRTC handle for {library}.");

        var native = assembly.GetType("Supprocom.MathBlocks.Cuda.MathBlocksCudaNative", throwOnError: true)!;
        int major;
        int minor;
        if (CompilesOnly)
        {
            var capability = Version.Parse(Environment.GetEnvironmentVariable(CompileForVariable)!);
            major = capability.Major;
            minor = capability.Minor;
        }
        else
        {
            _ = InvokeStatic(native, "EnsureContext", [0]);
            var device = (int)InvokeStatic(native, "GetDevice", [0])!;
            var getAttribute = native.GetMethod("cuDeviceGetAttribute", BindingFlags.Static | BindingFlags.Public | BindingFlags.NonPublic)!;
            major = ReadDeviceAttribute(getAttribute, ComputeCapabilityMajorAttribute, device, "major");
            minor = ReadDeviceAttribute(getAttribute, ComputeCapabilityMinorAttribute, device, "minor");
        }

        var architectureOption = native.GetMethod("ArchitectureOption", BindingFlags.Static | BindingFlags.NonPublic)!;
        var formatArchitectureOption = architectureOption.CreateDelegate<Func<string, string>>();
        return new CompilerTarget(handle, library.Major, library.Minor, major, minor, formatArchitectureOption);
    }

    private static int ReadDeviceAttribute(MethodInfo getAttribute, int attribute, int device, string label)
    {
        object?[] arguments = [0, Enum.ToObject(getAttribute.GetParameters()[1].ParameterType, attribute), device];
        var result = (int)getAttribute.Invoke(null, arguments)!;
        if (result != 0)
            throw new InvalidOperationException($"cuDeviceGetAttribute({label}) failed with CUDA result {result}.");
        return (int)arguments[0]!;
    }

    private static object? InvokeStatic(Type type, string methodName, object?[] arguments)
    {
        try
        {
            return type.GetMethod(methodName, BindingFlags.Static | BindingFlags.Public | BindingFlags.NonPublic)!.Invoke(null, arguments);
        }
        catch (TargetInvocationException exception) when (exception.InnerException is not null)
        {
            throw exception.InnerException;
        }
    }

    /// <summary>Demotes unused generated runner entry points to static device functions so NVRTC compiles only the kernels a test calls.</summary>
    internal static string DemoteRunnerEntryPoints(
        string composedSource,
        IReadOnlySet<string>? keepGlobalKernels = null)
    {
        var text = composedSource;
        foreach (var entryPoint in RunnerEntryPoints)
        {
            if (keepGlobalKernels is not null && keepGlobalKernels.Contains(entryPoint))
                continue;
            text = text.Replace(
                $"extern \"C\" __global__ void {entryPoint}(",
                $"static __device__ void {entryPoint}(",
                StringComparison.Ordinal);
        }

        return text;
    }

    private static string CompileDefaultUnmodifiedCompute86Ptx() =>
        CompilePtxWithoutDevice(MathBlockCudaDeviceModule.Source, "mathblocks.cu");

    /// <summary>
    /// Gets the PTX of the composed source compiled for <c>compute_86</c> with <c>--fmad=false</c>, through the disk cache. Needs NVRTC and no device.
    /// A failed compile throws <see cref="InvalidOperationException"/> with the compiler's message.
    /// </summary>
    internal static string CompilePtxWithoutDevice(string composedSource, string sourceName)
    {
        var library = MathBlockCudaNvrtcLibrary.Current;
        const string architecture = "compute_86";
        string[] keyOptions =
        [
            $"nvrtc={library.Major}.{library.Minor}",
            $"architecture={architecture}",
            "extension=.ptx",
            "--fmad=false",
            "--prec-div=true",
            "--prec-sqrt=true",
            "without-device=true"
        ];
        var key = MathBlockCudaTestModuleCache.Key(composedSource, sourceName, keyOptions);
        var bytes = ReadOrCompile(
            key,
            ".ptx",
            () =>
            {
                var compile = typeof(MathBlockCatalog).Assembly
                    .GetType("Supprocom.MathBlocks.Cuda.MathBlocksCudaNative", throwOnError: true)!
                    .GetMethod(
                        "CompilePtxWithoutDevice",
                        BindingFlags.Static | BindingFlags.NonPublic | BindingFlags.Public,
                        [typeof(string), typeof(string), typeof(string)])!;
                try
                {
                    return (byte[])compile.Invoke(null, [composedSource, sourceName, architecture])!;
                }
                catch (TargetInvocationException exception) when (exception.InnerException is not null)
                {
                    throw new InvalidOperationException(exception.InnerException.Message, exception.InnerException);
                }
            });
        return Encoding.UTF8.GetString(bytes).TrimEnd('\0');
    }

    /// <summary>Extracts the <c>#line</c> sections originating from <c>MathBlockSoftDouble.cs</c> out of the Window translation unit.</summary>
    internal static string ExtractSoftDoubleSection(string windowUnit)
    {
        ArgumentNullException.ThrowIfNull(windowUnit);
        var builder = new StringBuilder();
        var include = false;
        var position = 0;
        while (position < windowUnit.Length)
        {
            var nextNewline = windowUnit.IndexOf('\n', position);
            var lineEnd = nextNewline < 0 ? windowUnit.Length : nextNewline + 1;
            var line = windowUnit.AsSpan(position, lineEnd - position);
            if (line.StartsWith("#line ", StringComparison.Ordinal))
                include = line.Contains("MathBlockSoftDouble.cs\"", StringComparison.Ordinal);
            if (include)
                builder.Append(line);
            position = lineEnd;
        }

        return builder.ToString();
    }

    // Keeps only the header, the closed 5-unit dependency set {Scalar, Vector, Complex, Probability, Elementwise},
    // and the MathBlockSoftDouble section from the Window unit required by Scalar and Complex.
    private static string PruneToElementwiseFusedUnits(string baseSource)
    {
        var parts = baseSource.Split(UnitSeparator, StringSplitOptions.None);
        if (parts.Length != 15)
            return baseSource;
        if (!parts[1].Contains("mathblocks_scalar_dispatch", StringComparison.Ordinal) ||
            !parts[2].Contains("mathblocks_vector_dispatch", StringComparison.Ordinal) ||
            !parts[3].Contains("mathblocks_complex_dispatch", StringComparison.Ordinal) ||
            !parts[5].Contains("mathblocks_probability_dispatch", StringComparison.Ordinal) ||
            !parts[12].Contains("mathblocks_window_dispatch", StringComparison.Ordinal) ||
            !parts[13].Contains("mathblocks_elementwise_dispatch", StringComparison.Ordinal))
        {
            return baseSource;
        }

        var softDouble = ExtractSoftDoubleSection(parts[12]);
        if (softDouble.Length == 0)
            return baseSource;

        return new StringBuilder(
                parts[0].Length + parts[1].Length + parts[2].Length + parts[3].Length + parts[5].Length + parts[13].Length + softDouble.Length + (5 * UnitSeparator.Length) + 1)
            .Append(parts[0])
            .Append(UnitSeparator).Append(parts[1])
            .Append(UnitSeparator).Append(parts[2])
            .Append(UnitSeparator).Append(parts[3])
            .Append(UnitSeparator).Append(parts[5])
            .Append(UnitSeparator).Append(parts[13])
            .Append('\n').Append(softDouble)
            .ToString();
    }

    private static byte[] ToNullTerminatedUtf8(string value)
    {
        var count = Encoding.UTF8.GetByteCount(value);
        var buffer = new byte[count + 1];
        _ = Encoding.UTF8.GetBytes(value, buffer);
        buffer[count] = 0;
        return buffer;
    }

    private sealed unsafe class CompilerTarget
    {
        private readonly delegate* unmanaged[Cdecl]<IntPtr*, byte*, byte*, int, IntPtr, IntPtr, int> createProgram;
        private readonly delegate* unmanaged[Cdecl]<IntPtr, int, IntPtr*, int> compileProgram;
        private readonly delegate* unmanaged[Cdecl]<IntPtr, nuint*, int> getProgramLogSize;
        private readonly delegate* unmanaged[Cdecl]<IntPtr, byte*, int> getProgramLog;
        private readonly delegate* unmanaged[Cdecl]<IntPtr, nuint*, int> getPtxSize;
        private readonly delegate* unmanaged[Cdecl]<IntPtr, byte*, int> getPtx;
        private readonly delegate* unmanaged[Cdecl]<IntPtr*, int> destroyProgram;
        private readonly delegate* unmanaged[Cdecl]<IntPtr, nuint*, int> getCubinSize;
        private readonly delegate* unmanaged[Cdecl]<IntPtr, byte*, int> getCubin;
        private readonly Func<string, string> formatArchitectureOption;
        private readonly bool useCubin;

        internal int NvrtcMajor { get; }

        internal int NvrtcMinor { get; }

        internal string Architecture { get; }

        internal string Extension { get; }

        internal CompilerTarget(
            IntPtr libraryHandle,
            int nvrtcMajor,
            int nvrtcMinor,
            int smMajor,
            int smMinor,
            Func<string, string> formatArchitectureOption)
        {
            NvrtcMajor = nvrtcMajor;
            NvrtcMinor = nvrtcMinor;
            this.formatArchitectureOption = formatArchitectureOption;

            createProgram = (delegate* unmanaged[Cdecl]<IntPtr*, byte*, byte*, int, IntPtr, IntPtr, int>)GetExport(libraryHandle, "nvrtcCreateProgram");
            compileProgram = (delegate* unmanaged[Cdecl]<IntPtr, int, IntPtr*, int>)GetExport(libraryHandle, "nvrtcCompileProgram");
            getProgramLogSize = (delegate* unmanaged[Cdecl]<IntPtr, nuint*, int>)GetExport(libraryHandle, "nvrtcGetProgramLogSize");
            getProgramLog = (delegate* unmanaged[Cdecl]<IntPtr, byte*, int>)GetExport(libraryHandle, "nvrtcGetProgramLog");
            getPtxSize = (delegate* unmanaged[Cdecl]<IntPtr, nuint*, int>)GetExport(libraryHandle, "nvrtcGetPTXSize");
            getPtx = (delegate* unmanaged[Cdecl]<IntPtr, byte*, int>)GetExport(libraryHandle, "nvrtcGetPTX");
            destroyProgram = (delegate* unmanaged[Cdecl]<IntPtr*, int>)GetExport(libraryHandle, "nvrtcDestroyProgram");

            if (NativeLibrary.TryGetExport(libraryHandle, "nvrtcGetCUBINSize", out var cubinSizeExport) &&
                NativeLibrary.TryGetExport(libraryHandle, "nvrtcGetCUBIN", out var cubinExport))
            {
                getCubinSize = (delegate* unmanaged[Cdecl]<IntPtr, nuint*, int>)cubinSizeExport;
                getCubin = (delegate* unmanaged[Cdecl]<IntPtr, byte*, int>)cubinExport;
                useCubin = true;
                Architecture = $"sm_{smMajor}{smMinor}";
                Extension = ".cubin";
            }
            else
            {
                Architecture = $"compute_{smMajor}{smMinor}";
                Extension = ".ptx";
            }
        }

        internal byte[] Compile(string composedSource, string sourceName, string fmadOption)
        {
            var sourceBytes = ToNullTerminatedUtf8(composedSource);
            var nameBytes = ToNullTerminatedUtf8(sourceName);
            IntPtr program = IntPtr.Zero;
            fixed (byte* sourcePointer = sourceBytes)
            fixed (byte* namePointer = nameBytes)
                Check(createProgram(&program, sourcePointer, namePointer, 0, IntPtr.Zero, IntPtr.Zero), "nvrtcCreateProgram");

            string[] options =
            [
                formatArchitectureOption(Architecture),
                fmadOption,
                "--prec-div=true",
                "--prec-sqrt=true"
            ];
            var optionPointers = new IntPtr[options.Length];
            try
            {
                for (var index = 0; index < options.Length; index++)
                    optionPointers[index] = Marshal.StringToCoTaskMemUTF8(options[index]);

                int compileResult;
                fixed (IntPtr* optionsPointer = optionPointers)
                    compileResult = compileProgram(program, optionPointers.Length, optionsPointer);

                if (compileResult != 0)
                    throw new InvalidOperationException($"NVRTC failed: {compileResult}. {ReadLog(program)}");

                nuint size = 0;
                if (useCubin)
                {
                    Check(getCubinSize(program, &size), "nvrtcGetCUBINSize");
                    var cubin = GC.AllocateUninitializedArray<byte>(checked((int)size));
                    fixed (byte* cubinPointer = cubin)
                        Check(getCubin(program, cubinPointer), "nvrtcGetCUBIN");
                    return cubin;
                }

                Check(getPtxSize(program, &size), "nvrtcGetPTXSize");
                var ptx = GC.AllocateUninitializedArray<byte>(checked((int)size));
                fixed (byte* ptxPointer = ptx)
                    Check(getPtx(program, ptxPointer), "nvrtcGetPTX");
                return ptx;
            }
            finally
            {
                foreach (var pointer in optionPointers)
                {
                    if (pointer != IntPtr.Zero)
                        Marshal.FreeCoTaskMem(pointer);
                }

                _ = destroyProgram(&program);
            }
        }

        private string ReadLog(IntPtr program)
        {
            nuint size = 0;
            if (getProgramLogSize(program, &size) != 0)
                return string.Empty;
            var bytes = new byte[checked((int)size)];
            fixed (byte* pointer = bytes)
                _ = getProgramLog(program, pointer);
            return Encoding.UTF8.GetString(bytes).TrimEnd('\0');
        }

        private static IntPtr GetExport(IntPtr handle, string name) =>
            NativeLibrary.GetExport(handle, name);

        private static void Check(int result, string operation)
        {
            if (result != 0)
                throw new InvalidOperationException($"{operation} failed with NVRTC result {result}.");
        }
    }
}
