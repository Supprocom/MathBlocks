using System.Collections.Concurrent;
using System.Runtime.CompilerServices;

namespace Supprocom.MathBlocks;

// Non-allocating CoreCLR span evaluators for vector-to-vector operations. The contract (MathBlockCudaOperationContract)
// resolves the operation's output type first, which throws on a type or unit rejection, and answers an invalid input with
// an invalid result, exactly as MathBlockOperation.EvaluateWith does. An evaluator therefore receives valid inputs whose
// types the operation's type resolver accepted, and it handles every other case the way the operation's own evaluator
// does: a valid empty result, an invalid result, or the same exception. A unit never changes a float, so evaluators read
// the rows without looking at units. Each evaluator applies the same function to the same floats as the operation's
// evaluator, so the rows are bit-identical.
internal static partial class MathBlockSpanKernels
{
    internal delegate MathBlockEvaluation SpanEvaluator(ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions options, MathBlockDomainContext context);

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

    internal static RowEvaluator? FindRows(string identity) =>
        rowCache.TryGetValue(identity, out var kernel) ? kernel : rowCache.GetOrAdd(identity, CreateRows);

    internal static SpanEvaluator? FindWindow(MathBlockOperation operation)
    {
        if (WindowMathBlocks.TryGetEntry(operation, out var entry, out var validity))
        {
            var form = entry.Form;
            return (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
                form.RunInto(inputs, validity, output, context);
        }

        if (WindowMaskedMathBlocks.TryGetEntry(operation, out var maskedForm, out var maskedValidity))
        {
            return (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
                maskedForm.RunInto(inputs, maskedValidity, output, context);
        }

        return null;
    }

    private static SpanEvaluator? Create(string identity) => identity switch
    {
        "vector.absolute@1" => UnaryBlock(MathBlockSimd.Absolute, alwaysFinite: true),
        "vector.sign@1" => Unary(static x => Math.Sign(x)),
        "vector.positive-part@1" => UnaryBlock(MathBlockSimd.PositivePart, alwaysFinite: true),
        "vector.square@1" => UnaryBlock(MathBlockSimd.Square, alwaysFinite: false),
        "vector.square-root@1" => UnaryBlock(MathBlockSimd.SquareRoot, alwaysFinite: false),
        "vector.exponential@1" => Unary(MathBlockScalar.Exponential),
        "vector.natural-logarithm@1" => Unary(MathBlockScalar.NaturalLogarithm),
        "vector.add@1" => Arithmetic(MathBlockSimd.Add),
        "vector.subtract@1" => Arithmetic(MathBlockSimd.Subtract),
        "vector.multiply@1" => Arithmetic(MathBlockSimd.Multiply),
        "vector.divide@1" => Arithmetic(MathBlockSimd.Divide),
        "vector.scale@1" => WithScalarBlock(MathBlockSimd.Scale),
        "vector.add-scalar@1" => WithScalarBlock(MathBlockSimd.AddScalar),
        "vector.power@1" => WithScalarBlock(MathBlockSingleElementaryVector.Power),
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
        "sequence.exponential-moving-average-masked@1" => MaskedExpansion(MathBlockMaskedExpansion.ExponentialMovingAverage, validity: false),
        "sequence.exponential-moving-average-masked-valid@1" => MaskedExpansion(MathBlockMaskedExpansion.ExponentialMovingAverage, validity: true),
        "vector.cumulative-sum-masked@1" => MaskedExpansion(MathBlockMaskedExpansion.CumulativeSum, validity: false),
        "vector.cumulative-sum-masked-valid@1" => MaskedExpansion(MathBlockMaskedExpansion.CumulativeSum, validity: true),
        "path.cumulative-deviation-masked@1" => MaskedExpansion(MathBlockMaskedExpansion.CumulativeDeviation, validity: false),
        "path.cumulative-deviation-masked-valid@1" => MaskedExpansion(MathBlockMaskedExpansion.CumulativeDeviation, validity: true),
        "path.hysteresis-masked@1" => MaskedExpansion(MathBlockMaskedExpansion.Hysteresis, validity: false),
        "path.hysteresis-masked-valid@1" => MaskedExpansion(MathBlockMaskedExpansion.Hysteresis, validity: true),
        "path.reflected-cumulative-sum-masked@1" => MaskedExpansion(MathBlockMaskedExpansion.ReflectedCumulativeSum, validity: false),
        "path.reflected-cumulative-sum-masked-valid@1" => MaskedExpansion(MathBlockMaskedExpansion.ReflectedCumulativeSum, validity: true),
        _ => CreateElementwise(identity) ?? CreateSeries(identity)
    };

    private static SpanEvaluator MaskedExpansion(int kind, bool validity) =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
            MathBlockMaskedExpansion.RunInto(inputs, kind, validity, output);

    private static MathBlockEvaluation Result(bool valid, int rows, MathBlockDomainContext context) =>
        new(valid, rows, context.NonConverged);

    private static MathBlockEvaluation Invalid(MathBlockDomainContext context) =>
        new(false, 0, context.NonConverged);

    private static MathBlockEvaluation Invalid(MathBlockDomainContext context, string reason)
    {
        context.InvalidReason = reason;
        return Invalid(context);
    }

    // The value evaluation of an operation is its span kernel, writing into an array of the result's own length.
    internal static MathBlockValue EvaluateValue(
        string identity,
        MathBlockTypeResolver resolver,
        IReadOnlyList<MathBlockValue> inputs,
        MathBlockDomainOptions options,
        MathBlockDomainContext? caller = null)
    {
        var values = inputs as MathBlockValue[] ?? MathBlockCollectionPrimitives.Map(inputs, static input => input);
        var kernel = Find(identity) ?? throw new InvalidOperationException($"Operation '{identity}' has no span evaluator.");
        var context = new MathBlockDomainContext(options, counting: caller is not null);
        context.OwnOutput();
        var evaluation = kernel(values, default, options, context);
        if (caller is not null && context.NonConverged > 0)
            caller.RecordNonConvergence();
        var type = resolver(MathBlockCollectionPrimitives.Map(values, static input => input.Type));
        if (context.OwnedFlags is { } flags)
            return MathBlockValue.BooleanVector(flags, true);
        if (context.OwnedOutput is { } output)
        {
            // A result that is not valid after the output was written holds a nonfinite element, which the value names.
            return MathBlockValue.Vector(output, type.Unit, true);
        }

        return MathBlockValue.Invalid(type, context.InvalidReason
            ?? throw new InvalidOperationException(string.Create(
                System.Globalization.CultureInfo.InvariantCulture,
                $"Operation '{identity}' gave no result and no reason after {evaluation.Rows} rows.")));
    }

    internal static void RequireLength(Span<float> output, int rows)
    {
        if (output.Length < rows)
        {
            throw new ArgumentException(
                string.Create(System.Globalization.CultureInfo.InvariantCulture, $"The output span needs {rows} elements; it has {output.Length}."),
                nameof(output));
        }
    }

    private static SpanEvaluator Standardize() =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var values = inputs[0].AsVector().Span;
            var rows = values.Length;
            var slice = context.Output(output, rows);
            MathBlockVectorMath.StandardizeSpan(values, slice);
            return Result(MathBlockSimd.AllFinite(slice), rows, context);
        };

    private static SpanEvaluator Repeat() =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var count = VectorMathBlocks.RequireNonnegativeInteger(inputs[1].AsScalar());
            if (count > domainOptions.MaximumGeneratedVectorLength)
                return Invalid(context, "The output length exceeds the operation limit.");
            var slice = context.Output(output, count);
            slice.Fill(inputs[0].AsScalar());
            return Result(true, count, context);
        };

    private static SpanEvaluator UnaryBlock(Action<ReadOnlySpan<float>, Span<float>> block, bool alwaysFinite) =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var values = inputs[0].AsVector().Span;
            var rows = values.Length;
            var slice = context.Output(output, rows);
            block(values, slice);
            return Result(alwaysFinite || MathBlockSimd.AllFinite(slice), rows, context);
        };

    private static SpanEvaluator Unary(Func<float, float> function) =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var values = inputs[0].AsVector().Span;
            var rows = values.Length;
            var slice = context.Output(output, rows);
            for (var index = 0; index < rows; index++)
                slice[index] = function(values[index]);
            return Result(MathBlockSimd.AllFinite(slice), rows, context);
        };

    private static SpanEvaluator Arithmetic(Action<ReadOnlySpan<float>, ReadOnlySpan<float>, Span<float>> block) =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var left = inputs[0].AsVector().Span;
            var right = inputs[1].AsVector().Span;
            if (left.Length != right.Length)
                return Invalid(context, "The inputs must have the same length.");
            var rows = left.Length;
            var slice = context.Output(output, rows);
            block(left, right, slice);
            return Result(MathBlockSimd.AllFinite(slice), rows, context);
        };

    private static SpanEvaluator WithScalarBlock(Action<ReadOnlySpan<float>, float, Span<float>> block) =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var values = inputs[0].AsVector().Span;
            var scalar = inputs[1].AsScalar();
            var rows = values.Length;
            var slice = context.Output(output, rows);
            block(values, scalar, slice);
            return Result(MathBlockSimd.AllFinite(slice), rows, context);
        };

    private static SpanEvaluator Comparison(Func<float, float, bool> function) =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var left = inputs[0].AsVector().Span;
            var right = inputs[1].AsVector().Span;
            if (left.Length != right.Length)
                return Invalid(context, "The inputs must have the same length.");
            var rows = left.Length;
            var result = context.Flags(output, rows);
            for (var index = 0; index < rows; index++)
                result.Set(index, function(left[index], right[index]));
            return Result(true, rows, context);
        };

    private static SpanEvaluator BooleanBinary(Func<bool, bool, bool> function) =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var left = inputs[0].AsBooleanVector().Span;
            var right = inputs[1].AsBooleanVector().Span;
            if (left.Length != right.Length)
                return Invalid(context, "The input row counts must be equal.");
            var rows = left.Length;
            var result = context.Flags(output, rows);
            for (var index = 0; index < rows; index++)
                result.Set(index, function(left[index], right[index]));
            return Result(true, rows, context);
        };

    private static SpanEvaluator BooleanNot() =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var flags = inputs[0].AsBooleanVector().Span;
            var rows = flags.Length;
            var result = context.Flags(output, rows);
            for (var index = 0; index < rows; index++)
                result.Set(index, !flags[index]);
            return Result(true, rows, context);
        };

    private static SpanEvaluator Select() =>
        (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var condition = inputs[0].AsBooleanVector().Span;
            var whenTrue = inputs[1].AsVector().Span;
            var whenFalse = inputs[2].AsVector().Span;
            if (condition.Length != whenTrue.Length || whenTrue.Length != whenFalse.Length)
                return Invalid(context, "The inputs must have the same length.");
            var rows = condition.Length;
            var slice = context.Output(output, rows);
            for (var index = 0; index < rows; index++)
                slice[index] = condition[index] ? whenTrue[index] : whenFalse[index];
            return Result(true, rows, context);
        };

    private static SpanEvaluator? CreateElementwise(string identity)
    {
        const string formPrefix = "elementwise.";
        const string validPrefix = "elementwise-valid.";
        var validity = identity.StartsWith(validPrefix, StringComparison.Ordinal);
        if (!validity && !identity.StartsWith(formPrefix, StringComparison.Ordinal))
            return null;
        var sourceIdentity = identity[(validity ? validPrefix.Length : formPrefix.Length)..];
        var source = FindSource(sourceIdentity);
        if (source is null)
            return null;

        if (MathBlockSimd.TryGetElementwiseUnary(sourceIdentity, out var simdUnary) && simdUnary is not null)
        {
            return (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
            {
                var values = inputs[0].AsVector().Span;
                var count = values.Length;
                RequireLength(output, count);
                var fill = validity ? 0f : inputs[1].AsScalar();
                simdUnary(values, fill, validity, output[..count], default);
                return Result(true, count, context);
            };
        }

        if (TryGetDirectTranscendentalUnary(sourceIdentity, out var directUnary) && directUnary is not null)
        {
            return (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
            {
                var values = inputs[0].AsVector().Span;
                var count = values.Length;
                RequireLength(output, count);
                var fill = validity ? 0f : inputs[1].AsScalar();
                directUnary(values, fill, validity, output[..count], default);
                return Result(true, count, context);
            };
        }

        if (MathBlockSimd.TryGetElementwiseBinary(sourceIdentity, out var simdBinary) && simdBinary is not null)
        {
            return (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
            {
                var count = ElementwiseCount(MathBlockSampleSizes.Pair, inputs);
                if (count < 0)
                    return Invalid(context);
                RequireLength(output, count);
                var fill = validity ? 0f : inputs[2].AsScalar();
                var leftIsVec = ReadArgument(in inputs[0], out var left, out var leftConst);
                var rightIsVec = ReadArgument(in inputs[1], out var right, out var rightConst);
                simdBinary(left, leftConst, leftIsVec, right, rightConst, rightIsVec, fill, validity, output[..count], default);
                return Result(true, count, context);
            };
        }

        var arity = source.Arity;
        var mode = validity ? ElementwiseOutput.Validity : ElementwiseOutput.Values;
        var isPower = string.Equals(sourceIdentity, "scalar.power@1", StringComparison.Ordinal);
        return (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var count = ElementwiseCount(arity, inputs);
            if (count < 0)
                return Invalid(context);
            RequireLength(output, count);
            var fill = validity ? 0f : inputs[arity].AsScalar();
            ElementwiseRows(source, isPower, inputs, domainOptions, context, fill, mode, output[..count], default);
            return Result(true, count, context);
        };
    }

    private static RowEvaluator? CreateRows(string identity)
    {
        const string formPrefix = "elementwise.";
        if (!identity.StartsWith(formPrefix, StringComparison.Ordinal))
            return null;
        var sourceIdentity = identity[formPrefix.Length..];
        var source = FindSource(sourceIdentity);
        if (source is null)
            return null;

        if (MathBlockSimd.TryGetElementwiseUnary(sourceIdentity, out var simdUnary) && simdUnary is not null)
        {
            return (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, Span<bool> rowValid, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
            {
                var values = inputs[0].AsVector().Span;
                var count = values.Length;
                RequireLength(output, count);
                RequireRowValidLength(rowValid, count);
                var fill = inputs[1].AsScalar();
                simdUnary(values, fill, false, output[..count], rowValid[..count]);
                return Result(true, count, context);
            };
        }

        if (TryGetDirectTranscendentalUnary(sourceIdentity, out var directUnary) && directUnary is not null)
        {
            return (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, Span<bool> rowValid, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
            {
                var values = inputs[0].AsVector().Span;
                var count = values.Length;
                RequireLength(output, count);
                RequireRowValidLength(rowValid, count);
                var fill = inputs[1].AsScalar();
                directUnary(values, fill, false, output[..count], rowValid[..count]);
                return Result(true, count, context);
            };
        }

        if (MathBlockSimd.TryGetElementwiseBinary(sourceIdentity, out var simdBinary) && simdBinary is not null)
        {
            return (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, Span<bool> rowValid, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
            {
                var count = ElementwiseCount(MathBlockSampleSizes.Pair, inputs);
                if (count < 0)
                    return Invalid(context);
                RequireLength(output, count);
                RequireRowValidLength(rowValid, count);
                var fill = inputs[2].AsScalar();
                var leftIsVec = ReadArgument(in inputs[0], out var left, out var leftConst);
                var rightIsVec = ReadArgument(in inputs[1], out var right, out var rightConst);
                simdBinary(left, leftConst, leftIsVec, right, rightConst, rightIsVec, fill, false, output[..count], rowValid[..count]);
                return Result(true, count, context);
            };
        }

        var arity = source.Arity;
        var isPower = string.Equals(sourceIdentity, "scalar.power@1", StringComparison.Ordinal);
        return (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, Span<bool> rowValid, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var count = ElementwiseCount(arity, inputs);
            if (count < 0)
                return Invalid(context);
            RequireLength(output, count);
            RequireRowValidLength(rowValid, count);
            var fill = inputs[arity].AsScalar();
            ElementwiseRows(source, isPower, inputs, domainOptions, context, fill, ElementwiseOutput.ValuesWithFlags, output[..count], rowValid[..count]);
            return Result(true, count, context);
        };
    }

    private static void RequireRowValidLength(Span<bool> rowValid, int count)
    {
        if (rowValid.Length < count)
        {
            throw new ArgumentException(
                string.Create(System.Globalization.CultureInfo.InvariantCulture, $"The row validity span needs {count} elements; it has {rowValid.Length}."),
                nameof(rowValid));
        }
    }

    private static MathBlockOperation? FindSource(string sourceIdentity)
    {
        foreach (var candidate in MathBlockCatalog.Standard.Operations)
        {
            if (!string.Equals(candidate.Identity, sourceIdentity, StringComparison.Ordinal))
                continue;
            if ((candidate.Arity == MathBlockSampleSizes.Single && (candidate.UnaryKernel is not null || candidate.UnaryDomainKernel is not null)) ||
                (candidate.Arity == 2 && candidate.BinaryKernel is not null) ||
                (candidate.Arity == 3 && candidate.TernaryDomainKernel is not null))
            {
                return candidate;
            }
        }

        return null;
    }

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

    private static void ElementwiseRows(
        MathBlockOperation source,
        bool isPower,
        ReadOnlySpan<MathBlockValue> inputs,
        MathBlockDomainOptions options,
        MathBlockDomainContext context,
        float fill,
        ElementwiseOutput mode,
        Span<float> output,
        Span<bool> rowValid)
    {
        if (source.Arity == MathBlockSampleSizes.Single)
        {
            if (source.UnaryDomainKernel is { } unaryDomain && !ReferenceEquals(options, MathBlockDomainOptions.Default))
                RunUnaryDomainElementwiseRows(unaryDomain, inputs[0].AsVector().Span, context, fill, mode, output, rowValid);
            else
                RunUnaryElementwiseRows(source.RowUnaryKernel, inputs[0].AsVector().Span, fill, mode, output, rowValid);
            return;
        }

        if (source.Arity == MathBlockSampleSizes.Pair)
        {
            var firstIsVector = ReadArgument(in inputs[0], out var first, out var constantFirst);
            var secondIsVector = ReadArgument(in inputs[1], out var second, out var constantSecond);
            if (firstIsVector && isPower)
            {
                if (secondIsVector)
                    MathBlockSingleElementaryVector.Power(first, second, output);
                else
                    MathBlockSingleElementaryVector.Power(first, constantSecond, output);
                for (var row = 0; row < output.Length; row++)
                    StoreRow(mode, output, rowValid, row, Math.IsFinite(output[row]), output[row], fill);
                return;
            }

            RunBinaryElementwiseRows(source.RowBinaryKernel, first, constantFirst, firstIsVector, second, constantSecond, secondIsVector, fill, mode, output, rowValid);
            return;
        }

        var v0IsVector = ReadArgument(in inputs[0], out var v0, out var c0);
        var v1IsVector = ReadArgument(in inputs[1], out var v1, out var c1);
        var v2IsVector = ReadArgument(in inputs[2], out var v2, out var c2);
        RunTernaryDomainElementwiseRows(source.RowTernaryKernel, v0, c0, v0IsVector, v1, c1, v1IsVector, v2, c2, v2IsVector, context, fill, mode, output, rowValid);
    }

    private static bool TryGetDirectTranscendentalUnary(
        string sourceIdentity,
        out Action<ReadOnlySpan<float>, float, bool, Span<float>, Span<bool>>? kernel)
    {
        kernel = sourceIdentity switch
        {
            "scalar.natural-logarithm@1" => RunNaturalLogarithmRows,
            "scalar.exponential@1" => RunExponentialRows,
            _ => null
        };
        if (kernel is null && MathBlockSingleElementaryVector.Find(sourceIdentity) is { } vector)
            kernel = Rows(vector);
        return kernel is not null;
    }

    // The rows of a function that CoreCLR evaluates on whole vectors.
    private static Action<ReadOnlySpan<float>, float, bool, Span<float>, Span<bool>> Rows(Action<ReadOnlySpan<float>, Span<float>> function) =>
        (values, fill, validityOnly, output, rowValid) =>
        {
            function(values, output);
            for (var row = 0; row < output.Length; row++)
            {
                var finite = Math.IsFinite(output[row]);
                output[row] = validityOnly ? finite ? 1f : 0f : finite ? output[row] : fill;
                if (!rowValid.IsEmpty)
                    rowValid[row] = finite;
            }
        };

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static void RunNaturalLogarithmRows(ReadOnlySpan<float> values, float fill, bool validityOnly, Span<float> output, Span<bool> rowValid)
    {
        if (validityOnly)
        {
            for (var row = 0; row < output.Length; row++)
                output[row] = Math.IsFinite(MathBlockScalar.NaturalLogarithm(values[row])) ? 1f : 0f;
            return;
        }

        if (rowValid.IsEmpty)
        {
            for (var row = 0; row < output.Length; row++)
            {
                var result = MathBlockScalar.NaturalLogarithm(values[row]);
                output[row] = Math.IsFinite(result) ? result : fill;
            }

            return;
        }

        for (var row = 0; row < output.Length; row++)
        {
            var result = MathBlockScalar.NaturalLogarithm(values[row]);
            var finite = Math.IsFinite(result);
            output[row] = finite ? result : fill;
            rowValid[row] = finite;
        }
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static void RunExponentialRows(ReadOnlySpan<float> values, float fill, bool validityOnly, Span<float> output, Span<bool> rowValid)
    {
        if (validityOnly)
        {
            for (var row = 0; row < output.Length; row++)
                output[row] = Math.IsFinite(MathBlockScalar.Exponential(values[row])) ? 1f : 0f;
            return;
        }

        if (rowValid.IsEmpty)
        {
            for (var row = 0; row < output.Length; row++)
            {
                var result = MathBlockScalar.Exponential(values[row]);
                output[row] = Math.IsFinite(result) ? result : fill;
            }

            return;
        }

        for (var row = 0; row < output.Length; row++)
        {
            var result = MathBlockScalar.Exponential(values[row]);
            var finite = Math.IsFinite(result);
            output[row] = finite ? result : fill;
            rowValid[row] = finite;
        }
    }

    private static void RunUnaryElementwiseRows(
        Func<float, float> unary,
        ReadOnlySpan<float> values,
        float fill,
        ElementwiseOutput mode,
        Span<float> output,
        Span<bool> rowValid)
    {
        var count = output.Length;
        var row = 0;
        while (row < count)
        {
            try
            {
                if (mode == ElementwiseOutput.Values)
                {
                    for (; row < count; row++)
                    {
                        var result = unary(values[row]);
                        output[row] = Math.IsFinite(result) ? result : fill;
                    }
                }
                else if (mode == ElementwiseOutput.Validity)
                {
                    for (; row < count; row++)
                        output[row] = Math.IsFinite(unary(values[row])) ? 1f : 0f;
                }
                else
                {
                    for (; row < count; row++)
                    {
                        var result = unary(values[row]);
                        var finite = Math.IsFinite(result);
                        output[row] = finite ? result : fill;
                        rowValid[row] = finite;
                    }
                }
            }
            catch (Exception exception) when (exception is ArithmeticException or ArgumentOutOfRangeException or IndexOutOfRangeException)
            {
                StoreRow(mode, output, rowValid, row, false, 0f, fill);
                row++;
            }
        }
    }

    private static void RunBinaryElementwiseRows(
        Func<float, float, float> binary,
        ReadOnlySpan<float> first,
        float constantFirst,
        bool firstIsVector,
        ReadOnlySpan<float> second,
        float constantSecond,
        bool secondIsVector,
        float fill,
        ElementwiseOutput mode,
        Span<float> output,
        Span<bool> rowValid)
    {
        var count = output.Length;
        var row = 0;
        while (row < count)
        {
            try
            {
                if (firstIsVector && secondIsVector)
                {
                    for (; row < count; row++)
                    {
                        var result = binary(first[row], second[row]);
                        StoreRow(mode, output, rowValid, row, Math.IsFinite(result), result, fill);
                    }
                }
                else if (firstIsVector)
                {
                    for (; row < count; row++)
                    {
                        var result = binary(first[row], constantSecond);
                        StoreRow(mode, output, rowValid, row, Math.IsFinite(result), result, fill);
                    }
                }
                else
                {
                    for (; row < count; row++)
                    {
                        var result = binary(constantFirst, second[row]);
                        StoreRow(mode, output, rowValid, row, Math.IsFinite(result), result, fill);
                    }
                }
            }
            catch (Exception exception) when (exception is ArithmeticException or ArgumentOutOfRangeException or IndexOutOfRangeException)
            {
                StoreRow(mode, output, rowValid, row, false, 0f, fill);
                row++;
            }
        }
    }

    private static void RunUnaryDomainElementwiseRows(
        Func<float, MathBlockDomainContext, float> unaryDomain,
        ReadOnlySpan<float> values,
        MathBlockDomainContext context,
        float fill,
        ElementwiseOutput mode,
        Span<float> output,
        Span<bool> rowValid)
    {
        var count = output.Length;
        var row = 0;
        while (row < count)
        {
            try
            {
                for (; row < count; row++)
                {
                    var result = unaryDomain(values[row], context);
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

    private static void RunTernaryDomainElementwiseRows(
        Func<float, float, float, MathBlockDomainContext, float> ternaryDomain,
        ReadOnlySpan<float> first,
        float c0,
        bool firstIsVector,
        ReadOnlySpan<float> second,
        float c1,
        bool secondIsVector,
        ReadOnlySpan<float> third,
        float c2,
        bool thirdIsVector,
        MathBlockDomainContext context,
        float fill,
        ElementwiseOutput mode,
        Span<float> output,
        Span<bool> rowValid)
    {
        var count = output.Length;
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
                    var result = ternaryDomain(x, y, z, context);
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
