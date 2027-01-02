using System.Reflection;
using System.Runtime.ExceptionServices;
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
        Assert.Equal(InternalPrecisionReflection.SinglePrecision, InternalPrecisionReflection.GetPrecision(result.Outputs["sum"]));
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

    private static readonly Type FusedExpressionType =
        typeof(MathBlockCatalog).Assembly.GetType("Supprocom.MathBlocks.MathBlockFusedExpression", throwOnError: true)!;

    private static readonly MethodInfo FusedCreateMethod =
        FusedExpressionType.GetMethod("Create", BindingFlags.Static | BindingFlags.Public | BindingFlags.NonPublic, [typeof(MathBlockProgram)])!;

    private static readonly MethodInfo FusedEvaluateMethod =
        FusedExpressionType.GetMethod(
            "EvaluateCoreCLR",
            BindingFlags.Instance | BindingFlags.Public | BindingFlags.NonPublic,
            [typeof(IReadOnlyDictionary<string, MathBlockValue>), typeof(IReadOnlyDictionary<string, MathBlockValue>), typeof(MathBlockDomainOptions)])!;

    private static object InvokeFusedEvaluate(
        object expression,
        Dictionary<string, MathBlockValue> inputs,
        MathBlockDomainOptions? options = null)
    {
        try
        {
            return FusedEvaluateMethod.Invoke(expression, [inputs, null, options])!;
        }
        catch (TargetInvocationException exception) when (exception.InnerException is not null)
        {
            ExceptionDispatchInfo.Capture(exception.InnerException).Throw();
            throw;
        }
    }

    /// <summary>Verifies the fused expression rejects Double, and records Single on its CoreCLR result.</summary>
    [Fact]
    public void TheFusedExpressionRejectsDoubleAndRecordsSingle()
    {
        var expression = FusedCreateMethod.Invoke(null, [AddProgram()])!;

        var error = Assert.Throws<NotSupportedException>(() => InvokeFusedEvaluate(expression, DoubleInputs(), DoubleOptions));
        var result = InvokeFusedEvaluate(expression, SingleInputs());
        var resultPrecision = result.GetType().GetProperty("Precision", BindingFlags.Instance | BindingFlags.Public | BindingFlags.NonPublic)!.GetValue(result)!;

        Assert.Contains("vector.add@1", error.Message, StringComparison.Ordinal);
        Assert.Contains("Double", error.Message, StringComparison.Ordinal);
        Assert.Throws<ArgumentException>(() => InvokeFusedEvaluate(expression, DoubleInputs()));
        Assert.Equal(InternalPrecisionReflection.SinglePrecision, resultPrecision);
    }

    /// <summary>Verifies no operation supports Double yet, so the support table rejects every identity of the catalog.</summary>
    [Fact]
    public void NoOperationSupportsDoubleYet()
    {
        var support = typeof(MathBlockCatalog).Assembly.GetType("Supprocom.MathBlocks.MathBlockPrecisionSupport", throwOnError: true)!;
        var supports = support.GetMethod("Supports", BindingFlags.Static | BindingFlags.NonPublic)!;

        foreach (var operation in MathBlockCatalog.Standard.Operations)
        {
            Assert.True((bool)supports.Invoke(null, [operation.Identity, InternalPrecisionReflection.SinglePrecision])!, operation.Identity);
            Assert.False((bool)supports.Invoke(null, [operation.Identity, InternalPrecisionReflection.DoublePrecision])!, operation.Identity);
        }
    }
}
