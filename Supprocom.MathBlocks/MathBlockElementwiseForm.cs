using System.Buffers;
using System.Runtime.Intrinsics;

namespace Supprocom.MathBlocks;

// One lift turns a scalar operation into its elementwise vector form. Each argument is a vector or a scalar; scalars
// are broadcast to every row and at least one argument is a vector. Every registered elementwise source executes
// through one direct span path over its float kernel (arity 1, 2 or 3, default and non-default domain options, and
// invalid scalar arguments alike) with no per-row MathBlockValue evaluation fallback.
internal sealed class MathBlockElementwiseForm
{
    // The binary source a blocked loop can compute.
    private enum Extremum
    {
        None,
        Minimum,
        Maximum
    }

    private readonly MathBlockOperation source;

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

    // Single span-based elementwise row path covering arity 1, 2 and 3, invalid scalar arguments and non-default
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

        var first = v0 is not null ? v0.Span : default;
        var second = v1 is not null ? v1.Span : default;
        var third = v2 is not null ? v2.Span : default;
        DispatchRows(arity, first, second, third, v0 is not null, v1 is not null, v2 is not null, c0, c1, c2, count, fill, values, valid, domain);
    }

    private void DispatchRows(
        int arity,
        ReadOnlySpan<float> first,
        ReadOnlySpan<float> second,
        ReadOnlySpan<float> third,
        bool firstIsVector,
        bool secondIsVector,
        bool thirdIsVector,
        float c0,
        float c1,
        float c2,
        int count,
        float fill,
        Span<float> values,
        Span<bool> valid,
        MathBlockDomainContext domain)
    {
        if (arity == MathBlockSampleSizes.Single)
        {
            if (source.UnaryDomainKernel is { } unaryDomain)
            {
                RunUnaryDomainRows(unaryDomain, first, firstIsVector, c0, count, fill, values, valid, domain);
            }
            else if (firstIsVector && MathBlockSingleElementaryVector.Find(source.Identity) is { } vector)
            {
                var results = values.IsEmpty ? MathBlockWindowScratch.Products(count)[..count] : values[..count];
                vector(first[..count], results);
                for (var row = 0; row < count; row++)
                    Store(row, Math.IsFinite(first[row]) && Math.IsFinite(results[row]), results[row], fill, values, valid);
            }
            else
            {
                RunUnaryRows(source.RowUnaryKernel, first, firstIsVector, c0, count, fill, values, valid);
            }

            return;
        }

        if (arity == MathBlockSampleSizes.Pair)
        {
            var binary = source.RowBinaryKernel;
            if (MathBlockSimd.UseBlocks && count >= MathBlockSimd.BlockWidth)
            {
                var kind = binary.Equals((Func<float, float, float>)MathBlockScalar.Minimum) ? Extremum.Minimum
                    : binary.Equals((Func<float, float, float>)MathBlockScalar.Maximum) ? Extremum.Maximum
                    : Extremum.None;
                if (kind != Extremum.None)
                {
                    RunBlocks(kind, first, second, firstIsVector, secondIsVector, c0, c1, count, fill, values, valid);
                    return;
                }
            }

            if (firstIsVector && string.Equals(source.Identity, "scalar.power@1", StringComparison.Ordinal))
            {
                var results = values.IsEmpty ? MathBlockWindowScratch.Products(count)[..count] : values[..count];
                if (secondIsVector)
                    MathBlockSingleElementaryVector.Power(first[..count], second[..count], results);
                else
                    MathBlockSingleElementaryVector.Power(first[..count], c1, results);
                for (var row = 0; row < count; row++)
                {
                    var finite = Math.IsFinite(first[row]) && Math.IsFinite(secondIsVector ? second[row] : c1) && Math.IsFinite(results[row]);
                    Store(row, finite, results[row], fill, values, valid);
                }

                return;
            }

            RunBinaryRows(binary, first, second, firstIsVector, secondIsVector, c0, c1, count, fill, values, valid);
            return;
        }

        RunTernaryDomainRows(source.RowTernaryKernel, first, second, third, firstIsVector, secondIsVector, thirdIsVector, c0, c1, c2, count, fill, values, valid, domain);
    }

    private static void RunUnaryRows(
        Func<float, float> unary,
        ReadOnlySpan<float> first,
        bool firstIsVector,
        float c0,
        int count,
        float fill,
        Span<float> values,
        Span<bool> valid)
    {
        var row = 0;
        while (row < count)
        {
            try
            {
                for (; row < count; row++)
                {
                    var x = firstIsVector ? first[row] : c0;
                    var computed = Math.IsFinite(x);
                    var result = 0f;
                    if (computed)
                    {
                        result = unary(x);
                        computed = Math.IsFinite(result);
                    }
                    Store(row, computed, result, fill, values, valid);
                }
            }
            catch (Exception exception) when (exception is ArithmeticException or ArgumentOutOfRangeException or IndexOutOfRangeException)
            {
                Store(row, false, 0f, fill, values, valid);
                row++;
            }
        }
    }

    private static void RunUnaryDomainRows(
        Func<float, MathBlockDomainContext, float> unaryDomain,
        ReadOnlySpan<float> first,
        bool firstIsVector,
        float c0,
        int count,
        float fill,
        Span<float> values,
        Span<bool> valid,
        MathBlockDomainContext domain)
    {
        var row = 0;
        while (row < count)
        {
            try
            {
                for (; row < count; row++)
                {
                    var x = firstIsVector ? first[row] : c0;
                    var computed = Math.IsFinite(x);
                    var result = 0f;
                    if (computed)
                    {
                        result = unaryDomain(x, domain);
                        computed = Math.IsFinite(result);
                    }
                    Store(row, computed, result, fill, values, valid);
                }
            }
            catch (Exception exception) when (exception is ArithmeticException or ArgumentOutOfRangeException or IndexOutOfRangeException)
            {
                Store(row, false, 0f, fill, values, valid);
                row++;
            }
        }
    }

    private static void RunBinaryRows(
        Func<float, float, float> binary,
        ReadOnlySpan<float> first,
        ReadOnlySpan<float> second,
        bool firstIsVector,
        bool secondIsVector,
        float c0,
        float c1,
        int count,
        float fill,
        Span<float> values,
        Span<bool> valid)
    {
        var row = 0;
        while (row < count)
        {
            try
            {
                for (; row < count; row++)
                {
                    var x = firstIsVector ? first[row] : c0;
                    var y = secondIsVector ? second[row] : c1;
                    var computed = Math.IsFinite(x) && Math.IsFinite(y);
                    var result = 0f;
                    if (computed)
                    {
                        result = binary(x, y);
                        computed = Math.IsFinite(result);
                    }
                    Store(row, computed, result, fill, values, valid);
                }
            }
            catch (Exception exception) when (exception is ArithmeticException or ArgumentOutOfRangeException or IndexOutOfRangeException)
            {
                Store(row, false, 0f, fill, values, valid);
                row++;
            }
        }
    }

    private static void RunTernaryDomainRows(
        Func<float, float, float, MathBlockDomainContext, float> ternaryDomain,
        ReadOnlySpan<float> first,
        ReadOnlySpan<float> second,
        ReadOnlySpan<float> third,
        bool firstIsVector,
        bool secondIsVector,
        bool thirdIsVector,
        float c0,
        float c1,
        float c2,
        int count,
        float fill,
        Span<float> values,
        Span<bool> valid,
        MathBlockDomainContext domain)
    {
        var row = 0;
        while (row < count)
        {
            try
            {
                for (; row < count; row++)
                {
                    var x = firstIsVector ? first[row] : c0;
                    var y = secondIsVector ? second[row] : c1;
                    var z = thirdIsVector ? third[row] : c2;
                    var computed = Math.IsFinite(x) && Math.IsFinite(y) && Math.IsFinite(z);
                    var result = 0f;
                    if (computed)
                    {
                        result = ternaryDomain(x, y, z, domain);
                        computed = Math.IsFinite(result);
                    }
                    Store(row, computed, result, fill, values, valid);
                }
            }
            catch (Exception exception) when (exception is ArithmeticException or ArgumentOutOfRangeException or IndexOutOfRangeException)
            {
                Store(row, false, 0f, fill, values, valid);
                row++;
            }
        }
    }

    private static void RunBlocks(
        Extremum kind,
        ReadOnlySpan<float> first,
        ReadOnlySpan<float> second,
        bool firstIsVector,
        bool secondIsVector,
        float c0,
        float c1,
        int count,
        float fill,
        Span<float> values,
        Span<bool> valid)
    {
        var firstConstant = Vector128.Create(c0);
        var secondConstant = Vector128.Create(c1);
        var row = 0;
        for (; row <= count - MathBlockSimd.BlockWidth; row += MathBlockSimd.BlockWidth)
        {
            var left = firstIsVector ? Vector128.Create<float>(first[row..]) : firstConstant;
            var right = secondIsVector ? Vector128.Create<float>(second[row..]) : secondConstant;
            if (MathBlockSimd.BlockIsFinite(left) && MathBlockSimd.BlockIsFinite(right))
            {
                var block = kind == Extremum.Minimum
                    ? MathBlockSimd.MinimumWithoutNaN(left, right)
                    : MathBlockSimd.MaximumWithoutNaN(left, right);
                if (!values.IsEmpty)
                    block.CopyTo(values[row..]);
                if (!valid.IsEmpty)
                    valid.Slice(row, MathBlockSimd.BlockWidth).Fill(true);
            }
            else
            {
                for (var offset = 0; offset < MathBlockSimd.BlockWidth; offset++)
                    RunRow(kind, first, second, firstIsVector, secondIsVector, c0, c1, row + offset, fill, values, valid);
            }
        }
        for (; row < count; row++)
            RunRow(kind, first, second, firstIsVector, secondIsVector, c0, c1, row, fill, values, valid);
    }

    private static void RunRow(
        Extremum kind,
        ReadOnlySpan<float> first,
        ReadOnlySpan<float> second,
        bool firstIsVector,
        bool secondIsVector,
        float c0,
        float c1,
        int row,
        float fill,
        Span<float> values,
        Span<bool> valid)
    {
        var x = firstIsVector ? first[row] : c0;
        var y = secondIsVector ? second[row] : c1;
        var computed = Math.IsFinite(x) && Math.IsFinite(y);
        var result = computed ? (kind == Extremum.Minimum ? Math.Min(x, y) : Math.Max(x, y)) : 0f;
        Store(row, computed, result, fill, values, valid);
    }

    private static void Store(int row, bool computed, float result, float fill, Span<float> values, Span<bool> valid)
    {
        if (!valid.IsEmpty)
            valid[row] = computed;
        if (!values.IsEmpty)
            values[row] = computed ? result : fill;
    }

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
