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

    // The lock of another process is tried again after this pause.
    private const int LockRetryMilliseconds = 100;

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

    /// <summary>Gets the PTX of the source after the device module for the domain options, for device 0. Needs a device.</summary>
    internal static byte[] Compile(string consumerSource, string sourceName, MathBlockDomainOptions domainOptions) =>
        CompileFor(consumerSource, sourceName, domainOptions, Architecture);

    /// <summary>Gets the PTX of the source after the device module for the domain options and an architecture. Needs NVRTC and no device.</summary>
    internal static byte[] CompileFor(string consumerSource, string sourceName, MathBlockDomainOptions domainOptions, string architecture)
    {
        var source = MathBlockCudaDeviceModule.ComposeSource(consumerSource, domainOptions);
        var options = Options(architecture);
        var key = MathBlockCudaTestModuleCache.Key(source, sourceName, options);
        var entry = Compiled.GetOrAdd(key, _ => new Lazy<byte[]>(() => ReadOrCompile(key, source, options)));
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
        using var held = Acquire(Path.Combine(directory, key + ".lock"));
        if (File.Exists(path))
            return File.ReadAllBytes(path);
        var ptx = Nvrtc(source, options);
        var temporary = Path.Combine(directory, key + "." + Guid.NewGuid().ToString("N") + ".tmp");
        File.WriteAllBytes(temporary, ptx);
        File.Move(temporary, path, overwrite: true);
        return ptx;
    }

    // Held while one process looks for the file and compiles it; the other waits here. The lock file stays.
    private static FileStream Acquire(string path)
    {
        while (true)
        {
            try
            {
                return new FileStream(path, FileMode.OpenOrCreate, FileAccess.ReadWrite, FileShare.None);
            }
            catch (IOException exception) when (exception.GetType() == typeof(IOException))
            {
                Thread.Sleep(LockRetryMilliseconds);
            }
        }
    }
}
