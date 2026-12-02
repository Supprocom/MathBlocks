using System.Reflection;
using System.Runtime.CompilerServices;
using System.Text;
using Supprocom.CSharp2CUDA;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Checks without a device that the masked gather translates to CUDA and compiles under NVRTC.</summary>
public sealed class MathBlockWindowMaskedGatherTranspileTests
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
        "internal static unsafe class MaskedGatherAdapter",
        "{",
        "    [CudaGlobal(Name = \"masked_gather_probe\")]",
        "    private static void Kernel(",
        "        int* presence, float* values, int* flags, int* offsets, float* scratch, int* flagScratch,",
        "        int* result, int start, int width, int maxMissing)",
        "    {",
        "        var count = MathBlockMaskedGather.Positions(presence, start, width, offsets);",
        "        MathBlockMaskedGather.GatherValues(values, start, offsets, count, scratch);",
        "        MathBlockMaskedGather.GatherFlags(flags, start, offsets, count, flagScratch);",
        "        result[0] = count;",
        "        result[1] = MathBlockMaskedGather.IsAdmissible(presence[start + width - 1] != 0, width, count, maxMissing) ? 1 : 0;",
        "        result[2] = MathBlockMaskedGather.OriginalOffset(offsets, count, 0);",
        "        result[3] = MathBlockMaskedGather.Row(presence, start + width - 1, width, maxMissing, offsets);",
        "        scratch[0] = MathBlockMaskedGather.Result(1, 0f, offsets, count);",
        "    }",
        "}");

    /// <summary>Verifies the gather class translates without a diagnostic and its CUDA source compiles to PTX.</summary>
    [Fact]
    [Trait("Category", "PtxAllowList")]
    public void GatherTranslatesAndCompilesWithoutADevice()
    {
        var root = FindRepositoryRoot();
        var gather = Path.Combine(root, "Supprocom.MathBlocks", "Core", "Masked", "MathBlockMaskedGather.cs");
        var directory = Directory.CreateTempSubdirectory("masked-gather-");
        try
        {
            var adapter = Path.Combine(directory.FullName, "MaskedGatherAdapter.cs");
            File.WriteAllText(adapter, Adapter);
            var usings = Path.Combine(directory.FullName, "GlobalUsings.cs");
            File.WriteAllText(usings, "global using System;\n");
            var result = CudaTranspiler.TranspileFiles([adapter, gather, usings]);
            Assert.True(
                result.Succeeded,
                string.Join(Environment.NewLine, result.Diagnostics.Select(diagnostic => diagnostic.ToString())));
            Assert.Contains("masked_gather_probe", result.Source, StringComparison.Ordinal);

            var compile = typeof(MathBlockCatalog).Assembly
                .GetType("Supprocom.MathBlocks.Cuda.MathBlocksCudaNative", throwOnError: true)!
                .GetMethod(
                    "CompilePtxWithoutDevice",
                    BindingFlags.Static | BindingFlags.NonPublic | BindingFlags.Public,
                    [typeof(string), typeof(string), typeof(string)])!;
            var bytes = (byte[])compile.Invoke(null, [result.Source, "masked-gather.cu", Architecture])!;
            var ptx = Encoding.UTF8.GetString(bytes).TrimEnd('\0');
            Assert.Contains(".entry masked_gather_probe", ptx, StringComparison.Ordinal);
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
