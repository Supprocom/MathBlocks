using System.Reflection;
using System.Runtime.CompilerServices;
using System.Text;
using Supprocom.CSharp2CUDA;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Checks without a device that the masked extreme core translates to CUDA and compiles under NVRTC.</summary>
public sealed class MathBlockWindowMaskedExtremeTranspileTests
{
    private const string Architecture = "compute_86";

    private static readonly string Adapter = string.Join(
        "\n",
        "using System;",
        "using Supprocom.CSharp2CUDA;",
        "",
        "namespace Supprocom.MathBlocks;",
        "",
        "[TranspileToCUDA]",
        "internal static unsafe class MaskedExtremeAdapter",
        "{",
        "    [CudaGlobal(Name = \"masked_extreme_probe\")]",
        "    private static void Kernel(",
        "        float* x, int* presence, int* deque, float* values, int* flags, int width, int maxMissing, int count)",
        "    {",
        "        MathBlockMaskedExtreme.Rows(x, presence, width, maxMissing, true, true, 0, count, deque, 0f, false, values, flags);",
        "        MathBlockMaskedExtreme.Rows(x, presence, width, maxMissing, false, false, 0, count, deque, 0f, true, values, flags);",
        "    }",
        "}");

    /// <summary>Verifies the extreme core translates without a diagnostic and its CUDA source compiles to PTX.</summary>
    [Fact]
    [Trait("Category", "PtxAllowList")]
    public void ExtremeTranslatesAndCompilesWithoutADevice()
    {
        var root = FindRepositoryRoot();
        var gather = Path.Combine(root, "Supprocom.MathBlocks", "Core", "Masked", "MathBlockMaskedExtreme.cs");
        var directory = Directory.CreateTempSubdirectory("masked-extreme-");
        try
        {
            var adapter = Path.Combine(directory.FullName, "MaskedExtremeAdapter.cs");
            File.WriteAllText(adapter, Adapter);
            var usings = Path.Combine(directory.FullName, "GlobalUsings.cs");
            File.WriteAllText(usings, "global using System;\n");
            var result = CudaTranspiler.TranspileFiles([adapter, gather, usings]);
            Assert.True(
                result.Succeeded,
                string.Join(Environment.NewLine, result.Diagnostics.Select(diagnostic => diagnostic.ToString())));
            Assert.Contains("masked_extreme_probe", result.Source, StringComparison.Ordinal);

            var compile = typeof(MathBlockCatalog).Assembly
                .GetType("Supprocom.MathBlocks.Cuda.MathBlocksCudaNative", throwOnError: true)!
                .GetMethod(
                    "CompilePtxWithoutDevice",
                    BindingFlags.Static | BindingFlags.NonPublic | BindingFlags.Public,
                    [typeof(string), typeof(string), typeof(string)])!;
            var bytes = (byte[])compile.Invoke(null, [result.Source, "masked-extreme.cu", Architecture])!;
            var ptx = Encoding.UTF8.GetString(bytes).TrimEnd('\0');
            Assert.Contains(".entry masked_extreme_probe", ptx, StringComparison.Ordinal);
        }
        finally
        {
            directory.Delete(recursive: true);
        }
    }

    private static string FindRepositoryRoot([CallerFilePath] string sourceFile = "")
    {
        foreach (var start in new[] { Path.GetDirectoryName(sourceFile)!, Directory.GetCurrentDirectory(), AppContext.BaseDirectory })
        {
            var directory = new DirectoryInfo(start);
            while (directory is not null)
            {
                if (Path.Exists(Path.Combine(directory.FullName, ".git")) &&
                    Directory.Exists(Path.Combine(directory.FullName, "Supprocom.MathBlocks")))
                    return directory.FullName;
                directory = directory.Parent;
            }
        }
        throw new DirectoryNotFoundException("The repository root was not found.");
    }
}
