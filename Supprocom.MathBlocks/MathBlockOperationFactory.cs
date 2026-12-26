namespace Supprocom.MathBlocks;

internal static class MathBlockOperationFactory
{
    public static MathBlockOperation Create(
        string identifier,
        int arity,
        MathBlockTypeResolver typeResolver,
        MathBlockEvaluator evaluator,
        IReadOnlyList<MathBlockValue> sampleInputs,
        MathBlockValue sampleOutput,
        // UGG override: UGG7002
        // Why: this is the tolerance of a regression case whose operation states none, and every caller can pass its own.
        float tolerance = 1e-5f,
        // UGG override: UGG7002
        // Why: the iteration count of a performance case whose operation states none, and every caller can pass its own.
        int performanceIterations = 64,
        MathBlockCausalityInfo? causality = null) =>
        CreateVersioned(
            identifier,
            1,
            arity,
            typeResolver,
            evaluator,
            sampleInputs,
            sampleOutput,
            tolerance,
            performanceIterations,
            causality);

    internal static MathBlockOperation CreateVersioned(
        string identifier,
        int version,
        int arity,
        MathBlockTypeResolver typeResolver,
        MathBlockEvaluator evaluator,
        IReadOnlyList<MathBlockValue> sampleInputs,
        MathBlockValue sampleOutput,
        // UGG override: UGG7002
        // Why: this is the tolerance of a regression case whose operation states none, and every caller can pass its own.
        float tolerance = 1e-5f,
        // UGG override: UGG7002
        // Why: the iteration count of a performance case whose operation states none, and every caller can pass its own.
        int performanceIterations = 64,
        MathBlockCausalityInfo? causality = null) =>
        new(
            identifier,
            version,
            arity,
            typeResolver,
            evaluator,
            [new MathBlockRegressionCase("reference", sampleInputs, sampleOutput, tolerance)],
            new MathBlockPerformanceCase(sampleInputs, performanceIterations),
            causality ?? MathBlockCausalityIndex.Resolve($"{identifier}@{version}"));

    // As Create, for an evaluator that reads domain options. Evaluate(inputs) runs it under the default context.
    public static MathBlockOperation CreateDomain(
        string identifier,
        int arity,
        MathBlockTypeResolver typeResolver,
        MathBlockDomainEvaluator evaluator,
        IReadOnlyList<MathBlockValue> sampleInputs,
        MathBlockValue sampleOutput,
        // UGG override: UGG7002
        // Why: this is the tolerance of a regression case whose operation states none, and every caller can pass its own.
        float tolerance = 1e-5f,
        // UGG override: UGG7002
        // Why: the iteration count of a performance case whose operation states none, and every caller can pass its own.
        int performanceIterations = 64,
        MathBlockCausalityInfo? causality = null)
    {
        var operation = Create(
            identifier,
            arity,
            typeResolver,
            inputs => evaluator(inputs, MathBlockDomainContext.Default),
            sampleInputs,
            sampleOutput,
            tolerance,
            performanceIterations,
            causality);
        operation.DomainEvaluator = evaluator;
        return operation;
    }

    public static MathBlockOperation ScalarUnary(
        string identifier,
        Func<float, float> function,
        float sample,
        float expected,
        MathBlockTypeResolver? resolver = null,
        // UGG override: UGG7002
        // Why: this is the tolerance of a regression case whose operation states none, and every caller can pass its own.
        float tolerance = 1e-5f)
    {
        var operation = Create(
            identifier,
            1,
            resolver ?? (types => MathBlockTypeRules.Unary(types, MathBlockValueKind.Scalar)),
            inputs =>
            {
                var outputType = (resolver ?? (types => MathBlockTypeRules.Unary(types, MathBlockValueKind.Scalar)))(
                    MathBlockCollectionPrimitives.Map(inputs, input => input.Type));
                return MathBlockValue.Scalar(function(inputs[0].AsScalar()), outputType.Unit);
            },
            [MathBlockValue.Scalar(sample)],
            MathBlockValue.Scalar(expected),
            tolerance,
            512);
        operation.UnaryKernel = function;
        return operation;
    }

    public static MathBlockOperation ScalarBinary(
        string identifier,
        Func<float, float, float> function,
        float left,
        float right,
        float expected,
        MathBlockTypeResolver resolver,
        // UGG override: UGG7002
        // Why: this is the tolerance of a regression case whose operation states none, and every caller can pass its own.
        float tolerance = 1e-5f)
    {
        var operation = Create(
            identifier,
            2,
            resolver,
            inputs =>
            {
                var outputType = resolver(MathBlockCollectionPrimitives.Map(inputs, input => input.Type));
                return MathBlockValue.Scalar(function(inputs[0].AsScalar(), inputs[1].AsScalar()), outputType.Unit);
            },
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
            2,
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
