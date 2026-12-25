using System.Text;
using Supprocom.MathBlocks.Cuda;
using Driver = Supprocom.MathBlocks.Tests.MathBlockCudaWorkerTestsBaseOpcodeDispatch.CudaDriver;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Compiles and loads one default-domain device module holding the static consumer kernels and default-contraction fused expressions of the card
/// test suite, so every default-domain consumer test runs against the same loaded <c>CUmodule</c> without recompiling the device header.
/// </summary>
internal static class MathBlockCudaSharedTestModule
{
    private static readonly Lazy<IntPtr> Loaded = new(Load, LazyThreadSafetyMode.ExecutionAndPublication);

    internal static IntPtr DefaultModule => Loaded.Value;

    internal static IntPtr GetFunction(string name)
    {
        var module = DefaultModule;
        Driver.Require(Driver.cuModuleGetFunction(out var function, module, name), "cuModuleGetFunction(" + name + ")");
        return function;
    }

    private static IntPtr Load()
    {
        Driver.Initialize();
        var ptx = MathBlockCudaTestPtx.Compile(ComposeConsumerSource(), "mathblocks-shared-test-module.cu");
        Driver.Require(Driver.cuModuleLoadData(out var module, ptx), "cuModuleLoadData(mathblocks-shared-test-module)");
        return module;
    }

    private static string ComposeConsumerSource()
    {
        var text = new StringBuilder(262_144);
        string[] scoped =
        [
            MathBlockConsumerDispatchTests.Kernel,
            Proof.VectorBlockDevice.KernelSource,
            Proof.RowFunctionKernels.Source(),
            MathBlockScratchlessKernelTests.Kernel,
            MathBlockAbiVersionSymbolTests.Kernel,
            MathBlockBinomialLoopEndTests.Kernel,
            MathBlockElementwiseRowDeviceTests.Kernel,
            MathBlockRowFunctionDeviceTests.Kernel(),
            MathBlockCudaWorkerTestsBaseOpcodeDispatch.KernelSource,
        ];
        for (var index = 0; index < scoped.Length; index++)
        {
            text.Append("namespace mathblocks_test_scope_").Append(index).Append(" {\n")
                .Append(scoped[index]).Append("\n}\n");
        }

        text.Append(MathBlockCudaTypeRuleModule.Source).Append('\n')
            .Append(MathBlockCudaWorkerTests.TypeRuleGridKernel).Append('\n');

        var seen = new HashSet<string>(StringComparer.Ordinal);
        void AppendExpression(MathBlockFusedExpression expression)
        {
            if (seen.Add(expression.Fingerprint))
                text.Append(expression.CudaSource).Append('\n');
        }

        foreach (var item in MathBlockFusedExpressionCudaTests.CreateCases())
            AppendExpression(item.Expression);
        foreach (var item in MathBlockFusedExpressionCudaTests.CreateElementwiseCases(out _))
            AppendExpression(item.Expression);
        foreach (var expression in MathBlockFusedExpressionCudaTests.NonFiniteScalarExpressions())
            AppendExpression(expression);
        foreach (var expression in MathBlockDeviceInvalidMaskTests.SharedExpressions())
            AppendExpression(expression);
        foreach (var expression in MathBlockScalarDeviceParityProofTests.SharedExpressions())
            AppendExpression(expression);

        return text.ToString();
    }
}
