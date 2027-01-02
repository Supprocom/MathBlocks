using System.Collections.Concurrent;
using System.Runtime.Intrinsics;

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
        "vector.absolute@1" => VectorNumbers("scalar.absolute@1"),
        "vector.sign@1" => VectorNumbers("scalar.sign@1"),
        "vector.positive-part@1" => VectorNumbers("scalar.positive-part@1"),
        "vector.square@1" => VectorNumbers("scalar.square@1"),
        "vector.square-root@1" => VectorNumbers("scalar.square-root@1"),
        "vector.exponential@1" => VectorNumbers("scalar.exponential@1"),
        "vector.natural-logarithm@1" => VectorNumbers("scalar.natural-logarithm@1"),
        "vector.add@1" => VectorNumbers("scalar.add@1"),
        "vector.subtract@1" => VectorNumbers("scalar.subtract@1"),
        "vector.multiply@1" => VectorNumbers("scalar.multiply@1"),
        "vector.divide@1" => VectorNumbers("scalar.divide@1"),
        "vector.scale@1" => VectorNumbers("scalar.multiply@1"),
        "vector.add-scalar@1" => VectorNumbers("scalar.add@1"),
        "vector.power@1" => VectorNumbers("scalar.power@1"),
        "vector.greater-than@1" => VectorFlags("scalar.greater-than@1"),
        "vector.less-than@1" => VectorFlags("scalar.less-than@1"),
        "vector.equal@1" => VectorFlags("scalar.equal@1"),
        "boolean-vector.and@1" => VectorFlags("boolean.and@1", MathBlockTypeRules.UnequalRowCounts),
        "boolean-vector.or@1" => VectorFlags("boolean.or@1", MathBlockTypeRules.UnequalRowCounts),
        "boolean-vector.xor@1" => VectorFlags("boolean.xor@1", MathBlockTypeRules.UnequalRowCounts),
        "boolean-vector.not@1" => VectorFlags("boolean.not@1"),
        "vector.select@1" => VectorNumbers("scalar.select@1"),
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

    // The value evaluation of an operation that is its span kernel. The kernel is looked up at the first call, when the
    // tables it is built from are ready, and kept.
    internal static MathBlockResolvedEvaluator ValueEvaluator(string identity)
    {
        SpanEvaluator? kernel = null;
        return (inputs, outputType, context) => EvaluateValue(
            identity,
            kernel ??= Find(identity) ?? throw new InvalidOperationException($"Operation '{identity}' has no span evaluator."),
            inputs,
            outputType,
            context);
    }

    // The kernel writes into an array of the result's own length, under the options of the caller's context.
    private static MathBlockValue EvaluateValue(
        string identity,
        SpanEvaluator kernel,
        IReadOnlyList<MathBlockValue> inputs,
        MathBlockType outputType,
        MathBlockDomainContext caller)
    {
        var values = inputs as MathBlockValue[] ?? MathBlockCollectionPrimitives.Map(inputs, static input => input);
        var context = MathBlockDomainContext.Rent(caller.Options);
        try
        {
            context.OwnOutput();
            var evaluation = kernel(values, default, context.Options, context);
            if (context.NonConverged > 0)
                caller.RecordNonConvergence();
            if (context.OwnedFlags is { } flags)
                return MathBlockValue.BooleanVector(flags, true);
            // A result that is not valid after the output was written holds a nonfinite element, which the value names.
            if (context.OwnedOutput is { } output)
                return MathBlockValue.Vector(output, outputType.Unit, true);
            return MathBlockValue.Invalid(outputType, context.InvalidReason
                ?? throw new InvalidOperationException(string.Create(
                    System.Globalization.CultureInfo.InvariantCulture,
                    $"Operation '{identity}' gave no result and no reason after {evaluation.Rows} rows.")));
        }
        finally
        {
            context.Return();
        }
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

    // The rows that the row kernels take at a time where the flags are turned into numbers (1024 bools = 32 * 32); any other count gives the same results.
    private static readonly int FlagRun = Vector256<byte>.Count * Vector256<byte>.Count;

    // A vector operation with a number for each row. It is invalid as a whole when one row is not computed.
    private static SpanEvaluator VectorNumbers(string scalarIdentity)
    {
        var kernel = MathBlockRowKernels.For(scalarIdentity);
        return (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var rows = VectorRows(inputs);
            if (rows < 0)
                return Invalid(context, MathBlockTypeRules.UnequalLengths);
            var block = new MathBlockRowBlock
            {
                First = MathBlockRowArgument.Of(inputs[0]),
                Second = inputs.Length > MathBlockSampleSizes.Single ? MathBlockRowArgument.Of(inputs[1]) : default,
                Third = inputs.Length > MathBlockSampleSizes.Pair ? MathBlockRowArgument.Of(inputs[MathBlockSampleSizes.Pair]) : default,
                Numbers = context.Output(output, rows),
                Domain = context
            };
            return Result(kernel(in block), rows, context);
        };
    }

    // A vector operation with a flag for each row: a comparison or a logic operation, whose rows are all computed.
    private static SpanEvaluator VectorFlags(string scalarIdentity, string unequalLengths = MathBlockTypeRules.UnequalLengths)
    {
        var kernel = MathBlockRowKernels.For(scalarIdentity);
        return (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var rows = VectorRows(inputs);
            if (rows < 0)
                return Invalid(context, unequalLengths);
            var first = MathBlockRowArgument.Of(inputs[0]);
            var second = inputs.Length > MathBlockSampleSizes.Single ? MathBlockRowArgument.Of(inputs[1]) : default;
            var result = context.Flags(output, rows);
            if (!result.Flags.IsEmpty)
            {
                var block = new MathBlockRowBlock { First = first, Second = second, Flags = result.Flags, Domain = context };
                kernel(in block);
            }
            else
            {
                Span<bool> run = stackalloc bool[FlagRun];
                for (var start = 0; start < rows; start += FlagRun)
                {
                    var length = Math.Min(FlagRun, rows - start);
                    kernel(new MathBlockRowBlock
                    {
                        First = first.Slice(start, length),
                        Second = inputs.Length > MathBlockSampleSizes.Single ? second.Slice(start, length) : default,
                        Flags = run[..length],
                        Domain = context
                    });
                    result.WriteNumbers(start, run[..length]);
                }
            }

            return Result(true, rows, context);
        };
    }

    // The row count of the vector and Boolean vector arguments, or -1 when they differ.
    private static int VectorRows(ReadOnlySpan<MathBlockValue> inputs)
    {
        var count = -1;
        foreach (ref readonly var input in inputs)
        {
            if (input.Type.Kind == MathBlockValueKind.Scalar)
                continue;
            var length = input.Type.Kind == MathBlockValueKind.BooleanVector
                ? input.AsBooleanVector().Span.Length
                : input.AsVector().Count;
            if (count >= 0 && count != length)
                return -1;
            count = length;
        }

        return count;
    }

    private static SpanEvaluator? CreateElementwise(string identity)
    {
        const string formPrefix = "elementwise.";
        const string validPrefix = "elementwise-valid.";
        var validity = identity.StartsWith(validPrefix, StringComparison.Ordinal);
        if (!validity && !identity.StartsWith(formPrefix, StringComparison.Ordinal))
            return null;
        var sourceIdentity = identity[(validity ? validPrefix.Length : formPrefix.Length)..];
        if (CreateElementwiseRows(sourceIdentity, validity, flagged: false) is not { } rows)
            return null;
        return (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
            rows(inputs, output, default, domainOptions, context);
    }

    private static RowEvaluator? CreateRows(string identity)
    {
        const string formPrefix = "elementwise.";
        if (!identity.StartsWith(formPrefix, StringComparison.Ordinal))
            return null;
        return CreateElementwiseRows(identity[formPrefix.Length..], validity: false, flagged: true);
    }

    // The evaluator of one elementwise source. With validity it writes 1 or 0 for each row; with flagged it writes the
    // values and one validity flag for each row.
    private static RowEvaluator? CreateElementwiseRows(string sourceIdentity, bool validity, bool flagged)
    {
        var source = FindSource(sourceIdentity);
        if (source is null)
            return null;

        var kernel = MathBlockRowKernels.For(source);
        var arity = source.Arity;
        return (ReadOnlySpan<MathBlockValue> inputs, Span<float> output, Span<bool> rowValid, MathBlockDomainOptions domainOptions, MathBlockDomainContext context) =>
        {
            var count = VectorRows(inputs[..arity]);
            if (count < 0)
                return Invalid(context);
            RequireLength(output, count);
            var flags = RowFlags(rowValid, count, flagged);
            var first = MathBlockRowArgument.Of(inputs[0]);
            var second = arity > MathBlockSampleSizes.Single ? MathBlockRowArgument.Of(inputs[1]) : default;
            var third = arity > MathBlockSampleSizes.Pair ? MathBlockRowArgument.Of(inputs[MathBlockSampleSizes.Pair]) : default;
            if (!validity)
            {
                // UGG override: UGG7001
                // Why: this is the elementwise form, which writes its fill.
                kernel(new MathBlockRowBlock
                {
                    First = first,
                    Second = second,
                    Third = third,
                    IsForm = true,
                    Fill = inputs[arity].AsScalar(),
                    Numbers = output[..count],
                    Flags = flags,
                    Domain = context
                });
                return Result(true, count, context);
            }

            Span<bool> run = stackalloc bool[FlagRun];
            for (var start = 0; start < count; start += FlagRun)
            {
                var length = Math.Min(FlagRun, count - start);
                // UGG override: UGG7001
                // Why: this is the elementwise form, which writes its fill.
                kernel(new MathBlockRowBlock
                {
                    First = first.Slice(start, length),
                    Second = arity > MathBlockSampleSizes.Single ? second.Slice(start, length) : default,
                    Third = arity > MathBlockSampleSizes.Pair ? third.Slice(start, length) : default,
                    IsForm = true,
                    Flags = run[..length],
                    Domain = context
                });
                for (var row = 0; row < length; row++)
                    output[start + row] = run[row] ? 1f : 0f;
            }

            return Result(true, count, context);
        };
    }

    // The flags to write: the first count elements of rowValid when the evaluator writes flags, and none otherwise.
    private static Span<bool> RowFlags(Span<bool> rowValid, int count, bool flagged)
    {
        if (!flagged)
            return default;
        RequireRowValidLength(rowValid, count);
        return rowValid[..count];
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

    internal static MathBlockOperation? FindSource(string sourceIdentity)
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
}
