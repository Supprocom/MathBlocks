using System.Text;
using Supprocom.CSharp2CUDA;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Transpiles the masked window core with CSharp2CUDA and compiles the result with NVRTC; no device is used.</summary>
public sealed class MathBlockMaskedWindowTranspileTests
{
    private const string Architecture = "compute_86";

    private static string FindCoreSource()
    {
        var directory = new DirectoryInfo(AppContext.BaseDirectory);
        while (directory is not null)
        {
            var candidate = Path.Combine(directory.FullName, "Supprocom.MathBlocks", "Core", "Masked", "MathBlockMaskedWindow.cs");
            if (File.Exists(candidate))
                return candidate;
            directory = directory.Parent;
        }

        throw new FileNotFoundException("MathBlockMaskedWindow.cs was not found above the test binaries.");
    }

    // The production file has no transpiler attributes; the test adds them, and declares the square root as the external
    // function the device dispatch supplies, so the file itself stays free of the package.
    private static string PrepareSource()
    {
        var source = File.ReadAllText(FindCoreSource());
        source = source.Replace("namespace Supprocom.MathBlocks;", "using System;\nusing Supprocom.CSharp2CUDA;\n", StringComparison.Ordinal);
        source = source.Replace("internal static class MathBlockMaskedWindow", "[TranspileToCUDA]\ninternal static class MathBlockMaskedWindow\n", StringComparison.Ordinal);
        source = source.Replace("MathBlockPrimitives.Sqrt(", "mathblocks_square_root(", StringComparison.Ordinal);
        var builder = new StringBuilder();
        foreach (var line in source.Split('\n'))
        {
            if (line.StartsWith("    internal static ", StringComparison.Ordinal) && !line.Contains("const ", StringComparison.Ordinal))
                builder.Append("    [CudaDevice]\n");
            builder.Append(line).Append('\n');
        }

        var text = builder.ToString();
        var brace = text.IndexOf("{\n", text.IndexOf("class MathBlockMaskedWindow", StringComparison.Ordinal), StringComparison.Ordinal) + 2;
        return text.Insert(brace, "    [CudaExternal(IsPure = true)]\n    private static float mathblocks_square_root(float value) => throw new NotSupportedException();\n\n");
    }

    /// <summary>Verifies the core transpiles and the transpiled source compiles to PTX without a device.</summary>
    [Fact]
    public void CoreTranspilesAndCompilesWithNvrtc()
    {
        var directory = Path.Combine(Path.GetTempPath(), "masked-window-" + Guid.NewGuid().ToString("N"));
        Directory.CreateDirectory(directory);
        try
        {
            var path = Path.Combine(directory, "MathBlockMaskedWindow.cs");
            File.WriteAllText(path, PrepareSource(), new UTF8Encoding(false));
            var result = CudaTranspiler.TranspileFile(path, options: new CudaTranspilationOptions { NewLine = "\n" });
            Assert.True(result.Succeeded, string.Join(Environment.NewLine, result.Diagnostics));
            Assert.Contains("MathBlockMaskedWindow", result.Source, StringComparison.Ordinal);

            // NVRTC needs a kernel to emit PTX for; the device functions compile with a trivial entry that calls none of them.
            var source = "extern \"C\" __global__ void masked_window_probe() {}\n" + result.Source;
            var compile = typeof(MathBlockCatalog).Assembly
                .GetType("Supprocom.MathBlocks.Cuda.MathBlocksCudaNative", throwOnError: true)!
                .GetMethod(
                    "CompilePtxWithoutDevice",
                    System.Reflection.BindingFlags.Static | System.Reflection.BindingFlags.NonPublic | System.Reflection.BindingFlags.Public,
                    [typeof(string), typeof(string), typeof(string)])!;
            var ptx = (byte[])compile.Invoke(null, [source, "masked-window.cu", Architecture])!;
            Assert.Contains(".entry", Encoding.UTF8.GetString(ptx), StringComparison.Ordinal);
        }
        finally
        {
            Directory.Delete(directory, recursive: true);
        }
    }
}
