using System.Diagnostics;
using System.Runtime.InteropServices;
using static Supprocom.MathBlocks.MathBlockInterchangeShapes;

namespace Supprocom.MathBlocks;

// The standard's vectors, matrices, statistics, selector and piecewise.
public static partial class MathBlockFormulaInterchange
{
    private static int[] ParseAll(
        List<FormulaXmlElement> arguments,
        VisibleExpressionState state,
        MathBlockFormulaFormat format,
        int depth)
    {
        var result = new int[arguments.Count];
        for (var index = 0; index < result.Length; index++)
            result[index] = ParseExpression(arguments[index], state, format, depth + 1);
        return result;
    }

    private static void RequireCount(MathBlockFormulaSymbol symbol, int[] inputs, int count)
    {
        if (inputs.Length != count)
            throw new FormatException($"The operator '{SymbolName(symbol)}' takes {count} argument(s), not {inputs.Length}.");
    }

    /// <summary>The standard symbols that build, take apart or reduce vectors and matrices.</summary>
    private static bool TryParseArrayApplication(
        MathBlockFormulaSymbol symbol,
        List<FormulaXmlElement> arguments,
        bool elementForm,
        VisibleExpressionState state,
        MathBlockFormulaFormat format,
        int depth,
        out int node)
    {
        node = 0;
        int[] inputs;
        switch (symbol.Dictionary, symbol.Name)
        {
            case ("s_data1", "mean"):
                node = ParseStatistic(symbol, "vector.mean", arguments, state, format, depth);
                return true;
            case ("s_data1", "median"):
                node = ParseStatistic(symbol, "vector.median", arguments, state, format, depth);
                return true;
            case ("s_data1", "sdev"):
                node = ParseStatistic(symbol, "statistics.population-standard-deviation", arguments, state, format, depth);
                return true;
            case ("s_data1", "variance"):
                node = ParseStatistic(symbol, "statistics.population-variance", arguments, state, format, depth);
                return true;
            case ("s_data1", "moment"):
                node = ParseMoment(symbol, arguments, elementForm, state, format, depth);
                return true;
            case ("complex1", "real"):
            case ("complex1", "imaginary"):
                node = ParseComplexPart(symbol, ParseAll(arguments, state, format, depth), state);
                return true;
            case ("linalg1", "determinant"):
                inputs = ParseAll(arguments, state, format, depth);
                RequireCount(symbol, inputs, 1);
                node = ApplyDeterminant(symbol, inputs[0], state);
                return true;
            case ("linalg1", "transpose"):
                inputs = ParseAll(arguments, state, format, depth);
                RequireCount(symbol, inputs, 1);
                node = ApplyTranspose(symbol, inputs[0], state);
                return true;
            case ("linalg1", "scalarproduct"):
                inputs = ParseAll(arguments, state, format, depth);
                RequireCount(symbol, inputs, BinaryArity);
                node = ApplyElement(state, symbol, "vector.dot", 1, Guard(state, symbol, "vector.dot", inputs));
                return true;
            case ("linalg1", "outerproduct"):
                inputs = ParseAll(arguments, state, format, depth);
                RequireCount(symbol, inputs, BinaryArity);
                node = ApplyElement(state, symbol, "matrix.outer-product", 1, Guard(state, symbol, "matrix.outer-product", inputs));
                return true;
            case ("linalg1", "selector") when elementForm:
                // The element takes the object and then the indices.
                inputs = ParseAll(arguments, state, format, depth);
                if (inputs.Length is not (2 or 3))
                    throw new FormatException("The operator 'selector' takes a vector and an index, or a matrix, a row and an optional column.");
                node = ApplySelector(symbol, inputs[0], inputs[1..], state);
                return true;
            case ("linalg1", "vector_selector") when !elementForm:
                // The symbols take the indices and then the object.
                inputs = ParseAll(arguments, state, format, depth);
                RequireCount(symbol, inputs, BinaryArity);
                node = ApplySelector(symbol, inputs[1], [inputs[0]], state);
                return true;
            case ("linalg1", "matrix_selector") when !elementForm:
                inputs = ParseAll(arguments, state, format, depth);
                RequireCount(symbol, inputs, 3);
                if (state.Builder.TypeOf(inputs[2]).Kind != MathBlockValueKind.Matrix)
                    throw Refuse(symbol, state, inputs, "its last argument has to be a matrix.");
                // UGG override: UGG7001
                // Why: OpenMath linalg1:matrix_selector passes the row and column indices (2 arguments) before the matrix.
                node = ApplySelector(symbol, inputs[2], inputs[..2], state);
                return true;
            case ("linalg2", "vector"):
                node = BuildVector(state, symbol, ParseAll(arguments, state, format, depth));
                return true;
            case ("linalg2", "matrix"):
                node = ParseMatrix(symbol, arguments, state, format, depth);
                return true;
            case ("linalg2", "matrixrow"):
                throw new FormatException("The operator 'linalg2:matrixrow' is a row of a matrix and is imported only inside one.");
            case ("piece1", "piecewise"):
                node = ParsePiecewise(arguments, state, format, depth);
                return true;
            case ("piece1", "piece"):
            case ("piece1", "otherwise"):
                throw new FormatException($"The operator '{SymbolName(symbol)}' is imported only inside a piecewise.");
            default:
                return false;
        }
    }

    // The data of a statistic: one vector, or the numbers themselves.
    private static int Data(MathBlockFormulaSymbol symbol, int[] inputs, VisibleExpressionState state)
    {
        if (inputs.Length == 0)
            throw new FormatException($"The operator '{SymbolName(symbol)}' of no values is not defined.");
        // UGG override: UGG7001
        // Why: a single vector argument is already the statistic's data vector; multiple scalars or a single scalar are packed into one.
        if (inputs.Length == 1 && state.Builder.TypeOf(inputs[0]).Kind == MathBlockValueKind.Vector)
            return inputs[0];
        return BuildVector(state, symbol, inputs);
    }

    private static int ParseStatistic(
        MathBlockFormulaSymbol symbol,
        string identifier,
        List<FormulaXmlElement> arguments,
        VisibleExpressionState state,
        MathBlockFormulaFormat format,
        int depth)
    {
        var data = Data(symbol, ParseAll(arguments, state, format, depth), state);
        return ApplyElement(state, symbol, identifier, 1, Guard(state, symbol, identifier, [data]));
    }

    private static FormulaXmlElement OnlyChild(FormulaXmlElement element)
    {
        RequireFormulaWhitespace(element);
        // UGG override: UGG7001
        // Why: a wrapper element such as <degree>, <momentabout>, or <otherwise> holds exactly one child; any other count throws FormatException below.
        return element.Children.Length == 1
            ? element.Children[0]
            : throw new FormatException($"The element <{element.LocalName}> has to hold one value.");
    }

    private static bool IsMeanSymbol(FormulaXmlElement element)
    {
        if (IsFormulaElement(element, "mean", MathMlNamespace))
            return element.Children.Length == 0 && IsFormulaWhitespace(element.Text);
        if (!IsFormulaElement(element, "csymbol", MathMlNamespace) && !IsFormulaElement(element, "OMS", OpenMathNamespace))
            return false;
        var symbol = ParseFormulaSymbol(element, 0, false);
        return IsOfficialSymbol(symbol) &&
            string.Equals(symbol.Dictionary, "s_data1", StringComparison.Ordinal) &&
            string.Equals(symbol.Name, "mean", StringComparison.Ordinal);
    }

    // The element form has the optional qualifiers degree and momentabout; the symbol takes the degree, the point and the data.
    private static int ParseMoment(
        MathBlockFormulaSymbol symbol,
        List<FormulaXmlElement> arguments,
        bool elementForm,
        VisibleExpressionState state,
        MathBlockFormulaFormat format,
        int depth)
    {
        FormulaXmlElement? degree = null;
        FormulaXmlElement? about = null;
        var first = 0;
        if (elementForm)
        {
            for (; first < arguments.Count; first++)
            {
                if (degree is null && IsFormulaElement(arguments[first], "degree", MathMlNamespace))
                    degree = OnlyChild(arguments[first]);
                else if (about is null && IsFormulaElement(arguments[first], "momentabout", MathMlNamespace))
                    about = OnlyChild(arguments[first]);
                else
                    break;
            }
        }
        else if (arguments.Count >= BinaryArity)
        {
            degree = arguments[0];
            about = arguments[1];
            first = BinaryArity;
        }
        if (degree is null)
            throw new FormatException("The operator 's_data1:moment' needs its degree.");
        var order = ParseExpression(degree, state, format, depth + 1);
        if (state.TryGetConstant(order, out var constant) && constant.Type.Kind == MathBlockValueKind.Scalar &&
            constant.AsScalar() is var written && (written < 0f || written != Math.Truncate(written)))
        {
            throw new FormatException("The degree of the operator 's_data1:moment' has to be a whole number that is not negative.");
        }
        var aboutMean = about is not null && IsMeanSymbol(about);
        var point = about is null || aboutMean ? (int?)null : ParseExpression(about, state, format, depth + 1);
        var data = Data(symbol, ParseAll(arguments.GetRange(first, arguments.Count - first), state, format, depth), state);
        if (point is { } center && !(state.TryGetConstant(center, out var zero) && zero.Type.Kind == MathBlockValueKind.Scalar && zero.AsScalar() == 0f))
        {
            var negated = ApplyElement(state, symbol, "scalar.negate", 1, Guard(state, symbol, "scalar.negate", [center]));
            data = ApplyElement(state, symbol, "vector.add-scalar", 1, Guard(state, symbol, "vector.add-scalar", [data, negated]));
        }
        var identifier = aboutMean ? "statistics.central-moment" : "statistics.raw-moment";
        return ApplyElement(state, symbol, identifier, 1, Guard(state, symbol, identifier, [data, order]));
    }

    private static int ParseComplexPart(MathBlockFormulaSymbol symbol, int[] inputs, VisibleExpressionState state)
    {
        RequireCount(symbol, inputs, 1);
        var real = string.Equals(symbol.Name, "real", StringComparison.Ordinal);
        switch (state.Builder.TypeOf(inputs[0]).Kind)
        {
            case MathBlockValueKind.Scalar:
                // A real number is its own real part and has the imaginary part 0 (x - x is +0).
                return real ? inputs[0] : ApplyElement(state, symbol, "scalar.subtract", 1, inputs[0], inputs[0]);
            case MathBlockValueKind.ComplexVector:
                return ApplyElement(state, symbol, real ? "complex-vector.real" : "complex-vector.imaginary", 1, inputs);
            default:
                throw Refuse(symbol, state, inputs, "it is imported for real numbers and complex vectors; no operation gives a part of one complex number.");
        }
    }

    private static int ApplyDeterminant(MathBlockFormulaSymbol symbol, int matrix, VisibleExpressionState state)
    {
        if (state.Builder.TypeOf(matrix).Kind == MathBlockValueKind.Matrix && state.RowCount(matrix) == 1 && state.ColumnCount(matrix) == 1)
        {
            // The determinant of one element is that element.
            var row = state.Builder.Apply("matrix.row", 1, matrix, Number(state, 0f));
            return state.Builder.Apply("vector.index", 1, row, Number(state, 0f));
        }
        return ApplyElement(state, symbol, "matrix.determinant", 1, Guard(state, symbol, "matrix.determinant", [matrix]));
    }

    private static int ApplyTranspose(MathBlockFormulaSymbol symbol, int operand, VisibleExpressionState state)
    {
        var type = state.Builder.TypeOf(operand);
        // A vector is a column in the standard, so its transpose is a matrix of one row.
        if (type.Kind == MathBlockValueKind.Vector)
            return JoinRows(state, symbol, Guard(state, symbol, "matrix.transpose", [operand]), type.Rows);
        var result = ApplyElement(state, symbol, "matrix.transpose", 1, Guard(state, symbol, "matrix.transpose", [operand]));
        state.SetShape(result, state.ColumnCount(operand), state.RowCount(operand));
        return result;
    }

    // Indices count from 1 in the standard. One index of a matrix gives the row.
    private static int ApplySelector(MathBlockFormulaSymbol symbol, int operand, int[] indices, VisibleExpressionState state)
    {
        var kind = state.Builder.TypeOf(operand).Kind;
        int[] all = [operand, .. indices];
        // UGG override: UGG7001
        // Why: selecting from a vector takes a single index; any other index count or target kind is refused below.
        if (!(kind == MathBlockValueKind.Vector && indices.Length == 1) && kind != MathBlockValueKind.Matrix)
            throw Refuse(symbol, state, all, "it takes a vector and one index, or a matrix and a row and an optional column.");
        var guarded = Guard(state, symbol, "selector", all);
        var result = guarded[0];
        for (var position = 1; position < guarded.Length; position++)
        {
            var offset = ApplyElement(state, symbol, "scalar.subtract", 1, guarded[position], Number(state, 1f));
            var identifier = state.Builder.TypeOf(result).Kind == MathBlockValueKind.Matrix ? "matrix.row" : "vector.index";
            result = ApplyElement(state, symbol, identifier, 1, result, offset);
        }
        return result;
    }

    /// <summary>A vector of the given numbers: a constant when all are written, else built from the values.</summary>
    private static int BuildVector(VisibleExpressionState state, MathBlockFormulaSymbol symbol, int[] entries)
    {
        var unit = entries.Length == 0 ? default : state.Builder.TypeOf(entries[0]).Unit;
        var written = true;
        for (var index = 0; index < entries.Length; index++)
        {
            var type = state.Builder.TypeOf(entries[index]);
            if (type.Kind != MathBlockValueKind.Scalar || type.Unit != unit)
                throw Refuse(symbol, state, [entries[index]], "the elements have to be numbers of one unit.");
            written &= state.TryGetConstant(entries[index], out _);
        }
        if (written)
        {
            var values = new float[entries.Length];
            for (var index = 0; index < entries.Length; index++)
            {
                _ = state.TryGetConstant(entries[index], out var value);
                values[index] = value.AsScalar();
            }
            return state.Constant(MathBlockValue.Vector(values, unit));
        }
        // UGG override: UGG7001
        // Why: a one-element non-constant vector cannot use vector.pair and is built with vector.repeat of length 1.
        if (entries.Length == 1)
            return state.Builder.Apply("vector.repeat", 1, entries[0], Number(state, 1f));
        var parts = new List<int>((entries.Length + 1) / 2);
        // UGG override: UGG7001
        // Why: entries are grouped in pairs (step 2, checking that index + 1 exists) to build the vector with vector.pair.
        for (var index = 0; index + 1 < entries.Length; index += 2)
            parts.Add(state.Builder.Apply("vector.pair", 1, entries[index], entries[index + 1]));
        if (entries.Length % 2 != 0)
            parts[^1] = state.Builder.Apply("vector.append", 1, parts[^1], entries[^1]);
        return Concatenate(state, parts);
    }

    // The vectors one after the other, joined in pairs, so that each element is copied a logarithmic number of times.
    private static int Concatenate(VisibleExpressionState state, List<int> parts)
    {
        // UGG override: UGG7001
        // Why: pairwise concatenation (two by two, logarithmic copy depth) terminates once all parts are reduced to parts[0].
        while (parts.Count > 1)
        {
            var next = new List<int>((parts.Count + 1) / 2);
            // UGG override: UGG7001
            // Why: each reduction pass joins adjacent pairs of vectors, advancing by 2.
            for (var index = 0; index < parts.Count; index += 2)
            {
                // UGG override: UGG7001
                // Why: each reduction step pairs parts[index] with parts[index + 1] when a second vector remains.
                next.Add(index + 1 < parts.Count
                    ? state.Builder.Apply("vector.concatenate", 1, parts[index], parts[index + 1])
                    : parts[index]);
            }
            parts = next;
        }
        return parts[0];
    }

    // A matrix of the given row vectors, which all have the given number of elements (0 when the type does not say).
    private static int JoinRows(VisibleExpressionState state, MathBlockFormulaSymbol symbol, int[] rows, int columns)
    {
        var result = rows switch
        {
            [var only] => ApplyElement(
                state,
                symbol,
                "matrix.reshape",
                1,
                only,
                Number(state, 1f),
                columns > 0 ? Number(state, columns) : state.Builder.Apply("vector.length", 1, only)),
            [var first, var second, ..] => StackRows(state, symbol, first, second, rows),
            _ => throw new UnreachableException("A matrix has at least one row.")
        };
        state.SetShape(result, rows.Length, columns);
        return result;
    }

    private static int StackRows(VisibleExpressionState state, MathBlockFormulaSymbol symbol, int first, int second, int[] rows)
    {
        var result = ApplyElement(state, symbol, "matrix.stack-rows", 1, first, second);
        for (var row = BinaryArity; row < rows.Length; row++)
            result = ApplyElement(state, symbol, "matrix.append-row", 1, result, rows[row]);
        return result;
    }

    private static bool TryGetRowEntries(FormulaXmlElement element, out List<FormulaXmlElement> entries)
    {
        if (IsFormulaElement(element, "matrixrow", MathMlNamespace))
        {
            RequireFormulaWhitespace(element);
            entries = CopyChildren(element.Children);
            return true;
        }
        return TryGetOfficialApplication(element, "linalg2", "matrixrow", out entries);
    }

    private static bool TryGetOfficialApplication(
        FormulaXmlElement element,
        string dictionary,
        string name,
        out List<FormulaXmlElement> arguments)
    {
        arguments = [];
        if (!IsFormulaApplication(element) || element.Children.Length == 0)
            return false;
        var head = element.Children[0];
        if (!IsFormulaElement(head, "csymbol", MathMlNamespace) && !IsFormulaElement(head, "OMS", OpenMathNamespace))
            return false;
        var symbol = ParseFormulaSymbol(head, element.Children.Length - 1, false);
        if (!IsOfficialSymbol(symbol) ||
            !string.Equals(symbol.Dictionary, dictionary, StringComparison.Ordinal) ||
            !string.Equals(symbol.Name, name, StringComparison.Ordinal))
        {
            return false;
        }
        RequireFormulaWhitespace(element);
        arguments = WithoutFirst(element.Children);
        return true;
    }

    private static int ParseMatrix(
        MathBlockFormulaSymbol symbol,
        List<FormulaXmlElement> arguments,
        VisibleExpressionState state,
        MathBlockFormulaFormat format,
        int depth)
    {
        if (arguments.Count == 0)
            throw new FormatException("The operator 'linalg2:matrix' needs at least one row.");
        var rows = new int[arguments.Count][];
        for (var row = 0; row < rows.Length; row++)
        {
            if (!TryGetRowEntries(arguments[row], out var entries))
                throw new FormatException("The operator 'linalg2:matrix' is imported from its rows (matrixrow) only.");
            rows[row] = ParseAll(entries, state, format, depth + 1);
            if (rows[row].Length == 0 || rows[row].Length != rows[0].Length)
                throw new FormatException("The rows of the operator 'linalg2:matrix' need one common number of elements, at least one.");
        }
        var columns = rows[0].Length;
        var unit = state.Builder.TypeOf(rows[0][0]).Unit;
        var written = true;
        foreach (var row in rows)
        {
            foreach (var entry in row)
            {
                var type = state.Builder.TypeOf(entry);
                if (type.Kind != MathBlockValueKind.Scalar || type.Unit != unit)
                    throw Refuse(symbol, state, [entry], "the elements have to be numbers of one unit.");
                written &= state.TryGetConstant(entry, out _);
            }
        }
        if (written)
        {
            var values = new float[rows.Length * columns];
            for (var index = 0; index < values.Length; index++)
            {
                _ = state.TryGetConstant(rows[index / columns][index % columns], out var value);
                values[index] = value.AsScalar();
            }
            return state.Constant(MathBlockValue.Matrix(new MathBlockMatrix(rows.Length, columns, values), unit));
        }
        var vectors = new int[rows.Length];
        for (var row = 0; row < rows.Length; row++)
            vectors[row] = BuildVector(state, symbol, rows[row]);
        return JoinRows(state, symbol, vectors, columns);
    }

    // The element <piecewise> and the symbol piece1:piecewise: the pieces (value, condition) and at most one otherwise.
    private static int ParsePiecewise(
        List<FormulaXmlElement> arguments,
        VisibleExpressionState state,
        MathBlockFormulaFormat format,
        int depth)
    {
        var pieces = new List<(FormulaXmlElement Value, FormulaXmlElement Condition)>();
        FormulaXmlElement? otherwise = null;
        foreach (ref readonly var argument in CollectionsMarshal.AsSpan(arguments))
        {
            if (IsFormulaElement(argument, "piece", MathMlNamespace))
            {
                RequireFormulaWhitespace(argument);
                if (argument.Children.Length != BinaryArity)
                    throw new FormatException("The element <piece> of a piecewise takes a value and a condition.");
                pieces.Add((argument.Children[0], argument.Children[1]));
            }
            else if (TryGetOfficialApplication(argument, "piece1", "piece", out var parts))
            {
                if (parts.Count != BinaryArity)
                    throw new FormatException("The symbol 'piece1:piece' of a piecewise takes a value and a condition.");
                pieces.Add((parts[0], parts[1]));
            }
            else if (otherwise is null && IsFormulaElement(argument, "otherwise", MathMlNamespace))
            {
                otherwise = OnlyChild(argument);
            }
            else if (otherwise is null && TryGetOfficialApplication(argument, "piece1", "otherwise", out var rest) && rest.Count == 1)
            {
                otherwise = rest[0];
            }
            else
            {
                throw new FormatException("The operator 'piece1:piecewise' takes pieces and at most one otherwise.");
            }
        }
        if (pieces.Count == 0 && otherwise is null)
            throw new FormatException("The operator 'piece1:piecewise' has no piece.");

        var remaining = state.Active;
        var chosen = new int[pieces.Count];
        var values = new int[pieces.Count];
        for (var index = 0; index < pieces.Count; index++)
        {
            var condition = ParseBranch(pieces[index].Condition, remaining, state, format, depth);
            if (state.Builder.TypeOf(condition).Kind != MathBlockValueKind.Boolean)
                throw new FormatException($"The condition of a piece of a piecewise has to be true or false; it has the type {state.Builder.TypeOf(condition).Kind}.");
            chosen[index] = remaining is { } before ? state.Builder.Apply("boolean.and", 1, before, condition) : condition;
            values[index] = ParseBranch(pieces[index].Value, chosen[index], state, format, depth);
            var negated = state.Builder.Apply("boolean.not", 1, condition);
            remaining = remaining is { } earlier ? state.Builder.Apply("boolean.and", 1, earlier, negated) : negated;
        }
        var last = otherwise is null ? (int?)null : ParseBranch(otherwise, remaining, state, format, depth);
        if (pieces.Count == 0)
            return last ?? throw new UnreachableException("A piecewise without pieces has an otherwise branch.");

        var type = state.Builder.TypeOf(last ?? values[0]);
        foreach (var value in values)
        {
            var found = state.Builder.TypeOf(value);
            if (found.Kind != type.Kind || found.Unit != type.Unit ||
                type.Kind is not (MathBlockValueKind.Scalar or MathBlockValueKind.Boolean))
            {
                throw new FormatException(
                    $"The values of a piecewise have to be all numbers of one unit or all truth values; found {type.Kind} and {found.Kind}.");
            }
        }

        // Without an otherwise, no true piece gives an invalid result: the reciprocal of 0, only when nothing was chosen.
        var noneChosen = remaining ?? throw new UnreachableException("A piecewise with pieces tracks a remaining condition.");
        int MissingValue() =>
            state.Builder.Apply("scalar.reciprocal", 1, Indicator(state, state.Builder.Apply("boolean.not", 1, noneChosen)));
        if (type.Kind == MathBlockValueKind.Scalar)
        {
            var result = last ?? state.Builder.Apply("scalar.multiply", 1, MissingValue(), Number(state, 1f, type.Unit));
            for (var index = pieces.Count - 1; index >= 0; index--)
                result = state.Builder.Apply("scalar.select", 1, chosen[index], values[index], result);
            return result;
        }
        var truth = last is { } given
            ? state.Builder.Apply("boolean.and", 1, given, noneChosen)
            : state.Builder.Apply("scalar.not-equal", 1, MissingValue(), Number(state, 1f));
        for (var index = 0; index < pieces.Count; index++)
            truth = state.Builder.Apply("boolean.or", 1, truth, state.Builder.Apply("boolean.and", 1, chosen[index], values[index]));
        return truth;
    }

    // One condition or value of a piecewise. Its operations are guarded by the flag, and its identifiers are not seen outside it,
    // because a node computed under a guard has another value elsewhere.
    private static int ParseBranch(
        FormulaXmlElement element,
        int? active,
        VisibleExpressionState state,
        MathBlockFormulaFormat format,
        int depth)
    {
        var outer = state.Active;
        var known = state.Ids;
        state.Ids = new Dictionary<string, int>(known, StringComparer.Ordinal);
        state.Active = active;
        var result = ParseExpression(element, state, format, depth + BinaryArity);
        state.Active = outer;
        state.Ids = known;
        return result;
    }
}
