namespace Supprocom.MathBlocks;

// The value and the validity form of sequence.lead and sequence.lag share this one core. The inputs are the series x, its
// per-row availability, the counts of contiguous steps before each row, the offset k and, for the value form, the fill.
// The whole call is invalid when the lengths differ, when k is not an integer of at least 1, or when a count is not a
// non-negative integer. Otherwise every row is either available (the shifted value and true) or unavailable (the fill and false).
internal static class MathBlockSequenceShift
{
    // UGG override: UGG7001
    // Why: the fill value of the operation's own sample case, test data and no bound.
    private const float SampleFill = -1f;

    internal static MathBlockOperation Create(string identifier, bool lead, bool validity, MathBlockCausalityInfo causality)
    {
        MathBlockTypeResolver resolver = types => ResolveType(types, validity);
        var sample = CreateSample(validity);
        var operation = MathBlockOperationFactory.Create(
            identifier,
            sample.Length,
            resolver,
            inputs => MathBlockSpanKernels.EvaluateValue($"{identifier}@1", resolver, inputs, MathBlockDomainOptions.Default),
            sample,
            CreateExpected(lead, validity),
            2e-6f,
            64,
            causality);
        return operation;
    }

    // The sample: a series of three chained rows, a gap, one row with unavailable x, a series start and a tail.
    private static MathBlockValue[] CreateSample(bool validity)
    {
        var inputs = new List<MathBlockValue>
        {
            MathBlockValue.Vector([10f, 20f, 30f, 40f, 50f, 60f]),
            MathBlockValue.BooleanVector([true, true, false, true, false, true]),
            MathBlockValue.Vector([0f, 1f, 2f, 0f, 1f, 2f]),
            MathBlockValue.Scalar(1f)
        };
        if (!validity)
            inputs.Add(MathBlockValue.Scalar(SampleFill));
        return [.. inputs];
    }

    private static MathBlockValue CreateExpected(bool lead, bool validity)
    {
        if (lead)
        {
            return validity
                ? MathBlockValue.BooleanVector([true, false, false, false, true, false])
                : MathBlockValue.Vector([20f, SampleFill, SampleFill, SampleFill, 60f, SampleFill]);
        }
        return validity
            ? MathBlockValue.BooleanVector([false, true, true, false, true, false])
            : MathBlockValue.Vector([SampleFill, 10f, 20f, SampleFill, 40f, SampleFill]);
    }

    private static MathBlockType ResolveType(IReadOnlyList<MathBlockType> types, bool validity)
    {
        MathBlockTypeRules.RequireKind(types[0], MathBlockValueKind.Vector);
        MathBlockTypeRules.RequireKind(types[1], MathBlockValueKind.BooleanVector);
        MathBlockTypeRules.RequireKind(types[2], MathBlockValueKind.Vector);
        MathBlockTypeRules.RequireDimensionless(types[2]);
        MathBlockTypeRules.RequireKind(types[3], MathBlockValueKind.Scalar);
        MathBlockTypeRules.RequireDimensionless(types[3]);
        if (validity)
            return MathBlockType.BooleanVector(types[0].Rows);
        MathBlockTypeRules.RequireKind(types[4], MathBlockValueKind.Scalar);
        if (types[4].Unit != types[0].Unit)
            throw new InvalidOperationException("The fill unit must equal the series unit.");
        return MathBlockType.Vector(types[0].Unit, types[0].Rows);
    }
}
