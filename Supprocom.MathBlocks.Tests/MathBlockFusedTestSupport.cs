using System.Reflection;
using System.Runtime.ExceptionServices;

namespace Supprocom.MathBlocks.Tests;

// Random pointwise programs and inputs for the fused-expression tests, and bit-exact comparison of values.
internal static class MathBlockFusedTestSupport
{
    private const BindingFlags StaticFlags = BindingFlags.Static | BindingFlags.Public | BindingFlags.NonPublic;
    private const BindingFlags InstanceFlags = BindingFlags.Instance | BindingFlags.Public | BindingFlags.NonPublic;

    private static readonly Assembly Library = typeof(MathBlockValue).Assembly;
    private static readonly Type FusedExpressionType = Library.GetType("Supprocom.MathBlocks.MathBlockFusedExpression", throwOnError: true)!;
    private static readonly Type FusedResultType = Library.GetType("Supprocom.MathBlocks.MathBlockFusedResult", throwOnError: true)!;
    private static readonly Type ScalarType = Library.GetType("Supprocom.MathBlocks.MathBlockScalar", throwOnError: true)!;

    private static readonly MethodInfo FusedCreateMethod =
        FusedExpressionType.GetMethod("Create", StaticFlags, null, [typeof(MathBlockProgram)], null)!;
    private static readonly MethodInfo FusedProgramGetter =
        FusedExpressionType.GetProperty("Program", InstanceFlags)!.GetGetMethod(nonPublic: true)!;
    private static readonly MethodInfo FusedFingerprintGetter =
        FusedExpressionType.GetProperty("Fingerprint", InstanceFlags)!.GetGetMethod(nonPublic: true)!;
    private static readonly MethodInfo FusedVectorInputNamesGetter =
        FusedExpressionType.GetProperty("VectorInputNames", InstanceFlags)!.GetGetMethod(nonPublic: true)!;
    private static readonly MethodInfo FusedScalarInputNamesGetter =
        FusedExpressionType.GetProperty("ScalarInputNames", InstanceFlags)!.GetGetMethod(nonPublic: true)!;
    private static readonly MethodInfo FusedOutputNamesGetter =
        FusedExpressionType.GetProperty("OutputNames", InstanceFlags)!.GetGetMethod(nonPublic: true)!;
    private static readonly MethodInfo FusedMaskNodeIndexesGetter =
        FusedExpressionType.GetProperty("MaskNodeIndexes", InstanceFlags)!.GetGetMethod(nonPublic: true)!;
    private static readonly MethodInfo FusedCudaFunctionNameGetter =
        FusedExpressionType.GetProperty("CudaFunctionName", InstanceFlags)!.GetGetMethod(nonPublic: true)!;
    private static readonly MethodInfo FusedCudaKernelNameGetter =
        FusedExpressionType.GetProperty("CudaKernelName", InstanceFlags)!.GetGetMethod(nonPublic: true)!;
    private static readonly MethodInfo FusedCudaSourceGetter =
        FusedExpressionType.GetProperty("CudaSource", InstanceFlags)!.GetGetMethod(nonPublic: true)!;
    private static readonly MethodInfo FusedEvaluateCoreClrTwoArgMethod = FusedExpressionType.GetMethod(
        "EvaluateCoreCLR",
        InstanceFlags,
        null,
        [typeof(IReadOnlyDictionary<string, MathBlockValue>), typeof(IReadOnlyDictionary<string, MathBlockValue>)],
        null)!;
    private static readonly MethodInfo FusedEvaluateCoreClrThreeArgMethod = FusedExpressionType.GetMethod(
        "EvaluateCoreCLR",
        InstanceFlags,
        null,
        [typeof(IReadOnlyDictionary<string, MathBlockValue>), typeof(IReadOnlyDictionary<string, MathBlockValue>), typeof(MathBlockDomainOptions)],
        null)!;
    private static readonly MethodInfo FusedCreateCudaResultMethod = FusedExpressionType.GetMethod(
        "CreateCudaResult",
        InstanceFlags,
        null,
        [
            typeof(IReadOnlyDictionary<string, MathBlockValue>),
            typeof(IReadOnlyDictionary<string, MathBlockValue>),
            typeof(IReadOnlyList<Array>),
            typeof(IReadOnlyList<int[]>),
            typeof(ulong)
        ],
        null)!;

    private static readonly MethodInfo ResultOutputsGetter =
        FusedResultType.GetProperty("Outputs", InstanceFlags)!.GetGetMethod(nonPublic: true)!;
    private static readonly MethodInfo ResultValidityGetter =
        FusedResultType.GetProperty("Validity", InstanceFlags)!.GetGetMethod(nonPublic: true)!;
    private static readonly MethodInfo ResultInvalidMaskGetter =
        FusedResultType.GetProperty("InvalidMask", InstanceFlags)!.GetGetMethod(nonPublic: true)!;
    private static readonly MethodInfo ResultNonConvergedGetter =
        FusedResultType.GetProperty("NonConvergedEvaluations", InstanceFlags)!.GetGetMethod(nonPublic: true)!;
    private static readonly MethodInfo ResultNonConvergedSetter =
        FusedResultType.GetProperty("NonConvergedEvaluations", InstanceFlags)!.GetSetMethod(nonPublic: true)!;

    internal static Func<float, float> ScalarExponential { get; } =
        ScalarType.GetMethod("Exponential", StaticFlags, null, [typeof(float)], null)!.CreateDelegate<Func<float, float>>();

    internal static Func<float, float> ScalarNaturalLogarithm { get; } =
        ScalarType.GetMethod("NaturalLogarithm", StaticFlags, null, [typeof(float)], null)!.CreateDelegate<Func<float, float>>();

    public const int FullRows = 302_893;

    // The fused row forms: identity, argument kinds and result kind. N is a Vector row, S a scalar, B a
    // BooleanVector row and C a ComplexVector row.
    public static readonly (string Identity, string Arguments, char Result)[] Operations =
    [
        ("vector.absolute", "N", 'N'), ("vector.add-scalar", "NS", 'N'), ("vector.add", "NN", 'N'),
        ("vector.subtract", "NN", 'N'), ("vector.multiply", "NN", 'N'), ("vector.divide", "NN", 'N'),
        ("vector.scale", "NS", 'N'), ("vector.sign", "N", 'N'), ("vector.positive-part", "N", 'N'),
        ("vector.square", "N", 'N'), ("vector.square-root", "N", 'N'), ("vector.exponential", "N", 'N'),
        ("vector.natural-logarithm", "N", 'N'), ("vector.power", "NS", 'N'), ("vector.equal", "NN", 'B'),
        ("vector.less-than", "NN", 'B'), ("vector.greater-than", "NN", 'B'), ("vector.select", "BNN", 'N'),
        ("boolean-vector.and", "BB", 'B'), ("boolean-vector.or", "BB", 'B'), ("boolean-vector.xor", "BB", 'B'),
        ("boolean-vector.not", "B", 'B'), ("complex-vector.create", "NN", 'C'), ("complex-vector.real", "C", 'N'),
        ("complex-vector.imaginary", "C", 'N'), ("complex-vector.magnitude", "C", 'N')
    ];

    // Adversarial values: signed zeros, subnormals, the edges of exp and log, huge values that overflow under
    // add, multiply and square, and exact ties.
    public static readonly float[] AdversarialValues =
    [
        0f, -0f, float.Epsilon, -float.Epsilon, 1.1754943e-38f, -1.1754943e-38f,
        5.28e-41f, -5.28e-41f, 1f, -1f, 0.5f, 2f, 709.782712893384f, 709.79f, -745.13f, -745.2f, 1.78e19f, 1.85e19f,
        3.16e37f, -3.16e37f, float.MaxValue, -float.MaxValue, 3f, -8f, 1.03e-37f, 1.4e-45f * 3
    ];

    public enum Regime
    {
        Benign,
        Signed,
        Adversarial
    }

    public static MathBlockProgram CreateRandomProgram(
        Random random,
        int vectorInputs,
        int booleanInputs,
        int scalarInputs,
        int operations,
        int outputs,
        int elementwisePercent = 0)
    {
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var byKind = new Dictionary<char, List<int>>
        {
            ['N'] = [],
            ['S'] = [],
            ['B'] = [],
            ['C'] = []
        };
        for (var index = 0; index < vectorInputs; index++)
            byKind['N'].Add(builder.Input($"x{index}", MathBlockType.Vector()));
        for (var index = 0; index < booleanInputs; index++)
            byKind['B'].Add(builder.Input($"m{index}", MathBlockType.BooleanVector()));
        for (var index = 0; index < scalarInputs; index++)
            byKind['S'].Add(builder.Input($"s{index}", MathBlockType.Scalar()));
        byKind['S'].Add(builder.Constant(MathBlockValue.Scalar(PickScalar(random))));

        var created = new List<(int Node, char Kind)>();
        while (created.Count < operations)
        {
            if (elementwisePercent > 0 && random.Next(100) < elementwisePercent)
            {
                if (byKind['N'].Count == 0)
                    continue;
                var (elementwise, kind) = ApplyRandomElementwise(builder, random, byKind);
                byKind[kind].Add(elementwise);
                created.Add((elementwise, kind));
                continue;
            }
            var (identity, arguments, result) = Operations[random.Next(Operations.Length)];
            if (arguments.Any(kind => byKind[kind].Count == 0))
                continue;
            var inputs = arguments.Select(kind => PickNode(random, byKind[kind])).ToArray();
            var node = builder.Apply(identity, 1, inputs);
            byKind[result].Add(node);
            created.Add((node, result));
        }

        var candidates = created.Where(item => item.Kind is 'N' or 'B').Select(item => item.Node).ToList();
        if (candidates.Count == 0)
            candidates.AddRange(byKind['N']);
        var chosen = new List<int>();
        for (var index = candidates.Count - 1; index >= 0 && chosen.Count < outputs; index--)
            if (chosen.Count == 0 || random.Next(3) != 0)
                chosen.Add(candidates[index]);
        for (var index = 0; index < chosen.Count; index++)
            builder.Output($"y{index}", chosen[index]);
        return builder.Build();
    }

    // An elementwise form (three in four) or sibling of a random source, with a random broadcast mask: argument k is a
    // Vector row when bit k is set and a scalar node otherwise. A form's fill is a scalar node.
    public static (int Node, char Kind) ApplyRandomElementwise(
        MathBlockProgramBuilder builder,
        Random random,
        Dictionary<char, List<int>> byKind)
    {
        var sources = MathBlockElementwiseTestSupport.SourceIdentifiers;
        var source = sources[random.Next(sources.Length)];
        var arity = MathBlockElementwiseTestSupport.SourceArity(source);
        var mask = random.Next(1, 1 << arity);
        var sibling = random.Next(4) == 0;
        var inputs = new List<int>();
        for (var index = 0; index < arity; index++)
            inputs.Add(PickNode(random, byKind[(mask >> index & 1) != 0 ? 'N' : 'S']));
        if (!sibling)
            inputs.Add(PickNode(random, byKind['S']));
        var node = builder.Apply(
            (sibling ? "elementwise-valid." : "elementwise.") + source, 1, [.. inputs]);
        return (node, sibling ? 'B' : 'N');
    }

    public static Dictionary<string, MathBlockValue> CreateInputs(
        MathBlockProgram program,
        int rows,
        Regime regime,
        Random random)
    {
        var pool = Enumerable.Range(0, 8).Select(_ => PickValue(random, regime)).ToArray();
        var inputs = new Dictionary<string, MathBlockValue>(StringComparer.Ordinal);
        foreach (var (name, type) in program.Inputs.OrderBy(pair => pair.Key, StringComparer.Ordinal))
        {
            switch (type.Kind)
            {
                case MathBlockValueKind.Vector:
                    var values = new float[rows];
                    for (var row = 0; row < rows; row++)
                        values[row] = random.Next(4) == 0 ? pool[random.Next(pool.Length)] : PickValue(random, regime);
                    inputs[name] = MathBlockValue.Vector(values);
                    break;
                case MathBlockValueKind.BooleanVector:
                    var flags = new bool[rows];
                    for (var row = 0; row < rows; row++)
                        flags[row] = random.Next(2) == 0;
                    inputs[name] = MathBlockValue.BooleanVector(flags);
                    break;
                default:
                    inputs[name] = MathBlockValue.Scalar(PickScalar(random));
                    break;
            }
        }
        return inputs;
    }

    // Random validity inputs for about half of the vector inputs, true in about four rows of five.
    public static Dictionary<string, MathBlockValue> CreateValidity(MathBlockProgram program, int rows, Random random)
    {
        var validity = new Dictionary<string, MathBlockValue>(StringComparer.Ordinal);
        foreach (var (name, type) in program.Inputs.OrderBy(pair => pair.Key, StringComparer.Ordinal))
        {
            if (type.Kind == MathBlockValueKind.Scalar || random.Next(2) == 0)
                continue;
            var flags = new bool[rows];
            for (var row = 0; row < rows; row++)
                flags[row] = random.Next(5) != 0;
            validity[name] = MathBlockValue.BooleanVector(flags);
        }
        return validity;
    }

    // The unfused reference for an output's row validity: the boolean-vector.and@1 combination of the validity
    // inputs of the vector inputs that reach the output, in input node order, and then of the elementwise-valid.*
    // sibling of every elementwise.* form on the path to the output, in node order. An invalid validity input gives
    // its reason. When a form on the path is invalid as a whole, so is its sibling and the output itself; the
    // reference is then undefined and null.
    public static MathBlockValue? CombineValidity(
        MathBlockProgram program,
        string output,
        IReadOnlyDictionary<string, MathBlockValue> inputs,
        IReadOnlyDictionary<string, MathBlockValue> validity,
        int rows)
    {
        var reached = new SortedSet<int>();
        var pending = new Stack<int>();
        pending.Push(program.OutputNodeIndexes[output]);
        while (pending.Count > 0)
        {
            var node = program.PlanNodes[pending.Pop()];
            reached.Add(node.Index);
            foreach (var input in node.Inputs)
                pending.Push(input);
        }

        var and = MathBlockCatalog.Standard.Get("boolean-vector.and");
        MathBlockValue? combined = null;
        foreach (var index in reached)
        {
            var node = program.PlanNodes[index];
            if (node.Kind != MathBlockProgramNodeKind.Input || node.Type.Kind == MathBlockValueKind.Scalar)
                continue;
            if (!validity.TryGetValue(node.Name!, out var value))
                continue;
            combined = combined is { } previous ? and.Evaluate([previous, value]) : value;
        }
        if (combined is { IsValid: false })
            return combined;

        MathBlockValue[]? values = null;
        foreach (var index in reached)
        {
            var node = program.PlanNodes[index];
            if (node.OperationIdentity is not { } identity ||
                !identity.StartsWith(FormPrefix, StringComparison.Ordinal))
                continue;
            values ??= EvaluateNodes(program, inputs);
            var sibling = Operation(SiblingPrefix + identity[FormPrefix.Length..]);
            var flags = sibling.Evaluate([.. node.Inputs.Take(node.Inputs.Count - 1).Select(input => values[input])]);
            if (!flags.IsValid)
                return null;
            combined = combined is { } previous ? and.Evaluate([previous, flags]) : flags;
        }
        return combined ?? MathBlockValue.BooleanVector(new bool[rows].Select(_ => true));
    }

    private const string FormPrefix = "elementwise.";
    private const string SiblingPrefix = "elementwise-valid.";

    // Every node's unfused value, each operation evaluated on its inputs' values as MathBlocksCoreCLRWorker does.
    public static MathBlockValue[] EvaluateNodes(MathBlockProgram program, IReadOnlyDictionary<string, MathBlockValue> inputs)
    {
        var values = new MathBlockValue[program.PlanNodes.Count];
        foreach (var node in program.PlanNodes)
            values[node.Index] = node.Kind switch
            {
                MathBlockProgramNodeKind.Input => inputs[node.Name!],
                MathBlockProgramNodeKind.Constant => node.Value,
                _ => Operation(node.OperationIdentity!).Evaluate([.. node.Inputs.Select(input => values[input])])
            };
        return values;
    }

    // The registry instance of an operation identity such as vector.add@1 or elementwise.scalar.cosine@1.
    public static MathBlockOperation Operation(string identity)
    {
        var at = identity.LastIndexOf('@');
        var name = at < 0 ? identity : identity[..at];
        var version = at < 0 ? 1 : int.Parse(identity[(at + 1)..], System.Globalization.CultureInfo.InvariantCulture);
        return MathBlockCatalog.Standard.Get(name, version);
    }

    public static void AssertSameValue(MathBlockValue expected, MathBlockValue actual, string context)
    {
        Assert.True(expected.Type == actual.Type, $"{context}: type {actual.Type}, expected {expected.Type}.");
        Assert.True(
            expected.IsValid == actual.IsValid,
            $"{context}: valid {actual.IsValid} ({actual.InvalidReason}), expected {expected.IsValid} ({expected.InvalidReason}).");
        Assert.True(
            string.Equals(expected.InvalidReason, actual.InvalidReason, StringComparison.Ordinal),
            $"{context}: reason '{actual.InvalidReason}', expected '{expected.InvalidReason}'.");
        if (expected.IsValid)
            AssertSamePayload(expected, actual, context);
    }

    public static void AssertSamePayload(MathBlockValue expected, MathBlockValue actual, string context)
    {
        if (expected.Type.Kind == MathBlockValueKind.Vector)
        {
            var left = expected.AsVector();
            var right = actual.AsVector();
            Assert.True(left.Count == right.Count, $"{context}: {right.Count} rows, expected {left.Count}.");
            for (var row = 0; row < left.Count; row++)
                if (BitConverter.SingleToUInt32Bits(left[row]) != BitConverter.SingleToUInt32Bits(right[row]))
                    Assert.Fail($"{context} row {row}: {right[row]:R} (0x{BitConverter.DoubleToUInt64Bits(right[row]):x16}), expected {left[row]:R} (0x{BitConverter.DoubleToUInt64Bits(left[row]):x16}).");
        }
        else
        {
            var left = expected.AsBooleanVector();
            var right = actual.AsBooleanVector();
            Assert.True(left.Count == right.Count, $"{context}: {right.Count} rows, expected {left.Count}.");
            for (var row = 0; row < left.Count; row++)
                if (left[row] != right[row])
                    Assert.Fail($"{context} row {row}: {right[row]}, expected {left[row]}.");
        }
    }

    // Checks a fused result against the unfused program and the and@1 combination of the validity inputs and the
    // elementwise siblings. Returns the number of outputs whose row validity has no unfused reference.
    public static int AssertMatchesUnfused(
        MathBlockProgram program,
        IReadOnlyDictionary<string, MathBlockValue> inputs,
        IReadOnlyDictionary<string, MathBlockValue> validity,
        ReflectedFusedResult result,
        string context)
    {
        var expected = program.Evaluate(inputs);
        var rows = inputs.Values.Where(value => value.IsValid && value.Type.Kind is MathBlockValueKind.Vector or
                MathBlockValueKind.BooleanVector)
            .Select(value => value.Type.Kind == MathBlockValueKind.Vector
                ? value.AsVector().Count
                : value.AsBooleanVector().Count)
            .FirstOrDefault();
        Assert.Equal(expected.Count, result.Outputs.Count);
        var undefined = 0;
        foreach (var (name, value) in expected)
        {
            AssertSameValue(value, result.Outputs[name], $"{context} output {name}");
            if (CombineValidity(program, name, inputs, validity, rows) is { } reference)
            {
                AssertSameValue(reference, result.Validity[name], $"{context} validity {name}");
            }
            else
            {
                // A form on the path is invalid as a whole, so the output is too and its row validity has no
                // unfused reference; only its shape is checked.
                Assert.False(value.IsValid, $"{context} output {name}: valid, but a form on its path is invalid.");
                Assert.True(
                    result.Validity[name].Type == MathBlockType.BooleanVector(rows),
                    $"{context} validity {name}: type {result.Validity[name].Type}.");
                undefined++;
            }
        }
        return undefined;
    }

    private static int PickNode(Random random, List<int> nodes) =>
        random.Next(3) == 0 ? nodes[random.Next(nodes.Count)] : nodes[Math.Max(0, nodes.Count - 1 - random.Next(3))];

    private static float PickScalar(Random random) =>
        new[] { 2f, 0.5f, -1f, 3f, 0f, -0f, 5.28e-41f, 2.5f, 1f / 3f, -0.75f }[random.Next(10)];

    private static float PickValue(Random random, Regime regime) => regime switch
    {
        Regime.Benign => 0.5f + random.NextSingle() * 1.5f,
        Regime.Signed => random.Next(6) switch
        {
            0 => random.Next(2) == 0 ? 0f : -0f,
            1 => (random.Next(2) == 0 ? 1 : -1) * float.Epsilon * random.Next(1, 1000),
            2 => (random.Next(2) == 0 ? 1 : -1) * 1.1754943e-38f * random.NextSingle(),
            _ => random.NextSingle() * 6f - 3f
        },
        _ => random.Next(3) == 0
            ? AdversarialValues[random.Next(AdversarialValues.Length)]
            : random.NextSingle() * 4f - 2f
    };

    private static object? Invoke(MethodInfo method, object? instance, object?[]? arguments)
    {
        try
        {
            return method.Invoke(instance, arguments);
        }
        catch (TargetInvocationException exception) when (exception.InnerException is not null)
        {
            ExceptionDispatchInfo.Capture(exception.InnerException).Throw();
            throw;
        }
    }

    internal sealed class ReflectedFusedExpression
    {
        internal static int MaximumOperationNodes { get; } =
            (int)FusedExpressionType.GetField("MaximumOperationNodes", StaticFlags)!.GetRawConstantValue()!;

        internal static int MaximumVectorInputs { get; } =
            (int)FusedExpressionType.GetField("MaximumVectorInputs", StaticFlags)!.GetRawConstantValue()!;

        internal static int MaximumOutputs { get; } =
            (int)FusedExpressionType.GetField("MaximumOutputs", StaticFlags)!.GetRawConstantValue()!;

        internal ReflectedFusedExpression(object instance) => Instance = instance;

        internal object Instance { get; }

        internal MathBlockProgram Program => (MathBlockProgram)Invoke(FusedProgramGetter, Instance, null)!;

        internal string Fingerprint => (string)Invoke(FusedFingerprintGetter, Instance, null)!;

        internal IReadOnlyList<string> VectorInputNames => (IReadOnlyList<string>)Invoke(FusedVectorInputNamesGetter, Instance, null)!;

        internal IReadOnlyList<string> ScalarInputNames => (IReadOnlyList<string>)Invoke(FusedScalarInputNamesGetter, Instance, null)!;

        internal IReadOnlyList<string> OutputNames => (IReadOnlyList<string>)Invoke(FusedOutputNamesGetter, Instance, null)!;

        internal IReadOnlyList<int> MaskNodeIndexes => (IReadOnlyList<int>)Invoke(FusedMaskNodeIndexesGetter, Instance, null)!;

        internal string CudaFunctionName => (string)Invoke(FusedCudaFunctionNameGetter, Instance, null)!;

        internal string CudaKernelName => (string)Invoke(FusedCudaKernelNameGetter, Instance, null)!;

        internal string CudaSource => (string)Invoke(FusedCudaSourceGetter, Instance, null)!;

        internal static ReflectedFusedExpression Create(MathBlockProgram program) =>
            new(Invoke(FusedCreateMethod, null, [program])!);

        internal ReflectedFusedResult EvaluateCoreCLR(
            IReadOnlyDictionary<string, MathBlockValue> inputs,
            IReadOnlyDictionary<string, MathBlockValue>? validity = null) =>
            new(Invoke(FusedEvaluateCoreClrTwoArgMethod, Instance, [inputs, validity])!);

        internal ReflectedFusedResult EvaluateCoreCLR(
            IReadOnlyDictionary<string, MathBlockValue> inputs,
            IReadOnlyDictionary<string, MathBlockValue>? validity,
            MathBlockDomainOptions? domainOptions) =>
            new(Invoke(FusedEvaluateCoreClrThreeArgMethod, Instance, [inputs, validity, domainOptions])!);

        internal ReflectedFusedResult CreateCudaResult(
            IReadOnlyDictionary<string, MathBlockValue> inputs,
            IReadOnlyDictionary<string, MathBlockValue>? validity,
            IReadOnlyList<Array> outputs,
            IReadOnlyList<int[]> validityOutputs,
            ulong invalidMask) =>
            new(Invoke(FusedCreateCudaResultMethod, Instance, [inputs, validity, outputs, validityOutputs, invalidMask])!);
    }

    internal sealed class ReflectedFusedResult
    {
        internal ReflectedFusedResult(object instance) => Instance = instance;

        internal object Instance { get; }

        internal IReadOnlyDictionary<string, MathBlockValue> Outputs =>
            (IReadOnlyDictionary<string, MathBlockValue>)Invoke(ResultOutputsGetter, Instance, null)!;

        internal IReadOnlyDictionary<string, MathBlockValue> Validity =>
            (IReadOnlyDictionary<string, MathBlockValue>)Invoke(ResultValidityGetter, Instance, null)!;

        internal ulong InvalidMask => (ulong)Invoke(ResultInvalidMaskGetter, Instance, null)!;

        internal IReadOnlyDictionary<string, long> NonConvergedEvaluations
        {
            get => (IReadOnlyDictionary<string, long>)Invoke(ResultNonConvergedGetter, Instance, null)!;
            set => _ = Invoke(ResultNonConvergedSetter, Instance, [value]);
        }
    }
}
