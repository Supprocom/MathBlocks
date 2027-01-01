using System.Diagnostics;

namespace Supprocom.MathBlocks;

// The kernel of each row operation, by the identity of its scalar operation. An operation without an entry in the block list
// calls its function for each row.
internal static class MathBlockRowKernels
{
    // A catalog operation is looked up only when it has no block, so ask when the kernel is first needed.
    internal static MathBlockRowKernel For(string identity) =>
        Block(identity) ?? EachRow(identity) ?? Rows(MathBlockSpanKernels.FindSource(identity)
            ?? throw new UnreachableException($"Operation '{identity}' has no row function."));

    internal static MathBlockRowKernel For(MathBlockOperation source) =>
        Block(source.Identity) ?? EachRow(source.Identity) ?? Rows(source);

    // The functions that iterate are named here.
    internal static MathBlockRowWork WorkOf(string identity)
    {
        if (Block(identity) is not null)
            return MathBlockRowWork.Block;
        return identity switch
        {
            "scalar.cube-root@1" or "special.regularized-incomplete-beta@1" => MathBlockRowWork.Iterating,
            // UGG override: UGG3103
            // Why: every other operation calls its function once for each row; it changes the chunks and no result bit.
            _ => MathBlockRowWork.EachRow
        };
    }

    // The comparisons, the selection and the logic operations have a block here and no scalar operation.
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
        "scalar.power@1" => Power,
        _ => MathBlockSingleElementaryVector.Find(identity) is { } vector ? Vector(vector) : null
    };

    // The operations that call their function for each row and are named here; the others take the source's function.
    private static MathBlockRowKernel? EachRow(string identity) => identity switch
    {
        "scalar.natural-logarithm@1" => static (in MathBlockRowBlock block) => Unary(default(NaturalLogarithmFunction), in block),
        "scalar.exponential@1" => static (in MathBlockRowBlock block) => Unary(default(ExponentialFunction), in block),
        "scalar.sign@1" => Unary(MathBlockScalar.Sign),
        "complex.magnitude@1" => Binary(static (real, imaginary) => MathBlockComplex.Magnitude(new Complex(real, imaginary))),
        _ => null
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
        for (var row = 0; row < count; row++)
            computed &= MathBlockSimd.WriteRow(function.Apply(first[row]), row, isForm, fill, numbers, flags);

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
        for (var row = 0; row < count; row++)
            computed &= MathBlockSimd.WriteRow(function(first[row], second[row]), row, isForm, fill, numbers, flags);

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
            for (var row = 0; row < count; row++)
                computed &= MathBlockSimd.WriteRow(function(first[row], second[row], third[row], domain), row, isForm, fill, numbers, flags);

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
