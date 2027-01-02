using Supprocom.MathBlocks.Cuda;
using Xunit.Abstractions;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Contains regression tests for Math Block Cuda Worker Tests.</summary>
public sealed partial class MathBlockCudaWorkerTests(ITestOutputHelper testOutput)
{
    /// <summary>Verifies cudacatalog contains each scalar vector boolean and complex block.</summary>
    [Fact]
    [Trait("Category", "CudaSourceContract")]
    public void CUDACatalogContainsEachScalarVectorBooleanAndComplexBlock()
    {
        var expected = MathBlockCatalog.Standard.Operations
            .Where(operation =>
                operation.Identifier.StartsWith("scalar.", StringComparison.Ordinal) ||
                operation.Identifier.StartsWith("boolean.", StringComparison.Ordinal) ||
                operation.Identifier.StartsWith("vector.", StringComparison.Ordinal) ||
                operation.Identifier.StartsWith("boolean-vector.", StringComparison.Ordinal) ||
                operation.Identifier.StartsWith("complex.", StringComparison.Ordinal) ||
                operation.Identifier.StartsWith("complex-vector.", StringComparison.Ordinal) ||
                operation.Identifier.StartsWith("complex-matrix.", StringComparison.Ordinal) ||
                (string.Equals(operation.Identifier, "transform.discrete-fourier", StringComparison.Ordinal) || string.Equals(operation.Identifier, "transform.inverse-discrete-fourier", StringComparison.Ordinal)) ||
string.Equals(operation.Identifier, "special.error-function", StringComparison.Ordinal))
            .Select(operation => operation.Identity)
            .Order(StringComparer.Ordinal)
            .ToArray();

        var supported = MathBlockCudaDeviceModule.Operations.Select(operation => operation.Identity).ToHashSet(StringComparer.Ordinal);
        Assert.All(expected, identity => Assert.Contains(identity, supported));
        var registered = MathBlockCatalog.Standard.Operations
            .Select(operation => operation.Identity)
            .ToHashSet(StringComparer.Ordinal);
        Assert.All(supported, identity => Assert.Contains(identity, registered));
    }

    /// <summary>Verifies cudakernel abipreserves readonly inputs across the dispatch bridge.</summary>
    [Fact]
    [Trait("Category", "CudaSourceContract")]
    public void CUDAKernelABIPreservesReadonlyInputsAcrossTheDispatchBridge()
    {
        var root = RepositoryRoot.Find();
        var dispatchSource = File.ReadAllText(Path.Combine(
            root,
            "MathBlocks.CudaSourceGenerator",
            "TranslationUnits",
            "DeviceDispatchModule.cs"));
        foreach (var family in new[]
                 {
                     "Scalar", "Vector", "Complex", "Matrix", "Probability", "SequencePath", "Statistics",
                     "Geometry", "Graph", "Advanced", "Transport", "Window"
                 })
        {
            var source = File.ReadAllText(Path.Combine(
                root,
                "MathBlocks.CudaSourceGenerator",
                "TranslationUnits",
                $"{family}Module.cs"));
            var dispatchStart = source.IndexOf("_dispatch\")]", StringComparison.Ordinal);
            Assert.True(dispatchStart >= 0, $"{family}Module.cs must declare a *_dispatch entry point.");
            var bodyStart = source.IndexOf('{', dispatchStart);
            Assert.True(bodyStart > dispatchStart, $"{family}Module.cs dispatch entry point must have a body.");
            var dispatchSignature = source[dispatchStart..bodyStart];
            // CSharp2CUDA 0.3.1 needs mutable pointer-array temporaries on each family *_dispatch
            // bridge, while public ABI entry points (mathblocks_window_run) and helpers
            // (mathblocks_carried_amount) take [CudaReadOnly] MathBlockSlot** inputs directly.
            Assert.Contains("MathBlockSlot** inputs", dispatchSignature, StringComparison.Ordinal);
            Assert.DoesNotContain("[CudaReadOnly] MathBlockSlot** inputs", dispatchSignature, StringComparison.Ordinal);
            Assert.Contains(
                "MathBlockSlot* first = Cuda.ReadOnly(input_count > 0 ? inputs[0] : null);",
                source[bodyStart..],
                StringComparison.Ordinal);
        }

        Assert.Contains("[CudaReadOnly] MathBlockSlot** inputs", dispatchSource, StringComparison.Ordinal);
        Assert.Contains("mathblocks_dispatch_inputs(", dispatchSource, StringComparison.Ordinal);
        Assert.Contains(
            "const MathBlockSlot* const* inputs",
            MathBlockCudaDeviceModule.Source,
            StringComparison.Ordinal);
        var normalizedSource = string.Join(
            ' ',
            MathBlockCudaDeviceModule.Source.Split(Array.Empty<char>(), StringSplitOptions.RemoveEmptyEntries))
            .Replace("( ", "(", StringComparison.Ordinal);
        Assert.Contains(
            MathBlockCudaDeviceModule.WindowRunSignature,
            normalizedSource,
            StringComparison.Ordinal);
    }

    /// <summary>Verifies the median of an even count, which sorts in scratch, on the device.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void CUDAMedianSortsItsScratch()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var values = MathBlockValue.Vector([4f, 1f, 3f, 2f]);
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var input = builder.Input("values", values.Type);
        var median = builder.Apply("vector.median", inputs: [input]);
        var program = builder.Output("median", median).Build();
        var output = MathBlockCudaHarness.Execute(
            program,
            new Dictionary<string, MathBlockValue>(StringComparer.Ordinal) { ["values"] = values })["median"];


        AssertExact(MathBlockValue.Scalar(2.5f), output);
    }

    /// <summary>Verifies cudaconditional mutual information scratch preserves the following output slot.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void CUDAConditionalMutualInformationScratchPreservesTheFollowingOutputSlot()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var inputs = new Dictionary<string, MathBlockValue>(StringComparer.Ordinal)
        {
            ["guard"] = MathBlockValue.Scalar(123_456.75f),
            ["joint"] = MathBlockValue.Vector([0.5f, 0f, 0f, 0.5f]),
            ["first-count"] = MathBlockValue.Scalar(2f),
            ["second-count"] = MathBlockValue.Scalar(2f),
            ["condition-count"] = MathBlockValue.Scalar(1f)
        };
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var guard = builder.Input("guard", inputs["guard"].Type);
        var joint = builder.Input("joint", inputs["joint"].Type);
        var firstCount = builder.Input("first-count", inputs["first-count"].Type);
        var secondCount = builder.Input("second-count", inputs["second-count"].Type);
        var conditionCount = builder.Input("condition-count", inputs["condition-count"].Type);
        var information = builder.Apply(
            "information.conditional-mutual-information",
            inputs: [joint, firstCount, secondCount, conditionCount]);
        var program = builder
            .Output("guard", guard)
            .Output("information", information)
            .Build();
        var cpu = program.Evaluate(inputs);
        var cuda = MathBlockCudaHarness.Execute(program, inputs);


        Assert.True(cpu["information"].AsScalar() > 0f);
        AssertExact(cpu["guard"], cuda["guard"]);
        AssertExact(cpu["information"], cuda["information"]);
    }

    /// <summary>Verifies cudadynamic repeat capacity propagates through boolean nodes.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void CUDADynamicRepeatCapacityPropagatesThroughBooleanNodes()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var inputs = new Dictionary<string, MathBlockValue>(StringComparer.Ordinal)
        {
            ["value"] = MathBlockValue.Scalar(2f),
            ["count"] = MathBlockValue.Scalar(4f)
        };
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var value = builder.Input("value", inputs["value"].Type);
        var count = builder.Input("count", inputs["count"].Type);
        var repeated = builder.Apply("vector.repeat", inputs: [value, count]);
        var equal = builder.Apply("vector.equal", inputs: [repeated, repeated]);
        var inverted = builder.Apply("boolean-vector.not", inputs: [equal]);
        var mask = builder.Apply("boolean-vector.and", inputs: [equal, inverted]);
        var trueCount = builder.Apply("boolean-vector.true-count", inputs: [mask]);
        var program = builder
            .Output("equal", equal)
            .Output("mask", mask)
            .Output("true-count", trueCount)
            .Build();
        var cpu = program.Evaluate(inputs);
        var cuda = MathBlockCudaHarness.Execute(program, inputs);


        AssertExact(MathBlockValue.BooleanVector([true, true, true, true]), cpu["equal"]);
        AssertExact(MathBlockValue.BooleanVector([false, false, false, false]), cpu["mask"]);
        AssertExact(MathBlockValue.Scalar(0f), cpu["true-count"]);
        Assert.All(cpu.Values, output => Assert.True(output.IsValid));
        Assert.All(cuda.Values, output => Assert.True(output.IsValid));
        AssertExact(cpu["equal"], cuda["equal"]);
        AssertExact(cpu["mask"], cuda["mask"]);
        AssertExact(cpu["true-count"], cuda["true-count"]);
    }

    /// <summary>Verifies cudadynamic slice capacity propagates through concatenate and reduction.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void CUDADynamicSliceCapacityPropagatesThroughConcatenateAndReduction()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var inputs = new Dictionary<string, MathBlockValue>(StringComparer.Ordinal)
        {
            ["values"] = MathBlockValue.Vector([1f, 2f, 3f, 4f, 5f, 6f]),
            ["start"] = MathBlockValue.Scalar(1f),
            ["length"] = MathBlockValue.Scalar(3f),
            ["tail-value"] = MathBlockValue.Scalar(7f),
            ["tail-count"] = MathBlockValue.Scalar(1f),
            ["offset"] = MathBlockValue.Scalar(10f),
            ["threshold"] = MathBlockValue.Vector([11f, 13f, 13f, 20f])
        };
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var values = builder.Input("values", inputs["values"].Type);
        var start = builder.Input("start", inputs["start"].Type);
        var length = builder.Input("length", inputs["length"].Type);
        var tailValue = builder.Input("tail-value", inputs["tail-value"].Type);
        var tailCount = builder.Input("tail-count", inputs["tail-count"].Type);
        var offset = builder.Input("offset", inputs["offset"].Type);
        var threshold = builder.Input("threshold", inputs["threshold"].Type);
        var sliced = builder.Apply("vector.slice", inputs: [values, start, length]);
        var tail = builder.Apply("vector.repeat", inputs: [tailValue, tailCount]);
        var concatenated = builder.Apply("vector.concatenate", inputs: [sliced, tail]);
        var arithmetic = builder.Apply("vector.add-scalar", inputs: [concatenated, offset]);
        var comparison = builder.Apply("vector.greater-than", inputs: [arithmetic, threshold]);
        var indices = builder.Apply("boolean-vector.true-indices", inputs: [comparison]);
        var gathered = builder.Apply("vector.gather", inputs: [arithmetic, indices]);
        var sum = builder.Apply("vector.sum", inputs: [gathered]);
        var program = builder
            .Output("sliced", sliced)
            .Output("tail", tail)
            .Output("concatenated", concatenated)
            .Output("arithmetic", arithmetic)
            .Output("comparison", comparison)
            .Output("indices", indices)
            .Output("gathered", gathered)
            .Output("sum", sum)
            .Build();
        var cpu = program.Evaluate(inputs);
        var cuda = MathBlockCudaHarness.Execute(program, inputs);


        AssertExact(MathBlockValue.Vector([2f, 3f, 4f]), cpu["sliced"]);
        AssertExact(MathBlockValue.Vector([7f]), cpu["tail"]);
        AssertExact(MathBlockValue.Vector([2f, 3f, 4f, 7f]), cpu["concatenated"]);
        AssertExact(MathBlockValue.Vector([12f, 13f, 14f, 17f]), cpu["arithmetic"]);
        AssertExact(MathBlockValue.BooleanVector([true, false, true, false]), cpu["comparison"]);
        AssertExact(MathBlockValue.Vector([0f, 2f]), cpu["indices"]);
        AssertExact(MathBlockValue.Vector([12f, 14f]), cpu["gathered"]);
        AssertExact(MathBlockValue.Scalar(26f), cpu["sum"]);
        Assert.All(cpu.Values, output => Assert.True(output.IsValid));
        Assert.All(cuda.Values, output => Assert.True(output.IsValid));
        foreach (var output in cpu)
            AssertExact(output.Value, cuda[output.Key]);
    }

    /// <summary>Verifies cudarolling order statistics preserve signed zero bits.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void CUDARollingOrderStatisticsPreserveSignedZeroBits()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var negativeZero = BitConverter.Int32BitsToSingle(int.MinValue);
        Verify(
            [negativeZero, negativeZero, negativeZero, negativeZero, negativeZero],
            5,
            [negativeZero],
            [negativeZero],
            [negativeZero]);
        Verify(
            [negativeZero, 0f, 0f, negativeZero, 0f],
            3,
            [negativeZero, 0f, 0f],
            [0f, 0f, negativeZero],
            [negativeZero, 0f, 0f]);

        void Verify(
            IReadOnlyList<float> source,
            int widthValue,
            IReadOnlyList<float> expectedMinimum,
            IReadOnlyList<float> expectedMedian,
            IReadOnlyList<float> expectedMaximum)
        {
            var values = MathBlockValue.Vector(source);
            var width = MathBlockValue.Scalar(widthValue);
            var zero = MathBlockValue.Scalar(0f);
            var half = MathBlockValue.Scalar(0.5f);
            var one = MathBlockValue.Scalar(1f);
            var inputs = new Dictionary<string, MathBlockValue>(StringComparer.Ordinal)
            {
                ["values"] = values,
                ["width"] = width,
                ["zero"] = zero,
                ["half"] = half,
                ["one"] = one
            };
            var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
            var valueNode = builder.Input("values", values.Type);
            var widthNode = builder.Input("width", width.Type);
            var zeroNode = builder.Input("zero", zero.Type);
            var halfNode = builder.Input("half", half.Type);
            var oneNode = builder.Input("one", one.Type);
            var minimum = builder.Apply(
                "sequence.rolling-quantile",
                inputs: [valueNode, widthNode, zeroNode]);
            var median = builder.Apply(
                "sequence.rolling-quantile",
                inputs: [valueNode, widthNode, halfNode]);
            var maximum = builder.Apply(
                "sequence.rolling-quantile",
                inputs: [valueNode, widthNode, oneNode]);
            var program = builder
                .Output("minimum", minimum)
                .Output("median", median)
                .Output("maximum", maximum)
                .Build();
            var cpu = program.Evaluate(inputs);
            AssertExact(MathBlockValue.Vector(expectedMinimum), cpu["minimum"]);
            AssertExact(MathBlockValue.Vector(expectedMedian), cpu["median"]);
            AssertExact(MathBlockValue.Vector(expectedMaximum), cpu["maximum"]);
            var cuda = MathBlockCudaHarness.Execute(program, inputs);
            AssertExact(cpu["minimum"], cuda["minimum"]);
            AssertExact(cpu["median"], cuda["median"]);
            AssertExact(cpu["maximum"], cuda["maximum"]);
        }
    }

    /// <summary>Verifies the device rolling median and quantile are exact at full-length widths of 2,048, 4,096 and 8,192 rows.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    [Trait("Category", "Performance")]
    public void CUDARollingOrderStatisticsAreExactAtDoublingLengths()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        foreach (var count in new[] { 2_048, 4_096, 8_192 })
        {
            var values = MathBlockValue.Vector(
                Enumerable.Range(0, count).Select(index =>
                    (float)((index * 104_729 + 17) % 65_521)));
            var width = MathBlockValue.Scalar(count);
            var probability = MathBlockValue.Scalar(0.375f);
            var inputs = new Dictionary<string, MathBlockValue>(StringComparer.Ordinal)
            {
                ["values"] = values,
                ["width"] = width,
                ["probability"] = probability
            };
            var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
            var valueNode = builder.Input("values", values.Type);
            var widthNode = builder.Input("width", width.Type);
            var probabilityNode = builder.Input("probability", probability.Type);
            var median = builder.Apply(
                "sequence.rolling-median",
                inputs: [valueNode, widthNode]);
            var quantile = builder.Apply(
                "sequence.rolling-quantile",
                inputs: [valueNode, widthNode, probabilityNode]);
            var program = builder
                .Output("median", median)
                .Output("quantile", quantile)
                .Build();
            var cpu = program.Evaluate(inputs);
            var cuda = MathBlockCudaHarness.Execute(program, inputs);
            AssertExact(cpu["median"], cuda["median"]);
            AssertExact(cpu["quantile"], cuda["quantile"]);
            Assert.Single(cuda["median"].AsVector());
            Assert.Single(cuda["quantile"].AsVector());
        }
    }

    /// <summary>Verifies the device full-history rolling median and quantile are exact.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    [Trait("Category", "Performance")]
    public void CUDAFullHistoryOrderStatisticsAreExact()
    {
        const int count = 305_581;
        var values = MathBlockValue.Vector(
            Enumerable.Range(0, count).Select(index =>
                (float)((index * 104_729L + 17) % 1_000_003)));
        var width = MathBlockValue.Scalar(count);
        Verify("sequence.rolling-median", null);
        Verify("sequence.rolling-quantile", 0.375f);

        void Verify(
            string identity,
            float? probability)
        {
            var inputs = new Dictionary<string, MathBlockValue>(StringComparer.Ordinal)
            {
                ["values"] = values,
                ["width"] = width
            };
            var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
            var valueNode = builder.Input("values", values.Type);
            var widthNode = builder.Input("width", width.Type);
            int output;
            if (probability.HasValue)
            {
                var probabilityValue = MathBlockValue.Scalar(probability.Value);
                inputs.Add("probability", probabilityValue);
                var probabilityNode = builder.Input("probability", probabilityValue.Type);
                output = builder.Apply(identity, inputs: [valueNode, widthNode, probabilityNode]);
            }
            else
            {
                output = builder.Apply(identity, inputs: [valueNode, widthNode]);
            }
            var program = builder.Output("result", output).Build();
            var cpu = program.Evaluate(inputs)["result"];
            var cuda = MathBlockCudaHarness.Execute(program, inputs)["result"];
            AssertExact(cpu, cuda);
            Assert.Single(cuda.AsVector());
        }
    }

    /// <summary>Verifies cudarolling order statistics cover full scale windows and adversarial inputs.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    [Trait("Category", "Performance")]
    public void CUDARollingOrderStatisticsCoverFullScaleWindowsAndAdversarialInputs()
    {
        const int count = 305_581;
        var widths = new[] { 1, 100, 2_048, count / 2, count };
        foreach (var pattern in new[] { "ordered", "reverse", "equal", "alternating", "pseudorandom" })
        {
            var raw = new float[count];
            for (var index = 0; index < raw.Length; index++)
            {
                raw[index] = pattern switch
                {
                    "ordered" => index - count / 2f,
                    "reverse" => count / 2f - index,
                    "equal" => 17f,
                    "alternating" => (index & 1) == 0 ? -3.16e12f : 3.16e12f,
                    _ => (index * 104_729L + 17) % 1_000_003 - 500_001f
                };
            }
            var values = MathBlockValue.Vector(raw);
            foreach (var widthValue in widths)
            {
                var width = MathBlockValue.Scalar(widthValue);
                var zero = MathBlockValue.Scalar(0f);
                var half = MathBlockValue.Scalar(0.5f);
                var one = MathBlockValue.Scalar(1f);
                var inputs = new Dictionary<string, MathBlockValue>(StringComparer.Ordinal)
                {
                    ["values"] = values,
                    ["width"] = width,
                    ["zero"] = zero,
                    ["half"] = half,
                    ["one"] = one
                };
                var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
                var valuesNode = builder.Input("values", values.Type);
                var widthNode = builder.Input("width", width.Type);
                var zeroNode = builder.Input("zero", zero.Type);
                var halfNode = builder.Input("half", half.Type);
                var oneNode = builder.Input("one", one.Type);
                var median = builder.Apply(
                    "sequence.rolling-median",
                    inputs: [valuesNode, widthNode]);
                var minimum = builder.Apply(
                    "sequence.rolling-quantile",
                    inputs: [valuesNode, widthNode, zeroNode]);
                var quantile = builder.Apply(
                    "sequence.rolling-quantile",
                    inputs: [valuesNode, widthNode, halfNode]);
                var maximum = builder.Apply(
                    "sequence.rolling-quantile",
                    inputs: [valuesNode, widthNode, oneNode]);
                var program = builder
                    .Output("median", median)
                    .Output("minimum", minimum)
                    .Output("quantile", quantile)
                    .Output("maximum", maximum)
                    .Build();
                var cpu = program.Evaluate(inputs);
                var cuda = MathBlockCudaHarness.Execute(program, inputs);
                AssertExact(cpu["median"], cuda["median"]);
                AssertExact(cpu["minimum"], cuda["minimum"]);
                AssertExact(cpu["quantile"], cuda["quantile"]);
                AssertExact(cpu["maximum"], cuda["maximum"]);
                AssertExact(cpu["median"], cpu["quantile"]);

            }
        }
    }

    /// <summary>Verifies every supported cudablock matches its cpuregression output exactly.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void EverySupportedCUDABlockMatchesItsCPURegressionOutputExactly()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var failures = new List<string>();
        var parityCaseCount = 0;
        foreach (var identity in MathBlockCudaDeviceModule.Operations.Select(item => item.Identity))
        {
            var separator = identity.LastIndexOf('@');
            var registry = MathBlockCatalog.Standard;
            var operation = registry.Get(
                identity[..separator],
                int.Parse(identity[(separator + 1)..], System.Globalization.CultureInfo.InvariantCulture));
            var cases = CreateParityCases(operation).ToArray();
            var builder = new MathBlockProgramBuilder(registry);
            var inputNodes = cases[0].Inputs
                .Select((input, index) => builder.Input($"input-{index}", input.Type))
                .ToArray();
            var outputNode = builder.Apply(operation.Identifier, operation.Version, inputNodes);
            var program = builder.Output("result", outputNode).Build();
            foreach (var regression in cases)
            {
                parityCaseCount++;
                var inputs = regression.Inputs
                    .Select((input, index) => new KeyValuePair<string, MathBlockValue>($"input-{index}", input))
                    .ToDictionary(item => item.Key, item => item.Value, StringComparer.Ordinal);
                var cuda = MathBlockCudaHarness.Execute(program, inputs)["result"];
                var cpu = operation.Evaluate(regression.Inputs);
                if (!IsExact(cpu, cuda))
                    failures.Add($"{identity}/{regression.Name}: CPU={Describe(cpu)}, CUDA={Describe(cuda)}");
            }
        }

        Assert.True(parityCaseCount >= 300, $"Only {parityCaseCount} parity cases ran.");
        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures));
    }

    /// <summary>
    /// Verifies the inverse sine and cosine give the CoreCLR bits on CUDA across [-1, 1]: a dense dyadic grid,
    /// fixed pseudo-random points, the 512 doubles next to each of -1 and 1, every power of two down to the
    /// smallest subnormal, and both zeros.
    /// </summary>
    [Theory]
    [Trait("Category", "CudaDevice")]
    [InlineData("scalar.arc-sine")]
    [InlineData("scalar.arc-cosine")]
    public void CUDAInverseSineAndCosineMatchCoreCLRBitForBitAcrossTheDomain(string identifier)
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var operation = MathBlockCatalog.Standard.Get(identifier, 1);
        var unit = operation.RegressionCases[0].Inputs[0].Type.Unit;
        var values = CreateUnitIntervalInputs();
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var input = builder.Input("input-0", MathBlockValue.Scalar(0f, unit).Type);
        var program = builder.Output("result", builder.Apply(operation.Identifier, operation.Version, input)).Build();
        var failures = new List<string>();
        foreach (var value in values)
        {
            MathBlockValue[] inputs = [MathBlockValue.Scalar(value, unit)];
            var cuda = MathBlockCudaHarness.Execute(program, new Dictionary<string, MathBlockValue>(StringComparer.Ordinal) { ["input-0"] = inputs[0] })["result"];
            var coreclr = operation.Evaluate(inputs);
            if (!IsExact(coreclr, cuda))
            {
                failures.Add(string.Create(
                    System.Globalization.CultureInfo.InvariantCulture,
                    $"x={value:R} (0x{BitConverter.SingleToInt32Bits(value):X8}): CoreCLR={Describe(coreclr)}, CUDA={Describe(cuda)}"));
            }
        }

        Assert.True(values.Length > 20_000, $"Only {values.Length} inputs were generated.");
        Assert.True(
            failures.Count == 0,
            $"{identifier}: {failures.Count} of {values.Length} inputs differ. First 20:{Environment.NewLine}" +
            string.Join(Environment.NewLine, failures.Take(20)));
    }

    /// <summary>
    /// Gets every scalar and special operation with scalar inputs, plus the elementwise and reduction vector forms
    /// whose result can carry the sign of a zero input.
    /// </summary>
    public static TheoryData<string> SignedZeroParityOperations
    {
        get
        {
            var data = new TheoryData<string>();
            foreach (var operation in MathBlockCatalog.Standard.Operations)
            {
                if ((operation.Identifier.StartsWith("scalar.", StringComparison.Ordinal) ||
                     operation.Identifier.StartsWith("special.", StringComparison.Ordinal)) &&
                    operation.RegressionCases[0].Inputs.All(input => input.Type.Kind == MathBlockValueKind.Scalar))
                {
                    data.Add(operation.Identifier);
                }
            }
            foreach (var identifier in SignedZeroVectorOperations)
                data.Add(identifier);
            foreach (var identifier in SignedZeroComplexOperations)
                data.Add(identifier);
            return data;
        }
    }

    private static readonly string[] SignedZeroVectorOperations =
    [
        "vector.absolute", "vector.sign", "vector.positive-part", "vector.square", "vector.square-root",
        "vector.exponential", "vector.cumulative-sum", "vector.cumulative-product", "vector.sum", "vector.product",
        "vector.maximum", "vector.minimum", "vector.add", "vector.subtract", "vector.multiply", "vector.divide",
        "vector.scale", "vector.add-scalar", "vector.power"
    ];

    // The C99 Annex G branch-cut operations, which take the sign of a zero imaginary part from arc-tangent-2.
    private static readonly string[] SignedZeroComplexOperations =
    [
        "complex.phase", "complex.natural-logarithm", "complex.square-root"
    ];

    /// <summary>
    /// Verifies CUDA gives the CoreCLR bits for every combination of +0, -0, 1, -1 and 0.5 in the scalar inputs, with
    /// vector inputs that hold every pairing of signed zeros.
    /// </summary>
    [Theory]
    [Trait("Category", "CudaDevice")]
    [MemberData(nameof(SignedZeroParityOperations))]
    public void CUDASignedZeroMatchesCoreCLRBitForBit(string identifier)
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var operation = MathBlockCatalog.Standard.Get(identifier);
        var cases = CreateSignedZeroCases(operation);
        // The program is built from a case with a finite CoreCLR result.
        var prototype = Array.Find(cases, inputs => operation.Evaluate(inputs).IsValid);
        Assert.True(
            prototype is not null && operation.Evaluate(prototype).IsValid,
            $"{identifier}: no case has a finite CoreCLR result to build from.");
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var inputNodes = prototype.Select((input, index) => builder.Input($"input-{index}", input.Type)).ToArray();
        var program = builder.Output("result", builder.Apply(operation.Identifier, operation.Version, inputNodes)).Build();
        var failures = new List<string>();
        foreach (var inputs in cases)
        {
            var coreclr = operation.Evaluate(inputs);
            var cuda = MathBlockCudaHarness.Execute(program, Named(inputs))["result"];
            if (!IsExact(coreclr, cuda))
                failures.Add($"({string.Join(", ", inputs.Select(DescribeBits))}): CoreCLR={DescribeBits(coreclr)}, CUDA={DescribeBits(cuda)}");
        }

        Assert.True(
            failures.Count == 0,
            $"{identifier}: {failures.Count} of {cases.Length} cases differ: " +
            string.Join("; ", failures));

        static Dictionary<string, MathBlockValue> Named(MathBlockValue[] inputs) =>
            inputs.Select((input, index) => (Name: $"input-{index}", Input: input))
                .ToDictionary(item => item.Name, item => item.Input, StringComparer.Ordinal);
    }

    private static string DescribeBits(MathBlockValue value)
    {
        if (!value.IsValid)
            return "invalid";
        static string Bits(float number) => $"0x{BitConverter.SingleToInt32Bits(number):X8}";
        return value.Type.Kind switch
        {
            MathBlockValueKind.Scalar => Bits(value.AsScalar()),
            MathBlockValueKind.Complex => $"({Bits(value.AsComplex().Real)}, {Bits(value.AsComplex().Imaginary)}i)",
            MathBlockValueKind.Vector => $"[{string.Join(' ', value.AsVector().ToArray().Select(Bits))}]",
            _ => Describe(value)
        };
    }

    private static MathBlockValue[][] CreateSignedZeroCases(MathBlockOperation operation)
    {
        // 0.5 gives operations such as logit a finite case to compile from.
        float[] scalars = [0f, -0f, 1f, -1f, 0.5f];
        // The first vector has no negative nonzero, so square-root stays finite; divide gets nonzero divisors.
        float[][] vectors =
        [
            [0f, 0f, -0f, -0f, 1f, 2f, 0f, -0f],
            string.Equals(operation.Identifier, "vector.divide", StringComparison.Ordinal)
                ? [1f, -1f, 1f, -1f, 2f, -2f, 0.5f, -0.5f]
                : [0f, -0f, 0f, -0f, 0f, 0f, 1f, -1f]
        ];
        var reference = operation.RegressionCases[0].Inputs;
        var cases = new List<MathBlockValue[]>();
        var combinations = 1;
        for (var index = 0; index < reference.Count; index++)
        {
            if (reference[index].Type.Kind == MathBlockValueKind.Scalar)
                combinations *= scalars.Length;
            else if (reference[index].Type.Kind == MathBlockValueKind.Complex)
                combinations *= scalars.Length * scalars.Length;
        }
        for (var combination = 0; combination < combinations; combination++)
        {
            var inputs = new MathBlockValue[reference.Count];
            var remaining = combination;
            var vectorIndex = 0;
            for (var index = 0; index < reference.Count; index++)
            {
                var unit = reference[index].Type.Unit;
                if (reference[index].Type.Kind == MathBlockValueKind.Scalar)
                {
                    inputs[index] = MathBlockValue.Scalar(scalars[remaining % scalars.Length], unit);
                    remaining /= scalars.Length;
                }
                else if (reference[index].Type.Kind == MathBlockValueKind.Complex)
                {
                    var real = scalars[remaining % scalars.Length];
                    remaining /= scalars.Length;
                    inputs[index] = MathBlockValue.Complex(new Complex(real, scalars[remaining % scalars.Length]), unit);
                    remaining /= scalars.Length;
                }
                else
                {
                    inputs[index] = MathBlockValue.Vector(vectors[vectorIndex++ % vectors.Length], unit);
                }
            }
            cases.Add(inputs);
        }
        return [.. cases];
    }

    private static float[] CreateUnitIntervalInputs()
    {
        var values = new List<float> { 0f, -0f, 1f, -1f };
        for (var index = 0; index <= 16_384; index++)
            values.Add(-1f + (index / 8_192f));
        // SplitMix64 with a fixed seed, mapped to [-1, 1).
        var state = 0x9E37_79B9_7F4A_7C15ul;
        for (var index = 0; index < 4_096; index++)
        {
            state += 0x9E37_79B9_7F4A_7C15ul;
            var bits = state;
            bits = (bits ^ (bits >> 30)) * 0xBF58_476D_1CE4_E5B9ul;
            bits = (bits ^ (bits >> 27)) * 0x94D0_49BB_1331_11EBul;
            bits ^= bits >> 31;
            values.Add(((bits >> 11) * (1f / (1ul << 53)) * 2f) - 1f);
        }
        var nearOne = 1f;
        for (var step = 0; step < 512; step++)
        {
            nearOne = MathF.BitDecrement(nearOne);
            values.Add(nearOne);
            values.Add(-nearOne);
        }
        for (var exponent = 1; exponent <= 149; exponent++)
        {
            var power = MathF.ScaleB(1f, -exponent);
            values.Add(power);
            values.Add(-power);
            values.Add(1f - power);
            values.Add(power - 1f);
        }
        values.Add(float.Epsilon * 3f);
        values.Add(-float.Epsilon * 3f);
        values.Add(BitConverter.Int32BitsToSingle(0x007F_FFFF));
        values.Add(-BitConverter.Int32BitsToSingle(0x007F_FFFF));
        return [.. values];
    }

    private static IEnumerable<MathBlockRegressionCase> CreateParityCases(MathBlockOperation operation)
    {
        foreach (var regression in operation.RegressionCases)
            yield return regression;

        if (operation.Identifier.StartsWith("vector.", StringComparison.Ordinal) ||
            operation.Identifier.StartsWith("boolean-vector.", StringComparison.Ordinal))
        {
            yield break;
        }

        if (!operation.Identifier.StartsWith("scalar.", StringComparison.Ordinal) &&
            !operation.Identifier.StartsWith("boolean.", StringComparison.Ordinal) &&
!string.Equals(operation.Identifier, "special.error-function", StringComparison.Ordinal))
        {
            yield break;
        }

        var reference = operation.RegressionCases[0].Inputs;
        MathBlockValue Scalar(int index, float value) => MathBlockValue.Scalar(value, reference[index].Type.Unit);
        if (operation.Identifier.StartsWith("boolean.", StringComparison.Ordinal))
        {
            yield return Case("boolean-a", operation.Arity == 1
                ? [MathBlockValue.Boolean(false)]
                : [MathBlockValue.Boolean(false), MathBlockValue.Boolean(true)]);
            yield return Case("boolean-b", operation.Arity == 1
                ? [MathBlockValue.Boolean(true)]
                : [MathBlockValue.Boolean(true), MathBlockValue.Boolean(true)]);
            yield break;
        }
        if (string.Equals(operation.Identifier, "scalar.select", StringComparison.Ordinal))
        {
            yield return Case("select-false", [MathBlockValue.Boolean(false), Scalar(1, 1.25f), Scalar(2, -2.5f)]);
            yield return Case("select-true", [MathBlockValue.Boolean(true), Scalar(1, -0.75f), Scalar(2, 2.5f)]);
            yield break;
        }
        if (string.Equals(operation.Identifier, "scalar.clamp", StringComparison.Ordinal))
        {
            yield return Case("clamp-middle", [Scalar(0, 0.375f), Scalar(1, -1.25f), Scalar(2, 0.875f)]);
            yield return Case("clamp-low", [Scalar(0, -2.5f), Scalar(1, -1.25f), Scalar(2, 0.875f)]);
            yield return Case("clamp-high", [Scalar(0, 2.5f), Scalar(1, -1.25f), Scalar(2, 0.875f)]);
            yield break;
        }
        if (operation.Arity == 2)
        {
            var pairs = operation.Identifier switch
            {
                "scalar.power" => new[] { (1.25f, 2.5f), (2.5f, -0.75f), (0.375f, 1.25f) },
                "scalar.divide" or "scalar.modulo" =>
                    new[] { (0.375f, -1.25f), (-2.5f, 0.75f), (7.25f, 2.5f) },
                "scalar.arc-tangent-2" =>
                    new[] { (0.375f, -1.25f), (-2.5f, 0.75f), (-0.75f, -1.25f) },
                _ => new[] { (0.375f, -1.25f), (-2.5f, 0.75f), (1.25f, 1.25f) }
            };
            for (var index = 0; index < pairs.Length; index++)
                yield return Case($"binary-{index}", [Scalar(0, pairs[index].Item1), Scalar(1, pairs[index].Item2)]);
            yield break;
        }

        float[] values = operation.Identifier switch
        {
            "scalar.square-root" or "scalar.natural-logarithm" or "scalar.binary-logarithm" or
                "scalar.common-logarithm" => [0.125f, 0.5f, 1.25f, 2.5f],
            "scalar.arc-sine" or "scalar.arc-cosine" or "scalar.inverse-hyperbolic-tangent" or
                "scalar.logit" => [0.125f, 0.25f, 0.75f, 0.875f],
            "scalar.inverse-hyperbolic-cosine" => [1f, 1.25f, 2.5f, 8f],
            "scalar.log-one-plus" => [-0.75f, -0.125f, 0.125f, 1.25f],
            "scalar.reciprocal" => [-2.5f, -0.75f, 0.125f, 1.25f],
            _ => [-2.5f, -0.75f, -0.125f, 0f, 0.125f, 0.75f, 2.5f]
        };
        for (var index = 0; index < values.Length; index++)
            yield return Case($"unary-{index}", [Scalar(0, values[index])]);

        MathBlockRegressionCase Case(string name, IReadOnlyList<MathBlockValue> inputs) =>
            new(name, inputs, operation.Evaluate(inputs));
    }

    private static void AssertExact(MathBlockValue expected, MathBlockValue actual) =>
        Assert.True(IsExact(expected, actual), $"CPU={Describe(expected)}, CUDA={Describe(actual)}");

    private static bool IsExact(MathBlockValue expected, MathBlockValue actual)
    {
        if (expected.Type != actual.Type || expected.IsValid != actual.IsValid)
            return false;
        if (!expected.IsValid)
            return true;
        return expected.Type.Kind switch
        {
            MathBlockValueKind.Scalar =>
                BitConverter.SingleToInt32Bits(expected.AsScalar()) ==
                BitConverter.SingleToInt32Bits(actual.AsScalar()),
            MathBlockValueKind.Boolean => expected.AsBoolean() == actual.AsBoolean(),
            MathBlockValueKind.Complex => ExactComplex(expected.AsComplex(), actual.AsComplex()),
            MathBlockValueKind.Vector => ExactDoubles(expected.AsVector(), actual.AsVector()),
            MathBlockValueKind.Matrix => ExactDoubles(
                expected.AsMatrix().ToArray(),
                actual.AsMatrix().ToArray()) &&
                expected.AsMatrix().Rows == actual.AsMatrix().Rows &&
                expected.AsMatrix().Columns == actual.AsMatrix().Columns,
            MathBlockValueKind.ComplexVector => ExactComplexes(
                expected.AsComplexVector(),
                actual.AsComplexVector()),
            MathBlockValueKind.ComplexMatrix => ExactComplexes(
                expected.AsComplexMatrix().ToArray(),
                actual.AsComplexMatrix().ToArray()) &&
                expected.AsComplexMatrix().Rows == actual.AsComplexMatrix().Rows &&
                expected.AsComplexMatrix().Columns == actual.AsComplexMatrix().Columns,
            MathBlockValueKind.PointSet => ExactPoints(expected.AsPointSet(), actual.AsPointSet()),
            MathBlockValueKind.Graph => ExactGraphs(expected.AsGraph(), actual.AsGraph()),
            MathBlockValueKind.RunSet => ExactRuns(expected.AsRunSet(), actual.AsRunSet()),
            MathBlockValueKind.BooleanVector => ExactBooleans(
                expected.AsBooleanVector(),
                actual.AsBooleanVector()),
            _ => false
        };
    }

    private static bool ExactDoubles(IReadOnlyList<float> expected, IReadOnlyList<float> actual) =>
        expected.Count == actual.Count && Enumerable.Range(0, expected.Count).All(index =>
            BitConverter.SingleToInt32Bits(expected[index]) == BitConverter.SingleToInt32Bits(actual[index]));

    private static bool ExactBooleans(MathBlockBooleanVector expected, MathBlockBooleanVector actual) =>
        expected.Count == actual.Count && Enumerable.Range(0, expected.Count).All(index =>
            expected[index] == actual[index]);

    private static bool ExactComplex(Complex expected, Complex actual) =>
        ExactDouble(expected.Real, actual.Real) && ExactDouble(expected.Imaginary, actual.Imaginary);

    private static bool ExactComplexes(IReadOnlyList<Complex> expected, IReadOnlyList<Complex> actual) =>
        expected.Count == actual.Count && Enumerable.Range(0, expected.Count).All(index =>
            ExactComplex(expected[index], actual[index]));

    private static bool ExactPoints(MathBlockPointSet expected, MathBlockPointSet actual) =>
        expected.Count == actual.Count && Enumerable.Range(0, expected.Count).All(index =>
            ExactDouble(expected[index].X, actual[index].X) &&
            ExactDouble(expected[index].Y, actual[index].Y));

    private static bool ExactGraphs(MathBlockGraph expected, MathBlockGraph actual) =>
        expected.VertexCount == actual.VertexCount &&
        expected.Count == actual.Count &&
        Enumerable.Range(0, expected.Count).All(index =>
            expected[index].From == actual[index].From &&
            expected[index].To == actual[index].To &&
            ExactDouble(expected[index].Weight, actual[index].Weight));

    private static bool ExactRuns(MathBlockRunSet expected, MathBlockRunSet actual) =>
        expected.Count == actual.Count && Enumerable.Range(0, expected.Count).All(index =>
            expected[index].Start == actual[index].Start &&
            expected[index].Length == actual[index].Length &&
            ExactDouble(expected[index].Value, actual[index].Value));

    private static bool ExactDouble(float expected, float actual) =>
        BitConverter.SingleToInt32Bits(expected) == BitConverter.SingleToInt32Bits(actual);

    private static string Describe(MathBlockValue value)
    {
        if (!value.IsValid)
            return "invalid";
        return value.Type.Kind switch
        {
            MathBlockValueKind.Scalar =>
                $"{value.AsScalar():R}/0x{BitConverter.SingleToInt32Bits(value.AsScalar()):x8}",
            MathBlockValueKind.Boolean => value.AsBoolean().ToString(),
            MathBlockValueKind.Vector => $"[{string.Join(',', value.AsVector().Select(item =>
                $"{item:R}/0x{BitConverter.SingleToInt32Bits(item):x8}"))}]",
            MathBlockValueKind.BooleanVector => $"[{string.Join(',', value.AsBooleanVector())}]",
            _ => value.Type.ToString()
        };
    }

}
