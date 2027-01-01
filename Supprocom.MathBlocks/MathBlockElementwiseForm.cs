using System.Buffers;

namespace Supprocom.MathBlocks;

// One lift turns a scalar operation into its elementwise vector form. Each argument is a vector or a scalar; scalars
// are broadcast to every row and at least one argument is a vector. Every registered elementwise source executes
// through the row kernel of its source (arity 1, 2 or 3, default and non-default domain options, and
// invalid scalar arguments alike) with no per-row MathBlockValue evaluation fallback.
internal sealed class MathBlockElementwiseForm
{
    private readonly MathBlockOperation source;
    private MathBlockRowKernel? kernel;

    // The second of the at most three operands of an elementwise source.
    private const int SecondOperand = 1;


    internal MathBlockElementwiseForm(MathBlockOperation source)
    {
        this.source = source;
        FormTypeResolver = ResolveFormType;
        ValidityTypeResolver = ResolveValidityType;
    }

    internal MathBlockOperation Source => source;

    internal MathBlockTypeResolver FormTypeResolver { get; }

    internal MathBlockTypeResolver ValidityTypeResolver { get; }

    internal int FormArity => source.Arity + 1;

    // The signature of the form or of its validity sibling: the lifted operation's signature row embedded in a lift row.
    internal MathBlockTypeSignature? CreateSignature(string identity, bool validity)
    {
        if (source.TypeSignature is not { RuleKind: MathBlockTypeRuleKind.Composed } inner)
            return null;
        var operands = new List<MathBlockTypeOperand>(inner.Operands.Count + 1);
        foreach (var operand in inner.Operands)
        {
            var mask = operand.AcceptedKindMask;
            if (operand.Accepts(MathBlockValueKind.Scalar))
                mask |= MathBlockTypeOperand.KindBit(MathBlockValueKind.Vector);
            operands.Add(operand with { AcceptedKindMask = mask, IsConstant = false });
        }
        if (!validity)
            operands.Add(new MathBlockTypeOperand(MathBlockTypeOperand.KindBit(MathBlockValueKind.Scalar), MathBlockTypeOperand.AnyUnit, false));
        return new MathBlockTypeSignature(
            identity,
            MathBlockTypeRuleKind.ElementwiseForm,
            [validity ? 1 : 0, .. inner.ToRow()],
            operands);
    }

    internal int ValidityArity => source.Arity;

    // The unit of the source result for the given argument types, which the fill must carry.
    internal MathBlockUnit ResolveSourceUnit(IReadOnlyList<MathBlockType> types) =>
        ResolveSourceType(types, out _).Unit;

    private MathBlockType ResolveFormType(IReadOnlyList<MathBlockType> types)
    {
        var sourceType = ResolveSourceType(types, out var rows);
        var fill = types[source.Arity];
        MathBlockTypeRules.RequireKind(fill, MathBlockValueKind.Scalar);
        if (fill.Unit != sourceType.Unit)
            throw new InvalidOperationException("The fill unit must equal the elementwise result unit.");
        return MathBlockType.Vector(sourceType.Unit, rows);
    }

    private MathBlockType ResolveValidityType(IReadOnlyList<MathBlockType> types)
    {
        _ = ResolveSourceType(types, out var rows);
        return MathBlockType.BooleanVector(rows);
    }

    internal MathBlockValue EvaluateForm(IReadOnlyList<MathBlockValue> inputs) => EvaluateForm(inputs, MathBlockDomainContext.Default);

    internal MathBlockValue EvaluateForm(IReadOnlyList<MathBlockValue> inputs, MathBlockDomainContext domain)
    {
        var type = FormTypeResolver(MathBlockCollectionPrimitives.Map(inputs, input => input.Type));
        if (!TryResolveCount(inputs, type, out var count, out var invalid))
            return invalid;
        var values = new float[count];
        Run(inputs, count, inputs[source.Arity].AsScalar(), values, default, domain);
        return MathBlockValue.Vector(values, type.Unit, true);
    }

    internal MathBlockValue EvaluateValidity(IReadOnlyList<MathBlockValue> inputs) => EvaluateValidity(inputs, MathBlockDomainContext.Default);

    internal MathBlockValue EvaluateValidity(IReadOnlyList<MathBlockValue> inputs, MathBlockDomainContext domain)
    {
        var type = ValidityTypeResolver(MathBlockCollectionPrimitives.Map(inputs, input => input.Type));
        if (!TryResolveCount(inputs, type, out var count, out var invalid))
            return invalid;
        var valid = new bool[count];
        Run(inputs, count, 0f, default, valid, domain);
        return MathBlockValue.BooleanVector(valid, true);
    }

    // A vector argument stands for one scalar of its unit per row, so the source resolver sees the row types. Equal
    // lengths are checked per evaluation, and unequal lengths give an invalid result rather than a type error.
    private MathBlockType ResolveSourceType(IReadOnlyList<MathBlockType> types, out int rows)
    {
        var sourceTypes = new MathBlockType[source.Arity];
        rows = 0;
        var vectors = 0;
        var consistent = true;
        for (var index = 0; index < source.Arity; index++)
        {
            var type = types[index];
            if (type.Kind != MathBlockValueKind.Vector)
            {
                sourceTypes[index] = type;
                continue;
            }
            vectors++;
            if (type.Rows > 0)
            {
                if (rows == 0)
                    rows = type.Rows;
                else if (rows != type.Rows)
                    consistent = false;
            }
            sourceTypes[index] = MathBlockType.Scalar(type.Unit);
        }
        if (vectors == 0)
            throw new InvalidOperationException("An elementwise form needs at least one vector argument.");
        if (!consistent)
            rows = 0;
        var output = source.ResolveOutputType(sourceTypes);
        MathBlockTypeRules.RequireKind(output, MathBlockValueKind.Scalar);
        return output;
    }

    private bool TryResolveCount(
        IReadOnlyList<MathBlockValue> inputs,
        MathBlockType type,
        out int count,
        out MathBlockValue invalid)
    {
        count = -1;
        for (var index = 0; index < source.Arity; index++)
        {
            if (inputs[index].Type.Kind != MathBlockValueKind.Vector)
                continue;
            var length = inputs[index].AsVector().Count;
            if (count < 0)
            {
                count = length;
            }
            else if (count != length)
            {
                invalid = MathBlockValue.Invalid(type, "The elementwise vector lengths differ.");
                return false;
            }
        }
        invalid = default;
        return true;
    }

    // Single elementwise row path covering arity 1, 2 and 3, invalid scalar arguments and non-default
    // domain options alike without constructing per-row MathBlockValue arguments.
    private void Run(
        IReadOnlyList<MathBlockValue> inputs,
        int count,
        float fill,
        Span<float> values,
        Span<bool> valid,
        MathBlockDomainContext domain)
    {
        var rented = ArrayPool<MathBlockType>.Shared.Rent(source.Arity);
        try
        {
            RunRows(inputs, rented.AsSpan(0, source.Arity), count, fill, values, valid, domain);
        }
        finally
        {
            ArrayPool<MathBlockType>.Shared.Return(rented, clearArray: true);
        }
    }

    private void RunRows(
        IReadOnlyList<MathBlockValue> inputs,
        Span<MathBlockType> types,
        int count,
        float fill,
        Span<float> values,
        Span<bool> valid,
        MathBlockDomainContext domain)
    {
        var arity = source.Arity;
        MathBlockVector? v0 = null;
        MathBlockVector? v1 = null;
        MathBlockVector? v2 = null;
        var c0 = 0f;
        var c1 = 0f;
        var c2 = 0f;
        var anyInvalidScalar = false;

        for (var index = 0; index < arity; index++)
        {
            var input = inputs[index];
            if (input.Type.Kind == MathBlockValueKind.Vector)
            {
                if (!input.IsValid)
                {
                    anyInvalidScalar = true;
                }
                else
                {
                    var vec = input.AsVector();
                    if (index == 0) v0 = vec;
                    else if (index == SecondOperand) v1 = vec;
                    else v2 = vec;
                }

                types[index] = MathBlockType.Scalar(input.Type.Unit);
            }
            else
            {
                types[index] = input.Type;
                if (!input.IsValid || input.Type.Kind != MathBlockValueKind.Scalar)
                {
                    anyInvalidScalar = true;
                }
                else
                {
                    var scalar = input.AsScalar();
                    if (index == 0) c0 = scalar;
                    else if (index == SecondOperand) c1 = scalar;
                    else c2 = scalar;
                }
            }
        }

        MathBlockType[] resolvedTypes = [.. types];
        var outputType = source.ResolveOutputType(resolvedTypes);
        if (!outputType.Accepts(MathBlockType.Scalar(outputType.Unit)))
        {
            if (count > 0)
            {
                throw new InvalidOperationException(
                    $"Operation '{source.Identity}' returned '{MathBlockType.Scalar(outputType.Unit)}', but its declared type is '{outputType}'.");
            }

            return;
        }

        // UGG override: UGG3105
        // Why: the vector inputs have no rows, so there are no output elements to compute or write.
        if (count <= 0)
            return;

        if (anyInvalidScalar)
        {
            if (!values.IsEmpty)
                values[..count].Fill(fill);
            if (!valid.IsEmpty)
                valid[..count].Clear();
            return;
        }

        kernel ??= MathBlockRowKernels.For(source);
        kernel(new MathBlockRowBlock
        {
            First = Argument(v0, c0),
            Second = Argument(v1, c1),
            Third = Argument(v2, c2),
            Fill = fill,
            Numbers = values,
            Flags = valid,
            Domain = domain
        });
    }

    private static MathBlockRowArgument Argument(MathBlockVector? vector, float number) =>
        vector is null ? new MathBlockRowArgument(number) : new MathBlockRowArgument(vector.Span);

    // One row: the source operation's own CoreCLR evaluation on the row's scalar arguments. Kept for fused-expression
    // row evaluation and row-reference tests.
    internal bool EvaluateRow(MathBlockValue[] rowInputs, out float value) => EvaluateRow(rowInputs, out value, MathBlockDomainContext.Default);

    internal bool EvaluateRow(MathBlockValue[] rowInputs, out float value, MathBlockDomainContext domain)
    {
        var result = source.Evaluate(rowInputs, domain);
        value = result.IsValid ? result.AsScalar() : 0f;
        return result.IsValid;
    }
}
