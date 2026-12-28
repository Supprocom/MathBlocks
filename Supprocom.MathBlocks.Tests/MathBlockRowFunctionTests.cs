using System.Globalization;
using System.Reflection;
using System.Text;
using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Contains the NVRTC and source tests of the per-row device functions <c>mathblocks_row_&lt;operation&gt;</c> and <c>mathblocks_row_sum</c>, which need NVRTC and no CUDA device:
/// the module source carries every signature the module publishes, a consumer-owned kernel that calls every function compiles after the device source of the defaults and of a
/// configured domain, a call with constant arguments compiles to PTX without a <c>call</c> instruction, and the generated source's default text is the library prelude's text.
/// </summary>
public sealed class MathBlockRowFunctionTests
{
    private const string Architecture = "compute_86";
    private const string CacheDirectoryVariable = "MATHBLOCKS_TEST_PTX_CACHE";
    private const string DefaultCacheDirectoryName = "mathblocks-test-cuda-cache";

    private static readonly Lazy<(string Ptx, string? Error)[]> CompiledRowFunctions = new(
        CompileRowFunctionCases,
        LazyThreadSafetyMode.ExecutionAndPublication);

    // The row functions in the order of the signature constants (mathblocks_row_sum comes after them): the function's operation, its number of double arguments and the
    // opcode of the scalar dispatch case it mirrors, which the device test runs through the dispatch.
    internal static readonly RowFunction[] Functions =
    [
        new("add", 2, 0), new("subtract", 2, 1), new("multiply", 2, 2), new("divide", 2, 3), new("absolute", 1, 5), new("square_root", 1, 14)
    ];

    private static readonly MethodInfo Compile = typeof(MathBlockCatalog).Assembly
        .GetType("Supprocom.MathBlocks.Cuda.MathBlocksCudaNative", throwOnError: true)!
        .GetMethod(
            "CompilePtxWithoutDevice",
            BindingFlags.Static | BindingFlags.NonPublic | BindingFlags.Public,
            [typeof(string), typeof(string), typeof(string)])!;

    // NVRTC ignores source line endings; these are not fingerprinted fixtures.
#pragma warning disable MA0136
    private const string InlineKernel = """
        extern "C" __global__ void mathblocks_row_inline(float* values, int* valid)
        {
            float value = 0.0f;
            valid[0] = mathblocks_row_add(1.5f, 2.25f, -1.0f, &value) ? 1 : 0;
            values[0] = value;
            valid[1] = mathblocks_row_divide(1.0f, 4.0f, -1.0f, &value) ? 1 : 0;
            values[1] = value;
            valid[2] = mathblocks_row_absolute(-2.0f, -1.0f, &value) ? 1 : 0;
            values[2] = value;
            valid[3] = mathblocks_row_multiply(3.0f, 0.5f, -1.0f, &value) ? 1 : 0;
            values[3] = value;
        }
        """;
#pragma warning restore MA0136

    /// <summary>Describes one row function: the operation, how many double arguments it takes, and the scalar dispatch opcode it mirrors.</summary>
    /// <param name="Operation">The operation name, as in <c>mathblocks_row_&lt;operation&gt;</c>.</param>
    /// <param name="Arity">The number of double arguments.</param>
    /// <param name="Opcode">The opcode of the scalar dispatch case the function mirrors.</param>
    internal sealed record RowFunction(string Operation, int Arity, int Opcode);

    /// <summary>Gets the source of a consumer kernel that calls every row function once with its arguments read from <c>x</c>.</summary>
    internal static string CallEveryFunctionKernel()
    {
        var text = new StringBuilder("extern \"C\" __global__ void mathblocks_row_probe(const float* x, const float* items, int count, float fill, float* y, int* v)\n{\n    float r = 0.0;\n");
        for (var index = 0; index < Functions.Length; index++)
        {
            var function = Functions[index];
            text.Append("    v[").Append(index.ToString(CultureInfo.InvariantCulture)).Append("] = mathblocks_row_").Append(function.Operation).Append('(');
            for (var argument = 0; argument < function.Arity; argument++)
                text.Append("x[").Append(argument.ToString(CultureInfo.InvariantCulture)).Append("], ");
            text.Append("fill, &r) ? 1 : 0;\n    y[").Append(index.ToString(CultureInfo.InvariantCulture)).Append("] = r;\n");
        }

        var sum = Functions.Length.ToString(CultureInfo.InvariantCulture);
        text.Append("    v[").Append(sum).Append("] = mathblocks_row_sum(items, count, fill, &r) ? 1 : 0;\n    y[").Append(sum).Append("] = r;\n}\n");
        return text.ToString();
    }

    /// <summary>Verifies the device source contains every published row function signature verbatim, under the defaults and a configured domain, and the ABI carries them.</summary>
    [Fact]
    [Trait("Category", "NvrtcInteropContract")]
    public void TheModuleSourceContainsEveryRowSignatureVerbatim()
    {
        var signatures = MathBlockCudaDeviceModule.RowFunctionSignatures.Split(';');
        var configured = MathBlockCudaDeviceModule.GetSource(Configured());

        Assert.Equal(Functions.Length + 1, signatures.Length);
        for (var index = 0; index < signatures.Length; index++)
        {
            Assert.Contains(signatures[index] + "\n", MathBlockCudaDeviceModule.Source, StringComparison.Ordinal);
            Assert.Contains(signatures[index] + "\n", configured, StringComparison.Ordinal);
        }

        for (var index = 0; index < Functions.Length; index++)
            Assert.StartsWith("static __device__ __forceinline__ bool mathblocks_row_" + Functions[index].Operation + "(", signatures[index], StringComparison.Ordinal);

        Assert.StartsWith("static __device__ __forceinline__ bool mathblocks_row_sum(", signatures[^1], StringComparison.Ordinal);
        Assert.Equal(MathBlockCudaDeviceModule.RowFunctionSignatures, MathBlockCudaDeviceModule.Abi.RowFunctionSignatures, StringComparer.Ordinal);
        Assert.NotEqual(
            MathBlockCudaDeviceModule.Abi.Fingerprint,
            (MathBlockCudaDeviceModule.Abi with { RowFunctionSignatures = string.Empty }).Fingerprint,
            StringComparer.Ordinal);
    }

    /// <summary>Verifies a consumer-owned kernel that calls every row function compiles with NVRTC after the device source of the defaults and of a configured domain.</summary>
    [Theory]
    [Trait("Category", "NvrtcInteropContract")]
    [InlineData(false)]
    [InlineData(true)]
    public void AConsumerKernelThatCallsEveryRowFunctionCompilesWithNVRTC(bool configured)
    {
        var result = CompiledRowFunctions.Value[configured ? 1 : 0];
        Assert.True(result.Error is null, result.Error);
        Assert.Contains(".entry mathblocks_row_probe", result.Ptx, StringComparison.Ordinal);
    }

    /// <summary>Verifies the kernel of the device test, which runs each operation through the scalar dispatch and its row function, compiles with NVRTC.</summary>
    [Fact]
    [Trait("Category", "NvrtcInteropContract")]
    public void TheDispatchComparisonKernelCompilesWithNVRTC()
    {
        var composed = MathBlockCudaTestPtx.DemoteRunnerEntryPoints(MathBlockCudaDeviceModule.ComposeSource(MathBlockRowFunctionDeviceTests.Kernel()));

        var ptx = CompileCachedPtx(composed, "mathblocks-row-dispatch.cu");

        Assert.Contains(".entry row_vs_dispatch", ptx, StringComparison.Ordinal);
    }

    /// <summary>Verifies a kernel that calls add, divide, absolute and multiply with constants compiles to PTX with no call instruction: the functions are inlined.</summary>
    [Fact]
    [Trait("Category", "NvrtcInteropContract")]
    public void ARowFunctionCalledWithConstantsIsInlined()
    {
        var baseSource = MathBlockFusedNvrtcTests.PruneToScalarUnit(MathBlockCudaDeviceModule.Source);
        var composed = MathBlockCudaTestPtx.DemoteRunnerEntryPoints(baseSource + "\n" + InlineKernel);

        var ptx = CompileCachedPtx(composed, "mathblocks-row-inline.cu");

        var start = ptx.IndexOf(".entry mathblocks_row_inline", StringComparison.Ordinal);
        Assert.True(start >= 0);
        var end = ptx.IndexOf("\n}", start, StringComparison.Ordinal);
        Assert.True(end > start);
        var body = ptx[start..end];
        Assert.DoesNotContain("call", body, StringComparison.Ordinal);
        Assert.Contains("st.global", body, StringComparison.Ordinal);
    }

    /// <summary>Verifies the row functions of the generated source's default text are the library prelude's text, so a configured source and the generated source agree.</summary>
    [Fact]
    [Trait("Category", "CudaSourceContract")]
    public void TheGeneratedSourceDefaultsAndTheLibraryPreludeHaveTheSameRowFunctions()
    {
        var startMarker = "// Per-row arithmetic for a consumer's fused kernel";
        var endMarker = "return mathblocks_row_finish(true, sum, fill, result);\n}";
        var generated = (string)typeof(MathBlockCudaDeviceModule).Assembly.GetType("Supprocom.MathBlocks.Cuda.MathBlockCudaGeneratedSource", throwOnError: true)!
            .GetField("Source")!.GetRawConstantValue()!;
        var defaults = MathBlockCudaDeviceModule.GetSource(MathBlockDomainOptions.Default);
        var guard = generated.IndexOf("#ifndef MATHBLOCKS_DOMAIN_PRELUDE", StringComparison.Ordinal);
        var guardEnd = generated.IndexOf("#endif", guard, StringComparison.Ordinal);

        var inGenerated = Extract(generated[guard..guardEnd], startMarker, endMarker);
        var inPrelude = Extract(defaults[..defaults.IndexOf("#ifndef MATHBLOCKS_DOMAIN_PRELUDE", StringComparison.Ordinal)], startMarker, endMarker);

        Assert.True(inGenerated.Length > 1000);
        Assert.Equal(inPrelude, inGenerated, StringComparer.Ordinal);
    }

    private static (string Ptx, string? Error)[] CompileRowFunctionCases()
    {
        var consumer = CallEveryFunctionKernel();
        var results = new (string Ptx, string? Error)[2];
        Parallel.For(
            0,
            2,
            new ParallelOptions { MaxDegreeOfParallelism = Math.Clamp(Environment.ProcessorCount, 1, 2) },
            index =>
            {
                var options = index == 1 ? Configured() : MathBlockDomainOptions.Default;
                var baseSource = MathBlockFusedNvrtcTests.PruneToScalarUnit(MathBlockCudaDeviceModule.GetSource(options));
                var composed = MathBlockCudaTestPtx.DemoteRunnerEntryPoints(baseSource + "\n" + consumer);
                try
                {
                    results[index] = (CompileCachedPtx(composed, "mathblocks-row-functions.cu"), null);
                }
                catch (InvalidOperationException exception)
                {
                    results[index] = (string.Empty, exception.Message);
                }
            });
        return results;
    }

    private static string CompileCachedPtx(string composedSource, string sourceName)
    {
        var library = MathBlockCudaNvrtcLibrary.Current;
        string[] keyOptions =
        [
            string.Create(CultureInfo.InvariantCulture, $"nvrtc={library.Major}.{library.Minor}"),
            "architecture=" + Architecture,
            "extension=.ptx",
            "--fmad=false",
            "--prec-div=true",
            "--prec-sqrt=true",
            "without-device=true"
        ];
        var key = MathBlockCudaTestModuleCache.Key(composedSource, sourceName, keyOptions);
        var directory = Environment.GetEnvironmentVariable(CacheDirectoryVariable);
        if (string.IsNullOrEmpty(directory))
            directory = Path.Combine(Path.GetTempPath(), DefaultCacheDirectoryName);

        _ = Directory.CreateDirectory(directory);
        var path = Path.Combine(directory, key + ".ptx");
        using var held = AcquireLock(Path.Combine(directory, key + ".lock"));
        if (File.Exists(path))
            return Encoding.UTF8.GetString(File.ReadAllBytes(path));

        byte[] bytes;
        try
        {
            bytes = (byte[])Compile.Invoke(null, [composedSource, sourceName, Architecture])!;
        }
        catch (TargetInvocationException exception) when (exception.InnerException is not null)
        {
            throw new InvalidOperationException(exception.InnerException.Message, exception.InnerException);
        }

        var temporary = Path.Combine(directory, key + "." + Guid.NewGuid().ToString("N") + ".tmp");
        try
        {
            File.WriteAllBytes(temporary, bytes);
            File.Move(temporary, path, overwrite: true);
        }
        finally
        {
            if (File.Exists(temporary))
                File.Delete(temporary);
        }

        return Encoding.UTF8.GetString(bytes);
    }

    private static FileStream AcquireLock(string path)
    {
        while (true)
        {
            try
            {
                return new FileStream(path, FileMode.OpenOrCreate, FileAccess.ReadWrite, FileShare.None);
            }
            catch (IOException exception) when (exception.GetType() == typeof(IOException))
            {
                Thread.Sleep(25);
            }
        }
    }

    private static string Extract(string text, string start, string end)
    {
        var first = text.IndexOf(start, StringComparison.Ordinal);
        Assert.True(first >= 0);
        var last = text.IndexOf(end, first, StringComparison.Ordinal);
        Assert.True(last > first);
        return text[first..(last + end.Length)];
    }

    private static MathBlockDomainOptions Configured() => new()
    {
        IncompleteBetaMaximumIterations = 1024,
        IncompleteBetaTolerance = 1e-10f,
        MaximumMatrixSize = 5000,
        CubeRootNewtonSteps = 5
    };
}
