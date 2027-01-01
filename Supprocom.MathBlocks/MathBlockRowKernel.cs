using System.Diagnostics;

namespace Supprocom.MathBlocks;

// Computes one block of rows. Returns whether every row is computed.
internal delegate bool MathBlockRowKernel(in MathBlockRowBlock block);

// One argument of a row kernel: a column of numbers, a column of flags, or one number for all rows.
internal readonly ref struct MathBlockRowArgument
{
    internal MathBlockRowArgument(ReadOnlySpan<float> numbers) => Numbers = numbers;

    internal MathBlockRowArgument(ReadOnlySpan<bool> flags) => Flags = flags;

    internal MathBlockRowArgument(float number) => Number = number;

    internal ReadOnlySpan<float> Numbers { get; }

    internal ReadOnlySpan<bool> Flags { get; }

    internal float Number { get; }

    // Whether the numbers differ by row. A column of no rows reads as a number, and no loop reads it.
    internal bool IsColumn => !Numbers.IsEmpty;

    internal float this[int row] => Numbers.IsEmpty ? Number : Numbers[row];

    // The argument that a vector, Boolean vector or scalar value is.
    internal static MathBlockRowArgument Of(MathBlockValue value) => value.Type.Kind switch
    {
        MathBlockValueKind.Vector => new(value.AsVector().Span),
        MathBlockValueKind.BooleanVector => new(value.AsBooleanVector().Span),
        _ => new(value.AsScalar())
    };

    // The same argument for a part of the rows.
    internal MathBlockRowArgument Slice(int start, int length)
    {
        if (!Flags.IsEmpty)
            return new(Flags.Slice(start, length));
        return Numbers.IsEmpty ? this : new(Numbers.Slice(start, length));
    }
}

// The rows of one call of a row kernel.
internal ref struct MathBlockRowBlock
{
    internal MathBlockRowArgument First { get; set; }
    internal MathBlockRowArgument Second { get; set; }
    internal MathBlockRowArgument Third { get; set; }

    // An elementwise form: takes the fill where a row isn't computed. A vector operation keeps its raw result.
    internal bool IsForm { get; set; }

    // Written where a form's row isn't computed.
    internal float Fill { get; set; }

    // An argument comes from a step that failed in this block, so it can hold infinities and NaN.
    internal bool ArgumentsMayFail { get; set; }

    // The result; empty if only the flags are wanted.
    internal Span<float> Numbers { get; set; }

    // The result of a comparison or logic; else whether each row is computed, or empty.
    internal Span<bool> Flags { get; set; }

    internal MathBlockDomainContext Domain { get; set; }

    internal readonly int Rows => Numbers.IsEmpty ? Flags.Length : Numbers.Length;
}

// The kernel of each row operation, by the identity of its scalar operation. An operation without an entry in the block list
// runs its own function in one loop for its number of arguments.
internal static class MathBlockRowKernels
{
    // A catalog operation is looked up only when it has no block, so ask when the kernel is first needed.
    internal static MathBlockRowKernel For(string identity) =>
        Block(identity) ?? Rows(MathBlockSpanKernels.FindSource(identity)
            ?? throw new UnreachableException($"Operation '{identity}' has no row function."));

    internal static MathBlockRowKernel For(MathBlockOperation source) => Block(source.Identity) ?? Rows(source);

    // The comparisons, the selection, the logic operations and the complex magnitude have a block here and no scalar operation.
    private static MathBlockRowKernel? Block(string identity) => identity switch
    {
        "scalar.absolute@1" => MathBlockSimd.Unary<MathBlockSimd.AbsoluteOp>,
        "scalar.negate@1" => MathBlockSimd.Unary<MathBlockSimd.NegateOp>,
        "scalar.positive-part@1" => MathBlockSimd.Unary<MathBlockSimd.PositivePartOp>,
        "scalar.reciprocal@1" => MathBlockSimd.Unary<MathBlockSimd.ReciprocalOp>,
        "scalar.square@1" => MathBlockSimd.Unary<MathBlockSimd.SquareOp>,
        "scalar.square-root@1" => MathBlockSimd.Unary<MathBlockSimd.SquareRootOp>,
        "scalar.add@1" => MathBlockSimd.Binary<MathBlockSimd.AddOp>,
        "scalar.subtract@1" => MathBlockSimd.Binary<MathBlockSimd.SubtractOp>,
        "scalar.multiply@1" => MathBlockSimd.Binary<MathBlockSimd.MultiplyOp>,
        "scalar.divide@1" => MathBlockSimd.Binary<MathBlockSimd.DivideOp>,
        "scalar.minimum@1" => MathBlockSimd.Binary<MathBlockSimd.MinimumOp>,
        "scalar.maximum@1" => MathBlockSimd.Binary<MathBlockSimd.MaximumOp>,
        "scalar.equal@1" => MathBlockSimd.Compare<MathBlockSimd.EqualOp>,
        "scalar.less-than@1" => MathBlockSimd.Compare<MathBlockSimd.LessThanOp>,
        "scalar.greater-than@1" => MathBlockSimd.Compare<MathBlockSimd.GreaterThanOp>,
        "scalar.select@1" => MathBlockSimd.Select,
        "boolean.and@1" => MathBlockSimd.Logic<MathBlockSimd.AndOp>,
        "boolean.or@1" => MathBlockSimd.Logic<MathBlockSimd.OrOp>,
        "boolean.xor@1" => MathBlockSimd.Logic<MathBlockSimd.XorOp>,
        "boolean.not@1" => MathBlockSimd.Logic<MathBlockSimd.NotOp>,
        "scalar.natural-logarithm@1" => static (in MathBlockRowBlock block) => Unary(default(NaturalLogarithmFunction), in block),
        "scalar.exponential@1" => static (in MathBlockRowBlock block) => Unary(default(ExponentialFunction), in block),
        "scalar.sign@1" => Unary(MathBlockScalar.Sign),
        "scalar.power@1" => Power,
        "complex.magnitude@1" => Binary(static (real, imaginary) => MathBlockComplex.Magnitude(new Complex(real, imaginary))),
        _ => MathBlockSingleElementaryVector.Find(identity) is { } vector ? Vector(vector) : null
    };

    private static MathBlockRowKernel Rows(MathBlockOperation source)
    {
        if (source.Arity == MathBlockSampleSizes.Single)
        {
            if (source.UnaryDomainKernel is not { } domain)
                return Unary(source.RowUnaryKernel);
            return (in MathBlockRowBlock block) => Unary(new DomainFunction(domain, block.Domain), in block);
        }

        return source.Arity == MathBlockSampleSizes.Pair ? Binary(source.RowBinaryKernel) : Ternary(source.RowTernaryKernel);
    }

    private static MathBlockRowKernel Unary(Func<float, float> function) =>
        (in MathBlockRowBlock block) => Unary(new DelegateFunction(function), in block);

    private static MathBlockRowKernel Binary(Func<float, float, float> function) =>
        (in MathBlockRowBlock block) => Binary(function, in block);

    // A row whose call throws is not computed, and the loop goes on after it.
    private static bool Unary<TFunction>(TFunction function, in MathBlockRowBlock block)
        where TFunction : struct, IScalarFunction
    {
        var first = block.First;
        var numbers = block.Numbers;
        var flags = block.Flags;
        var isForm = block.IsForm;
        var fill = block.Fill;
        var count = block.Rows;
        var computed = true;
        var row = 0;
        while (row < count)
        {
            try
            {
                for (; row < count; row++)
                    computed &= MathBlockSimd.WriteRow(function.Apply(first[row]), row, isForm, fill, numbers, flags);
            }
            catch (Exception exception) when (exception is ArithmeticException or ArgumentOutOfRangeException or IndexOutOfRangeException)
            {
                computed = MathBlockSimd.WriteRow(float.NaN, row, isForm, fill, numbers, flags);
                row++;
            }
        }

        return computed;
    }

    private static bool Binary(Func<float, float, float> function, in MathBlockRowBlock block)
    {
        var first = block.First;
        var second = block.Second;
        var numbers = block.Numbers;
        var flags = block.Flags;
        var isForm = block.IsForm;
        var fill = block.Fill;
        var count = block.Rows;
        var computed = true;
        var row = 0;
        while (row < count)
        {
            try
            {
                for (; row < count; row++)
                    computed &= MathBlockSimd.WriteRow(function(first[row], second[row]), row, isForm, fill, numbers, flags);
            }
            catch (Exception exception) when (exception is ArithmeticException or ArgumentOutOfRangeException or IndexOutOfRangeException)
            {
                computed = MathBlockSimd.WriteRow(float.NaN, row, isForm, fill, numbers, flags);
                row++;
            }
        }

        return computed;
    }

    private static MathBlockRowKernel Ternary(Func<float, float, float, MathBlockDomainContext, float> function) =>
        (in MathBlockRowBlock block) =>
        {
            var first = block.First;
            var second = block.Second;
            var third = block.Third;
            var numbers = block.Numbers;
            var flags = block.Flags;
            var isForm = block.IsForm;
            var fill = block.Fill;
            var domain = block.Domain;
            var count = block.Rows;
            var computed = true;
            var row = 0;
            while (row < count)
            {
                try
                {
                    for (; row < count; row++)
                        computed &= MathBlockSimd.WriteRow(function(first[row], second[row], third[row], domain), row, isForm, fill, numbers, flags);
                }
                catch (Exception exception) when (exception is ArithmeticException or ArgumentOutOfRangeException or IndexOutOfRangeException)
                {
                    computed = MathBlockSimd.WriteRow(float.NaN, row, isForm, fill, numbers, flags);
                    row++;
                }
            }

            return computed;
        };

    // A function that CoreCLR evaluates on whole vectors.
    private static MathBlockRowKernel Vector(Action<ReadOnlySpan<float>, Span<float>> function) =>
        (in MathBlockRowBlock block) =>
        {
            var results = Results(in block);
            if (block.First.IsColumn)
            {
                function(block.First.Numbers[..results.Length], results);
            }
            else
            {
                results.Fill(block.First.Number);
                function(results, results);
            }

            return Finish(results, in block);
        };

    // A column of bases is raised on whole vectors; one base for all rows takes the scalar function.
    private static bool Power(in MathBlockRowBlock block)
    {
        // The whole-vector power takes finite bases only.
        if (!block.First.IsColumn || block.ArgumentsMayFail)
            return Binary(MathBlockScalar.Power, in block);
        var results = Results(in block);
        var bases = block.First.Numbers[..results.Length];
        if (block.Second.IsColumn)
            MathBlockSingleElementaryVector.Power(bases, block.Second.Numbers[..results.Length], results);
        else
            MathBlockSingleElementaryVector.Power(bases, block.Second.Number, results);
        return Finish(results, in block);
    }

    // Where a whole-vector function writes: the numbers of the block, or scratch when only the flags are wanted.
    private static Span<float> Results(in MathBlockRowBlock block) =>
        block.Numbers.IsEmpty ? MathBlockWindowScratch.Products(block.Rows)[..block.Rows] : block.Numbers;

    private static bool Finish(ReadOnlySpan<float> results, in MathBlockRowBlock block)
    {
        var computed = true;
        for (var row = 0; row < results.Length; row++)
            computed &= MathBlockSimd.WriteRow(results[row], row, block.IsForm, block.Fill, block.Numbers, block.Flags);
        return computed;
    }

    // A function that the one-argument loop calls.
    private interface IScalarFunction
    {
        float Apply(float value);
    }

    private readonly struct NaturalLogarithmFunction : IScalarFunction
    {
        public float Apply(float value) => MathBlockScalar.NaturalLogarithm(value);
    }

    private readonly struct ExponentialFunction : IScalarFunction
    {
        public float Apply(float value) => MathBlockScalar.Exponential(value);
    }

    private readonly struct DelegateFunction(Func<float, float> function) : IScalarFunction
    {
        public float Apply(float value) => function(value);
    }

    private readonly struct DomainFunction(Func<float, MathBlockDomainContext, float> function, MathBlockDomainContext domain) : IScalarFunction
    {
        public float Apply(float value) => function(value, domain);
    }
}
