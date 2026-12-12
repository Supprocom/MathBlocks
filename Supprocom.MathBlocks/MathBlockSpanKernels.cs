using System.Collections.Concurrent;

namespace Supprocom.MathBlocks;

// Non-allocating CoreCLR span evaluators for vector-to-vector operations. The contract (MathBlockCudaOperationContract)
// resolves the operation's output type first, which throws on a type or unit rejection, and answers an invalid input with
// an invalid result, exactly as MathBlockOperation.EvaluateWith does. An evaluator therefore receives valid inputs whose
// types the operation's type resolver accepted, and it handles every other case the way the operation's own evaluator
// does: a valid empty result, an invalid result, or the same exception. A unit never changes a float, so evaluators read
// the rows without looking at units. Each evaluator applies the same function to the same floats as the operation's
// evaluator, so the rows are bit-identical.
internal static class MathBlockSpanKernels
{
    // Writes the rows of the operation into output and returns whether the result is valid, its rows and the non-converged
    // count of the context. An invalid result carries no rows of its own: the contract reports the rows of the output type.
    // It may throw ArithmeticException, ArgumentOutOfRangeException or IndexOutOfRangeException where the operation's
    // evaluator throws them; the contract turns them into an invalid result.
    internal delegate MathBlockEvaluation SpanEvaluator(ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions options, MathBlockDomainContext context);

    // The same for an elementwise form with its per-row validity: rowValid[i] is the validity sibling's flag of row i.
    internal delegate MathBlockEvaluation RowEvaluator(ReadOnlySpan<MathBlockValue> inputs, Span<float> output, Span<bool> rowValid, MathBlockDomainOptions options, MathBlockDomainContext context);

    private enum ElementwiseOutput
    {
        Values,
        Validity,
        ValuesWithFlags
    }

    private static readonly ConcurrentDictionary<string, SpanEvaluator?> cache = new(StringComparer.Ordinal);
    private static readonly ConcurrentDictionary<string, RowEvaluator?> rowCache = new(StringComparer.Ordinal);

    internal static SpanEvaluator? Find(string identity) =>
        cache.TryGetValue(identity, out var kernel) ? kernel : cache.GetOrAdd(identity, Create);

    // The elementwise form with its per-row validity: row i holds the form's value (the fill where the row is not
    // computed) and rowValid[i] the validity sibling's flag.
    internal static RowEvaluator? FindRows(string identity) =>
        rowCache.TryGetValue(identity, out var kernel) ? kernel : rowCache.GetOrAdd(identity, CreateRows);

    // The evaluator of a window form or its validity sibling, found by the operation instance and not by identity: the
    // direct-lift instances of the tests carry the same identities and have none.
    // The sibling writes 1 for a computed row and 0 for any other, as the Boolean-vector copy of the allocating path does.
    internal static SpanEvaluator? FindWindow(MathBlockOperation operation)
    {
        if (!WindowMathBlocks.TryGetEntry(operation, out var entry, out var validity) || !entry.Form.HasSpanRows)
            return null;

        var form = entry.Form;
        return (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
            form.RunInto(inputs, validity, output, context);
    }

    private static SpanEvaluator? Create(string identity) => identity switch
    {
        "vector.absolute@1" => Unary(static x => Math.Abs(x)),
        "vector.sign@1" => Unary(static x => Math.Sign(x)),
        "vector.positive-part@1" => Unary(static x => Math.Max(x, 0f)),
        "vector.square@1" => Unary(static x => x * x),
        "vector.square-root@1" => Unary(static x => Math.Sqrt(x)),
        "vector.exponential@1" => Unary(MathBlockScalar.Exponential),
        "vector.natural-logarithm@1" => Unary(MathBlockScalar.NaturalLogarithm),
        "vector.add@1" => Arithmetic(MathBlockSimd.Add),
        "vector.subtract@1" => Arithmetic(MathBlockSimd.Subtract),
        "vector.multiply@1" => Arithmetic(MathBlockSimd.Multiply),
        "vector.divide@1" => Arithmetic(MathBlockSimd.Divide),
        "vector.scale@1" => WithScalar(static (x, s) => x * s),
        "vector.add-scalar@1" => WithScalar(static (x, s) => x + s),
        "vector.power@1" => WithScalar(MathBlockScalar.Power),
        "vector.greater-than@1" => Comparison(static (a, b) => a > b),
        "vector.less-than@1" => Comparison(static (a, b) => a < b),
        "vector.equal@1" => Comparison(static (a, b) => a == b),
        "boolean-vector.and@1" => BooleanBinary(static (a, b) => a && b),
        "boolean-vector.or@1" => BooleanBinary(static (a, b) => a || b),
        "boolean-vector.xor@1" => BooleanBinary(static (a, b) => a != b),
        "boolean-vector.not@1" => BooleanNot(),
        "vector.select@1" => Select(),
        "vector.standardize@1" => Standardize(),
        "vector.repeat@1" => Repeat(),
        _ => CreateElementwise(identity)
    };

    private static MathBlockEvaluation Result(bool valid, int rows, MathBlockDomainContext context) =>
        new(valid, rows, context.NonConverged);

    // An invalid result: the contract reports the rows of the output type.
    private static MathBlockEvaluation Invalid(MathBlockDomainContext context) =>
        new(false, 0, context.NonConverged);

    internal static void RequireLength(Span<float> output, int rows)
    {
        if (output.Length < rows)
        {
            throw new ArgumentException(
                string.Create(System.Globalization.CultureInfo.InvariantCulture, $"The output span needs {rows} elements; it has {output.Length}."),
                nameof(output));
        }
    }

    // vector.standardize: the mean, deviation and division of MathBlockVectorMath.Standardize, which calls this very
    // span form for a vector input. An empty vector gives a valid empty result there too.
    private static SpanEvaluator Standardize() =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var values = inputs[0].AsVector().Span;
            var rows = values.Length;
            RequireLength(output, rows);
            MathBlockVectorMath.StandardizeSpan(values, output[..rows]);
            return Result(MathBlockSimd.AllFinite(output[..rows]), rows, context);
        };

    // vector.repeat: the value of input 0 in count rows, count being input 1. The count goes through the same
    // RequireNonnegativeInteger as the operation's evaluator (a bad count throws the exception it turns into an invalid
    // result), and a count above the generated-length limit of the domain options is an invalid result there too.
    private static SpanEvaluator Repeat() =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var count = VectorMathBlocks.RequireNonnegativeInteger(inputs[1].AsScalar());
            if (count > domainOptions.MaximumGeneratedVectorLength)
                return Invalid(context);
            RequireLength(output, count);
            output[..count].Fill(inputs[0].AsScalar());
            return Result(true, count, context);
        };

    private static SpanEvaluator Unary(Func<float, float> function) =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var values = inputs[0].AsVector().Span;
            var rows = values.Length;
            RequireLength(output, rows);
            for (var index = 0; index < values.Length; index++)
                output[index] = function(values[index]);
            return Result(MathBlockSimd.AllFinite(output[..rows]), rows, context);
        };

    // Unequal lengths (one of them empty, since the type resolver rejects two known unequal lengths) are an invalid
    // result in the operation's evaluator, before it computes anything.
    private static SpanEvaluator Arithmetic(Action<ReadOnlySpan<float>, ReadOnlySpan<float>, Span<float>> block) =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var left = inputs[0].AsVector().Span;
            var right = inputs[1].AsVector().Span;
            if (left.Length != right.Length)
                return Invalid(context);
            var rows = left.Length;
            RequireLength(output, rows);
            block(left, right, output[..rows]);
            return Result(MathBlockSimd.AllFinite(output[..rows]), rows, context);
        };

    private static SpanEvaluator WithScalar(Func<float, float, float> function) =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var values = inputs[0].AsVector().Span;
            var scalar = inputs[1].AsScalar();
            var rows = values.Length;
            RequireLength(output, rows);
            for (var index = 0; index < values.Length; index++)
                output[index] = function(values[index], scalar);
            return Result(MathBlockSimd.AllFinite(output[..rows]), rows, context);
        };

    private static SpanEvaluator Comparison(Func<float, float, bool> function) =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var left = inputs[0].AsVector().Span;
            var right = inputs[1].AsVector().Span;
            if (left.Length != right.Length)
                return Invalid(context);
            var rows = left.Length;
            RequireLength(output, rows);
            for (var index = 0; index < rows; index++)
                output[index] = function(left[index], right[index]) ? 1f : 0f;
            return Result(true, rows, context);
        };

    private static SpanEvaluator BooleanBinary(Func<bool, bool, bool> function) =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var left = inputs[0].AsBooleanVector().Span;
            var right = inputs[1].AsBooleanVector().Span;
            if (left.Length != right.Length)
                return Invalid(context);
            var rows = left.Length;
            RequireLength(output, rows);
            for (var index = 0; index < rows; index++)
                output[index] = function(left[index], right[index]) ? 1f : 0f;
            return Result(true, rows, context);
        };

    private static SpanEvaluator BooleanNot() =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var flags = inputs[0].AsBooleanVector().Span;
            var rows = flags.Length;
            RequireLength(output, rows);
            for (var index = 0; index < rows; index++)
                output[index] = flags[index] ? 0f : 1f;
            return Result(true, rows, context);
        };

    private static SpanEvaluator Select() =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var condition = inputs[0].AsBooleanVector().Span;
            var whenTrue = inputs[1].AsVector().Span;
            var whenFalse = inputs[2].AsVector().Span;
            if (condition.Length != whenTrue.Length || whenTrue.Length != whenFalse.Length)
                return Invalid(context);
            var rows = condition.Length;
            RequireLength(output, rows);
            for (var index = 0; index < rows; index++)
                output[index] = condition[index] ? whenTrue[index] : whenFalse[index];
            return Result(true, rows, context);
        };

    // elementwise.<source> and elementwise-valid.<source>: row i is the source's own kernel on row i, and the fill
    // (the last argument of the form) where the result is not finite or the kernel raises one of the three exceptions
    // Evaluate turns into an invalid row. The validity sibling writes 1 for a computed row and 0 otherwise. Vector
    // arguments of different lengths are an invalid result, and a length of zero is a valid empty result, as in
    // MathBlockElementwiseForm.EvaluateForm.
    private static SpanEvaluator? CreateElementwise(string identity)
    {
        const string formPrefix = "elementwise.";
        const string validPrefix = "elementwise-valid.";
        var validity = identity.StartsWith(validPrefix, StringComparison.Ordinal);
        if (!validity && !identity.StartsWith(formPrefix, StringComparison.Ordinal))
            return null;
        var source = FindSource(identity[(validity ? validPrefix.Length : formPrefix.Length)..]);
        if (source is null)
            return null;
        var arity = source.Arity;
        var mode = validity ? ElementwiseOutput.Validity : ElementwiseOutput.Values;
        return (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var count = ElementwiseCount(arity, inputs);
            if (count < 0)
                return Invalid(context);
            RequireLength(output, count);
            var fill = validity ? 0f : inputs[arity].AsScalar();
            ElementwiseRows(source, inputs, domainOptions, context, fill, mode, output[..count], default);
            return Result(true, count, context);
        };
    }

    private static RowEvaluator? CreateRows(string identity)
    {
        const string formPrefix = "elementwise.";
        if (!identity.StartsWith(formPrefix, StringComparison.Ordinal))
            return null;
        var source = FindSource(identity[formPrefix.Length..]);
        if (source is null)
            return null;
        var arity = source.Arity;
        return (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, Span<bool> rowValid, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var count = ElementwiseCount(arity, inputs);
            if (count < 0)
                return Invalid(context);
            RequireLength(output, count);
            if (rowValid.Length < count)
            {
                throw new ArgumentException(
                    string.Create(System.Globalization.CultureInfo.InvariantCulture, $"The row validity span needs {count} elements; it has {rowValid.Length}."),
                    nameof(rowValid));
            }

            var fill = inputs[arity].AsScalar();
            ElementwiseRows(source, inputs, domainOptions, context, fill, ElementwiseOutput.ValuesWithFlags, output[..count], rowValid[..count]);
            return Result(true, count, context);
        };
    }

    private static MathBlockOperation? FindSource(string sourceIdentity)
    {
        foreach (var candidate in MathBlockCatalog.Standard.Operations)
        {
            if (string.Equals(candidate.Identity, sourceIdentity, StringComparison.Ordinal) &&
                candidate.Arity is 1 or 2 &&
                ((candidate.Arity == 1 && candidate.UnaryKernel is not null) || (candidate.Arity == 2 && candidate.BinaryKernel is not null)))
            {
                return candidate;
            }
        }

        return null;
    }

    // The row count of the elementwise form: the common length of its vector arguments, or -1 when they differ (the
    // form's invalid result, as in MathBlockElementwiseForm.TryResolveCount). The form resolver requires at least one.
    private static int ElementwiseCount(int arity, ReadOnlySpan<MathBlockValue> inputs)
    {
        var count = -1;
        for (var index = 0; index < arity; index++)
        {
            if (inputs[index].Type.Kind != MathBlockValueKind.Vector)
                continue;
            var length = inputs[index].AsVector().Count;
            if (count < 0)
                count = length;
            else if (count != length)
                return -1;
        }

        return count;
    }

    // A vector argument gives its rows, any other (a scalar, by the source's type resolver) its one value.
    private static bool ReadArgument(in MathBlockValue value, out ReadOnlySpan<float> span, out float constant)
    {
        if (value.Type.Kind == MathBlockValueKind.Vector)
        {
            span = value.AsVector().Span;
            constant = 0f;
            return true;
        }

        span = default;
        constant = value.AsScalar();
        return false;
    }

    // The rows of an elementwise form or sibling. A source that reads domain options evaluates its rows under them, as
    // the form's own per-row path does; otherwise the rows are the source's kernel on each row.
    private static void ElementwiseRows(
        MathBlockOperation source,
        ReadOnlySpan<MathBlockValue> inputs,
        MathBlockDomainOptions options,
        MathBlockDomainContext context,
        float fill,
        ElementwiseOutput mode,
        Span<float> output,
        Span<bool> rowValid)
    {
        if (source.DomainEvaluator is not null && !ReferenceEquals(options, MathBlockDomainOptions.Default))
        {
            ElementwiseSourceRows(source, inputs, context, fill, mode, output, rowValid);
            return;
        }

        var arity = source.Arity;
        var unary = source.UnaryKernel;
        var binary = source.BinaryKernel;
        var firstIsVector = ReadArgument(in inputs[0], out var first, out var constantFirst);
        ReadOnlySpan<float> second = default;
        var constantSecond = 0f;
        var secondIsVector = arity == 2 && ReadArgument(in inputs[1], out second, out constantSecond);
        var count = output.Length;
        var row = 0;
        while (row < count)
        {
            try
            {
                for (; row < count; row++)
                {
                    var x = firstIsVector ? first[row] : constantFirst;
                    var y = secondIsVector ? second[row] : constantSecond;
                    var result = arity == 1 ? unary!(x) : binary!(x, y);
                    StoreRow(mode, output, rowValid, row, Math.IsFinite(result), result, fill);
                }
            }
            catch (Exception exception) when (exception is ArithmeticException or ArgumentOutOfRangeException or IndexOutOfRangeException)
            {
                StoreRow(mode, output, rowValid, row, false, 0f, fill);
                row++;
            }
        }
    }

    // The per-row evaluation of MathBlockElementwiseForm.Run: the source operation's own evaluation of each row's scalar
    // arguments under the context's options, which count its non-converged evaluations.
    private static void ElementwiseSourceRows(
        MathBlockOperation source,
        ReadOnlySpan<MathBlockValue> inputs,
        MathBlockDomainContext context,
        float fill,
        ElementwiseOutput mode,
        Span<float> output,
        Span<bool> rowValid)
    {
        var rowInputs = new MathBlockValue[source.Arity];
        var vectors = new MathBlockVector?[source.Arity];
        var units = new MathBlockUnit[source.Arity];
        for (var index = 0; index < source.Arity; index++)
        {
            if (inputs[index].Type.Kind == MathBlockValueKind.Vector)
            {
                vectors[index] = inputs[index].AsVector();
                units[index] = inputs[index].Type.Unit;
            }
            else
            {
                rowInputs[index] = inputs[index];
            }
        }

        for (var row = 0; row < output.Length; row++)
        {
            for (var index = 0; index < vectors.Length; index++)
            {
                if (vectors[index] is { } vector)
                    rowInputs[index] = MathBlockValue.Scalar(vector[row], units[index]);
            }

            var result = source.Evaluate(rowInputs, context);
            StoreRow(mode, output, rowValid, row, result.IsValid, result.IsValid ? result.AsScalar() : 0f, fill);
        }
    }

    private static void StoreRow(ElementwiseOutput mode, Span<float> output, Span<bool> rowValid, int row, bool computed, float result, float fill)
    {
        if (mode == ElementwiseOutput.Validity)
        {
            output[row] = computed ? 1f : 0f;
            return;
        }

        output[row] = computed ? result : fill;
        if (mode == ElementwiseOutput.ValuesWithFlags)
            rowValid[row] = computed;
    }
}
