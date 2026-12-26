using System.Diagnostics.CodeAnalysis;
using System.Globalization;

namespace Supprocom.MathBlocks;

// An operation written by its own name: <csymbol>statistics.pearson-correlation</csymbol> or <OMS name="..."/>.
public static partial class MathBlockFormulaInterchange
{
    private const string OperationNamePrefix = "op.";

    private static readonly HashSet<string> BareContentElements = new(StringComparer.Ordinal)
    {
        "apply", "ci", "cn", "csymbol", "semantics", "piecewise", "vector", "matrix",
        "true", "false", "pi", "exponentiale", "eulergamma", "imaginaryi"
    };

    private static readonly HashSet<string> BareOpenMathElements = new(StringComparer.Ordinal)
    {
        "OMA", "OMV", "OMI", "OMF", "OMS", "OMATTR"
    };

    private static bool IsBareContentElement(string localName) => BareContentElements.Contains(localName);

    private static bool IsBareOpenMathElement(string localName) => BareOpenMathElements.Contains(localName);

    /// <summary>
    /// A symbol that names a catalog operation: without a cd, or in the operation dictionary of a profile. The name is the identifier,
    /// optionally with the version as <c>@1</c> or in the exported form <c>op.name.v1</c>; without a version it is the current one.
    /// </summary>
    private static bool TryGetNamedOperation(FormulaXmlElement head, [NotNullWhen(true)] out MathBlockOperation? operation)
    {
        operation = null;
        var openMath = IsFormulaElement(head, "OMS", OpenMathNamespace);
        if (!openMath && !IsFormulaElement(head, "csymbol", MathMlNamespace))
            return false;
        var dictionary = GetFormulaAttribute(head, "cd");
        if (dictionary is not null && !IsOperationDictionary(dictionary))
            return false;
        if (dictionary is null && GetFormulaAttribute(head, "definitionURL") is not null)
            return false;
        var name = openMath ? GetFormulaAttribute(head, "name") : head.Text.Trim();
        if (string.IsNullOrEmpty(name) || head.Children.Length != 0)
            return false;
        var version = 0;
        var at = name.LastIndexOf('@');
        if (name.StartsWith(OperationNamePrefix, StringComparison.Ordinal))
        {
            var mark = name.LastIndexOf(".v", StringComparison.Ordinal);
            if (mark <= OperationNamePrefix.Length || !TryReadVersion(name[(mark + 2)..], out version))
                return false;
            name = name[OperationNamePrefix.Length..mark];
        }
        else if (at >= 0)
        {
            if (!TryReadVersion(name[(at + 1)..], out version))
                return false;
            name = name[..at];
        }
        foreach (var candidate in MathBlockCatalog.Standard.Operations)
        {
            if (string.Equals(candidate.Identifier, name, StringComparison.Ordinal) &&
                (version == 0 ? operation is null || candidate.Version > operation.Version : candidate.Version == version))
            {
                operation = candidate;
            }
        }
        return operation is not null;
    }

    private static bool IsOperationDictionary(string dictionary)
    {
        foreach (var profile in Profiles)
        {
            if (string.Equals(dictionary, profile.FormulaOperationDictionary, StringComparison.Ordinal))
                return true;
        }
        return false;
    }

    private static bool TryReadVersion(string text, out int version) =>
        int.TryParse(text, NumberStyles.None, CultureInfo.InvariantCulture, out version) && version > 0;

    private static int ParseNamedApplication(
        FormulaXmlElement element,
        MathBlockOperation operation,
        VisibleExpressionState state,
        MathBlockFormulaFormat format,
        int depth)
    {
        var count = element.Children.Length - 1;
        if (count != operation.Arity)
            throw new FormatException($"The operation '{operation.Identifier}' takes {operation.Arity} argument(s), not {count}.");
        var inputs = new int[count];
        // An operation by name is calculated as written, also inside a piece that is not chosen: its operands get no harmless values,
        // which would be other data for it and could make it invalid on their own.
        var active = state.Active;
        state.Active = null;
        for (var index = 0; index < count; index++)
            inputs[index] = ParseExpression(element.Children[index + 1], state, format, depth + 1);
        state.Active = active;
        try
        {
            return state.Builder.Apply(operation.Identifier, operation.Version, inputs);
        }
        catch (Exception exception) when (exception is ArgumentException or InvalidOperationException)
        {
            var kinds = new string[inputs.Length];
            for (var index = 0; index < inputs.Length; index++)
                kinds[index] = state.Builder.TypeOf(inputs[index]).Kind.ToString();
            var found = string.Join(", ", kinds);
            throw new FormatException(
                $"The operation '{operation.Identifier}' cannot be applied to ({found}): {exception.Message}",
                exception);
        }
    }
}
