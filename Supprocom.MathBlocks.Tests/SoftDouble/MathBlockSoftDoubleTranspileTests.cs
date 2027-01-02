using System.Reflection;
using System.Text;
using System.Text.RegularExpressions;
using Supprocom.CSharp2CUDA;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Transpiles MathBlockSoftDouble.cs with CSharp2CUDA 0.3.1 behind the test-only device entry (<see cref="SoftDoubleDeviceSource"/>) and compiles the CUDA with NVRTC for compute_86 under
/// --fmad=false, --prec-div=true and --prec-sqrt=true, without a device; the PTX allow-list rules run on the result and the soft kernels hold no floating-point instruction at all.
/// </summary>
public sealed partial class MathBlockSoftDoubleTranspileTests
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

    [GeneratedRegex(@"\.(?:f32|f64)\b", RegexOptions.CultureInvariant, 5000)]
    private static partial Regex FloatingPointType();

    internal static string TranspileSoftDouble()
    {
        var root = RepositoryRoot.Find();
        var softDouble = Path.Combine(root, "Supprocom.MathBlocks", "Core", "SoftDouble", "MathBlockSoftDouble.cs");
        var trace = Path.Combine(root, "MathBlocks.CudaSourceGenerator", "TranslationUnits", "Shared", "MathBlockTrace.cs");
        var directory = Directory.CreateTempSubdirectory("mathblocks-soft-double");
        try
        {
            var entry = Path.Combine(directory.FullName, "MathBlockSoftDoubleDevice.cs");
            File.WriteAllText(entry, SoftDoubleDeviceSource.Entry(), new UTF8Encoding(false));
            var options = new CudaTranspilationOptions { NewLine = "\n", SourceRoot = directory.FullName };
            var result = CudaTranspiler.TranspileFiles([softDouble, trace, entry], options: options);
            Assert.True(result.Succeeded, string.Join(Environment.NewLine, result.Diagnostics));
            return DeviceTracePrelude + result.Source.ReplaceLineEndings("\n");
        }
        finally
        {
            directory.Delete(recursive: true);
        }
    }

    internal static string CompileToPtx(string source)
    {
        try
        {
            var bytes = MathBlockCudaTestPtx.CompileSource(source, "mathblocks-soft-double.cu", Architecture);
            return Encoding.UTF8.GetString(bytes).TrimEnd('\0');
        }
        catch (TargetInvocationException exception) when (exception.InnerException is not null)
        {
            throw new InvalidOperationException(exception.InnerException.Message, exception.InnerException);
        }
    }

    /// <summary>Verifies the soft-double transpiles, compiles with NVRTC, passes the PTX allow-list scan, and its soft kernels use no floating-point register.</summary>
    [Fact]
    [Trait("Category", "NvrtcInteropContract")]
    public void TheSoftDoubleTranspilesAndCompilesWithNvrtc()
    {
        var source = TranspileSoftDouble();
        Assert.Contains("soft_double_parity", source, StringComparison.Ordinal);
        var ptx = CompileToPtx(source);
        Assert.Contains(".entry soft_double_parity", ptx, StringComparison.Ordinal);
        Assert.Contains(".entry native_double_parity", ptx, StringComparison.Ordinal);
        foreach (var (kernel, _, _) in SoftDoubleDeviceSource.Benchmarks)
            Assert.Contains(".entry " + kernel, ptx, StringComparison.Ordinal);

        var findings = MathBlockPtxAllowListTests.Scan(ptx);
        Assert.True(findings.Count == 0, string.Join(Environment.NewLine, findings));

        // The soft route is integer code: no kernel of it holds a floating-point instruction.
        var entry = string.Empty;
        var floating = new List<string>();
        foreach (var raw in ptx.Split('\n'))
        {
            var line = raw.Trim();
            if (line.StartsWith(".visible .entry ", StringComparison.Ordinal))
                entry = line[".visible .entry ".Length..].Split('(')[0];
            var soft = entry.StartsWith("soft_double_parity", StringComparison.Ordinal) || entry.StartsWith("bench_soft_", StringComparison.Ordinal);
            if (soft && !line.StartsWith('.') && !line.StartsWith("//", StringComparison.Ordinal) && FloatingPointType().IsMatch(line))
                floating.Add($"{entry}: {line}");
        }

        Assert.True(floating.Count == 0, string.Join(Environment.NewLine, floating.Take(10)));
    }
}
