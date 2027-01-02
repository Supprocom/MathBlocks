using System.Runtime.CompilerServices;
using System.Text;
using Supprocom.CSharp2CUDA;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Transpiles the single-precision bit-level primitives with CSharp2CUDA together with the kernels of their device sweep, compiles the
/// result with NVRTC without a device and applies the PTX allow-list rules to it: the kernels must hold none of the forbidden forms.
/// </summary>
public sealed class MathBlockBitsDeviceSourceTests
{
    private const string Architecture = "compute_86";

    private const string DeviceTracePrelude =
        "#ifndef MATHBLOCKS_DEVICE_TRACE_DEFINED\n" +
        "#define MATHBLOCKS_DEVICE_TRACE_DEFINED 1\n" +
        "__device__ unsigned int* mathblocks_device_trace_flags = nullptr;\n" +
        "static __device__ __forceinline__ void mathblocks_trace_record(int site_id)\n" +
        "{\n" +
        "    unsigned int* flags = mathblocks_device_trace_flags;\n" +
        "    if (flags != nullptr)\n" +
        "        atomicOr(&flags[(site_id >> 5) & 7], 1u << (site_id & 31));\n" +
        "}\n" +
        "static __device__ __forceinline__ void RecordBranch(int site_id) { mathblocks_trace_record(site_id); }\n" +
        "static __device__ __forceinline__ void RecordLimit(int site_id, long long observed, long long limit) { (void)observed; (void)limit; mathblocks_trace_record(site_id); }\n" +
        "static __device__ __forceinline__ void RecordSaturation(int site_id) { mathblocks_trace_record(site_id); }\n" +
        "static __device__ __forceinline__ void RecordSkip(int site_id) { mathblocks_trace_record(site_id); }\n" +
        "#endif\n\n";

    private static readonly string[] UnitFiles =
    [
        Path.Combine("Supprocom.MathBlocks", "MathBlockSampleSizes.cs"),
        Path.Combine("Supprocom.MathBlocks", "Core", "Bits", "MathBlockBits32.cs"),
        Path.Combine("MathBlocks.CudaSourceGenerator", "TranslationUnits", "Shared", "MathBlockTrace.cs"),
        Path.Combine("MathBlocks.CudaSourceGenerator", "TranslationUnits", "MathBlockBitsSweep.cs"),
        Path.Combine("MathBlocks.CudaSourceGenerator", "TranslationUnits", "MathBlockBitsDevice.cs")
    ];

    /// <summary>Gets the CUDA source of the bit-level primitives and the sweep kernels, transpiled by CSharp2CUDA.</summary>
    internal static string TranspiledSource()
    {
        var root = FindRepositoryRoot();
        var result = CudaTranspiler.TranspileFiles(
            UnitFiles.Select(file => Path.Combine(root, file)).ToArray(),
            options: new CudaTranspilationOptions { NewLine = "\n", SourceRoot = root });
        Assert.True(result.Succeeded, string.Join(Environment.NewLine, result.Diagnostics));
        return DeviceTracePrelude + result.Source;
    }

    /// <summary>Verifies the translation succeeds and both kernels are in the CUDA source.</summary>
    [Fact]
    [Trait("Category", "NvrtcInteropContract")]
    public void TheBitLevelPrimitivesTranspileWithCSharp2CUDA()
    {
        var source = TranspiledSource();
        foreach (var kernel in new[] { "bits32_checksum", "bits32_probe" })
            Assert.Contains(kernel, source, StringComparison.Ordinal);
    }

    /// <summary>Verifies the source compiles with NVRTC and the kernels have no approximate, flushing, tensor, libdevice or float atomic form.</summary>
    [Fact]
    [Trait("Category", "PtxAllowList")]
    public void TheBitLevelKernelsCompileAndPassThePtxAllowList()
    {
        var source = TranspiledSource();
        var bytes = MathBlockCudaTestPtx.CompileSource(source, "mathblocks-bits.cu", Architecture);
        var ptx = Encoding.UTF8.GetString(bytes).TrimEnd('\0');
        // MATHBLOCKS_BITS_DUMP names a folder that receives the CUDA source and the PTX, to read what an instruction compiles to.
        var dump = Environment.GetEnvironmentVariable("MATHBLOCKS_BITS_DUMP");
        if (!string.IsNullOrEmpty(dump))
        {
            _ = Directory.CreateDirectory(dump);
            File.WriteAllText(Path.Combine(dump, "mathblocks-bits.cu"), source);
            File.WriteAllText(Path.Combine(dump, "mathblocks-bits.ptx"), ptx);
        }

        Assert.Contains(".entry bits32_checksum", ptx, StringComparison.Ordinal);
        Assert.Contains(".entry bits32_probe", ptx, StringComparison.Ordinal);
        var findings = MathBlockPtxAllowListTests.Scan(ptx).ToArray();
        Assert.True(findings.Length == 0, string.Join(Environment.NewLine, findings));
    }

    private static string FindRepositoryRoot([CallerFilePath] string sourceFile = "")
    {
        foreach (var start in new[] { Path.GetDirectoryName(sourceFile)!, Directory.GetCurrentDirectory(), AppContext.BaseDirectory })
        {
            var directory = new DirectoryInfo(start);
            while (directory is not null)
            {
                if (Directory.Exists(Path.Combine(directory.FullName, "Supprocom.MathBlocks", "Core")) &&
                    Directory.Exists(Path.Combine(directory.FullName, "MathBlocks.CudaSourceGenerator")))
                    return directory.FullName;
                directory = directory.Parent;
            }
        }

        throw new DirectoryNotFoundException("The repository root was not found.");
    }
}
