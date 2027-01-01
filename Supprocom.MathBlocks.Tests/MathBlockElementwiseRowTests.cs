using System.Reflection;
using System.Text;
using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Contains the NVRTC tests of the single-row elementwise device function <c>mathblocks_elementwise_row</c>, which need NVRTC and no CUDA device:
/// the module source carries the declaration <see cref="MathBlockCudaDeviceModule.ElementwiseRowSignature"/> publishes, and a consumer-owned
/// kernel that calls the function compiles after the device source of the defaults and of a configured domain.
/// </summary>
public sealed class MathBlockElementwiseRowTests
{
    private const string Architecture = "compute_86";

    private static readonly Lazy<(string Ptx, string? Error)[]> CompiledRows = new(
        CompileBoth,
        LazyThreadSafetyMode.ExecutionAndPublication);

    private static readonly MethodInfo Compile = typeof(MathBlockCatalog).Assembly
        .GetType("Supprocom.MathBlocks.Cuda.MathBlocksCudaNative", throwOnError: true)!
        .GetMethod(
            "CompilePtxWithoutDevice",
            BindingFlags.Static | BindingFlags.NonPublic | BindingFlags.Public,
            [typeof(string), typeof(string), typeof(string)])!;

    // NVRTC ignores source line endings; this is not a fingerprinted fixture.
#pragma warning disable MA0136
    internal const string RowKernel = """
        extern "C" __global__ void mathblocks_row_probe(
            const int* opcodes, const float* a, const float* b, const float* c, float fill, float* values, int* valid, int count)
        {
            int row = blockIdx.x * blockDim.x + threadIdx.x;
            if (row >= count)
                return;
            float value = 0.0f;
            valid[row] = mathblocks_elementwise_row(opcodes[row], a[row], b[row], c[row], fill, &value) ? 1 : 0;
            values[row] = value;
        }
        """;
#pragma warning restore MA0136

    /// <summary>Verifies the device source declares and defines each public function exactly as its signature says, line breaks and spaces aside, under the defaults and a configured domain.</summary>
    [Theory]
    [Trait("Category", "NvrtcInteropContract")]
    [InlineData(MathBlockCudaDeviceModule.DispatchSignature)]
    [InlineData(MathBlockCudaDeviceModule.ElementwiseRowSignature)]
    [InlineData(MathBlockCudaDeviceModule.OperationRowSignature)]
    public void TheModuleSourceDeclaresAndDefinesTheSignature(string signature)
    {
        foreach (var source in new[] { MathBlockCudaDeviceModule.Source, MathBlockCudaDeviceModule.GetSource(Configured()) })
        {
            // A definition has a #line between its head and its body.
            var code = WithoutWhiteSpace(string.Join('\n', source.Split('\n').Where(line => !line.StartsWith("#line", StringComparison.Ordinal))));
            Assert.Contains(WithoutWhiteSpace(signature) + ";", code, StringComparison.Ordinal);
            Assert.Contains(WithoutWhiteSpace(signature) + "{", code, StringComparison.Ordinal);
        }
    }

    /// <summary>Verifies a consumer-owned kernel that calls the row function compiles with NVRTC after the device source of the defaults and of a configured domain.</summary>
    [Theory]
    [Trait("Category", "NvrtcInteropContract")]
    [InlineData(false)]
    [InlineData(true)]
    public void AConsumerKernelThatCallsTheElementwiseRowFunctionCompilesWithNVRTC(bool configured)
    {
        var result = CompiledRows.Value[configured ? 1 : 0];
        Assert.True(result.Error is null, result.Error);
        Assert.Contains(".entry mathblocks_row_probe", result.Ptx, StringComparison.Ordinal);
    }

    private static string WithoutWhiteSpace(string text) => string.Concat(text.Where(character => !char.IsWhiteSpace(character)));

    private static (string Ptx, string? Error)[] CompileBoth()
    {
        Assert.DoesNotContain("mathblocks_row_probe", MathBlockCudaDeviceModule.Source, StringComparison.Ordinal);
        var results = new (string Ptx, string? Error)[2];
        Parallel.For(
            0,
            2,
            new ParallelOptions { MaxDegreeOfParallelism = Math.Clamp(Environment.ProcessorCount, 1, 2) },
            index =>
            {
                var options = index == 1 ? Configured() : MathBlockDomainOptions.Default;
                var baseSource = MathBlockFusedNvrtcTests.PruneToElementwiseFusedUnits(MathBlockCudaDeviceModule.GetSource(options));
                var composed = MathBlockCudaTestPtx.DemoteRunnerEntryPoints(baseSource + "\n" + RowKernel);
                try
                {
                    var bytes = (byte[])Compile.Invoke(null, [composed, "mathblocks-elementwise-row.cu", Architecture])!;
                    results[index] = (Encoding.UTF8.GetString(bytes), null);
                }
                catch (TargetInvocationException exception) when (exception.InnerException is not null)
                {
                    results[index] = (string.Empty, exception.InnerException.Message);
                }
                catch (InvalidOperationException exception)
                {
                    results[index] = (string.Empty, exception.Message);
                }
            });
        return results;
    }

    private static MathBlockDomainOptions Configured() => new()
    {
        IncompleteBetaMaximumIterations = 1024,
        IncompleteBetaTolerance = 1e-10f,
        MaximumMatrixSize = 5000,
        CubeRootNewtonSteps = 5
    };
}
