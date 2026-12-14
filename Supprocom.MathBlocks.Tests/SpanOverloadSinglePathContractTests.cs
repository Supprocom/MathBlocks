using System.Reflection;
using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Settles the four single-span-path contract questions against <see cref="MathBlockOperation"/>'s allocating contract:
/// (i) declared output-shape validation, (ii) zero non-converged count on invalid inputs, (iii) declared output rows on
/// caught domain exceptions, and (iv) reentrancy and zero retention of per-thread type and window argument buffers.
/// </summary>
public sealed class SpanOverloadSinglePathContractTests
{
    private static readonly FieldInfo SpanKernelField = typeof(MathBlockCudaOperationContract)
        .GetField("spanKernel", BindingFlags.Instance | BindingFlags.NonPublic)!;

    private static readonly FieldInfo SpanKernelResolvedField = typeof(MathBlockCudaOperationContract)
        .GetField("spanKernelResolved", BindingFlags.Instance | BindingFlags.NonPublic)!;

    private static readonly Type SpanEvaluatorType = typeof(MathBlockOperation).Assembly
        .GetType("Supprocom.MathBlocks.MathBlockSpanKernels+SpanEvaluator", throwOnError: true)!;

    private static readonly Type WindowFormType = typeof(MathBlockOperation).Assembly
        .GetType("Supprocom.MathBlocks.MathBlockWindowForm", throwOnError: true)!;

    private static readonly FieldInfo ListBuffersField = WindowFormType
        .GetField("listBuffers", BindingFlags.Static | BindingFlags.NonPublic)!;

    /// <summary>
    /// Open difference (i): when a span evaluator returns a valid row count that violates the operation's declared fixed
    /// output row count, the span overload throws the same <see cref="InvalidOperationException"/> as <c>EvaluateWith</c>.
    /// </summary>
    [Fact]
    public void DeclaredOutputShapeMismatchThrowsEvaluateWithException()
    {
        var input = MathBlockValue.Vector([1f, 2f, 3f, 4f]);
        var factor = MathBlockValue.Scalar(1f);
        var operation = new MathBlockOperation(
            "vector.scale",
            1,
            2,
            static types => MathBlockType.Vector(types[0].Unit, 4),
            static _ => MathBlockValue.Vector([1f, 2f, 3f]),
            [new MathBlockRegressionCase("placeholder", [input, factor], MathBlockValue.Invalid(MathBlockType.Vector(default, 4), "bad"))],
            new MathBlockPerformanceCase([input, factor], 1, 1000f));

        var expectedError = Assert.Throws<InvalidOperationException>(() => operation.Evaluate([input, factor]));
        var contract = CreateContractWithWrongRowSpanEvaluator(operation);
        var buffer = new float[8];
        var actualError = Assert.Throws<InvalidOperationException>(() =>
            contract.EvaluateCoreCLR([input, factor], buffer, MathBlockDomainOptions.Default));

        Assert.Equal(expectedError.Message, actualError.Message);
    }

    /// <summary>
    /// Open difference (ii): any invalid input short-circuits before domain evaluation, returning <c>IsValid == false</c>,
    /// <c>Rows == outputType.Rows</c>, and <c>NonConvergedCount == 0</c> even under non-converging domain options.
    /// </summary>
    [Fact]
    public void InvalidInputsReportZeroNonConvergedCountAndDeclaredRows()
    {
        var tightOptions = new MathBlockDomainOptions
        {
            IncompleteBetaMaximumIterations = 1,
            IncompleteBetaTolerance = 0f,
            IncompleteBetaNonConvergence = MathBlockNonConvergencePolicy.Estimate
        };
        var price = MathBlockUnit.Basis0;
        var validVector = MathBlockValue.Vector([1f, 2f, 3f, 4f, 5f], price);
        var invalidVector = MathBlockValue.Invalid(MathBlockType.Vector(price, 5), "upstream invalid");
        var buffer = new float[16];
        var rowValid = new bool[16];

        var scale = MathBlockCudaDeviceModule.GetOperation("vector.scale@1");
        var scaleEval = scale.EvaluateCoreCLR([invalidVector, MathBlockValue.Scalar(2f)], buffer, tightOptions);
        Assert.False(scaleEval.IsValid);
        Assert.Equal(5, scaleEval.Rows);
        Assert.Equal(0L, scaleEval.NonConvergedCount);

        var scaleSecondInvalid = scale.EvaluateCoreCLR(
            [validVector, MathBlockValue.Invalid(MathBlockType.Scalar(), "bad scalar")], buffer, tightOptions);
        Assert.False(scaleSecondInvalid.IsValid);
        Assert.Equal(5, scaleSecondInvalid.Rows);
        Assert.Equal(0L, scaleSecondInvalid.NonConvergedCount);

        var divide = MathBlockCudaDeviceModule.GetOperation("elementwise.scalar.divide@1");
        var divideRowEval = divide.EvaluateCoreCLR(
            [validVector, invalidVector, MathBlockValue.Scalar(0f)], buffer, rowValid, tightOptions);
        Assert.False(divideRowEval.IsValid);
        Assert.Equal(5, divideRowEval.Rows);
        Assert.Equal(0L, divideRowEval.NonConvergedCount);
    }

    /// <summary>
    /// Open difference (iii): domain exceptions (<see cref="ArgumentOutOfRangeException"/>, <see cref="ArithmeticException"/>,
    /// <see cref="IndexOutOfRangeException"/>) thrown inside a span evaluator return <c>(false, outputType.Rows, nonConverged)</c>,
    /// matching the allocating evaluation.
    /// </summary>
    [Fact]
    public void CaughtDomainExceptionsReportDeclaredRowsAndNonConvergedCount()
    {
        var price = MathBlockUnit.Basis0;
        var series = MathBlockValue.Vector([1f, 2f, 3f, 4f, 5f, 6f], price);
        var buffer = new float[16];

        var repeat = MathBlockCudaDeviceModule.GetOperation("vector.repeat@1");
        foreach (var badCount in new[] { -1f, 2.5f, 1e20f })
        {
            var inputs = new[] { MathBlockValue.Scalar(3f, price), MathBlockValue.Scalar(badCount) };
            var expected = repeat.EvaluateCoreCLR((IReadOnlyList<MathBlockValue>)inputs);
            var actual = repeat.EvaluateCoreCLR(inputs, buffer, MathBlockDomainOptions.Default);
            Assert.False(expected.IsValid);
            Assert.False(actual.IsValid);
            Assert.Equal(expected.Type.Rows, actual.Rows);
            Assert.Equal(0L, actual.NonConvergedCount);
        }

        var winMax = MathBlockCudaDeviceModule.GetOperation("window.vector.maximum@1");
        var winMaxValid = MathBlockCudaDeviceModule.GetOperation("window-valid.vector.maximum@1");
        foreach (var badWidth in new[] { 0f, -3f, 2.5f })
        {
            var formInputs = new[] { series, MathBlockValue.Scalar(badWidth), MathBlockValue.Scalar(0f, price) };
            var expectedForm = winMax.EvaluateCoreCLR((IReadOnlyList<MathBlockValue>)formInputs);
            var actualForm = winMax.EvaluateCoreCLR(formInputs, buffer, MathBlockDomainOptions.Default);
            Assert.False(expectedForm.IsValid);
            Assert.False(actualForm.IsValid);
            Assert.Equal(6, expectedForm.Type.Rows);
            Assert.Equal(expectedForm.Type.Rows, actualForm.Rows);

            var validInputs = new[] { series, MathBlockValue.Scalar(badWidth) };
            var expectedValid = winMaxValid.EvaluateCoreCLR((IReadOnlyList<MathBlockValue>)validInputs);
            var actualValid = winMaxValid.EvaluateCoreCLR(validInputs, buffer, MathBlockDomainOptions.Default);
            Assert.False(expectedValid.IsValid);
            Assert.False(actualValid.IsValid);
            Assert.Equal(6, expectedValid.Type.Rows);
            Assert.Equal(expectedValid.Type.Rows, actualValid.Rows);
        }
    }

    /// <summary>
    /// Open difference (iv): per-thread type and window argument buffers use rent-and-return semantics so a same-thread
    /// reentrant <c>EvaluateCoreCLR</c> call of the same arity never clobbers the outer call's buffer, and window argument
    /// slots retain no references after returning.
    /// </summary>
    [Fact]
    public void ThreadStaticTypeAndWindowBuffersAreReentrantAndCleared()
    {
        var price = MathBlockUnit.Basis0;
        var volume = MathBlockUnit.Basis1;
        var innerWindow = MathBlockCudaDeviceModule.GetOperation("window.vector.maximum@1");
        var innerSeries = MathBlockValue.Vector([10f, 20f, 30f, 40f], volume);
        var innerBuffer = new float[4];
        var observedOuterTypes = Array.Empty<MathBlockType>();

        var outerSample = new[]
        {
            MathBlockValue.Vector([1f, 2f, 3f], price),
            MathBlockValue.Scalar(2f),
            MathBlockValue.Scalar(0f, price)
        };
        var reentrantOp = new MathBlockOperation(
            "window.vector.maximum",
            1,
            3,
            types =>
            {
                var innerEval = innerWindow.EvaluateCoreCLR(
                    [innerSeries, MathBlockValue.Scalar(2f), MathBlockValue.Scalar(0f, volume)],
                    innerBuffer,
                    MathBlockDomainOptions.Default);
                Assert.True(innerEval.IsValid);
                observedOuterTypes = [types[0], types[1], types[2]];
                return MathBlockType.Vector(types[0].Unit, types[0].Rows);
            },
            static inputs => inputs[0],
            [new MathBlockRegressionCase("ok", outerSample, outerSample[0])],
            new MathBlockPerformanceCase(outerSample, 1, 1000f));

        var contract = CreatePlainContract(reentrantOp);
        var outerBuffer = new float[3];
        var eval = contract.EvaluateCoreCLR(outerSample, outerBuffer, MathBlockDomainOptions.Default);

        Assert.True(eval.IsValid);
        Assert.Equal([outerSample[0].Type, outerSample[1].Type, outerSample[2].Type], observedOuterTypes);
        Assert.Equal([1f, 2f, 3f], outerBuffer);

        var listBuffers = (MathBlockValue[]?[]?)ListBuffersField.GetValue(null);
        Assert.NotNull(listBuffers);
        Assert.NotNull(listBuffers[3]);
        Assert.All(listBuffers[3]!, static slot => Assert.Equal(default, slot));
    }

    private static MathBlockCudaOperationContract CreatePlainContract(MathBlockOperation operation)
    {
        var template = MathBlockCudaDeviceModule.GetOperation("vector.scale@1");
        var ctor = Assert.Single(typeof(MathBlockCudaOperationContract)
            .GetConstructors(BindingFlags.Instance | BindingFlags.NonPublic));
        return (MathBlockCudaOperationContract)ctor.Invoke(
            [operation, template.Family, template.Opcode, template.NativeBlockSize, MathBlockCudaDeviceModule.SourceFingerprint]);
    }

    private static MathBlockCudaOperationContract CreateContractWithWrongRowSpanEvaluator(MathBlockOperation operation)
    {
        var contract = CreatePlainContract(operation);
        var method = typeof(SpanOverloadSinglePathContractTests)
            .GetMethod(nameof(WrongRowEvaluator), BindingFlags.Static | BindingFlags.NonPublic)!;
        var evaluator = Delegate.CreateDelegate(SpanEvaluatorType, method);
        SpanKernelField.SetValue(contract, evaluator);
        SpanKernelResolvedField.SetValue(contract, true);
        return contract;
    }

    private static MathBlockEvaluation WrongRowEvaluator(
        ReadOnlySpan<MathBlockValue> inputs,
        Span<float> output,
        MathBlockDomainOptions options,
        object context)
    {
        _ = inputs;
        _ = options;
        _ = context;
        output[0] = 1f;
        output[1] = 2f;
        output[2] = 3f;
        return new MathBlockEvaluation(true, 3, 0);
    }
}
