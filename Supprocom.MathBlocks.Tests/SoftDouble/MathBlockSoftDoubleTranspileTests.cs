using System.Reflection;
using System.Runtime.CompilerServices;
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

    [GeneratedRegex(@"\.(?:f32|f64)\b", RegexOptions.CultureInvariant, 5000)]
    private static partial Regex FloatingPointType();

    private static string FindSource([CallerFilePath] string sourceFile = "")
    {
        var directory = new DirectoryInfo(Path.GetDirectoryName(sourceFile)!);
        while (directory is not null)
        {
            var candidate = Path.Combine(directory.FullName, "Supprocom.MathBlocks", "Core", "SoftDouble", "MathBlockSoftDouble.cs");
            if (File.Exists(candidate))
                return candidate;
            directory = directory.Parent;
        }

        throw new FileNotFoundException("MathBlockSoftDouble.cs was not found above the test source.");
    }

    internal static string TranspileSoftDouble()
    {
        var directory = Directory.CreateTempSubdirectory("mathblocks-soft-double");
        try
        {
            var entry = Path.Combine(directory.FullName, "MathBlockSoftDoubleDevice.cs");
            File.WriteAllText(entry, SoftDoubleDeviceSource.Entry(), new UTF8Encoding(false));
            var options = new CudaTranspilationOptions { NewLine = "\n", SourceRoot = directory.FullName };
            var result = CudaTranspiler.TranspileFiles([FindSource(), entry], options: options);
            Assert.True(result.Succeeded, string.Join(Environment.NewLine, result.Diagnostics));
            return result.Source.ReplaceLineEndings("\n");
        }
        finally
        {
            directory.Delete(recursive: true);
        }
    }

    internal static string CompileToPtx(string source)
    {
        var compile = typeof(MathBlockCatalog).Assembly
            .GetType("Supprocom.MathBlocks.Cuda.MathBlocksCudaNative", throwOnError: true)!
            .GetMethod(
                "CompilePtxWithoutDevice",
                BindingFlags.Static | BindingFlags.NonPublic | BindingFlags.Public,
                [typeof(string), typeof(string), typeof(string)])!;
        try
        {
            var bytes = (byte[])compile.Invoke(null, [source, "mathblocks-soft-double.cu", Architecture])!;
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
