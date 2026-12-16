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

        var contract = CreateContractWithSpanEvaluator(reentrantOp, nameof(CopyFirstVectorEvaluator));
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

    /// <summary>
    /// Verifies that warm window and SIMD elementwise span kernels allocate 0 bytes even when alternating across
    /// distinct window widths, and match the allocating contract bit for bit on signed-zero, subnormal, and extreme inputs.
    /// </summary>
    [Fact]
    public void WindowAndSimdElementwiseKernelsAllocateZeroBytesAcrossWidthsAndMatchSignedZeroExtremes()
    {
        var unit = MathBlockUnit.Basis0;
        var raw = new float[257];
        float[] pattern = [-0.0f, +0.0f, -0.0f, float.Epsilon, -float.Epsilon, 1.25f, -3.5f, float.MaxValue, float.MinValue, +0.0f, -0.0f];
        for (var index = 0; index < raw.Length; index++)
            raw[index] = pattern[index % pattern.Length];

        var series = MathBlockValue.Vector(raw, unit);
        var positiveRaw = new float[257];
        for (var index = 0; index < positiveRaw.Length; index++)
            positiveRaw[index] = (index % 7 == 0) ? float.Epsilon : (index % 11 == 0 ? 0f : 0.25f + (index % 19) * 0.5f);
        var positiveSeries = MathBlockValue.Vector(positiveRaw);

        var output = new float[raw.Length];
        var flags = new bool[raw.Length];
        int[] widths = [89, 3, 55, 5, 34, 8, 21, 13, 1];
        var maxOp = MathBlockCudaDeviceModule.GetOperation("window.vector.maximum@1");
        var quantileOp = MathBlockCudaDeviceModule.GetOperation("window.vector.quantile@1");
        var iqrOp = MathBlockCudaDeviceModule.GetOperation("window.statistics.interquartile-range@1");
        var madOp = MathBlockCudaDeviceModule.GetOperation("window.statistics.median-absolute-deviation@1");
        var geoOp = MathBlockCudaDeviceModule.GetOperation("window.vector.geometric-mean@1");

        Span<MathBlockValue> args3 = new MathBlockValue[3];
        Span<MathBlockValue> args4 = new MathBlockValue[4];
        var fillUnit = MathBlockValue.Scalar(-7f, unit);
        var fillDim = MathBlockValue.Scalar(-7f);
        var prob = MathBlockValue.Scalar(0.37f);

        foreach (var width in widths)
        {
            var widthVal = MathBlockValue.Scalar(width);
            AssertExactSpanVsAllocating(maxOp, [series, widthVal, fillUnit], output);
            AssertExactSpanVsAllocating(quantileOp, [series, prob, widthVal, fillUnit], output);
            AssertExactSpanVsAllocating(iqrOp, [series, widthVal, fillUnit], output);
            AssertExactSpanVsAllocating(madOp, [series, widthVal, fillUnit], output);
            AssertExactSpanVsAllocating(geoOp, [positiveSeries, widthVal, fillDim], output);
        }

        var widthValues = widths.Select(static w => MathBlockValue.Scalar(w)).ToArray();
        var before = GC.GetAllocatedBytesForCurrentThread();
        for (var index = 0; index < widthValues.Length; index++)
        {
            var w = widthValues[index];
            args3[0] = series;
            args3[1] = w;
            args3[2] = fillUnit;
            _ = maxOp.EvaluateCoreCLR(args3, output, MathBlockDomainOptions.Default);
            _ = iqrOp.EvaluateCoreCLR(args3, output, MathBlockDomainOptions.Default);
            _ = madOp.EvaluateCoreCLR(args3, output, MathBlockDomainOptions.Default);

            args3[0] = positiveSeries;
            args3[2] = fillDim;
            _ = geoOp.EvaluateCoreCLR(args3, output, MathBlockDomainOptions.Default);

            args4[0] = series;
            args4[1] = prob;
            args4[2] = w;
            args4[3] = fillUnit;
            _ = quantileOp.EvaluateCoreCLR(args4, output, MathBlockDomainOptions.Default);
        }

        var allocated = GC.GetAllocatedBytesForCurrentThread() - before;
        Assert.Equal(0L, allocated);
    }

    /// <summary>
    /// Verifies that warm <c>window-masked.*</c> (sliding and gather) and masked expanding span kernels allocate 0 bytes
    /// across alternating widths and match the allocating contract bit for bit.
    /// </summary>
    [Fact]
    public void MaskedWindowAndExpansionKernelsAllocateZeroBytesAcrossWidths()
    {
        var unit = MathBlockUnit.Basis0;
        var raw = new float[257];
        var positiveRaw = new float[257];
        var presenceFlags = new bool[257];
        float[] pattern = [-0.0f, +0.0f, -0.0f, float.Epsilon, -float.Epsilon, 1.25f, -3.5f, 100f, -100f, +0.0f, -0.0f];
        for (var index = 0; index < raw.Length; index++)
        {
            raw[index] = pattern[index % pattern.Length];
            positiveRaw[index] = 0.25f + (index % 19) * 0.5f;
            presenceFlags[index] = (index % 7) != 2;
        }

        var series = MathBlockValue.Vector(raw, unit);
        var positiveSeries = MathBlockValue.Vector(positiveRaw);
        var presence = MathBlockValue.BooleanVector(presenceFlags);
        var output = new float[raw.Length];
        int[] widths = [89, 3, 55, 5, 34, 8, 21, 13, 1];
        var maskedMaxOp = MathBlockCudaDeviceModule.GetOperation("window-masked.vector.maximum@1");
        var maskedIqrOp = MathBlockCudaDeviceModule.GetOperation("window-masked.statistics.interquartile-range@1");
        var maskedEmaOp = MathBlockCudaDeviceModule.GetOperation("sequence.exponential-moving-average-masked@1");

        var fillUnit = MathBlockValue.Scalar(-7f, unit);
        var fillDim = MathBlockValue.Scalar(-7f);
        var alpha = MathBlockValue.Scalar(0.25f);
        var zeroMissing = MathBlockValue.Scalar(0f);
        var oneMissing = MathBlockValue.Scalar(1f);

        foreach (var width in widths)
        {
            var widthVal = MathBlockValue.Scalar(width);
            var maxMissingVal = width > 1 ? oneMissing : zeroMissing;
            AssertExactSpanVsAllocating(maskedMaxOp, [series, presence, widthVal, maxMissingVal, fillUnit], output);
            AssertExactSpanVsAllocating(maskedIqrOp, [series, presence, widthVal, maxMissingVal, fillUnit], output);
            AssertExactSpanVsAllocating(maskedEmaOp, [positiveSeries, presence, alpha, widthVal, maxMissingVal, fillDim], output);
        }

        Span<MathBlockValue> args5 = new MathBlockValue[5];
        Span<MathBlockValue> args6 = new MathBlockValue[6];
        var widthValues = widths.Select(static w => MathBlockValue.Scalar(w)).ToArray();
        var before = GC.GetAllocatedBytesForCurrentThread();
        for (var index = 0; index < widthValues.Length; index++)
        {
            var w = widthValues[index];
            var maxMissingVal = widths[index] > 1 ? oneMissing : zeroMissing;
            args5[0] = series;
            args5[1] = presence;
            args5[2] = w;
            args5[3] = maxMissingVal;
            args5[4] = fillUnit;
            _ = maskedMaxOp.EvaluateCoreCLR(args5, output, MathBlockDomainOptions.Default);
            _ = maskedIqrOp.EvaluateCoreCLR(args5, output, MathBlockDomainOptions.Default);

            args6[0] = positiveSeries;
            args6[1] = presence;
            args6[2] = alpha;
            args6[3] = w;
            args6[4] = maxMissingVal;
            args6[5] = fillDim;
            _ = maskedEmaOp.EvaluateCoreCLR(args6, output, MathBlockDomainOptions.Default);
        }

        var allocated = GC.GetAllocatedBytesForCurrentThread() - before;
        Assert.Equal(0L, allocated);
    }

    /// <summary>
    /// Verifies that the 12 Vector128 SIMD elementwise scalar twins match the allocating contract bit for bit across
    /// vector-vector, vector-scalar, and scalar-vector inputs including signed zeros, subnormals, and extreme values.
    /// </summary>
    [Fact]
    public void SimdElementwiseTwinsMatchAllocatingContractOnSignedZeroSubnormalAndExtremes()
    {
        var unit = MathBlockUnit.Basis0;
        var raw = new float[257];
        float[] pattern = [-0.0f, +0.0f, -0.0f, float.Epsilon, -float.Epsilon, 1.25f, -3.5f, float.MaxValue, float.MinValue, +0.0f, -0.0f];
        for (var index = 0; index < raw.Length; index++)
            raw[index] = pattern[index % pattern.Length];

        var series = MathBlockValue.Vector(raw, unit);
        var output = new float[raw.Length];
        var flags = new bool[raw.Length];
        var fillUnit = MathBlockValue.Scalar(-7f, unit);
        var fillDim = MathBlockValue.Scalar(-7f);

        string[] unaryTwins =
        [
            "elementwise.scalar.absolute@1",
            "elementwise.scalar.negate@1",
            "elementwise.scalar.positive-part@1",
            "elementwise.scalar.reciprocal@1",
            "elementwise.scalar.square@1",
            "elementwise.scalar.square-root@1"
        ];
        foreach (var id in unaryTwins)
        {
            var contract = MathBlockCudaDeviceModule.GetOperation(id);
            var outUnit = id switch
            {
                "elementwise.scalar.reciprocal@1" => MathBlockUnit.Dimensionless.Divide(unit),
                "elementwise.scalar.square@1" => unit.Multiply(unit),
                "elementwise.scalar.square-root@1" => default,
                _ => unit
            };
            var inputVec = string.Equals(id, "elementwise.scalar.square-root@1", StringComparison.Ordinal)
                ? MathBlockValue.Vector(raw)
                : series;
            var fill = MathBlockValue.Scalar(-9f, outUnit);
            AssertExactElementwiseVsAllocating(contract, [inputVec, fill], output, flags);
        }

        var rhsRaw = raw.Reverse().ToArray();
        var rhs = MathBlockValue.Vector(rhsRaw, unit);
        string[] binarySameUnitTwins =
        [
            "elementwise.scalar.add@1",
            "elementwise.scalar.subtract@1",
            "elementwise.scalar.minimum@1",
            "elementwise.scalar.maximum@1"
        ];
        foreach (var id in binarySameUnitTwins)
        {
            var contract = MathBlockCudaDeviceModule.GetOperation(id);
            AssertExactElementwiseVsAllocating(contract, [series, rhs, fillUnit], output, flags);
            AssertExactElementwiseVsAllocating(contract, [series, MathBlockValue.Scalar(-0.0f, unit), fillUnit], output, flags);
            AssertExactElementwiseVsAllocating(contract, [MathBlockValue.Scalar(-0.0f, unit), rhs, fillUnit], output, flags);
        }

        var divideContract = MathBlockCudaDeviceModule.GetOperation("elementwise.scalar.divide@1");
        AssertExactElementwiseVsAllocating(divideContract, [series, rhs, fillDim], output, flags);
        AssertExactElementwiseVsAllocating(divideContract, [series, MathBlockValue.Scalar(float.Epsilon, unit), fillDim], output, flags);
        AssertExactElementwiseVsAllocating(divideContract, [MathBlockValue.Scalar(float.Epsilon, unit), rhs, fillDim], output, flags);
    }

    /// <summary>
    /// Pins that an unregistered Vector or BooleanVector contract without a span evaluator fails immediately with
    /// <see cref="InvalidOperationException"/> and never falls back to the allocating evaluation path.
    /// </summary>
    [Fact]
    public void MissingSpanEvaluatorThrowsAndNeverFallsBack()
    {
        var input = MathBlockValue.Vector([1f, 2f, 3f], MathBlockUnit.Basis0);
        var width = MathBlockValue.Scalar(2f);
        var fill = MathBlockValue.Scalar(0f, MathBlockUnit.Basis0);
        var allocateCalled = false;
        var unmapped = new MathBlockOperation(
            "window.vector.maximum",
            1,
            3,
            static types => MathBlockType.Vector(types[0].Unit, types[0].Rows),
            inputs =>
            {
                allocateCalled = true;
                return inputs[0];
            },
            [new MathBlockRegressionCase("ok", [input, width, fill], input)],
            new MathBlockPerformanceCase([input, width, fill], 1, 1000f));

        var contract = CreatePlainContract(unmapped);
        var buffer = new float[3];
        var error = Assert.Throws<InvalidOperationException>(() =>
            contract.EvaluateCoreCLR([input, width, fill], buffer, MathBlockDomainOptions.Default));

        Assert.Equal("Operation 'window.vector.maximum@1' has no span evaluator.", error.Message);
        Assert.False(allocateCalled);
    }

    private static void AssertExactSpanVsAllocating(
        MathBlockCudaOperationContract contract,
        MathBlockValue[] inputs,
        Span<float> output)
    {
        var expected = contract.EvaluateCoreCLR(inputs);
        var actual = contract.EvaluateCoreCLR(inputs, output, MathBlockDomainOptions.Default);
        Assert.Equal(expected.IsValid, actual.IsValid);
        if (!expected.IsValid)
            return;
        var vec = expected.AsVector();
        Assert.Equal(vec.Count, actual.Rows);
        for (var i = 0; i < vec.Count; i++)
            Assert.Equal(BitConverter.SingleToInt32Bits(vec[i]), BitConverter.SingleToInt32Bits(output[i]));
    }

    private static void AssertExactElementwiseVsAllocating(
        MathBlockCudaOperationContract contract,
        MathBlockValue[] inputs,
        Span<float> output,
        Span<bool> flags)
    {
        AssertExactSpanVsAllocating(contract, inputs, output);
        var expected = contract.EvaluateCoreCLR(inputs).AsVector();
        var validityContract = MathBlockCudaDeviceModule.GetOperation("elementwise-valid." + contract.Identity["elementwise.".Length..]);
        var expectedFlags = validityContract.EvaluateCoreCLR(inputs[..^1]).AsBooleanVector();
        var rowEval = contract.EvaluateCoreCLR(inputs, output, flags, MathBlockDomainOptions.Default);
        Assert.True(rowEval.IsValid);
        Assert.Equal(expected.Count, rowEval.Rows);
        for (var i = 0; i < expected.Count; i++)
        {
            Assert.Equal(BitConverter.SingleToInt32Bits(expected[i]), BitConverter.SingleToInt32Bits(output[i]));
            Assert.Equal(expectedFlags[i], flags[i]);
        }
    }

    private static MathBlockCudaOperationContract CreatePlainContract(MathBlockOperation operation)
    {
        var template = MathBlockCudaDeviceModule.GetOperation("vector.scale@1");
        var ctor = Assert.Single(typeof(MathBlockCudaOperationContract)
            .GetConstructors(BindingFlags.Instance | BindingFlags.NonPublic));
        return (MathBlockCudaOperationContract)ctor.Invoke(
            [operation, template.Family, template.Opcode, template.NativeBlockSize, MathBlockCudaDeviceModule.SourceFingerprint]);
    }

    private static MathBlockCudaOperationContract CreateContractWithWrongRowSpanEvaluator(MathBlockOperation operation) =>
        CreateContractWithSpanEvaluator(operation, nameof(WrongRowEvaluator));

    private static MathBlockCudaOperationContract CreateContractWithSpanEvaluator(MathBlockOperation operation, string evaluatorMethodName)
    {
        var contract = CreatePlainContract(operation);
        var method = typeof(SpanOverloadSinglePathContractTests)
            .GetMethod(evaluatorMethodName, BindingFlags.Static | BindingFlags.NonPublic)!;
        var evaluator = Delegate.CreateDelegate(SpanEvaluatorType, method);
        SpanKernelField.SetValue(contract, evaluator);
        SpanKernelResolvedField.SetValue(contract, true);
        return contract;
    }

    private static MathBlockEvaluation CopyFirstVectorEvaluator(
        ReadOnlySpan<MathBlockValue> inputs,
        Span<float> output,
        MathBlockDomainOptions options,
        object context)
    {
        _ = options;
        _ = context;
        var vector = inputs[0].AsVector();
        for (var i = 0; i < vector.Count; i++)
            output[i] = vector[i];
        return new MathBlockEvaluation(true, vector.Count, 0);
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
