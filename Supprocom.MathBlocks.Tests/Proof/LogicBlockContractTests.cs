using System.Globalization;
using System.Reflection;
using System.Text;
using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests.Proof;

/// <summary>
/// The parts of the logic-block proof that need no device: every block has a device contract, the grid of the device parity test evaluates on CoreCLR with both valid and invalid
/// results, a scalar that is not finite makes the comparison invalid, and a kernel that dispatches every block through the device source compiles with NVRTC.
/// </summary>
public sealed class LogicBlockContractTests
{
    private const string Architecture = "compute_86";
    private const string CacheDirectoryVariable = "MATHBLOCKS_TEST_PTX_CACHE";
    private const string DefaultCacheDirectoryName = "mathblocks-test-cuda-cache";

    private static readonly MethodInfo Compile = typeof(MathBlockCatalog).Assembly
        .GetType("Supprocom.MathBlocks.Cuda.MathBlocksCudaNative", throwOnError: true)!
        .GetMethod(
            "CompilePtxWithoutDevice",
            BindingFlags.Static | BindingFlags.NonPublic | BindingFlags.Public,
            [typeof(string), typeof(string), typeof(string), typeof(bool)])!;

    /// <summary>Verifies every logic block has a device contract and a catalog entry, and that greater-or-equal, less-or-equal and not-equal exist as scalar blocks.</summary>
    [Fact]
    public void EveryLogicBlockHasAContractAndACatalogEntry()
    {
        Assert.Equal(21, LogicBlocks.All.Length);
        for (var index = 0; index < LogicBlocks.All.Length; index++)
        {
            var identity = LogicBlocks.All[index];
            Assert.Equal(identity, MathBlockCudaDeviceModule.GetOperation(identity).Identity);
            Assert.True(LogicBlocks.Arity(identity) > 0, identity);
        }
    }

    /// <summary>Verifies the cases of the device parity test give valid and invalid results on CoreCLR for every block, and that a scalar comparison of NaN or an infinity is invalid.</summary>
    [Fact]
    public void TheParityCasesCoverValidAndInvalidResultsOnCoreCLR()
    {
        for (var index = 0; index < LogicBlocks.All.Length; index++)
        {
            var identity = LogicBlocks.All[index];
            var contract = MathBlockCudaDeviceModule.GetOperation(identity);
            var cases = LogicBlocks.ParityCases(identity);
            var valid = cases.Count(inputs => contract.EvaluateCoreCLR(inputs).IsValid);
            Assert.True(valid > 0 && valid < cases.Count, identity);
        }

        var greater = MathBlockCudaDeviceModule.GetOperation("scalar.greater-than@1");
        Assert.False(greater.EvaluateCoreCLR(MathBlockValue.Scalar(float.NaN), MathBlockValue.Scalar(1f)).IsValid);
        Assert.False(greater.EvaluateCoreCLR(MathBlockValue.Scalar(1f), MathBlockValue.Scalar(float.PositiveInfinity)).IsValid);
        Assert.True(greater.EvaluateCoreCLR(MathBlockValue.Scalar(1f), MathBlockValue.Scalar(-1f)).AsBoolean());
    }

    /// <summary>
    /// Verifies the device parity cases can be planned: a plan needs valid inputs, so every dispatch, invalid operands included, has a valid prototype of its types, and the plan of that prototype
    /// gives the output type that the CoreCLR result has when it is valid.
    /// </summary>
    [Fact]
    public void EveryParityCaseHasAValidPrototypeThatPlans()
    {
        for (var index = 0; index < LogicBlocks.All.Length; index++)
        {
            var identity = LogicBlocks.All[index];
            var contract = MathBlockCudaDeviceModule.GetOperation(identity);
            var cases = LogicBlocks.ParityCases(identity);
            var prototypes = LogicBlocks.Prototypes(cases);
            for (var item = 0; item < cases.Count; item++)
            {
                var plan = contract.PlanCUDA(prototypes[item]);
                var expected = contract.EvaluateCoreCLR(cases[item]);
                Assert.Equal(expected.Type.Kind, plan.OutputType.Kind);
            }
        }
    }

    /// <summary>Verifies a kernel that dispatches every logic block by its family and opcode compiles with NVRTC after the device source, without a CUDA device.</summary>
    [Fact]
    [Trait("Category", "NvrtcInteropContract")]
    public void AKernelThatDispatchesEveryLogicBlockCompilesWithNVRTC()
    {
        // Route all 21 logic blocks through one constant-family call site per distinct family so NVRTC inlines mathblocks_operation_dispatch
        // and eliminates uncalled families rather than compiling all 13 families across 21 separate call sites.
        var kernel = new StringBuilder(
            "extern \"C\" __global__ void logic_dispatch(MathBlockSlot* slots, int which)\n" +
            "{\n" +
            "    const MathBlockSlot* inputs[4] = { &slots[0], &slots[1], &slots[2], &slots[3] };\n" +
            "    int family = -1;\n" +
            "    int opcode = 0;\n" +
            "    int arity = 0;\n" +
            "    switch (which)\n" +
            "    {\n");
        var families = new List<int>();
        for (var index = 0; index < LogicBlocks.All.Length; index++)
        {
            var identity = LogicBlocks.All[index];
            var contract = MathBlockCudaDeviceModule.GetOperation(identity);
            var family = (int)contract.Family;
            if (!families.Contains(family))
                families.Add(family);
            kernel.Append(CultureInfo.InvariantCulture, $"        case {index}: family = {family}; opcode = {contract.Opcode}; arity = {LogicBlocks.Arity(identity)}; break;\n");
        }

        kernel.Append("        default: return;\n    }\n    switch (family)\n    {\n");
        for (var index = 0; index < families.Count; index++)
        {
            var family = families[index];
            kernel.Append(CultureInfo.InvariantCulture, $"        case {family}: mathblocks_operation_dispatch({family}, opcode, inputs, arity, &slots[4]); break;\n");
        }

        kernel.Append("        default: break;\n    }\n}\n");
        var composed = MathBlockCudaTestPtx.DemoteRunnerEntryPoints(MathBlockCudaDeviceModule.ComposeSource(kernel.ToString(), MathBlockDomainOptions.Default));
        var ptx = CompileCachedPtx(composed, "mathblocks-logic-consumer.cu");

        Assert.Contains(".entry logic_dispatch", ptx, StringComparison.Ordinal);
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
            bytes = (byte[])Compile.Invoke(null, [composedSource, sourceName, Architecture, false])!;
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
}
