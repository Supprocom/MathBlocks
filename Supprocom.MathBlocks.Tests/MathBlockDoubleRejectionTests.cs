using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Contains tests that Double is rejected at plan or creation time for an operation without Double support, and that mixing precisions is rejected.</summary>
public sealed class MathBlockDoubleRejectionTests
{
    private static readonly MathBlockDomainOptions DoubleOptions =
        InternalPrecisionReflection.CreateDomainOptions(precision: InternalPrecisionReflection.DoublePrecision);

    private static MathBlockProgram AddProgram()
    {
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var x = builder.Input("x", MathBlockType.Vector());
        var y = builder.Input("y", MathBlockType.Vector());
        return builder.Output("sum", builder.Apply("vector.add", 1, x, y)).Build();
    }

    private static Dictionary<string, MathBlockValue> SingleInputs() => new(StringComparer.Ordinal)
    {
        ["x"] = MathBlockValue.Vector([1f, 2f]),
        ["y"] = MathBlockValue.Vector([3f, 4f])
    };

    private static Dictionary<string, MathBlockValue> DoubleInputs() => new(StringComparer.Ordinal)
    {
        ["x"] = InternalPrecisionReflection.DoubleVector([1d, 2d]),
        ["y"] = InternalPrecisionReflection.DoubleVector([3d, 4d])
    };

    /// <summary>Verifies the CoreCLR worker rejects a Double program, naming the operation and the precision, and never runs it in Single.</summary>
    [Fact]
    public void TheCoreCLRWorkerRejectsDoubleForAnOperationWithoutDoubleSupport()
    {
        var worker = MathBlocksCoreCLRWorker.Create(DoubleOptions);

        var inDouble = Assert.Throws<NotSupportedException>(() => worker.Execute(AddProgram(), DoubleInputs()));
        var withSingleValues = Assert.Throws<NotSupportedException>(() => worker.ExecuteWithDiagnostics(AddProgram(), SingleInputs()));

        Assert.Contains("vector.add@1", inDouble.Message, StringComparison.Ordinal);
        Assert.Contains("Double", inDouble.Message, StringComparison.Ordinal);
        Assert.Contains("vector.add@1", withSingleValues.Message, StringComparison.Ordinal);
    }

    /// <summary>Verifies one evaluation has one precision: Double values in a Single evaluation are rejected, and so are Single values in a Double one.</summary>
    [Fact]
    public void MixingFloatAndDoubleValuesInOneEvaluationIsRejected()
    {
        var program = AddProgram();
        var mixed = new Dictionary<string, MathBlockValue>(StringComparer.Ordinal)
        {
            ["x"] = MathBlockValue.Vector([1f, 2f]),
            ["y"] = InternalPrecisionReflection.DoubleVector([3d, 4d])
        };

        var single = Assert.Throws<ArgumentException>(() => MathBlocksCoreCLRWorker.Shared.Execute(program, DoubleInputs()));
        var mixedSingle = Assert.Throws<ArgumentException>(() => MathBlocksCoreCLRWorker.Shared.Execute(program, mixed));

        Assert.Contains("one precision", single.Message, StringComparison.Ordinal);
        Assert.Contains("Double", single.Message, StringComparison.Ordinal);
        Assert.Contains("one precision", mixedSingle.Message, StringComparison.Ordinal);
        Assert.Throws<ArgumentException>(() => MathBlocksCoreCLRWorker.Shared.Execute(program, SingleInputs().Concat(DoubleInputs()).GroupBy(pair => pair.Key, StringComparer.Ordinal).ToDictionary(group => group.Key, group => group.Last().Value, StringComparer.Ordinal)));
    }

    /// <summary>Verifies the Single execution is unchanged and records its precision.</summary>
    [Fact]
    public void TheSingleExecutionIsUnchangedAndRecordsItsPrecision()
    {
        var result = MathBlocksCoreCLRWorker.Shared.ExecuteWithDiagnostics(AddProgram(), SingleInputs());
        var vector = result.Outputs["sum"].AsVector();

        Assert.Equal([4f, 6f], vector.ToArray());
        Assert.Equal(InternalPrecisionReflection.SinglePrecision, InternalPrecisionReflection.GetPrecision(result));
        Assert.Null(InternalPrecisionReflection.GetDoubleRoute(result));
        Assert.Equal(InternalPrecisionReflection.SinglePrecision, InternalPrecisionReflection.GetPrecision(result.Outputs["sum"]));
    }

    /// <summary>Verifies the CUDA program planning rejects Double before any device is touched.</summary>
    [Fact]
    public void TheCUDAProgramRejectsDoubleAtCreationWithoutADevice()
    {
        var worker = new MathBlocksCUDAWorker();
        var program = AddProgram();

        var error = Assert.Throws<NotSupportedException>(
            () => worker.CompileWithOptions(program, MathBlocksCudaOptions.Default, DoubleInputs(), DoubleOptions));
        var emulated = Assert.Throws<NotSupportedException>(
            () => worker.CompileWithOptions(
                program,
                MathBlocksCudaOptions.Default,
                null,
                InternalPrecisionReflection.CreateDomainOptions(
                    precision: InternalPrecisionReflection.DoublePrecision,
                    doubleRoute: InternalPrecisionReflection.EmulatedRoute)));
        var mixed = Assert.Throws<ArgumentException>(
            () => worker.CompileWithOptions(program, MathBlocksCudaOptions.Default, DoubleInputs(), MathBlockDomainOptions.Default));

        Assert.Contains("vector.add@1", error.Message, StringComparison.Ordinal);
        Assert.Contains("Double", error.Message, StringComparison.Ordinal);
        Assert.Contains("vector.add@1", emulated.Message, StringComparison.Ordinal);
        Assert.Contains("one precision", mixed.Message, StringComparison.Ordinal);
    }

    /// <summary>Verifies the operation contract rejects Double when it plans or evaluates.</summary>
    [Fact]
    public void TheOperationContractRejectsDouble()
    {
        var contract = MathBlockCudaDeviceModule.Operations.First(operation => string.Equals(operation.Identity, "vector.add@1", StringComparison.Ordinal));
        MathBlockValue[] prototypes = [MathBlockValue.Vector([1f, 2f]), MathBlockValue.Vector([3f, 4f])];

        var plan = Assert.Throws<NotSupportedException>(() => contract.PlanCUDA(prototypes, DoubleOptions, MathBlockCudaDeviceModule.DispatcherBlockSize));
        var evaluate = Assert.Throws<NotSupportedException>(() => contract.EvaluateCoreCLR(prototypes, DoubleOptions));

        Assert.Contains("vector.add@1", plan.Message, StringComparison.Ordinal);
        Assert.Contains("vector.add@1", evaluate.Message, StringComparison.Ordinal);
        Assert.Contains("Double", evaluate.Message, StringComparison.Ordinal);
    }

    /// <summary>Verifies the fused expression rejects Double, and records Single on its CoreCLR result.</summary>
    [Fact]
    public void TheFusedExpressionRejectsDoubleAndRecordsSingle()
    {
        var expression = MathBlockFusedExpression.Create(AddProgram());

        var error = Assert.Throws<NotSupportedException>(() => expression.EvaluateCoreCLR(DoubleInputs(), null, DoubleOptions, null));
        var result = expression.EvaluateCoreCLR(SingleInputs());

        Assert.Contains("vector.add@1", error.Message, StringComparison.Ordinal);
        Assert.Contains("Double", error.Message, StringComparison.Ordinal);
        Assert.Throws<ArgumentException>(() => expression.EvaluateCoreCLR(DoubleInputs()));
        Assert.Equal(InternalPrecisionReflection.SinglePrecision, InternalPrecisionReflection.GetPrecision(result));
        Assert.Null(InternalPrecisionReflection.GetDoubleRoute(result));
    }

    /// <summary>Verifies the fused CUDA runner rejects Double before it compiles anything.</summary>
    [Fact]
    public void TheFusedCudaRunnerRejectsDoubleBeforeTheDevice()
    {
        var expression = MathBlockFusedExpression.Create(AddProgram());

        var runner = typeof(MathBlocksCUDAWorker).Assembly.GetType("Supprocom.MathBlocks.Cuda.MathBlockFusedCudaRunner", throwOnError: true)!;
        var run = runner.GetMethod("RunWithDomain", System.Reflection.BindingFlags.Public | System.Reflection.BindingFlags.Static)!;
        IReadOnlyList<IReadOnlyDictionary<string, MathBlockValue>> inputs = [DoubleInputs()];
        IReadOnlyList<IReadOnlyDictionary<string, MathBlockValue>?> validity = [null];

        var invocation = Assert.Throws<System.Reflection.TargetInvocationException>(
            () => run.Invoke(null, ["// consumer", false, new[] { expression }, inputs, validity, MathBlocksCudaOptions.Default, DoubleOptions]));
        var error = Assert.IsType<NotSupportedException>(invocation.InnerException);

        Assert.Contains("vector.add@1", error.Message, StringComparison.Ordinal);
    }

    /// <summary>Verifies no operation supports Double yet, so the support table rejects every identity of the catalog.</summary>
    [Fact]
    public void NoOperationSupportsDoubleYet()
    {
        var support = typeof(MathBlockCatalog).Assembly.GetType("Supprocom.MathBlocks.MathBlockPrecisionSupport", throwOnError: true)!;
        var supports = support.GetMethod("Supports", System.Reflection.BindingFlags.Static | System.Reflection.BindingFlags.NonPublic)!;

        foreach (var operation in MathBlockCatalog.Standard.Operations)
        {
            Assert.True((bool)supports.Invoke(null, [operation.Identity, InternalPrecisionReflection.SinglePrecision])!, operation.Identity);
            Assert.False((bool)supports.Invoke(null, [operation.Identity, InternalPrecisionReflection.DoublePrecision])!, operation.Identity);
        }
    }
}
