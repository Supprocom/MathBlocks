namespace Supprocom.MathBlocks;

// Trailing-window form over a series operation. Every registered window.* and window-accurate.* form carries a direct
// MathBlockWindowKernel that computes its rows into spans; the type, length, width and fill rules match the lifted
// source contract, and warm-up or uncomputed rows receive the fill value (with validity flag false).
internal sealed class MathBlockWindowForm
{
    private readonly MathBlockOperation source;
    private readonly MathBlockWindowLift lift;
    private readonly bool[] series;
    private readonly MathBlockWindowKernel kernel;

    internal MathBlockWindowForm(
        MathBlockOperation source,
        MathBlockWindowLift lift,
        bool[] series,
        MathBlockWindowKernel kernel)
    {
        ArgumentNullException.ThrowIfNull(kernel);
        if (series.Length != source.Arity)
            throw new ArgumentException("The window series map must cover every source input.", nameof(series));
        this.source = source;
        this.lift = lift;
        this.series = series;
        this.kernel = kernel;
        FormTypeResolver = ResolveFormType;
        ValidityTypeResolver = ResolveValidityType;
    }

    internal MathBlockOperation Source => source;

    internal MathBlockWindowKernel Kernel => kernel;

    // The call-local copy of the inputs that the kernels read as a list, kept per thread and cleared after each call, so
    // the span path does not allocate an array of the inputs. One buffer per input count, which no more than a form has.
    [ThreadStatic]
    private static MathBlockValue[][]? listBuffers;

    // Computes the rows of the form (or of its validity sibling) into a caller-owned span, with the kernel's own row code,
    // so the rows are those of EvaluateForm and EvaluateValidity.
    internal MathBlockEvaluation RunInto(
        ReadOnlySpan<MathBlockValue> inputs,
        bool validityForm,
        Span<float> output,
        MathBlockDomainContext context)
    {
        if (!TryResolveExtent(inputs, out var count, out var width))
            return new MathBlockEvaluation(false, 0, context.NonConverged);
        var fill = validityForm ? 0f : inputs[source.Arity + 1].AsScalar();
        MathBlockSpanKernels.RequireLength(output, count);
        // The sibling's flags are written into the first count bytes of the float span, then widened to 1 and 0 from the
        // last row down: float row r covers bytes 4r .. 4r + 3, which are above every flag byte below r still to be read.
        var flags = validityForm ? System.Runtime.InteropServices.MemoryMarshal.Cast<float, bool>(output)[..count] : default;
        var values = validityForm ? default : output[..count];
        var list = listBuffers ??= new MathBlockValue[8][];
        MathBlockValue[] buffer;
        if (inputs.Length < list.Length && list[inputs.Length] is { } cached)
        {
            list[inputs.Length] = null!;
            buffer = cached;
        }
        else
        {
            buffer = new MathBlockValue[inputs.Length];
        }

        inputs.CopyTo(buffer);
        try
        {
            var prepared = kernel.Prepare(buffer);
            kernel.Run(prepared, buffer, count, width, fill, values, flags);
        }
        finally
        {
            for (var index = 0; index < buffer.Length; index++)
                buffer[index] = default;
            if (inputs.Length < list.Length)
                list[inputs.Length] = buffer;
        }

        if (validityForm)
        {
            for (var row = count - 1; row >= 0; row--)
                output[row] = flags[row] ? 1f : 0f;
        }

        return new MathBlockEvaluation(true, count, context.NonConverged);
    }

    // TryResolveExtent on a span of valid inputs: the common series length and the width, or false for the two invalid
    // results of the form (lengths that differ, and a width beyond the length).
    private bool TryResolveExtent(ReadOnlySpan<MathBlockValue> inputs, out int count, out int width)
    {
        count = -1;
        width = 0;
        for (var index = 0; index < source.Arity; index++)
        {
            if (!series[index])
                continue;
            var length = inputs[index].Type.Kind == MathBlockValueKind.Vector
                ? inputs[index].AsVector().Count
                : inputs[index].AsBooleanVector().Count;
            if (count < 0)
                count = length;
            else if (count != length)
                return false;
        }

        width = VectorMathBlocks.RequirePositiveInteger(inputs[source.Arity].AsScalar());
        return width <= count;
    }

    internal int SourceArity => source.Arity;

    internal MathBlockTypeResolver FormTypeResolver { get; }

    internal MathBlockTypeResolver ValidityTypeResolver { get; }

    internal int FormArity => source.Arity + 2;

    // The signature of the form or of its validity sibling: the lifted operation's signature row embedded in a lift row.
    internal MathBlockTypeSignature? CreateSignature(string identity, bool validity)
    {
        if (source.TypeSignature is not { RuleKind: MathBlockTypeRuleKind.Composed } inner)
            return null;
        var seriesKinds = MathBlockTypeOperand.KindBit(MathBlockValueKind.Vector) |
            MathBlockTypeOperand.KindBit(MathBlockValueKind.BooleanVector);
        var operands = new List<MathBlockTypeOperand>(inner.Operands.Count + 2);
        var seriesMask = 0;
        for (var index = 0; index < inner.Operands.Count; index++)
        {
            var operand = inner.Operands[index];
            if (series[index])
            {
                seriesMask |= 1 << index;
                operand = operand with { AcceptedKindMask = operand.AcceptedKindMask & seriesKinds };
            }
            operands.Add(operand with { IsConstant = false });
        }
        operands.Add(new MathBlockTypeOperand(
            MathBlockTypeOperand.KindBit(MathBlockValueKind.Scalar), MathBlockTypeOperand.DimensionlessUnit, true));
        if (!validity)
            operands.Add(new MathBlockTypeOperand(MathBlockTypeOperand.KindBit(MathBlockValueKind.Scalar), MathBlockTypeOperand.AnyUnit, false));
        return new MathBlockTypeSignature(
            identity,
            MathBlockTypeRuleKind.WindowForm,
            [validity ? 1 : 0, lift == MathBlockWindowLift.LastRow ? 1 : 0, seriesMask, .. inner.ToRow()],
            operands);
    }

    internal int ValidityArity => source.Arity + 1;

    private MathBlockType ResolveFormType(IReadOnlyList<MathBlockType> types)
    {
        var sourceType = ResolveSourceType(types, out var rows);
        RequireWidthType(types[source.Arity]);
        var fill = types[source.Arity + 1];
        MathBlockTypeRules.RequireKind(fill, MathBlockValueKind.Scalar);
        if (fill.Unit != sourceType.Unit)
            throw new InvalidOperationException("The fill unit must equal the window result unit.");
        return MathBlockType.Vector(sourceType.Unit, rows);
    }

    private MathBlockType ResolveValidityType(IReadOnlyList<MathBlockType> types)
    {
        _ = ResolveSourceType(types, out var rows);
        RequireWidthType(types[source.Arity]);
        return MathBlockType.BooleanVector(rows);
    }

    internal MathBlockValue EvaluateForm(IReadOnlyList<MathBlockValue> inputs) => EvaluateForm(inputs, null, null);

    internal MathBlockValue EvaluateValidity(IReadOnlyList<MathBlockValue> inputs) => EvaluateValidity(inputs, null);

    // With a capture, the same pass also computes the validity rows and leaves them in the capture.
    internal MathBlockValue EvaluateForm(
        IReadOnlyList<MathBlockValue> inputs,
        MathBlockWindowPreparation? preparation,
        MathBlockWindowValidityCapture? capture)
    {
        var type = FormTypeResolver(MathBlockCollectionPrimitives.Map(inputs, input => input.Type));
        if (!TryResolveExtent(inputs, type, out var count, out var width, out var invalid))
            return invalid;
        var values = new float[count];
        var valid = capture is null ? null : new bool[count];
        var prepared = preparation is null ? kernel.Prepare(inputs) : preparation.Get(kernel, inputs);
        kernel.Run(prepared, inputs, count, width, inputs[source.Arity + 1].AsScalar(), values, valid);
        if (capture is not null)
            capture.Valid = valid;
        return MathBlockValue.Vector(values, type.Unit, true);
    }

    internal MathBlockValue EvaluateValidity(
        IReadOnlyList<MathBlockValue> inputs,
        MathBlockWindowPreparation? preparation)
    {
        var type = ValidityTypeResolver(MathBlockCollectionPrimitives.Map(inputs, input => input.Type));
        if (!TryResolveExtent(inputs, type, out var count, out var width, out var invalid))
            return invalid;
        var valid = new bool[count];
        var prepared = preparation is null ? kernel.Prepare(inputs) : preparation.Get(kernel, inputs);
        kernel.Run(prepared, inputs, count, width, 0f, default, valid);
        return MathBlockValue.BooleanVector(valid, true);
    }

    // The unit of one window's result for the given series and parameter types.
    internal MathBlockUnit ResolveResultUnit(IReadOnlyList<MathBlockType> sourceTypes) =>
        ResolveSourceType(sourceTypes, out _).Unit;

    [ThreadStatic]
    private static MathBlockType[][]? sourceTypeBuffers;

    // The source resolver sees shapeless series types, so equal-length checks happen per evaluation and unequal
    // lengths give an invalid result rather than a type error.
    private MathBlockType ResolveSourceType(IReadOnlyList<MathBlockType> types, out int rows)
    {
        var buffers = sourceTypeBuffers ??= new MathBlockType[8][];
        MathBlockType[] sourceTypes;
        if (source.Arity < buffers.Length && buffers[source.Arity] is { } cached)
        {
            buffers[source.Arity] = null!;
            sourceTypes = cached;
        }
        else
        {
            sourceTypes = new MathBlockType[source.Arity];
        }

        rows = 0;
        var consistent = true;
        try
        {
            for (var index = 0; index < source.Arity; index++)
            {
                var type = types[index];
                if (!series[index])
                {
                    sourceTypes[index] = type;
                    continue;
                }
                if (type.Kind is not (MathBlockValueKind.Vector or MathBlockValueKind.BooleanVector))
                    throw new InvalidOperationException($"Expected a series input, but found '{type.Kind}'.");
                if (type.Rows > 0)
                {
                    if (rows == 0)
                        rows = type.Rows;
                    else if (rows != type.Rows)
                        consistent = false;
                }
                sourceTypes[index] = new MathBlockType(type.Kind, type.Unit);
            }
            if (!consistent)
                rows = 0;
            var output = source.ResolveOutputType(sourceTypes);
            MathBlockTypeRules.RequireKind(
                output,
                lift == MathBlockWindowLift.Scalar ? MathBlockValueKind.Scalar : MathBlockValueKind.Vector);
            return output;
        }
        finally
        {
            for (var index = 0; index < sourceTypes.Length; index++)
                sourceTypes[index] = default;
            if (source.Arity < buffers.Length)
                buffers[source.Arity] = sourceTypes;
        }
    }

    private static void RequireWidthType(MathBlockType type)
    {
        MathBlockTypeRules.RequireKind(type, MathBlockValueKind.Scalar);
        MathBlockTypeRules.RequireDimensionless(type);
    }

    private bool TryResolveExtent(
        IReadOnlyList<MathBlockValue> inputs,
        MathBlockType type,
        out int count,
        out int width,
        out MathBlockValue invalid)
    {
        count = -1;
        for (var index = 0; index < source.Arity; index++)
        {
            if (!series[index])
                continue;
            var length = inputs[index].Type.Kind == MathBlockValueKind.Vector
                ? inputs[index].AsVector().Count
                : inputs[index].AsBooleanVector().Count;
            if (count < 0)
            {
                count = length;
            }
            else if (count != length)
            {
                width = 0;
                invalid = MathBlockValue.Invalid(type, "The window series lengths differ.");
                return false;
            }
        }
        width = VectorMathBlocks.RequirePositiveInteger(inputs[source.Arity].AsScalar());
        if (width > count)
        {
            invalid = MathBlockValue.Invalid(type, "The width is outside the sequence domain.");
            return false;
        }
        invalid = default;
        return true;
    }
}
