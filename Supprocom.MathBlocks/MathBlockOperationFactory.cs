namespace Supprocom.MathBlocks;

// Builds the operations of the catalog. An operation takes as many inputs as its reference case has.
internal static class MathBlockOperationFactory
{
    // UGG override: UGG7001
    // Why: the version is a part of an operation's identity, and every operation begins with this one.
    internal const int FirstVersion = 1;

    // UGG override: UGG7002
    // Why: tolerance is the default of a regression case whose operation states none, and every caller can pass its own.
    public static MathBlockOperation Create(
        string identifier,
        MathBlockTypeResolver typeResolver,
        MathBlockEvaluator evaluator,
        IReadOnlyList<MathBlockValue> sampleInputs,
        MathBlockValue sampleOutput,
        float tolerance = 1e-5f,
        int performanceIterations = 64,
        MathBlockCausalityInfo? causality = null) =>
        Create(identifier, typeResolver, (inputs, _, _) => evaluator(inputs), sampleInputs, sampleOutput, tolerance, performanceIterations, causality);

    // UGG override: UGG7002
    // Why: tolerance is the default of a regression case whose operation states none, and every caller can pass its own.
    public static MathBlockOperation Create(
        string identifier,
        MathBlockTypeResolver typeResolver,
        MathBlockResolvedEvaluator evaluator,
        IReadOnlyList<MathBlockValue> sampleInputs,
        MathBlockValue sampleOutput,
        float tolerance = 1e-5f,
        int performanceIterations = 64,
        MathBlockCausalityInfo? causality = null) =>
        CreateVersioned(identifier, FirstVersion, typeResolver, evaluator, sampleInputs, sampleOutput, tolerance, performanceIterations, causality);

    /// <summary>Creates an operation whose one implementation is its span kernel.</summary>
    // UGG override: UGG7002
    // Why: tolerance is the default of a regression case whose operation states none, and every caller can pass its own.
    public static MathBlockOperation CreateKernel(
        string identifier,
        MathBlockTypeResolver typeResolver,
        IReadOnlyList<MathBlockValue> sampleInputs,
        MathBlockValue sampleOutput,
        float tolerance = 1e-5f,
        int performanceIterations = 64,
        MathBlockCausalityInfo? causality = null) =>
        Create(identifier, typeResolver, MathBlockSpanKernels.ValueEvaluator($"{identifier}@1"), sampleInputs, sampleOutput, tolerance, performanceIterations, causality);

    // UGG override: UGG7002
    // Why: tolerance is the default of a regression case whose operation states none, and every caller can pass its own.
    internal static MathBlockOperation CreateVersioned(
        string identifier,
        int version,
        MathBlockTypeResolver typeResolver,
        MathBlockResolvedEvaluator evaluator,
        IReadOnlyList<MathBlockValue> sampleInputs,
        MathBlockValue sampleOutput,
        float tolerance = 1e-5f,
        int performanceIterations = 64,
        MathBlockCausalityInfo? causality = null) =>
        new(
            identifier,
            version,
            sampleInputs.Count,
            typeResolver,
            evaluator,
            [new MathBlockRegressionCase("reference", sampleInputs, sampleOutput, tolerance)],
            new MathBlockPerformanceCase(sampleInputs, performanceIterations),
            causality ?? MathBlockFeatureIndex.ResolveCausality($"{identifier}@{version}"));

    // UGG override: UGG7002
    // Why: tolerance is the default of a regression case whose operation states none, and every caller can pass its own.
    public static MathBlockOperation ScalarUnary(
        string identifier,
        Func<float, float> function,
        float sample,
        float expected,
        MathBlockTypeResolver? resolver = null,
        float tolerance = 1e-5f)
    {
        var operation = Create(
            identifier,
            resolver ?? (types => MathBlockTypeRules.Unary(types, MathBlockValueKind.Scalar)),
            (inputs, outputType, _) => MathBlockValue.Scalar(function(inputs[0].AsScalar()), outputType.Unit),
            [MathBlockValue.Scalar(sample)],
            MathBlockValue.Scalar(expected),
            tolerance,
            512);
        operation.UnaryKernel = function;
        return operation;
    }

    // UGG override: UGG7002
    // Why: tolerance is the default of a regression case whose operation states none, and every caller can pass its own.
    public static MathBlockOperation ScalarBinary(
        string identifier,
        Func<float, float, float> function,
        float left,
        float right,
        float expected,
        MathBlockTypeResolver resolver,
        float tolerance = 1e-5f)
    {
        var operation = Create(
            identifier,
            resolver,
            (inputs, outputType, _) => MathBlockValue.Scalar(function(inputs[0].AsScalar(), inputs[1].AsScalar()), outputType.Unit),
            [MathBlockValue.Scalar(left), MathBlockValue.Scalar(right)],
            MathBlockValue.Scalar(expected),
            tolerance,
            512);
        operation.BinaryKernel = function;
        return operation;
    }

    public static MathBlockOperation ScalarComparison(
        string identifier,
        Func<float, float, bool> function,
        float left,
        float right,
        bool expected) =>
        Create(
            identifier,
            MathBlockTypeRules.Comparison,
            inputs => MathBlockValue.Boolean(function(inputs[0].AsScalar(), inputs[1].AsScalar())),
            [MathBlockValue.Scalar(left), MathBlockValue.Scalar(right)],
            MathBlockValue.Boolean(expected),
            performanceIterations: 512);

    // An invalid result carries the type the operation declares for these inputs, so the declared-type check in
    // MathBlockOperation.Evaluate accepts it. A bare kind such as MathBlockType.Vector() has no length, and is
    // rejected whenever the declared type knows the length.
    public static MathBlockValue Invalid(
        MathBlockTypeResolver resolver,
        IReadOnlyList<MathBlockValue> inputs,
        string reason) =>
        MathBlockValue.Invalid(resolver(MathBlockCollectionPrimitives.Map(inputs, input => input.Type)), reason);

    // A point-set graph whose edge weights overflowed is an invalid result of the declared type, not a graph that
    // fails validation. Input 0 is the point set: it gives the vertex count and the unit.
    public static MathBlockValue Graph(
        IReadOnlyList<MathBlockGraphEdge> edges,
        MathBlockTypeResolver resolver,
        IReadOnlyList<MathBlockValue> inputs)
    {
        for (var index = 0; index < edges.Count; index++)
            if (!Math.IsFinite(edges[index].Weight))
                return Invalid(resolver, inputs, "An edge weight is not finite.");
        return MathBlockValue.Graph(new MathBlockGraph(inputs[0].AsPointSet().Count, edges), inputs[0].Type.Unit);
    }
}
