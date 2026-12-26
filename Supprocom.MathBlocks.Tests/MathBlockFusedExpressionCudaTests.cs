using System.Diagnostics;
using System.Runtime.InteropServices;
using Supprocom.MathBlocks.Cuda;
using Xunit.Abstractions;
using static Supprocom.MathBlocks.Tests.MathBlockFusedTestSupport;
using Driver = Supprocom.MathBlocks.Tests.MathBlockCudaWorkerTestsBaseOpcodeDispatch.CudaDriver;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Checks CoreCLR/CUDA parity of fused expressions on a CUDA device.</summary>
[Collection("CudaCard")]
public sealed class MathBlockFusedExpressionCudaTests(ITestOutputHelper output, MathBlockFusedCudaModuleFixture shared)
    : IClassFixture<MathBlockFusedCudaModuleFixture>
{
    /// <summary>
    /// The fused CUDA kernel equals EvaluateCoreCLR bit for bit, including invalid state, reasons, row validity and
    /// the invalid mask, and equals the generic dispatcher's values and validity, under --fmad=false and --fmad=true.
    /// </summary>
    [Theory]
    [Trait("Category", "CudaDevice")]
    [Trait("Category", "CudaExecution")]
    [InlineData(false)]
    [InlineData(true)]
    public void CUDAFusedKernelEqualsCoreCLRAndTheGenericDispatcherBitForBit(bool fusedMultiplyAdd)
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var cases = shared.Cases;
        var (ran, valid, _) = AssertCudaCases(cases, fusedMultiplyAdd);
        output.WriteLine($"fmad={fusedMultiplyAdd}: {ran} cases, {valid} valid outputs compared bit for bit.");
    }

    /// <summary>
    /// Fused programs with elementwise forms and siblings: the CUDA kernel equals EvaluateCoreCLR bit for bit,
    /// including invalid state, reasons, row validity and the invalid mask, and equals the generic dispatcher's values
    /// and validity, under --fmad=false and --fmad=true. The cases are every form and sibling under every broadcast
    /// mask on edge rows, every source at the full row count, random programs and invalid inputs.
    /// </summary>
    [Theory]
    [Trait("Category", "CudaDevice")]
    [Trait("Category", "CudaExecution")]
    [InlineData(false)]
    [InlineData(true)]
    public void CUDAFusedElementwiseKernelEqualsCoreCLRAndTheGenericDispatcherBitForBit(bool fusedMultiplyAdd)
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var (cases, expected) = shared.Elementwise;
        var (ran, valid, filled) = AssertCudaCases(cases, fusedMultiplyAdd);
        output.WriteLine($"fmad={fusedMultiplyAdd}: {ran} elementwise cases, {valid} valid outputs and {filled} " +
                         "filled rows of valid outputs compared bit for bit.");
        Assert.Equal(expected, ran);
        // Guards against cases that never reach the fill select: filled rows of valid outputs were compared.
        Assert.True(filled > 0, "No filled row of a valid output was compared.");
    }

    /// <summary>
    /// The fused CUDA kernel equals EvaluateCoreCLR bit for bit, including invalid state, row validity and the invalid mask, at fused block sizes
    /// of 1, 7, 32, 100, 129, 256 and the device maximum and at fused grids of 1 and 7 blocks, and reports the geometry of its launch.
    /// </summary>
    [Theory]
    [Trait("Category", "CudaDevice")]
    [Trait("Category", "LaunchOptions")]
    [InlineData("block-1")]
    [InlineData("block-7")]
    [InlineData("block-32")]
    [InlineData("block-100")]
    [InlineData("block-129")]
    [InlineData("block-256")]
    [InlineData("block-device-maximum")]
    [InlineData("blocks-1")]
    [InlineData("blocks-7")]
    [InlineData("block-7-blocks-3")]
    public void CUDAFusedKernelEqualsCoreCLRUnderFusedLaunchOptions(string optionSet)
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var cases = shared.Cases;
        var options = optionSet switch
        {
            "block-device-maximum" => new MathBlocksCudaOptions { FusedBlockSize = DeviceMaximumThreadsPerBlock() },
            "blocks-1" => new MathBlocksCudaOptions { FusedMaximumBlocks = 1 },
            "blocks-7" => new MathBlocksCudaOptions { FusedMaximumBlocks = 7 },
            "block-7-blocks-3" => new MathBlocksCudaOptions { FusedBlockSize = 7, FusedMaximumBlocks = 3 },
            _ => new MathBlocksCudaOptions { FusedBlockSize = int.Parse(optionSet["block-".Length..], System.Globalization.CultureInfo.InvariantCulture) },
        };
        var expressions = cases.Select(item => item.Expression).ToArray();

        MathBlockFusedResult[] Run(MathBlocksCudaOptions launchOptions) => shared.Run(
            false,
            expressions,
            cases.Select(item => (IReadOnlyDictionary<string, MathBlockValue>)item.Inputs).ToArray(),
            cases.Select(item => (IReadOnlyDictionary<string, MathBlockValue>?)item.Validity).ToArray(),
            launchOptions);

        MathBlockFusedResult[] results;
        try
        {
            results = Run(options);
        }
        catch (ArgumentOutOfRangeException exception) when (string.Equals(optionSet, "block-device-maximum", StringComparison.Ordinal))
        {
            // A fused kernel whose register use limits it below the device maximum is rejected at launch setup with an error that names the
            // kernel and its own maximum; the case then runs at that maximum.
            var maximum = MathBlockKernelMaximumMessage.Parse(exception.Message);
            Assert.True(maximum >= 1 && maximum < options.FusedBlockSize, $"{optionSet}: kernel maximum {maximum}, block size {options.FusedBlockSize}.");
            options = new MathBlocksCudaOptions { FusedBlockSize = maximum };
            results = Run(options);
        }

        var clamped = 0;
        for (var index = 0; index < cases.Length; index++)
        {
            var (name, expression, inputs, validity) = cases[index];
            var context = $"{name} {optionSet}";
            var reference = expression.EvaluateCoreCLR(inputs, validity);
            Assert.Equal(reference.InvalidMask, results[index].InvalidMask);
            foreach (var (outputName, value) in reference.Outputs)
            {
                AssertSameValue(value, results[index].Outputs[outputName], $"{context} output {outputName}");
                AssertSameValue(reference.Validity[outputName], results[index].Validity[outputName], $"{context} validity {outputName}");
            }

            var launch = results[index].Launch;
            Assert.NotNull(launch);
            Assert.Equal(expression.CudaKernelName, launch.Operation);
            Assert.Null(launch.NodeIndex);
            Assert.Equal(options.FusedBlockSize, launch.ThreadsPerBlock);
            Assert.Equal(Math.Min(options.FusedMaximumBlocks, launch.WantedBlocks), launch.Blocks);
            Assert.Equal(launch.Blocks < launch.WantedBlocks ? "FusedMaximumBlocks" : null, launch.ClampedBy);
            if (launch.ClampedBy is not null)
                clamped++;
        }

        if (options.FusedMaximumBlocks < 8)
            Assert.True(clamped > 0, $"{optionSet}: no case had more rows than the clamped grid covers.");
    }

    internal static IEnumerable<MathBlockFusedExpression> NonFiniteScalarExpressions()
    {
        foreach (var (operation, constantFill) in new[]
        {
            ("vector.power", false),
            ("elementwise.scalar.negate", false),
            ("elementwise-valid.scalar.maximum", false),
            ("elementwise.scalar.maximum", true),
        })
        {
            yield return BuildNonFiniteScalarExpression(operation, constantFill);
        }
    }

    private static MathBlockFusedExpression BuildNonFiniteScalarExpression(string operation, bool constantFill)
    {
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var x = builder.Input("x", MathBlockType.Vector());
        var scalar = builder.Input("s", MathBlockType.Scalar());
        var node = constantFill
            ? builder.Apply(operation, 1, x, scalar, builder.Constant(MathBlockValue.Scalar(-1f)))
            : builder.Apply(operation, 1, x, scalar);
        return MathBlockFusedExpression.Create(builder.Output("y", node).Build());
    }

    /// <summary>
    /// A scalar input that is not finite, passed to the ready-made kernel as it is, sets the mask bit of the node that takes it where the node's
    /// arithmetic would not: the exponent of vector.power, an elementwise fill that no row takes, and the scalar argument of an elementwise
    /// sibling and form. With a finite scalar no bit is set and every row is valid.
    /// </summary>
    [Theory]
    [Trait("Category", "CudaDevice")]
    [Trait("Category", "CudaExecution")]
    [InlineData("vector.power", false, 2f, float.PositiveInfinity)]
    [InlineData("elementwise.scalar.negate", false, -1f, float.NaN)]
    [InlineData("elementwise-valid.scalar.maximum", false, 2f, float.NaN)]
    [InlineData("elementwise.scalar.maximum", true, 2f, float.NaN)]
    public void CUDAFusedKernelSetsTheMaskBitForAScalarInputThatIsNotFinite(string operation, bool constantFill, float finite, float notFinite)
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var expression = BuildNonFiniteScalarExpression(operation, constantFill);
        float[] rows = [0.5f, 0.5f, 0.5f];

        var (valid, mask) = LaunchRaw(expression, rows, finite);
        Assert.Equal(0ul, mask);
        Assert.Equal(new[] { 1, 1, 1 }, valid);

        Assert.Equal(1ul, LaunchRaw(expression, rows, notFinite).Mask);
    }

    // Launches the ready-made kernel of an expression with one vector input, one scalar input and one output on buffers filled here, so the
    // scalar reaches it without the check a MathBlockValue makes. Gives the output's row validity and the invalid mask.
    private static (int[] Valid, ulong Mask) LaunchRaw(MathBlockFusedExpression expression, float[] rows, float scalar)
    {
        var buffers = new List<ulong>();
        var host = new List<IntPtr>();

        IntPtr Host(int bytes)
        {
            var pointer = Marshal.AllocHGlobal(bytes);
            host.Add(pointer);
            return pointer;
        }

        // A device buffer of 64 bytes, zeroed or holding the given 8-byte words.
        ulong Device(params long[] words)
        {
            var source = Host(64);
            Marshal.Copy(new long[8], 0, source, 8);
            Marshal.Copy(words, 0, source, words.Length);
            Driver.Require(Driver.cuMemAlloc(out var pointer, (UIntPtr)64u), "cuMemAlloc");
            buffers.Add(pointer);
            Driver.Require(Driver.cuMemcpyHtoD(pointer, source, (UIntPtr)64u), "cuMemcpyHtoD");
            return pointer;
        }

        static long Bits(float low, float high) =>
            (uint)BitConverter.SingleToInt32Bits(low) | ((long)BitConverter.SingleToInt32Bits(high) << 32);

        IntPtr Box(ulong value)
        {
            var pointer = Host(sizeof(long));
            Marshal.WriteInt64(pointer, unchecked((long)value));
            return pointer;
        }

        try
        {
            Driver.Initialize();
            var function = MathBlockCudaSharedTestModule.GetFunction(expression.CudaKernelName);

            var output = Device();
            var outputValidity = Device();
            var mask = Device();
            IntPtr[] arguments =
            [
                Box(Device((long)Device(Bits(rows[0], rows[1]), Bits(rows[2], 0f)))),
                Box(Device(Bits(scalar, 0f))),
                Box(Device(0L)),
                Box((ulong)rows.Length),
                Box(Device((long)output)),
                Box(Device((long)outputValidity)),
                Box(mask)
            ];
            var parameters = Host(arguments.Length * IntPtr.Size);
            Marshal.Copy(arguments, 0, parameters, arguments.Length);
            Driver.Require(
                Driver.cuLaunchKernel(function, 1, 1, 1, 1, 1, 1, 0, IntPtr.Zero, parameters, IntPtr.Zero),
                "cuLaunchKernel");
            Driver.Require(Driver.cuStreamSynchronize(IntPtr.Zero), "cuStreamSynchronize");

            var valid = new int[rows.Length];
            var downloaded = Host(64);
            Driver.Require(Driver.cuMemcpyDtoH(downloaded, outputValidity, (UIntPtr)64u), "cuMemcpyDtoH");
            Marshal.Copy(downloaded, valid, 0, valid.Length);
            Driver.Require(Driver.cuMemcpyDtoH(downloaded, mask, (UIntPtr)64u), "cuMemcpyDtoH");
            return (valid, unchecked((ulong)Marshal.ReadInt64(downloaded)));
        }
        finally
        {
            foreach (ref var pointer in CollectionsMarshal.AsSpan(buffers))
                _ = Driver.cuMemFree(pointer);
            foreach (ref var pointer in CollectionsMarshal.AsSpan(host))
                Marshal.FreeHGlobal(pointer);
        }
    }

    private static int DeviceMaximumThreadsPerBlock()
    {
        var native = typeof(MathBlocksCUDAWorker).Assembly.GetType("Supprocom.MathBlocks.Cuda.MathBlocksCudaNative", throwOnError: true)!;
        var limits = native.GetMethod("GetDeviceLimits")!.Invoke(null, [0])!;
        return (int)limits.GetType().GetProperty("MaximumThreadsPerBlock")!.GetValue(limits)!;
    }

    // Runs the cases in the shared NVRTC program and compares each with EvaluateCoreCLR and the generic dispatcher. Returns
    // the cases compared, the valid outputs and the rows of valid outputs that are not valid in their row validity.
    private (int Ran, int Valid, long Filled) AssertCudaCases(
        (string Name, MathBlockFusedExpression Expression, Dictionary<string, MathBlockValue> Inputs,
            Dictionary<string, MathBlockValue>? Validity)[] cases,
        bool fusedMultiplyAdd)
    {
        var expressions = cases.Select(item => item.Expression).ToArray();

        var watch = Stopwatch.StartNew();
        var results = shared.Run(
            fusedMultiplyAdd,
            expressions,
            cases.Select(item => (IReadOnlyDictionary<string, MathBlockValue>)item.Inputs).ToArray(),
            cases.Select(item => (IReadOnlyDictionary<string, MathBlockValue>?)item.Validity).ToArray(),
            MathBlocksCudaOptions.Default);
        output.WriteLine($"fmad={fusedMultiplyAdd}: {cases.Length} cases compiled and run in {watch.Elapsed.TotalSeconds:F1} s.");

        var worker = new MathBlocksCUDAWorker();
        var valid = 0;
        var filled = 0L;
        var ran = 0;
        for (var index = 0; index < cases.Length; index++)
        {
            var (name, expression, inputs, validity) = cases[index];
            var context = $"{name} fmad={fusedMultiplyAdd}";
            var reference = expression.EvaluateCoreCLR(inputs, validity);
            Assert.Equal(reference.InvalidMask, results[index].InvalidMask);
            var caseValid = 0;
            foreach (var (outputName, value) in reference.Outputs)
            {
                AssertSameValue(value, results[index].Outputs[outputName], $"{context} output {outputName}");
                AssertSameValue(reference.Validity[outputName], results[index].Validity[outputName], $"{context} validity {outputName}");
                if (value.IsValid)
                {
                    caseValid++;
                    if (reference.Validity[outputName].IsValid)
                        filled += reference.Validity[outputName].AsBooleanVector().Count(flag => !flag);
                }
            }
            valid += caseValid;
            ran++;
            output.WriteLine($"{context}: {caseValid} of {reference.Outputs.Count} outputs valid");

            using var generic = worker.Compile(expression.Program, CreatePrototype(inputs));
            IReadOnlyDictionary<string, MathBlockValue> dispatched;
            try
            {
                dispatched = generic.Execute(inputs);
            }
            catch (ArgumentException exception) when (
                exception.Message.StartsWith("A valid vector must contain finite values.", StringComparison.Ordinal))
            {
                // The generic Complex dispatcher's magnitude case (opcode 16) has no finiteness check, so an
                // overflowing magnitude reaches the host as a valid slot with an infinite element, and reading it
                // throws. CoreCLR and the fused kernel mark that node invalid.
                Assert.Contains(
                    expression.Program.PlanNodes,
                    node => string.Equals(node.OperationIdentity, "complex-vector.magnitude@1", StringComparison.Ordinal));
                output.WriteLine($"{context}: the generic dispatcher returned a nonfinite magnitude.");
                continue;
            }
            foreach (var (outputName, value) in results[index].Outputs)
            {
                var other = dispatched[outputName];
                Assert.True(
                    value.IsValid == other.IsValid,
                    $"{context} output {outputName}: fused valid {value.IsValid}, generic dispatcher valid {other.IsValid}.");
                if (value.IsValid)
                    AssertSamePayload(other, value, $"{context} output {outputName} against the generic dispatcher");
            }
        }
        return (ran, valid, filled);
    }

    // The generic dispatcher sizes its buffers from valid prototype inputs, so each invalid input is replaced by a
    // valid value of its kind and the case's row count; the case then runs with its own inputs.
    private static Dictionary<string, MathBlockValue> CreatePrototype(Dictionary<string, MathBlockValue> inputs)
    {
        var rows = inputs.Values.Where(value => value.IsValid && value.Type.Kind is MathBlockValueKind.Vector or
                MathBlockValueKind.BooleanVector)
            .Select(value => value.Type.Kind == MathBlockValueKind.Vector
                ? value.AsVector().Count
                : value.AsBooleanVector().Count)
            .FirstOrDefault();
        var prototype = new Dictionary<string, MathBlockValue>(StringComparer.Ordinal);
        foreach (var (name, value) in inputs)
            prototype[name] = value.IsValid ? value : value.Type.Kind switch
            {
                MathBlockValueKind.Vector => MathBlockValue.Vector(new float[rows], value.Type.Unit),
                MathBlockValueKind.BooleanVector => MathBlockValue.BooleanVector(new bool[rows]),
                _ => MathBlockValue.Scalar(0f, value.Type.Unit)
            };
        return prototype;
    }

    /// <summary>Times the fused kernel against the generic dispatcher at the full row count.</summary>
    /// <remarks>
    /// Both times have the inputs already on the device and exclude downloads: the fused time is one kernel launch
    /// and synchronization, and the generic time is one launch of the resident graph and its synchronization.
    /// </remarks>
    [Fact]
    [Trait("Category", "CudaExecution")]
    [Trait("Category", "Performance")]
    public void CUDAFusedKernelTimingAtFullRowCount()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var random = new Random(4);
        TimeAtFullRowCount((CreateRandomProgram(random, 4, 1, 1, 64, 4), random));
    }

    /// <summary>
    /// Times the fused kernel against the generic dispatcher at the full row count, for random programs of 64
    /// operation nodes of which about half are elementwise forms and siblings.
    /// </summary>
    [Fact]
    [Trait("Category", "CudaExecution")]
    [Trait("Category", "Performance")]
    public void CUDAFusedElementwiseKernelTimingAtFullRowCount()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var runs = new[] { 5, 6 }.Select(seed =>
        {
            var random = new Random(seed);
            return (CreateRandomProgram(random, 4, 1, 1, 64, 4, elementwisePercent: 50), random);
        }).ToArray();
        TimeAtFullRowCount(runs);
    }

    // Both times have the inputs already on the device and exclude downloads: the fused time is one kernel launch
    // and synchronization, and the generic time is one launch of the resident graph and its synchronization. The fused
    // kernels of all programs are compiled in one NVRTC program.
    private void TimeAtFullRowCount(params (MathBlockProgram Program, Random Random)[] runs)
    {
        const int repeats = 10;
        var expressions = runs.Select(run => MathBlockFusedExpression.Create(run.Program)).ToArray();
        var inputSets = runs.Select(run => CreateInputs(run.Program, FullRows, Regime.Benign, run.Random)).ToArray();
        RunCuda(
            string.Concat(expressions.DistinctBy(item => item.Fingerprint, StringComparer.Ordinal).Select(item => item.CudaSource + "\n")),
            false,
            expressions.SelectMany(item => Enumerable.Repeat(item, repeats + 1)).ToArray(),
            inputSets.SelectMany(item => Enumerable.Repeat((IReadOnlyDictionary<string, MathBlockValue>)item, repeats + 1)).ToArray(),
            Enumerable.Repeat((IReadOnlyDictionary<string, MathBlockValue>?)null, runs.Length * (repeats + 1)).ToArray());
        var runner = typeof(MathBlocksCUDAWorker).Assembly.GetType("Supprocom.MathBlocks.Cuda.MathBlockFusedCudaRunner", true)!;
        var times = (IReadOnlyList<float>)runner.GetProperty("LaunchMilliseconds")!.GetValue(null)!;
        for (var index = 0; index < runs.Length; index++)
        {
            var fused = times.Skip(index * (repeats + 1) + 1).Take(repeats).ToArray();
            CompareWithTheDispatcher(runs[index].Program, expressions[index], inputSets[index], fused);
        }
    }

    // Times the generic dispatcher as many times as the fused kernel was timed and writes both.
    private void CompareWithTheDispatcher(
        MathBlockProgram program,
        MathBlockFusedExpression expression,
        Dictionary<string, MathBlockValue> inputs,
        float[] fused)
    {
        var repeats = fused.Length;
        using var generic = new MathBlocksCUDAWorker().Compile(program, inputs);
        generic.UploadInputs(inputs);
        generic.ExecuteResident();
        generic.Synchronize();
        var dispatched = new float[repeats];
        for (var repeat = 0; repeat < repeats; repeat++)
        {
            var watch = Stopwatch.StartNew();
            generic.ExecuteResident();
            generic.Synchronize();
            dispatched[repeat] = (float)watch.Elapsed.TotalMilliseconds;
        }
        var ratios = fused.Zip(dispatched, (left, right) => left / right).ToArray();
        var elementwise = program.PlanNodes.Count(node =>
            node.OperationIdentity?.StartsWith("elementwise", StringComparison.Ordinal) == true);
        output.WriteLine($"{expression.MaskNodeIndexes.Count} operation nodes ({elementwise} elementwise), {FullRows} rows, {repeats} repeats");
        output.WriteLine($"fused kernel ms: {Spread(fused)}");
        output.WriteLine($"generic dispatcher graph ms: {Spread(dispatched)}");
        output.WriteLine($"fused / generic, per repeat: {Spread(ratios)}");
        output.WriteLine($"fused kernel ms, each: {string.Join(' ', fused.Select(value => value.ToString("F3", System.Globalization.CultureInfo.InvariantCulture)))}");
        output.WriteLine($"generic ms, each: {string.Join(' ', dispatched.Select(value => value.ToString("F3", System.Globalization.CultureInfo.InvariantCulture)))}");
    }

    private static string Spread(float[] values)
    {
        var sorted = values.Order().ToArray();
        var median = (sorted[(sorted.Length - 1) / 2] + sorted[sorted.Length / 2]) / 2f;
        return string.Create(
            System.Globalization.CultureInfo.InvariantCulture,
            $"min {sorted[0]:F4}, median {median:F4}, max {sorted[^1]:F4}");
    }

    private static readonly Lazy<(string Name, MathBlockFusedExpression Expression, Dictionary<string, MathBlockValue> Inputs,
        Dictionary<string, MathBlockValue>? Validity)[]> CachedCases = new(BuildCases);

    private static readonly Lazy<((string Name, MathBlockFusedExpression Expression, Dictionary<string, MathBlockValue> Inputs,
        Dictionary<string, MathBlockValue>? Validity)[] Cases, int Expected)> CachedElementwiseCases = new(BuildElementwiseCases);

    internal static (string Name, MathBlockFusedExpression Expression, Dictionary<string, MathBlockValue> Inputs,
        Dictionary<string, MathBlockValue>? Validity)[] CreateCases() => CachedCases.Value;

    private static (string Name, MathBlockFusedExpression Expression, Dictionary<string, MathBlockValue> Inputs,
        Dictionary<string, MathBlockValue>? Validity)[] BuildCases()
    {
        var cases = new List<(string, MathBlockFusedExpression, Dictionary<string, MathBlockValue>, Dictionary<string, MathBlockValue>?)>();
        var random = new Random(611);

        var golden = MathBlockFusedExpression.Create(MathBlockFusedExpressionSourceTests.CreateGoldenProgram());
        foreach (var regime in Enum.GetValues<Regime>())
        {
            var inputs = CreateInputs(golden.Program, FullRows, regime, random);
            cases.Add(($"golden {regime}", golden, inputs, CreateValidity(golden.Program, FullRows, random)));
        }

        // A multiply feeding an add is the pattern a contracting compiler turns into a fused multiply-add.
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var x = builder.Input("x", MathBlockType.Vector());
        var y = builder.Input("y", MathBlockType.Vector());
        var z = builder.Input("z", MathBlockType.Vector());
        var contracted = MathBlockFusedExpression.Create(builder
            .Output("a", builder.Apply("vector.add", 1, builder.Apply("vector.multiply", 1, x, y), z))
            .Output("b", builder.Apply("vector.subtract", 1, z, builder.Apply("vector.multiply", 1, y, y)))
            .Build());
        cases.Add(("multiply-add", contracted, CreateInputs(contracted.Program, FullRows, Regime.Signed, random), null));

        // One whole-vector invalid row makes an output invalid, so at the full row count most random programs end
        // invalid. For two thirds of the trials, the first of up to 40 drawn programs with a valid output is kept.
        for (var trial = 0; trial < 60; trial++)
        {
            var regime = (Regime)(trial % 3);
            var rows = trial < 12 ? FullRows : random.Next(1, 500);
            var preferValid = trial % 3 != 2;
            for (var attempt = 0; ; attempt++)
            {
                var program = CreateRandomProgram(
                    random, random.Next(1, 7), random.Next(0, 3), random.Next(0, 3),
                    random.Next(1, MathBlockFusedExpression.MaximumOperationNodes + 1),
                    random.Next(1, MathBlockFusedExpression.MaximumOutputs + 1));
                var fused = MathBlockFusedExpression.Create(program);
                var inputs = CreateInputs(program, rows, regime, random);
                var validity = CreateValidity(program, rows, random);
                if (preferValid && attempt < 40 &&
                    !fused.EvaluateCoreCLR(inputs, validity).Outputs.Values.Any(value => value.IsValid))
                    continue;
                cases.Add(($"random {trial} ({regime}, {rows} rows)", fused, inputs, validity));
                break;
            }
        }

        foreach (var (identity, arguments, _) in Operations)
            AddAdversarialCases(cases, identity, arguments);
        return [.. cases];
    }

    // Every form and sibling under every broadcast mask on the edge cases of the CoreCLR tests; every source with
    // every argument a vector at the full row count; random programs with elementwise forms, a fifth of them at the
    // full row count; and the invalid-state cases. expected is the number of cases the generators produce.
    internal static (string Name, MathBlockFusedExpression Expression, Dictionary<string, MathBlockValue> Inputs,
        Dictionary<string, MathBlockValue>? Validity)[] CreateElementwiseCases(out int expected)
    {
        var cached = CachedElementwiseCases.Value;
        expected = cached.Expected;
        return cached.Cases;
    }

    private static ((string Name, MathBlockFusedExpression Expression, Dictionary<string, MathBlockValue> Inputs,
        Dictionary<string, MathBlockValue>? Validity)[] Cases, int Expected) BuildElementwiseCases()
    {
        var cases = new List<(string, MathBlockFusedExpression, Dictionary<string, MathBlockValue>, Dictionary<string, MathBlockValue>?)>();
        var expected = 0;
        foreach (var source in MathBlockElementwiseTestSupport.SourceIdentifiers)
        {
            foreach (var mask in MathBlockElementwiseTestSupport.BroadcastMasks(source))
            {
                MathBlockFusedExpression? fused = null;
                foreach (var (name, program, inputs, validity) in MathBlockFusedExpressionElementwiseTests.CreateEdgeCases(source, mask))
                {
                    fused ??= MathBlockFusedExpression.Create(program);
                    cases.Add((name, fused, inputs, validity));
                }
                expected += MathBlockFusedExpressionElementwiseTests.EdgeCasesPerMask;
            }

            var vectors = (1 << MathBlockElementwiseTestSupport.SourceArity(source)) - 1;
            var edge = MathBlockFusedExpressionElementwiseTests.CreateEdgeCases(source, vectors).First();
            var arguments = MathBlockElementwiseTestSupport.CreateArguments(source, FullRows, vectors, 61_000 + source.Length);
            var full = new Dictionary<string, MathBlockValue>(StringComparer.Ordinal)
            {
                ["other"] = MathBlockValue.Vector(Enumerable.Range(0, FullRows).Select(row => row % 1_000 * 0.25f).ToArray()),
                ["fill"] = MathBlockValue.Scalar(-0f)
            };
            for (var index = 0; index < arguments.Length; index++)
                full[$"a{index}"] = arguments[index];
            var fullValidity = new Dictionary<string, MathBlockValue>(StringComparer.Ordinal)
            {
                ["a0"] = MathBlockValue.BooleanVector(Enumerable.Range(0, FullRows).Select(row => row % 13 != 5))
            };
            cases.Add(($"{source} all vectors, {FullRows} rows", MathBlockFusedExpression.Create(edge.Program), full, fullValidity));
            expected++;
        }

        const int trials = 40;
        var random = new Random(612);
        for (var trial = 0; trial < trials; trial++)
        {
            var regime = (Regime)(trial % 3);
            var rows = trial < trials / 5 ? FullRows : random.Next(1, 500);
            var preferValid = trial % 3 != 2;
            for (var attempt = 0; ; attempt++)
            {
                var program = CreateRandomProgram(
                    random, random.Next(1, 7), random.Next(0, 3), random.Next(0, 3),
                    random.Next(1, MathBlockFusedExpression.MaximumOperationNodes + 1),
                    random.Next(1, MathBlockFusedExpression.MaximumOutputs + 1),
                    elementwisePercent: 40);
                var fused = MathBlockFusedExpression.Create(program);
                var inputs = CreateInputs(program, rows, regime, random);
                var validity = CreateValidity(program, rows, random);
                if (preferValid && attempt < 40 &&
                    !fused.EvaluateCoreCLR(inputs, validity).Outputs.Values.Any(value => value.IsValid))
                    continue;
                cases.Add(($"elementwise random {trial} ({regime}, {rows} rows)", fused, inputs, validity));
                break;
            }
        }
        expected += trials;

        var (_, invalidState) = MathBlockFusedExpressionElementwiseTests.CreateInvalidStateProgram();
        expected += MathBlockFusedExpressionElementwiseTests.CreateInvalidStateCases().Count();
        foreach (var (name, inputs) in MathBlockFusedExpressionElementwiseTests.CreateInvalidStateCases())
            cases.Add(($"invalid state {name}", invalidState, inputs, null));
        return ([.. cases], expected);
    }

    // Each operation on every pair of adversarial values, once as one vector (usually invalid as a whole) and once
    // restricted to the pairs whose single-row result is valid, so the valid bits are compared too.
    private static void AddAdversarialCases(
        List<(string, MathBlockFusedExpression, Dictionary<string, MathBlockValue>, Dictionary<string, MathBlockValue>?)> cases,
        string identity,
        string arguments)
    {
        var values = AdversarialValues;
        var pairs = new List<(float Left, float Right)>();
        foreach (var left in values)
            foreach (var right in values)
                pairs.Add((left, right));
        var scalars = arguments.Contains('S', StringComparison.Ordinal) ? new[] { 2f, -0f, 0.5f, 1f / 3f, -1f } : [2f];
        foreach (var scalar in scalars)
        {
            var (program, all) = CreatePairProgram(identity, arguments, pairs, scalar);
            var fused = MathBlockFusedExpression.Create(program);
            cases.Add(($"{identity} all pairs, scalar {scalar:R}", fused, all, null));
            var kept = pairs.Where(pair => program.Evaluate(CreatePairInputs(arguments, [pair], scalar)).Values.All(value => value.IsValid)).ToList();
            if (kept.Count > 0)
                cases.Add(($"{identity} valid pairs, scalar {scalar:R}", fused, CreatePairInputs(arguments, kept, scalar), null));
        }
    }

    private static Dictionary<string, MathBlockValue> CreatePairInputs(string arguments, List<(float Left, float Right)> pairs, float scalar)
    {
        var left = pairs.Select(pair => pair.Left).ToArray();
        var right = pairs.Select(pair => pair.Right).ToArray();
        var inputs = new Dictionary<string, MathBlockValue>(StringComparer.Ordinal);
        var nodeIndex = 0;
        var numbers = 0;
        foreach (var kind in arguments)
        {
            switch (kind)
            {
                case 'N':
                    inputs[$"x{numbers}"] = MathBlockValue.Vector(numbers++ % 2 == 0 ? left : right);
                    break;
                case 'S':
                    inputs["s"] = MathBlockValue.Scalar(scalar);
                    break;
                case 'B':
                    var flagIndex = nodeIndex + 1;
                    inputs[$"b{nodeIndex}"] = MathBlockValue.BooleanVector(
                        Enumerable.Range(0, pairs.Count).Select(row => (row + flagIndex) % 3 == 0));
                    break;
                default:
                    inputs["re"] = MathBlockValue.Vector(left);
                    inputs["im"] = MathBlockValue.Vector(right);
                    break;
            }

            nodeIndex++;
        }

        return inputs;
    }

    private static (MathBlockProgram Program, Dictionary<string, MathBlockValue> Inputs) CreatePairProgram(
        string identity,
        string arguments,
        List<(float Left, float Right)> pairs,
        float scalar)
    {
        var left = pairs.Select(pair => pair.Left).ToArray();
        var right = pairs.Select(pair => pair.Right).ToArray();
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var inputs = new Dictionary<string, MathBlockValue>(StringComparer.Ordinal);
        var nodes = new List<int>();
        var numbers = 0;
        foreach (var kind in arguments)
        {
            switch (kind)
            {
                case 'N':
                    var name = $"x{numbers}";
                    nodes.Add(builder.Input(name, MathBlockType.Vector()));
                    inputs[name] = MathBlockValue.Vector(numbers++ % 2 == 0 ? left : right);
                    break;
                case 'S':
                    nodes.Add(builder.Input("s", MathBlockType.Scalar()));
                    inputs["s"] = MathBlockValue.Scalar(scalar);
                    break;
                case 'B':
                    var flag = $"b{nodes.Count}";
                    nodes.Add(builder.Input(flag, MathBlockType.BooleanVector()));
                    inputs[flag] = MathBlockValue.BooleanVector(
                        Enumerable.Range(0, pairs.Count).Select(row => (row + nodes.Count) % 3 == 0));
                    break;
                default:
                    nodes.Add(builder.Apply(
                        "complex-vector.create", 1,
                        builder.Input("re", MathBlockType.Vector()), builder.Input("im", MathBlockType.Vector())));
                    inputs["re"] = MathBlockValue.Vector(left);
                    inputs["im"] = MathBlockValue.Vector(right);
                    break;
            }
        }
        var result = builder.Apply(identity, 1, [.. nodes]);
        if (string.Equals(identity, "complex-vector.create", StringComparison.Ordinal))
        {
            builder.Output("imaginary", builder.Apply("complex-vector.imaginary", 1, result));
            result = builder.Apply("complex-vector.real", 1, result);
        }
        builder.Output("y", result);
        return (builder.Build(), inputs);
    }
}
