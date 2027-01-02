using System.Collections.Concurrent;
using System.Text;
using Supprocom.MathBlocks.Cuda;
using Driver = Supprocom.MathBlocks.Tests.MathBlockCudaWorkerTestsBaseOpcodeDispatch.CudaDriver;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Compiles a consumer source after the device module as a customer does, with NVRTC and <see cref="MathBlockCudaDeviceModule.CompileOptions"/>,
/// once per distinct compile input, and hands the same PTX to every caller; each caller loads and unloads its own module. When the environment
/// variable <c>MATHBLOCKS_TEST_PTX_CACHE</c> names a directory, the PTX is also shared between test processes through it.
/// </summary>
internal static class MathBlockCudaTestPtx
{
    private const string DirectoryVariable = "MATHBLOCKS_TEST_PTX_CACHE";

    // CU_DEVICE_ATTRIBUTE_COMPUTE_CAPABILITY_MAJOR and _MINOR of the CUDA driver API.
    private const int ComputeCapabilityMajor = 75, ComputeCapabilityMinor = 76;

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

    private static readonly ConcurrentDictionary<string, Lazy<byte[]>> Compiled = new(StringComparer.Ordinal);
    private static readonly Lazy<string> ArchitectureOfDevice = new(DeviceArchitecture);

    /// <summary>Gets the unmodified full device module PTX compiled for <c>compute_86</c> with <see cref="MathBlockCudaDeviceModule.CompileOptions"/>, shared across tests in this process.</summary>
    internal static readonly Lazy<string> DefaultUnmodifiedCompute86Ptx = new(
        () => Encoding.UTF8.GetString(CompileSource(MathBlockCudaDeviceModule.Source, "mathblocks.cu", "compute_86")).TrimEnd('\0'),
        LazyThreadSafetyMode.ExecutionAndPublication);

    /// <summary>Gets the compute architecture of device 0, such as <c>compute_86</c>. Needs a device.</summary>
    internal static string Architecture => ArchitectureOfDevice.Value;

    /// <summary>Gets the NVRTC options of a compile for an architecture such as <c>compute_86</c>.</summary>
    internal static string[] Options(string architecture) =>
        [$"--gpu-architecture={architecture}", .. MathBlockCudaDeviceModule.CompileOptions];

    /// <summary>Gets the PTX for the default domain options and <c>--fmad=false</c>. Needs a device.</summary>
    internal static byte[] Compile(string consumerSource, string sourceName) =>
        Compile(consumerSource, sourceName, MathBlockDomainOptions.Default);

    /// <summary>
    /// Gets the PTX of the source after the device module for the domain options, for device 0, with the generated kernels that the consumer does
    /// not call demoted to device functions. Needs a device.
    /// </summary>
    internal static byte[] Compile(
        string consumerSource,
        string sourceName,
        MathBlockDomainOptions domainOptions,
        bool fusedMultiplyAdd = false,
        IReadOnlySet<string>? keepGlobalKernels = null,
        bool pruneToElementwiseFused = false)
    {
        var composed = MathBlockCudaDeviceModule.ComposeSource(consumerSource, domainOptions);
        if (pruneToElementwiseFused)
        {
            var baseSource = MathBlockCudaDeviceModule.GetSource(domainOptions);
            composed = composed.Replace(baseSource, PruneToElementwiseFusedUnits(baseSource), StringComparison.Ordinal);
        }

        return Cached(DemoteRunnerEntryPoints(composed, keepGlobalKernels), sourceName, Architecture, fusedMultiplyAdd);
    }

    /// <summary>Gets the PTX of the source after the device module for the domain options and an architecture. Needs NVRTC and no device.</summary>
    internal static byte[] CompileFor(string consumerSource, string sourceName, MathBlockDomainOptions domainOptions, string architecture) =>
        Cached(MathBlockCudaDeviceModule.ComposeSource(consumerSource, domainOptions), sourceName, architecture, fusedMultiplyAdd: false);

    /// <summary>Gets the PTX of the composed source compiled for <c>compute_86</c> with <c>--fmad=false</c>, through the cache. Needs NVRTC and no device.</summary>
    internal static string CompilePtxWithoutDevice(string composedSource, string sourceName) =>
        Encoding.UTF8.GetString(Cached(composedSource, sourceName, "compute_86", fusedMultiplyAdd: false)).TrimEnd('\0');

    /// <summary>
    /// Gets the PTX of a source as it stands, nothing added, for an architecture, with either contraction setting a consumer may choose, optionally
    /// as relocatable device code. Needs NVRTC and no device.
    /// </summary>
    internal static byte[] CompileSource(string source, string sourceName, string architecture, bool fusedMultiplyAdd = false, bool relocatable = false)
    {
        ArgumentException.ThrowIfNullOrEmpty(sourceName);
        var options = Options(architecture)
            .Select(option => fusedMultiplyAdd && string.Equals(option, "--fmad=false", StringComparison.Ordinal) ? "--fmad=true" : option);
        return Nvrtc(source, relocatable ? [.. options, "--relocatable-device-code=true"] : [.. options]);
    }

    private static byte[] Cached(string source, string sourceName, string architecture, bool fusedMultiplyAdd)
    {
        var options = Options(architecture)
            .Select(option => fusedMultiplyAdd && string.Equals(option, "--fmad=false", StringComparison.Ordinal) ? "--fmad=true" : option)
            .ToArray();
        var key = MathBlockCudaTestModuleCache.Key(source, sourceName, options);
        var entry = Compiled.GetOrAdd(
            key,
            static (cacheKey, state) => new Lazy<byte[]>(() => ReadOrCompile(cacheKey, state.Source, state.Options)),
            (Source: source, Options: options));
        try
        {
            return entry.Value;
        }
        catch
        {
            // A failed compile is not kept: the next caller compiles again.
            _ = Compiled.TryRemove(new KeyValuePair<string, Lazy<byte[]>>(key, entry));
            throw;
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
            !parts[12].Contains("mathblocks_window_run", StringComparison.Ordinal) ||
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

    private static string DeviceArchitecture()
    {
        Driver.Initialize();
        Driver.Require(Driver.cuDeviceGet(out var device, 0), "cuDeviceGet");
        Driver.Require(Driver.cuDeviceGetAttribute(out var major, ComputeCapabilityMajor, device), "cuDeviceGetAttribute");
        Driver.Require(Driver.cuDeviceGetAttribute(out var minor, ComputeCapabilityMinor, device), "cuDeviceGetAttribute");
        return string.Create(System.Globalization.CultureInfo.InvariantCulture, $"compute_{major}{minor}");
    }

    private static byte[] Nvrtc(string source, string[] options)
    {
        var result = MathBlockNvrtcWithOptions.Compile(source, options);
        return result.Code == 0
            ? result.Ptx
            : throw new InvalidOperationException($"NVRTC failed with result {result.Code}. {result.Log}");
    }

    private static byte[] ReadOrCompile(string key, string source, string[] options)
    {
        var directory = Environment.GetEnvironmentVariable(DirectoryVariable);
        if (string.IsNullOrEmpty(directory))
            return Nvrtc(source, options);
        _ = Directory.CreateDirectory(directory);
        var path = Path.Combine(directory, key + ".ptx");
        using var held = FileLock.Acquire(Path.Combine(directory, key + ".lock"));
        if (File.Exists(path))
            return File.ReadAllBytes(path);
        var ptx = Nvrtc(source, options);
        var temporary = Path.Combine(directory, key + "." + Guid.NewGuid().ToString("N") + ".tmp");
        File.WriteAllBytes(temporary, ptx);
        File.Move(temporary, path, overwrite: true);
        return ptx;
    }
}
