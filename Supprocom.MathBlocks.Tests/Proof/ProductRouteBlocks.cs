namespace Supprocom.MathBlocks.Tests.Proof;

/// <summary>
/// The blocks and input classes of the product-route proof, the public MathBlocksCUDAProgram. The vector arithmetic blocks are the per-row blocks of the catalog that are exact
/// and total on finite rows (add, subtract, multiply, divide, the two scalar forms, absolute, sign, positive-part and square); square-root, exponential, logarithm and
/// power have a domain and are left to their own proofs. The logic blocks are the vector and Boolean-vector blocks, including the three Boolean-vector reducers that read every row.
/// A vector never holds a value that is not finite (MathBlockValue.Vector throws), so a non-finite operand is an invalid value on this route: the Invalid class holds every vector operand
/// as invalid. A non-finite row that a block produces itself is covered by the chained divide of the parity test.
/// </summary>
internal static class ProductRouteBlocks
{
    /// <summary>The class of ordinary finite values of both signs.</summary>
    internal const string Typical = "Typical";

    /// <summary>The class where every vector operand is an invalid value (its rows were not finite).</summary>
    internal const string Invalid = "Invalid";

    /// <summary>The class where every row takes one of four value kinds in turn (typical, signed zero, tie, large magnitude).</summary>
    internal const string Mixed = "Mixed";

    /// <summary>The class of +0 and -0 in every operand, in every pairing.</summary>
    internal const string SignedZeros = "SignedZeros";

    /// <summary>The class where both operands hold equal values on every row.</summary>
    internal const string Ties = "Ties";

    /// <summary>The scalar of the scalar forms.</summary>
    internal const float Constant = 1.5f;

    /// <summary>The input classes of the cost matrix and of the parity test.</summary>
    internal static readonly string[] Classes = [Typical, Invalid, Mixed, SignedZeros, Ties];

    /// <summary>The per-row vector arithmetic blocks.</summary>
    internal static readonly string[] Arithmetic =
    [
        "vector.add@1", "vector.subtract@1", "vector.multiply@1", "vector.divide@1", "vector.add-scalar@1", "vector.scale@1",
        "vector.absolute@1", "vector.sign@1", "vector.positive-part@1", "vector.square@1"
    ];

    /// <summary>The vector and Boolean-vector logic blocks (the Boolean-vector reducers and true-count read every row).</summary>
    internal static readonly string[] Logic =
    [
        .. LogicBlocks.VectorComparisons, LogicBlocks.VectorSelect, .. LogicBlocks.BooleanVectorBinary, LogicBlocks.BooleanVectorNot,
        .. LogicBlocks.WholeVectorReducers, "boolean-vector.true-count@1"
    ];

    /// <summary>Every block of the product-route proof.</summary>
    internal static string[] All { get; } = [.. Arithmetic, .. Logic];

    /// <summary>Gets whether the block has a float vector operand, which a chained divide can make non-finite.</summary>
    internal static bool HasFloatVectorOperand(string identity) => !identity.StartsWith("boolean-vector.", StringComparison.Ordinal);

    /// <summary>Gets the index of the first float vector operand (the one a chained divide replaces).</summary>
    internal static int FirstFloatOperand(string identity) => string.Equals(identity, LogicBlocks.VectorSelect, StringComparison.Ordinal) ? 1 : 0;

    /// <summary>Builds the operands of one block on one input class at the row count.</summary>
    internal static MathBlockValue[] Operands(string identity, string className, int rows)
    {
        var first = new float[rows];
        var second = new float[rows];
        var divide = string.Equals(identity, "vector.divide@1", StringComparison.Ordinal);
        for (var row = 0; row < rows; row++)
        {
            var kind = className switch
            {
                Mixed => row % 4,
                SignedZeros => 1,
                Ties => 2,
                _ => 0
            };
            (first[row], second[row]) = Pair(kind, row, divide);
        }

        var inputs = Build(identity, first, second);
        if (!string.Equals(className, Invalid, StringComparison.Ordinal))
            return inputs;
        for (var operand = 0; operand < inputs.Length; operand++)
        {
            if (inputs[operand].Type.Kind is MathBlockValueKind.Vector or MathBlockValueKind.BooleanVector)
                inputs[operand] = MathBlockValue.Invalid(inputs[operand].Type, "The operand rows are not finite.");
        }

        return inputs;
    }

    // Kind 0 typical, 1 signed zeros, 2 ties, 3 large magnitude. A divisor is never zero; the magnitudes keep every product and square finite.
    private static (float First, float Second) Pair(int kind, int row, bool divide)
    {
        var negative = (row & 1) != 0;
        switch (kind)
        {
            case 1:
                var left = negative ? -0f : 0f;
                var right = (row & 2) != 0 ? -0f : 0f;
                return (left, divide ? ((row & 2) != 0 ? -1f : 1f) : right);
            case 2:
                var tie = ((row * 7) % 5) switch { 0 => 1f, 1 => 2f, 2 => 0.5f, 3 => -1f, _ => 3f };
                return (tie, tie);
            case 3:
                return (negative ? -1e15f : 1e15f, (row & 2) != 0 ? -1e15f : 1e15f);
            default:
                var a = ((row * 37 % 1000) - 500) / 50f;
                var b = (((row * 53) % 997) + 1) / 64f;
                return (a, negative ? -b : b);
        }
    }

    // Operands of a block from two finite rows: the flags and the other flags as the logic proof builds them, the scalar forms with the constant.
    private static MathBlockValue[] Build(string identity, float[] first, float[] second)
    {
        if (Array.IndexOf(Logic, identity) >= 0)
            return LogicBlocks.VectorInputs(identity, first, second);
        var vector = MathBlockValue.Vector(first, MathBlockUnit.Dimensionless);
        return LogicBlocks.Arity(identity) switch
        {
            1 => [vector],
            _ when identity.EndsWith("-scalar@1", StringComparison.Ordinal) || string.Equals(identity, "vector.scale@1", StringComparison.Ordinal) => [vector, MathBlockValue.Scalar(Constant)],
            _ => [vector, MathBlockValue.Vector(second, MathBlockUnit.Dimensionless)]
        };
    }
}
