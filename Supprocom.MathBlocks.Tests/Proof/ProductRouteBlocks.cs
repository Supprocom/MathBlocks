namespace Supprocom.MathBlocks.Tests.Proof;

/// <summary>
/// The blocks and input classes of the product-route proof, the public MathBlocksCUDAProgram. The vector arithmetic blocks are the per-row blocks of the catalog; the logic blocks are the
/// vector and Boolean-vector blocks (the Boolean-vector reducers and true-count read every row); the shape blocks change the length of their operand or build a vector from scalars.
/// A vector never holds a value that is not finite (MathBlockValue.Vector throws), so a non-finite operand is an invalid value on this route: the Invalid class holds every vector operand
/// as invalid. The NonFinite class holds finite operands whose exact result is not finite at the first, the middle and the last row (exp overflow, ln of zero, a zero divisor and so on), so the
/// device validity rule is exercised per row. A non-finite row that a block produces itself is also covered by the chained divide of the parity test.
/// </summary>
internal static class ProductRouteBlocks
{
    /// <summary>The class of ordinary finite values of both signs (positive where the block has a domain).</summary>
    internal const string Typical = "Typical";

    /// <summary>The class where every vector operand is an invalid value (its rows were not finite).</summary>
    internal const string Invalid = "Invalid";

    /// <summary>The class where every row takes one of four value kinds in turn (typical, signed zero, tie, large magnitude).</summary>
    internal const string Mixed = "Mixed";

    /// <summary>The class of +0 and -0 in every operand, in every pairing.</summary>
    internal const string SignedZeros = "SignedZeros";

    /// <summary>The class where both operands hold equal values on every row.</summary>
    internal const string Ties = "Ties";

    /// <summary>The class where the exact result is not finite at the first, middle and last row; only the blocks that can overflow or leave their domain have it.</summary>
    internal const string NonFinite = "NonFinite";

    /// <summary>The class of the in-memory spoof market columns (close as the first operand, volume as the second), as the proof matrix has it.</summary>
    internal const string Spoof = "Spoof";

    /// <summary>The class of whole-number counts (the proof matrix class of the same name).</summary>
    internal const string Counts = nameof(ProofClass.Counts);

    /// <summary>The class of magnitudes between 1e31 and 1e37 or 1e-37 and 1e-31.</summary>
    internal const string Extreme = nameof(ProofClass.Extreme);

    /// <summary>The class of operands whose sum, difference, product or quotient overflows.</summary>
    internal const string NearOverflow = nameof(ProofClass.NearOverflow);

    /// <summary>The class of subnormal values of both signs.</summary>
    internal const string Subnormal = nameof(ProofClass.Subnormal);

    /// <summary>The class of signed zeros, units, negative radicands and the largest and smallest finite magnitudes.</summary>
    internal const string DomainEdge = nameof(ProofClass.DomainEdge);

    /// <summary>The scalar of the scalar forms.</summary>
    internal const float Constant = 1.5f;

    /// <summary>The identity of the rank block, which compares every row with every other row and is left out of the largest counts.</summary>
    internal const string Rank = "vector.rank@1";

    /// <summary>The input classes of the cost matrix.</summary>
    internal static readonly string[] Classes = [Typical, Invalid, Mixed, SignedZeros, Ties];

    /// <summary>The input classes of the lane-route cost matrix: the cost classes and the spoof market class.</summary>
    internal static readonly string[] LaneClasses = [Typical, Mixed, Invalid, SignedZeros, Ties, Spoof];

    /// <summary>The input classes written by hand here (a block without a non-finite result has no NonFinite operands).</summary>
    internal static readonly string[] HandWrittenClasses = [Typical, Invalid, Mixed, SignedZeros, Ties, NonFinite];

    /// <summary>The input classes of the parity tests: the hand-written ones and the seeded classes of ProofData.</summary>
    internal static readonly string[] ParityClasses = [.. HandWrittenClasses, Counts, Extreme, NearOverflow, Subnormal, DomainEdge];

    /// <summary>The per-row vector arithmetic blocks of the cost matrix.</summary>
    internal static readonly string[] Arithmetic =
    [
        "vector.add@1", "vector.subtract@1", "vector.multiply@1", "vector.divide@1", "vector.add-scalar@1", "vector.scale@1",
        "vector.absolute@1", "vector.sign@1", "vector.positive-part@1", "vector.square@1"
    ];

    /// <summary>The arithmetic blocks with a domain or an overflow, proven for parity only.</summary>
    internal static readonly string[] DomainArithmetic = ["vector.square-root@1", "vector.exponential@1", "vector.natural-logarithm@1", "vector.power@1"];

    /// <summary>The vector and Boolean-vector logic blocks (the Boolean-vector reducers and true-count read every row).</summary>
    internal static readonly string[] Logic =
    [
        .. LogicBlocks.VectorComparisons, LogicBlocks.VectorSelect, .. LogicBlocks.BooleanVectorBinary, LogicBlocks.BooleanVectorNot,
        .. LogicBlocks.WholeVectorReducers, "boolean-vector.true-count@1"
    ];

    /// <summary>The blocks that change the length of the vector or build one from scalars, proven for parity only.</summary>
    internal static readonly string[] Shape =
    [
        "vector.append@1", "vector.prepend@1", "vector.concatenate@1", "vector.gather@1", "vector.slice@1", "vector.reverse@1", "vector.repeat@1", "vector.linspace@1",
        Rank, "vector.normalize-l1@1", "vector.normalize-l2@1"
    ];

    private static readonly string[] PositiveDomain = ["vector.square-root@1", "vector.natural-logarithm@1", "vector.power@1"];

    private static readonly string[] WithNonFiniteResult =
    [
        "vector.exponential@1", "vector.natural-logarithm@1", "vector.square-root@1", "vector.power@1", "vector.divide@1", "vector.multiply@1", "vector.add@1",
        "vector.subtract@1", "vector.square@1", "vector.scale@1", "vector.normalize-l1@1", "vector.normalize-l2@1"
    ];

    /// <summary>The blocks of the cost matrix.</summary>
    internal static string[] CostBlocks { get; } = [.. Arithmetic, .. Logic];

    /// <summary>Every block of the product-route proof.</summary>
    internal static string[] All { get; } = [.. Arithmetic, .. DomainArithmetic, .. Logic, .. Shape];

    /// <summary>Gets whether the block has a float vector operand, which a chained divide can make non-finite.</summary>
    internal static bool HasFloatVectorOperand(string identity) =>
        !identity.StartsWith("boolean-vector.", StringComparison.Ordinal) && !string.Equals(identity, "vector.repeat@1", StringComparison.Ordinal)
        && !string.Equals(identity, "vector.linspace@1", StringComparison.Ordinal);

    /// <summary>Gets the index of the first float vector operand (the one a chained divide replaces).</summary>
    internal static int FirstFloatOperand(string identity) => string.Equals(identity, LogicBlocks.VectorSelect, StringComparison.Ordinal) ? 1 : 0;

    /// <summary>Builds the operands of a block on a class that every block has.</summary>
    internal static MathBlockValue[] Required(string identity, string className, int rows) =>
        Operands(identity, className, rows) ?? throw new InvalidOperationException($"{identity} has no {className} class.");

    /// <summary>Builds the operands of one block on one input class at the row count; null when the block has no such class.</summary>
    internal static MathBlockValue[]? Operands(string identity, string className, int rows)
    {
        var nonFinite = string.Equals(className, NonFinite, StringComparison.Ordinal);
        if (nonFinite && !HasNonFiniteResult(identity))
            return null;
        var data = DataClass(className);
        var first = data is { } firstKind ? ProofData.Series(firstKind, rows, 100 + (int)firstKind, 0, false) : new float[rows];
        var second = data is { } secondKind ? ProofData.Series(secondKind, rows, 200 + (int)secondKind, 1, false) : new float[rows];
        if (data is null)
            FillHandWritten(identity, className, first, second);
        var scalar = data is not null && rows > 0 ? second[rows - 1] : Constant;
        if (nonFinite && rows > 0)
        {
            int[] bad = [0, rows / 2, rows - 1];
            for (var index = 0; index < bad.Length; index++)
                scalar = MakeNonFinite(identity, first, second, bad[index], scalar);
        }

        var inputs = Build(identity, className, first, second, scalar, rows);
        if (!string.Equals(className, Invalid, StringComparison.Ordinal))
            return inputs;
        var invalidated = false;
        for (var operand = 0; operand < inputs.Length; operand++)
        {
            if (inputs[operand].Type.Kind is MathBlockValueKind.Vector or MathBlockValueKind.BooleanVector)
            {
                inputs[operand] = MathBlockValue.Invalid(inputs[operand].Type, "The operand rows are not finite.");
                invalidated = true;
            }
        }

        if (!invalidated)
            inputs[0] = MathBlockValue.Invalid(inputs[0].Type, "The first scalar is not finite.");
        return inputs;
    }

    // The proof matrix class that generates the rows of a class name, or null for the classes written by hand here.
    private static ProofClass? DataClass(string className) => className switch
    {
        Counts => ProofClass.Counts,
        Extreme => ProofClass.Extreme,
        NearOverflow => ProofClass.NearOverflow,
        Subnormal => ProofClass.Subnormal,
        DomainEdge => ProofClass.DomainEdge,
        _ => null
    };

    // The rows of the hand-written classes and of Spoof; the operands of Invalid are the typical rows.
    private static void FillHandWritten(string identity, string className, float[] first, float[] second)
    {
        var divide = string.Equals(identity, "vector.divide@1", StringComparison.Ordinal);
        var positive = Array.IndexOf(PositiveDomain, identity) >= 0;
        var bounded = string.Equals(identity, "vector.exponential@1", StringComparison.Ordinal);
        var kindOf = className switch { Mixed => -1, SignedZeros => 1, Ties => 2, _ => 0 };
        var spoof = string.Equals(className, Spoof, StringComparison.Ordinal);
        var closes = spoof ? ProofSets.Tile(ProofSpoofMarketData.Get().Close, first.Length, 0) : [];
        var volumes = spoof ? ProofSets.Tile(ProofSpoofMarketData.Get().Volume, first.Length, 1) : [];
        for (var row = 0; row < first.Length; row++)
        {
            if (spoof)
            {
                first[row] = closes[row];
                second[row] = divide && volumes[row] == 0f ? 1f : volumes[row];
            }
            else
            {
                (first[row], second[row]) = Pair(kindOf < 0 ? row % 4 : kindOf, row, divide);
            }

            if (positive && kindOf != 1)
                first[row] = Math.Abs(first[row]) + 0.5f;
            if (bounded)
                first[row] = Math.Clamp(first[row], -20f, 20f);
        }
    }

    private static bool HasNonFiniteResult(string identity) => Array.IndexOf(WithNonFiniteResult, identity) >= 0;

    // Puts a value at the row whose exact result is not finite; returns the scalar operand to use (power takes a negative exponent so that a zero base gives infinity).
    private static float MakeNonFinite(string identity, float[] first, float[] second, int row, float scalar)
    {
        switch (identity)
        {
            case "vector.exponential@1":
                first[row] = 100f;
                break;
            case "vector.natural-logarithm@1":
                first[row] = 0f;
                break;
            case "vector.square-root@1":
                first[row] = -1f;
                break;
            case "vector.power@1":
                first[row] = 0f;
                return -1f;
            case "vector.divide@1":
                second[row] = 0f;
                break;
            case "vector.multiply@1":
                first[row] = 3e30f;
                second[row] = 3e30f;
                break;
            case "vector.add@1":
                first[row] = 3e38f;
                second[row] = 3e38f;
                break;
            case "vector.subtract@1":
                first[row] = 3e38f;
                second[row] = -3e38f;
                break;
            case "vector.square@1":
                first[row] = 1e30f;
                break;
            default:
                first[row] = 3e38f;
                break;
        }

        return scalar;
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

    // The scalar of a block that builds a vector from scalars, by class: the seeded classes take the first row of the operand.
    private static float ClassScalar(string className, float[] first) => className switch
    {
        SignedZeros => -0f,
        Ties => 2f,
        Mixed => -3.75f,
        _ => DataClass(className) is not null && first.Length > 0 ? first[0] : Constant
    };

    // Operands of a block from two finite rows: the flags and the other flags as the logic proof builds them, the scalar forms with the scalar, and the shape blocks with meaningful
    // indices, starts and lengths.
    private static MathBlockValue[] Build(string identity, string className, float[] first, float[] second, float scalar, int rows)
    {
        if (Array.IndexOf(Logic, identity) >= 0)
            return LogicBlocks.VectorInputs(identity, first, second);
        var vector = MathBlockValue.Vector(first, MathBlockUnit.Dimensionless);
        switch (identity)
        {
            case "vector.power@1":
                return [vector, MathBlockValue.Scalar(scalar < 0f ? scalar : 2f)];
            case "vector.add-scalar@1" or "vector.scale@1" or "vector.append@1" or "vector.prepend@1":
                return [vector, MathBlockValue.Scalar(scalar)];
            case "vector.concatenate@1":
                // The planner needs a positive row count for the second operand (RequireInputShapeRows, MathBlocksCUDAProgram.cs:1781-1793 at 7775f2d), so it is never shorter than one row.
                return [vector, MathBlockValue.Vector(second[..(rows / 2 > 0 ? rows / 2 : rows)], MathBlockUnit.Dimensionless)];
            case "vector.gather@1":
                return [vector, MathBlockValue.Vector(Indices(rows), MathBlockUnit.Dimensionless)];
            case "vector.slice@1":
                var start = rows > 130 ? 127 : rows / 3;
                var length = rows > 130 ? rows - 128 : rows - start - (rows / 7);
                return [vector, MathBlockValue.Scalar(start), MathBlockValue.Scalar(length)];
            case "vector.repeat@1":
                return [MathBlockValue.Scalar(ClassScalar(className, first)), MathBlockValue.Scalar(rows)];
            case "vector.linspace@1":
                var begin = ClassScalar(className, first);
                var end = DataClass(className) is not null && second.Length > 0
                    ? second[0]
                    : className switch { SignedZeros => 0f, Ties => begin, _ => begin + 7.5f };
                return [MathBlockValue.Scalar(begin), MathBlockValue.Scalar(end), MathBlockValue.Scalar(rows)];
            default:
                return LogicBlocks.Arity(identity) == 1 ? [vector] : [vector, MathBlockValue.Vector(second, MathBlockUnit.Dimensionless)];
        }
    }

    // Indices spread over the whole input in a fixed scrambled order; the first one is the last element and the last one the first.
    private static float[] Indices(int rows)
    {
        var indices = new float[rows];
        for (var row = 0; row < rows; row++)
            indices[row] = (int)((long)row * 7919 % rows);
        if (rows > 0)
        {
            indices[0] = rows - 1;
            indices[rows - 1] = 0f;
        }

        return indices;
    }
}
