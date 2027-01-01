namespace Supprocom.MathBlocks;

// Arithmetic, functions and relations from other software, decided by the types the caller gives for the variables.
public static partial class MathBlockFormulaInterchange
{
    private static string SymbolName(MathBlockFormulaSymbol symbol) => $"{symbol.Dictionary}:{symbol.Name}";

    private static bool IsOfficialSymbol(MathBlockFormulaSymbol symbol) =>
        string.Equals(symbol.ContentDictionaryBase, OfficialContentDictionaryBase, StringComparison.Ordinal);

    private static string DescribeOperands(VisibleExpressionState state, int[] inputs)
    {
        var operands = new List<string>(inputs.Length);
        foreach (var input in inputs)
        {
            var type = state.Builder.TypeOf(input).Kind;
            var variable = VariableName(state, input);
            operands.Add(variable is not null
                ? $"the variable '{variable}' of type {type}"
                : $"an expression of type {type}");
        }
        return string.Join(" and ", operands);
    }

    private static FormatException Refuse(MathBlockFormulaSymbol symbol, VisibleExpressionState state, int[] inputs, string reason) =>
        new($"The operator '{SymbolName(symbol)}' cannot be applied to {DescribeOperands(state, inputs)}: {reason}{ScalarProductHint(state, inputs)}");

    // Where a number is needed and vectors are there, the standard's operator that makes one number of two vectors.
    private static string ScalarProductHint(VisibleExpressionState state, int[] inputs)
    {
        foreach (var input in inputs)
        {
            if (state.Builder.TypeOf(input).Kind == MathBlockValueKind.Vector)
                return " For one number from two vectors, write scalarproduct (linalg1:scalarproduct).";
        }
        return string.Empty;
    }

    /// <summary>Applies one operation for an element of the document; a type the operation does not take is reported with the element.</summary>
    private static int ApplyElement(
        VisibleExpressionState state,
        MathBlockFormulaSymbol symbol,
        string identifier,
        int version,
        params int[] inputs)
    {
        try
        {
            return state.Builder.Apply(identifier, version, inputs);
        }
        catch (Exception exception) when (exception is ArgumentException or InvalidOperationException)
        {
            throw new FormatException(
                $"The operator '{SymbolName(symbol)}' ({identifier}) cannot be applied to {DescribeOperands(state, inputs)}: {exception.Message} Declare the variables with the type that operator needs, or use an operation for that type.{ScalarProductHint(state, inputs)}",
                exception);
        }
    }

    private static int Number(VisibleExpressionState state, float value, MathBlockUnit unit = default) =>
        state.Constant(MathBlockValue.Scalar(value, unit));

    /// <summary>
    /// Inside a piece of a piecewise, gives the operands of an operation harmless values when the piece is not the chosen one, so that it
    /// cannot make the result invalid; the chosen piece gets its operands bit for bit.
    /// </summary>
    private static int[] Guard(VisibleExpressionState state, MathBlockFormulaSymbol symbol, string identifier, int[] inputs)
    {
        if (state.Active is not { } active)
            return inputs;
        var result = new int[inputs.Length];
        for (var index = 0; index < inputs.Length; index++)
        {
            var type = state.Builder.TypeOf(inputs[index]);
            result[index] = type.Kind switch
            {
                // 1 is inside the domain of every scalar operation here but the inverse hyperbolic tangent.
                MathBlockValueKind.Scalar => state.Builder.Apply(
                    "scalar.select",
                    1,
                    active,
                    inputs[index],
                    Number(state, string.Equals(identifier, "scalar.inverse-hyperbolic-tangent", StringComparison.Ordinal) ? 0f : 1f, type.Unit)),
                MathBlockValueKind.Vector => state.Builder.Apply("vector.scale", 1, inputs[index], Indicator(state, active)),
                MathBlockValueKind.Matrix => GuardMatrix(state, inputs[index], active),
                MathBlockValueKind.Boolean or MathBlockValueKind.BooleanVector => inputs[index],
                _ => throw Refuse(symbol, state, inputs, "it is not imported inside a piecewise for this type.")
            };
        }
        return result;
    }

    // 1 where the flag is true and 0 elsewhere.
    private static int Indicator(VisibleExpressionState state, int flag) =>
        state.Builder.Apply("scalar.select", 1, flag, Number(state, 1f), Number(state, 0f));

    private static int GuardMatrix(VisibleExpressionState state, int matrix, int active)
    {
        var result = state.Builder.Apply("matrix.scale", 1, matrix, Indicator(state, active));
        state.KeepShape(matrix, result);
        return result;
    }

    /// <summary>The meaning of a standard arithmetic, function or relation symbol when an operand is a vector or a matrix.</summary>
    private static bool TryApplyToArrays(
        VisibleExpressionState state,
        MathBlockFormulaSymbol symbol,
        string identifier,
        int[] inputs,
        out int node)
    {
        node = 0;
        var kinds = new MathBlockValueKind[inputs.Length];
        var arrays = false;
        for (var index = 0; index < inputs.Length; index++)
        {
            kinds[index] = state.Builder.TypeOf(inputs[index]).Kind;
            arrays |= kinds[index] is MathBlockValueKind.Vector or MathBlockValueKind.Matrix;
        }
        if (!arrays)
            return false;
        var first = kinds[0];
        // UGG override: UGG7001
        // Why: unary operators have no second operand at index 1, so only inputs with a second element read kinds[1].
        var second = kinds.Length > 1 ? kinds[1] : kinds[0];

        if (FindArrayOperation(symbol, kinds) is var (row, swapped))
        {
            int[] operands = swapped ? [inputs[1], inputs[0]] : [inputs[0], .. inputs[1..]];
            node = ApplyRow(state, symbol, row, operands);
            return true;
        }
        node = ApplyArrayOperator(state, symbol, identifier, inputs, first, second);
        return true;
    }

    private static int ApplyArrayOperator(
        VisibleExpressionState state,
        MathBlockFormulaSymbol symbol,
        string identifier,
        int[] inputs,
        MathBlockValueKind first,
        MathBlockValueKind second)
    {
        const MathBlockValueKind scalar = MathBlockValueKind.Scalar;
        const MathBlockValueKind vector = MathBlockValueKind.Vector;
        int Guarded(string operation, int left, int right)
        {
            var operands = Guard(state, symbol, operation, [left, right]);
            return ApplyElement(state, symbol, operation, 1, operands);
        }

        switch (identifier)
        {
            case "scalar.add":
                throw Refuse(symbol, state, inputs, "a sum takes numbers and vectors, or two matrices of one shape.");
            case "scalar.subtract":
                if (first == vector && second == scalar)
                    return Guarded("vector.add-scalar", inputs[0], Negated(state, symbol, inputs[1]));
                if (first == scalar && second == vector)
                    return Guarded("vector.add-scalar", Guarded("vector.scale", inputs[1], Number(state, -1f)), inputs[0]);
                throw Refuse(symbol, state, inputs, "a difference takes numbers and vectors, or two matrices of one shape.");
            case "scalar.negate":
                var negated = Guarded(first == vector ? "vector.scale" : "matrix.scale", inputs[0], Number(state, -1f));
                if (first == MathBlockValueKind.Matrix)
                    state.KeepShape(inputs[0], negated);
                return negated;
            case "scalar.multiply":
                throw Refuse(symbol, state, inputs,
                    "a vector counts as a matrix with one column; write transpose of the vector for a row vector.");
            case "scalar.divide":
                if (first == scalar && second == vector)
                    return ApplyElement(state, symbol, "vector.divide", 1, Repeated(state, inputs[0], inputs[1]), OneWhereNotChosen(state, inputs[1]));
                if (second != scalar)
                    throw Refuse(symbol, state, inputs, "a matrix is divided by a number only, and nothing is divided by a matrix.");
                return ApplyElementwise(state, symbol, identifier, inputs);
            case "scalar.power":
                if (first == scalar && second == vector)
                    return ApplyElementwise(state, symbol, identifier, [Repeated(state, inputs[0], inputs[1]), inputs[1]]);
                if (first == vector && second is scalar or vector)
                    return ApplyElementwise(state, symbol, identifier, inputs);
                throw Refuse(symbol, state, inputs, "a power takes a number or a vector as its exponent; a matrix takes a whole number.");
            case "scalar.equal":
            case "scalar.not-equal":
            case "scalar.greater-than":
            case "scalar.greater-or-equal":
            case "scalar.less-than":
            case "scalar.less-or-equal":
                return ApplyRelationToVectors(state, symbol, identifier, inputs, first, second);
            case "scalar.maximum":
            case "scalar.minimum":
                if (first != vector || second != vector)
                    throw Refuse(symbol, state, inputs, "the maximum and minimum take numbers, or vectors of one length compared element by element.");
                return ApplyElementwise(state, symbol, identifier, inputs);
            case "scalar.absolute":
            case "scalar.floor":
            case "scalar.ceiling":
            case "scalar.sine":
            case "scalar.cosine":
            case "scalar.tangent":
            case "scalar.arc-sine":
            case "scalar.arc-cosine":
            case "scalar.arc-tangent":
            case "scalar.hyperbolic-sine":
            case "scalar.hyperbolic-cosine":
            case "scalar.hyperbolic-tangent":
            case "scalar.inverse-hyperbolic-sine":
            case "scalar.inverse-hyperbolic-cosine":
            case "scalar.inverse-hyperbolic-tangent":
            case "scalar.exponential":
            case "scalar.natural-logarithm":
            case "scalar.common-logarithm":
            case "scalar.binary-logarithm":
            case "scalar.square-root":
                return ApplyElementwise(state, symbol, identifier, inputs);
            default:
                throw Refuse(symbol, state, inputs, $"it is imported for numbers only ({identifier} takes Scalar values).");
        }
    }

    private static int ApplyRelationToVectors(
        VisibleExpressionState state,
        MathBlockFormulaSymbol symbol,
        string identifier,
        int[] inputs,
        MathBlockValueKind first,
        MathBlockValueKind second)
    {
        if (first != MathBlockValueKind.Vector || second != MathBlockValueKind.Vector)
            throw Refuse(symbol, state, inputs, "a relation takes two numbers, or two vectors of one length compared element by element.");
        // The elements of a vector are finite, so each relation is one of the three comparisons or its negation.
        var (comparison, negated) = identifier switch
        {
            "scalar.equal" => ("vector.equal", false),
            "scalar.not-equal" => ("vector.equal", true),
            "scalar.greater-than" => ("vector.greater-than", false),
            "scalar.less-or-equal" => ("vector.greater-than", true),
            "scalar.less-than" => ("vector.less-than", false),
            _ => ("vector.less-than", true)
        };
        var result = ApplyElement(state, symbol, comparison, 1, Guard(state, symbol, comparison, [inputs[0], inputs[1]]));
        return negated ? state.Builder.Apply("boolean-vector.not", 1, result) : result;
    }

    private static int Negated(VisibleExpressionState state, MathBlockFormulaSymbol symbol, int number) =>
        ApplyElement(state, symbol, "scalar.negate", 1, Guard(state, symbol, "scalar.negate", [number]));

    // The number once for each element of the vector it meets.
    private static int Repeated(VisibleExpressionState state, int number, int vector) =>
        state.Builder.Apply("vector.repeat", 1, number, state.Builder.Apply("vector.length", 1, vector));

    // A divisor or a base of a piece that is not chosen is 1 in every element; the chosen piece gets its own values.
    private static int OneWhereNotChosen(VisibleExpressionState state, int vector)
    {
        if (state.Active is not { } active)
            return vector;
        var indicator = Indicator(state, active);
        var scaled = state.Builder.Apply("vector.scale", 1, vector, indicator);
        var fill = state.Builder.Apply("scalar.subtract", 1, Number(state, 1f), indicator);
        return state.Builder.Apply("vector.add-scalar", 1, scaled, fill);
    }

    // The row of the table for the operator and the kinds; a number first with a vector or matrix uses the row with the number second.
    private static (MathBlockFormulaStandardOperators.Row Row, bool Swapped)? FindArrayOperation(
        MathBlockFormulaSymbol symbol,
        MathBlockValueKind[] kinds)
    {
        var letters = new char[kinds.Length];
        for (var index = 0; index < kinds.Length; index++)
            letters[index] = KindLetter(kinds[index]);
        var operands = new string(letters);
        if (MathBlockFormulaStandardOperators.Find(symbol.Dictionary, symbol.Name, operands) is { } row)
            return (row, false);
        var scalarVector = string.Equals(operands, "SV", StringComparison.Ordinal);
        if ((scalarVector || string.Equals(operands, "SM", StringComparison.Ordinal)) &&
            (string.Equals(symbol.Name, "plus", StringComparison.Ordinal) || string.Equals(symbol.Name, "times", StringComparison.Ordinal)) &&
            MathBlockFormulaStandardOperators.Find(symbol.Dictionary, symbol.Name, scalarVector ? "VS" : "MS") is { } swapped)
        {
            return (swapped, true);
        }
        return null;
    }

    private static char KindLetter(MathBlockValueKind kind) => kind switch
    {
        MathBlockValueKind.Scalar => 'S',
        MathBlockValueKind.Vector => 'V',
        MathBlockValueKind.Matrix => 'M',
        _ => '?'
    };

    private static int ApplyRow(
        VisibleExpressionState state,
        MathBlockFormulaSymbol symbol,
        MathBlockFormulaStandardOperators.Row row,
        int[] operands)
    {
        var identifier = row.Operation;
        switch (identifier)
        {
            // A value of a piece that is not chosen is 1 where 0 would be outside the domain.
            case "vector.divide":
                return ApplyElement(state, symbol, identifier, 1, Guard(state, symbol, identifier, [operands[0]])[0], OneWhereNotChosen(state, operands[1]));
            case "vector.natural-logarithm":
                return ApplyElement(state, symbol, identifier, 1, OneWhereNotChosen(state, operands[0]));
            case "vector.power":
                // The operation takes plain numbers; with units each element is raised by the elementwise operation.
                return state.Builder.TypeOf(operands[0]).Unit == default && state.Builder.TypeOf(operands[1]).Unit == default
                    ? ApplyElement(state, symbol, identifier, 1, OneWhereNotChosen(state, operands[0]), Guard(state, symbol, identifier, [operands[1]])[0])
                    : ApplyElementwise(state, symbol, "scalar.power", operands);
            case "matrix.integer-power":
                if (state.TryGetConstant(operands[1], out var exponent) && exponent.AsScalar() is var written &&
                    (written < 0f || written != Math.Truncate(written)))
                {
                    throw Refuse(symbol, state, operands, "the exponent of a matrix has to be a whole number that is not negative.");
                }
                break;
            default:
                break;
        }
        var node = ApplyElement(state, symbol, identifier, 1, Guard(state, symbol, identifier, operands));
        if ((string.Equals(row.Operands, "MS", StringComparison.Ordinal) || string.Equals(row.Operands, "MM", StringComparison.Ordinal)) &&
            identifier is not ("matrix.multiply"))
        {
            state.KeepShape(operands[0], node);
        }
        return node;
    }

    /// <summary>A scalar operation on each element of a vector or a matrix; the first operand is the array. A matrix is taken as the vector of its entries.</summary>
    private static int ApplyElementwise(
        VisibleExpressionState state,
        MathBlockFormulaSymbol symbol,
        string identifier,
        int[] inputs)
    {
        if (state.Builder.TypeOf(inputs[0]).Kind == MathBlockValueKind.Vector)
            return ApplyRows(state, symbol, identifier, inputs);
        var matrix = inputs[0];
        var operands = (int[])inputs.Clone();
        operands[0] = state.Builder.Apply("matrix.flatten", 1, matrix);
        var entries = ApplyRows(state, symbol, identifier, operands);
        var rows = state.RowCount(matrix);
        var columns = state.ColumnCount(matrix);

        // A count the type does not say is the length of the first column or row.
        int Size(int count, string line) => count > 0
            ? Number(state, count)
            : state.Builder.Apply("vector.length", 1, state.Builder.Apply(line, 1, matrix, Number(state, 0f)));

        var result = ApplyElement(state, symbol, "matrix.reshape", 1, entries, Size(rows, "matrix.column"), Size(columns, "matrix.row"));
        state.SetShape(result, rows, columns);
        return result;
    }

    // The elementwise form fills a row outside the domain and stays valid; the standard has no such fill, so one such row makes the
    // whole result invalid, through the reciprocal of 0.
    private static int ApplyRows(
        VisibleExpressionState state,
        MathBlockFormulaSymbol symbol,
        string identifier,
        int[] inputs)
    {
        var scalarTypes = new MathBlockType[inputs.Length];
        for (var index = 0; index < inputs.Length; index++)
            scalarTypes[index] = MathBlockType.Scalar(state.Builder.TypeOf(inputs[index]).Unit);
        MathBlockUnit unit;
        try
        {
            unit = MathBlockCatalog.Standard.Get(identifier, 1).ResolveOutputType(scalarTypes).Unit;
        }
        catch (InvalidOperationException exception)
        {
            throw Refuse(symbol, state, inputs, exception.Message);
        }
        var form = ApplyElement(state, symbol, "elementwise." + identifier, 1, [.. inputs, Number(state, 0f, unit)]);
        var allValid = state.Builder.Apply(
            "boolean-vector.all",
            1,
            state.Builder.Apply("elementwise-valid." + identifier, 1, inputs));
        if (state.Active is { } active)
            allValid = state.Builder.Apply("boolean.or", 1, allValid, state.Builder.Apply("boolean.not", 1, active));
        var gate = state.Builder.Apply("scalar.reciprocal", 1, Indicator(state, allValid));
        return state.Builder.Apply("vector.scale", 1, form, gate);
    }
}
