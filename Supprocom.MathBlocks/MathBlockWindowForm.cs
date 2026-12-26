namespace Supprocom.MathBlocks;

// Trailing-window form over a series operation. Every registered window.* and window-accurate.* form carries a direct
// MathBlockWindowKernel that computes its rows into spans; WithoutKernel() keeps the unaccelerated direct lift solely
// as the test oracle behind WindowMathBlocks.CreateDirectReference.
internal sealed class MathBlockWindowForm
{
    private readonly MathBlockOperation source;
    private readonly MathBlockWindowLift lift;
    private readonly bool[] series;
    private readonly MathBlockWindowKernel? kernel;

    internal MathBlockWindowForm(
        MathBlockOperation source,
        MathBlockWindowLift lift,
        bool[] series,
        MathBlockWindowKernel? kernel)
    {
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

    internal MathBlockWindowLift Lift => lift;

    internal bool IsSeries(int index) => series[index];

    internal MathBlockWindowKernel? Kernel => kernel;

    // The same form evaluated by the direct lift, kept as the reference for the kernels.
    internal MathBlockWindowForm WithoutKernel() => new(source, lift, series, null);

    // The call-local copy of the inputs that the kernels read as a list, kept per thread and cleared after each call, so
    // the span path does not allocate an array of the inputs.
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
        var activeKernel = kernel ?? throw new InvalidOperationException($"Window source '{source.Identity}' has no span kernel.");
        if (!TryResolveExtent(inputs, out var count, out var width))
            return new MathBlockEvaluation(false, 0, context.NonConverged);
        var fill = validityForm ? 0f : inputs[source.Arity + 1].AsScalar();
        MathBlockSpanKernels.RequireLength(output, count);
        // UGG override: UGG4002
        // Why: the validity form writes one flag byte per row into the output memory, which is read back as flags.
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
            var prepared = activeKernel.Prepare(buffer);
            activeKernel.Run(prepared, buffer, count, width, fill, values, flags);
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
        MathBlockGuard.RequireDimensionlessScalar(types[source.Arity]);
        var fill = types[source.Arity + 1];
        MathBlockTypeRules.RequireKind(fill, MathBlockValueKind.Scalar);
        if (fill.Unit != sourceType.Unit)
            throw new InvalidOperationException("The fill unit must equal the window result unit.");
        return MathBlockType.Vector(sourceType.Unit, rows);
    }

    private MathBlockType ResolveValidityType(IReadOnlyList<MathBlockType> types)
    {
        _ = ResolveSourceType(types, out var rows);
        MathBlockGuard.RequireDimensionlessScalar(types[source.Arity]);
        return MathBlockType.BooleanVector(rows);
    }

    internal MathBlockValue EvaluateForm(IReadOnlyList<MathBlockValue> inputs) => EvaluateForm(inputs, null, null);

    internal MathBlockValue EvaluateValidity(IReadOnlyList<MathBlockValue> inputs) => EvaluateValidity(inputs, null);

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
        Run(inputs, count, width, inputs[source.Arity + 1].AsScalar(), values, valid, preparation);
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
        Run(inputs, count, width, 0f, null, valid, preparation);
        return MathBlockValue.BooleanVector(valid, true);
    }

    internal MathBlockUnit ResolveResultUnit(IReadOnlyList<MathBlockType> sourceTypes) =>
        ResolveSourceType(sourceTypes, out _).Unit;

    [ThreadStatic]
    private static MathBlockType[][]? sourceTypeBuffers;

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

    private void Run(
        IReadOnlyList<MathBlockValue> inputs,
        int count,
        int width,
        float fill,
        float[]? values,
        bool[]? valid,
        MathBlockWindowPreparation? preparation)
    {
        if (kernel is not null)
        {
            var prepared = preparation is null ? kernel.Prepare(inputs) : preparation.Get(kernel, inputs);
            kernel.Run(prepared, inputs, count, width, fill, values, valid);
            return;
        }

        var windowInputs = new MathBlockValue[source.Arity];
        var windowTypes = new MathBlockType[source.Arity];
        var vectors = new MathBlockVector?[source.Arity];
        var booleanVectors = new MathBlockBooleanVector?[source.Arity];
        var vectorBuffers = new float[]?[source.Arity];
        var booleanBuffers = new bool[]?[source.Arity];
        var allInputsValid = true;
        for (var index = 0; index < source.Arity; index++)
        {
            if (!series[index])
            {
                windowInputs[index] = inputs[index];
            }
            else if (inputs[index].Type.Kind == MathBlockValueKind.Vector)
            {
                vectors[index] = inputs[index].AsVector();
                var buffer = new float[width];
                vectorBuffers[index] = buffer;
                windowInputs[index] = MathBlockValue.Vector(buffer, inputs[index].Type.Unit, true);
            }
            else
            {
                booleanVectors[index] = inputs[index].AsBooleanVector();
                var buffer = new bool[width];
                booleanBuffers[index] = buffer;
                windowInputs[index] = MathBlockValue.BooleanVector(buffer, true);
            }
            windowTypes[index] = windowInputs[index].Type;
            if (!windowInputs[index].IsValid)
                allInputsValid = false;
        }

        var outputType = source.ResolveOutputType(windowTypes);
        if (values is not null)
            for (var row = 0; row < width - 1; row++)
                values[row] = fill;
        if (!allInputsValid)
        {
            if (valid is not null)
                for (var row = width - 1; row < count; row++)
                    valid[row] = false;
            if (values is not null)
                for (var row = width - 1; row < count; row++)
                    values[row] = fill;
            return;
        }

        for (var end = width - 1; end < count; end++)
        {
            var start = end - width + 1;
            for (var index = 0; index < source.Arity; index++)
            {
                if (vectors[index] is { } vector)
                    vector.Span.Slice(start, width).CopyTo(vectorBuffers[index]);
                else if (booleanVectors[index] is { } booleanVector)
                    booleanVector.Span.Slice(start, width).CopyTo(booleanBuffers[index]);
            }
            var result = source.EvaluateResolvedValid(windowInputs, outputType);
            if (valid is not null)
                valid[end] = result.IsValid;
            if (values is not null)
            {
                values[end] = !result.IsValid
                    ? fill
                    : lift == MathBlockWindowLift.Scalar
                        ? result.AsScalar()
                        : result.AsVector()[width - 1];
            }
        }
    }
}
