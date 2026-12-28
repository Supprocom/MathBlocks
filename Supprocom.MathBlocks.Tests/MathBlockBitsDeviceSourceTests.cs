using System.Reflection;
using System.Runtime.CompilerServices;
using System.Text;
using Supprocom.CSharp2CUDA;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Transpiles the bit-level primitives of both precisions with CSharp2CUDA 0.3.1 together with the kernels of their device sweeps, compiles the
/// result with NVRTC without a device and applies the PTX allow-list rules to it. The bit-level kernels must hold none of the forbidden forms;
/// the findings of the hardware candidates are reported, because a candidate that breaks a rule is out.
/// </summary>
public sealed class MathBlockBitsDeviceSourceTests
{
    private const string Architecture = "compute_86";

    private static readonly string[] UnitFiles =
    [
        Path.Combine("Supprocom.MathBlocks", "MathBlockSampleSizes.cs"),
        Path.Combine("Supprocom.MathBlocks", "Core", "Bits", "MathBlockBits32.cs"),
        Path.Combine("Supprocom.MathBlocks", "Core", "Bits", "MathBlockBits64.cs"),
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
        return result.Source;
    }

    /// <summary>Verifies the translation succeeds and every bit-level function and every kernel is in the CUDA source.</summary>
    [Fact]
    [Trait("Category", "NvrtcInteropContract")]
    public void TheBitLevelPrimitivesTranspileWithCSharp2CUDA()
    {
        var source = TranspiledSource();
        foreach (var kernel in new[] { "bits32_floor_ref", "bits32_floor_hw", "bits64_scaleb_ref", "bits64_other_ref", "bits32_ilogb_hw" })
            Assert.Contains(kernel, source, StringComparison.Ordinal);
    }

    /// <summary>Verifies the source compiles with NVRTC and the bit-level kernels have no approximate, flushing, tensor, libdevice or float atomic form.</summary>
    [Fact]
    [Trait("Category", "PtxAllowList")]
    public void TheBitLevelKernelsCompileAndPassThePtxAllowList()
    {
        var compile = typeof(MathBlockCatalog).Assembly
            .GetType("Supprocom.MathBlocks.Cuda.MathBlocksCudaNative", throwOnError: true)!
            .GetMethod(
                "CompilePtxWithoutDevice",
                BindingFlags.Static | BindingFlags.NonPublic | BindingFlags.Public,
                [typeof(string), typeof(string), typeof(string)])!;
        var source = TranspiledSource();
        var bytes = (byte[])compile.Invoke(null, [source, "mathblocks-bits.cu", Architecture])!;
        var ptx = Encoding.UTF8.GetString(bytes).TrimEnd('\0');
        // MATHBLOCKS_BITS_DUMP names a folder that receives the CUDA source and the PTX, to read what an instruction compiles to.
        var dump = Environment.GetEnvironmentVariable("MATHBLOCKS_BITS_DUMP");
        if (!string.IsNullOrEmpty(dump))
        {
            _ = Directory.CreateDirectory(dump);
            File.WriteAllText(Path.Combine(dump, "mathblocks-bits.cu"), source);
            File.WriteAllText(Path.Combine(dump, "mathblocks-bits.ptx"), ptx);
        }

        Assert.Contains(".entry bits32_floor_ref", ptx, StringComparison.Ordinal);
        Assert.Contains(".entry bits64_floor_hy", ptx, StringComparison.Ordinal);
        Assert.DoesNotContain("bits32_scaleb_hw", ptx, StringComparison.Ordinal);

        var findings = MathBlockPtxAllowListTests.Scan(ptx);
        var reference = findings.Where(finding => !finding.Contains("_hw", StringComparison.Ordinal) && !finding.Contains("_hy", StringComparison.Ordinal)).ToArray();
        var hardware = findings.Where(finding => finding.Contains("_hw", StringComparison.Ordinal) || finding.Contains("_hy", StringComparison.Ordinal)).ToArray();
        // The hardware candidates' findings are data for the choice table: a candidate with a finding is not chosen on the device.
        Console.WriteLine("hardware candidates with an allow-list finding: " + hardware.Length);
        foreach (var finding in hardware)
            Console.WriteLine("  " + finding);
        Assert.True(reference.Length == 0, string.Join(Environment.NewLine, reference));
    }

    internal static string FindRepositoryRoot([CallerFilePath] string sourceFile = "")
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
