namespace Supprocom.MathBlocks;

// How Profile 3 writes an operation with the standard's operator where the standard's form is more than the operator on the same arguments.
public static partial class MathBlockFormulaInterchange
{
    // UGG override: UGG7001
    // Why: the degree of a square root is 2 by mathematical definition.
    private const float SquareRootDegree = 2f;

    // UGG override: UGG7001
    // Why: the base of a binary logarithm is 2 by mathematical definition.
    private const float BinaryLogarithmBase = 2f;

    // UGG override: UGG7001
    // Why: the base of a common logarithm is 10 by mathematical definition.
    private const float CommonLogarithmBase = 10f;

    // One thing to write: a node of the program, a number, a symbol by itself or an application that is not a node.
    private sealed record FormulaPart(
        int Node,
        float? Number = null,
        MathBlockFormulaSymbol? Symbol = null,
        FormulaPart[]? Arguments = null)
    {
        // UGG override: UGG7001
        // Why: sentinel outside valid non-negative program node indices, marking a part that is not a node.
        internal const int NoNode = -1;
    }

    private static FormulaPart StandardSymbol(string dictionary, string name) =>
        new(FormulaPart.NoNode, Symbol: new MathBlockFormulaSymbol(OfficialContentDictionaryBase, dictionary, name));

    /// <summary>The operator and the arguments that are written for an operation node.</summary>
    private static (MathBlockFormulaSymbol Symbol, FormulaPart[] Arguments) WrittenApplication(
        FormulaSelection selection,
        int index)
    {
        var node = selection.Program.Nodes[index];
        var standard = ReferenceEquals(selection.Profile, Profile3);
        if (standard && TryGetCheckedElementwise(selection, index, out var symbol, out var arguments))
            return (symbol, arguments);
        var mapping = RequireMapping(selection.Profile, node.Operation, false);
        var inputs = ToParts(node.Inputs);
        return (mapping.Symbol, standard ? StandardArguments(mapping.Identity, inputs) : inputs);
    }

    private static FormulaPart[] ToParts(int[] inputs)
    {
        var parts = new FormulaPart[inputs.Length];
        for (var index = 0; index < inputs.Length; index++)
            parts[index] = new FormulaPart(inputs[index]);
        return parts;
    }

    private static FormulaPart[] StandardArguments(string identity, FormulaPart[] inputs) =>
        identity[..identity.LastIndexOf('@')] switch
        {
            "scalar.square-root" or "vector.square-root" => [inputs[0], new FormulaPart(FormulaPart.NoNode, SquareRootDegree)],
            "scalar.binary-logarithm" => [new FormulaPart(FormulaPart.NoNode, BinaryLogarithmBase), inputs[0]],
            "scalar.common-logarithm" => [new FormulaPart(FormulaPart.NoNode, CommonLogarithmBase), inputs[0]],
            "scalar.maximum" or "scalar.minimum" =>
                [StandardSymbol("set1", "set") with { Arguments = inputs }],
            // The symbol takes the degree, the point and the data.
            "statistics.raw-moment" => [inputs[1], new FormulaPart(FormulaPart.NoNode, 0f), inputs[0]],
            "statistics.central-moment" => [inputs[1], StandardSymbol("s_data1", "mean"), inputs[0]],
            _ => inputs
        };

    /// <summary>
    /// The import of a standard function of vectors that no single vector operation has builds: the elementwise operation, made invalid as a
    /// whole when one element is outside the domain. That is the function itself, element by element, so it is written as such.
    /// </summary>
    private static bool TryGetCheckedElementwise(
        FormulaSelection selection,
        int index,
        out MathBlockFormulaSymbol symbol,
        out FormulaPart[] arguments)
    {
        symbol = default;
        arguments = [];
        var nodes = selection.Program.Nodes;
        if (!TryGetApplication(nodes, index, "vector.scale", out var scale) ||
            !TryGetApplication(nodes, scale[1], "scalar.reciprocal", out var reciprocal) ||
            !TryGetApplication(nodes, reciprocal[0], "scalar.select", out var select) ||
            !IsScalarConstant(nodes, select[1], 1f) || !IsScalarConstant(nodes, select[2], 0f) ||
            !TryGetApplication(nodes, select[0], "boolean-vector.all", out var all) ||
            nodes[all[0]].Operation is not { } validity || nodes[scale[0]].Operation is not { } form)
        {
            return false;
        }
        const string validityFamily = "elementwise-valid.";
        const string formFamily = "elementwise.";
        if (!validity.Identifier.StartsWith(validityFamily, StringComparison.Ordinal))
            return false;
        var identifier = validity.Identifier[validityFamily.Length..];
        // The import of these gives the vector operation, so the checked form of them is not what the standard operator means on the way back.
        if (string.Equals(identifier, "scalar.absolute", StringComparison.Ordinal) ||
            string.Equals(identifier, "scalar.square-root", StringComparison.Ordinal) ||
            string.Equals(identifier, "scalar.natural-logarithm", StringComparison.Ordinal) ||
            string.Equals(identifier, "scalar.exponential", StringComparison.Ordinal) ||
            !string.Equals(form.Identifier, formFamily + identifier, StringComparison.Ordinal))
        {
            return false;
        }
        var checkedInputs = nodes[all[0]].Inputs;
        var formInputs = nodes[scale[0]].Inputs;
        // The last input of the form is the fill, which no element gets when all are inside the domain.
        if (formInputs.Length != checkedInputs.Length + 1 || !formInputs.AsSpan(0, checkedInputs.Length).SequenceEqual(checkedInputs))
            return false;
        var operation = selection.Profile.OpenMathProfile.Registry.Get(identifier, 1);
        if (!selection.Profile.TryGetOperationMapping(operation, out var mapping) ||
            mapping.Kind != MathBlockFormulaMappingKind.OfficialContentDictionary)
        {
            return false;
        }
        symbol = mapping.Symbol;
        arguments = StandardArguments(mapping.Identity, ToParts(checkedInputs));
        return true;
    }

    private static bool TryGetApplication(MathBlockProgram.Node[] nodes, int index, string identifier, out int[] inputs)
    {
        var node = nodes[index];
        inputs = node.Inputs;
        return node.Kind == MathBlockProgramBuilder.NodeKind.Operation && node.Operation is { } operation &&
            string.Equals(operation.Identifier, identifier, StringComparison.Ordinal);
    }

    private static bool IsScalarConstant(MathBlockProgram.Node[] nodes, int index, float value)
    {
        var node = nodes[index];
        return node.Kind == MathBlockProgramBuilder.NodeKind.Constant && node.Value.Type.Kind == MathBlockValueKind.Scalar &&
            node.Value.AsScalar() == value;
    }
}
