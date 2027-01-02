using System.Globalization;
using System.Xml;
using Supprocom.MathBlocks;
using static MathBlocks.ProfileGenerator.ProfileArtifactWriter;

namespace MathBlocks.ProfileGenerator;

/// <summary>Creates the generated content dictionaries of one OpenMath profile version.</summary>
internal static class OpenMathProfileArtifacts
{
    // The published profile versions.
    internal const int FirstProfileVersion = 1, SecondProfileVersion = 2;

    private const string OpenMathStandardVersion = "2.0";
    private const string ContentDictionaryNamespace = "http://www.openmath.org/OpenMathCD";
    private const string Profile1OperationsResource =
        "Supprocom.MathBlocks.OpenMath.v1.mathblocks_operations1.ocd";
    private const string PublishedBase =
        "https://raw.githubusercontent.com/Supprocom/MathBlocks/main/openmath/v";

    /// <summary>Gets the operations of a profile version at generation time.</summary>
    /// <remarks>
    /// Profile 1 is the frozen operation list from its embedded Profile 1 content dictionary.
    /// Profile 2 is every operation of the standard catalog, read without the Profile 2 descriptor
    /// so that the artifacts can be generated before its hash locks are updated.
    /// </remarks>
    internal static IReadOnlyList<MathBlockOperation> Operations(int version) => version switch
    {
        FirstProfileVersion => LoadProfile1Operations(),
        SecondProfileVersion => MathBlockCatalog.Standard.Operations,
        _ => throw new ArgumentOutOfRangeException(nameof(version))
    };

    /// <summary>Creates the five generated artifacts of a profile version.</summary>
    internal static GeneratedArtifact[] Create(
        int version,
        IReadOnlyList<MathBlockOperation> operations)
    {
        var text = TextFor(version);
        var suffix = version.ToString(CultureInfo.InvariantCulture);
        var contentDictionaryBase = string.Concat(PublishedBase, suffix);
        var programDictionary = string.Concat("mathblocks_program", suffix);
        var operationDictionary = string.Concat("mathblocks_operations", suffix);
        var typeDictionary = string.Concat("mathblocks_types", suffix);
        var valueDictionary = string.Concat("mathblocks_values", suffix);
        var artifacts = new List<GeneratedArtifact>();
        var context = new DictionaryContext(contentDictionaryBase, suffix, OpenMathStandardVersion, text);

        artifacts.Add(CreateContentDictionary(
            context,
            programDictionary,
            "This content dictionary defines the MathBlocks program envelope and its ordered program nodes.",
            [
                new("program", "application", "This application contains one ordered node collection and one ordered output collection."),
                new("nodes", "application", "This application contains program nodes in their canonical order."),
                new("input", "application", "This application defines one named and typed program input."),
                new("constant", "application", "This application defines one typed program constant."),
                new("outputs", "application", "This application contains named program outputs in their canonical order."),
                new("output", "application", "This application defines one named output and its local node reference.")
            ]));

        artifacts.Add(CreateContentDictionary(
            context,
            operationDictionary,
            text.OperationDictionaryDescription,
            OperationDefinitions(operations, "MathBlocks operation", "operand references")));

        artifacts.Add(CreateContentDictionary(
            context,
            typeDictionary,
            "This content dictionary defines MathBlocks value types, shapes, units, and rational dimensions.",
            [
                new("type", "application", "This application defines one MathBlocks value type, unit, row count, and column count."),
                new("scalar", "constant", "This symbol identifies the scalar value kind."),
                new("boolean", "constant", "This symbol identifies the Boolean value kind."),
                new("complex", "constant", "This symbol identifies the complex value kind."),
                new("vector", "constant", "This symbol identifies the vector value kind."),
                new("matrix", "constant", "This symbol identifies the matrix value kind."),
                new("complex-vector", "constant", "This symbol identifies the complex-vector value kind."),
                new("complex-matrix", "constant", "This symbol identifies the complex-matrix value kind."),
                new("point-set", "constant", "This symbol identifies the point-set value kind."),
                new("graph", "constant", "This symbol identifies the graph value kind."),
                new("run-set", "constant", "This symbol identifies the run-set value kind."),
                new("boolean-vector", "constant", "This symbol identifies the Boolean-vector value kind."),
                new("unit", "application", "This application defines the four rational dimensions of a MathBlocks unit."),
                new("rational", "application", "This application defines a normalized integer numerator and a positive denominator.")
            ]));

        artifacts.Add(CreateContentDictionary(
            context,
            valueDictionary,
            "This content dictionary defines exact MathBlocks structured constant values.",
            [
                new("vector", "application", "This application defines an ordered vector of binary64 values."),
                new("matrix", "application", "This application defines a row-major matrix of binary64 values."),
                new("complex", "application", "This application defines one complex value from real and imaginary binary64 values."),
                new("complex-vector", "application", "This application defines an ordered vector of complex values."),
                new("complex-matrix", "application", "This application defines a row-major matrix of complex values."),
                new("point-set", "application", "This application defines an ordered set of two-dimensional points."),
                new("point", "application", "This application defines one two-dimensional point."),
                new("graph", "application", "This application defines a graph vertex count and an ordered edge collection."),
                new("edge", "application", "This application defines one directed weighted graph edge."),
                new("run-set", "application", "This application defines an ordered run collection."),
                new("run", "application", "This application defines one run start, length, and binary64 value."),
                new("boolean-vector", "application", "This application defines an ordered vector of Boolean values."),
                new("true", "constant", "This symbol defines the Boolean true value."),
                new("false", "constant", "This symbol defines the Boolean false value.")
            ]));

        artifacts.Add(CreateContentDictionaryGroup(
            context,
            string.Concat("mathblocks_profile", suffix),
            "This group defines the deterministic MathBlocks OpenMath program profile.",
            [
                .. new[] { programDictionary, operationDictionary, typeDictionary, valueDictionary }
                    .Select(context.Member)
            ]));
        return [.. artifacts];
    }

    private static MathBlockOperation[] LoadProfile1Operations()
    {
        var bySymbol = new Dictionary<string, MathBlockOperation>(StringComparer.Ordinal);
        foreach (var operation in MathBlockCatalog.Standard.Operations)
            bySymbol.Add(OperationSymbolName(operation), operation);

        using var stream = typeof(MathBlockCatalog).Assembly.GetManifestResourceStream(Profile1OperationsResource) ??
            throw new InvalidOperationException("An embedded OpenMath profile artifact is missing.");
        using var reader = XmlReader.Create(
            stream,
            new XmlReaderSettings { DtdProcessing = DtdProcessing.Prohibit, XmlResolver = null });
        var result = new List<MathBlockOperation>();
        while (reader.ReadToFollowing("Name", ContentDictionaryNamespace))
        {
            var name = reader.ReadElementContentAsString();
            if (bySymbol.TryGetValue(name, out var operation))
                result.Add(operation);
        }
        return [.. result];
    }

    // The human-readable text that differs between profile versions.
    private static ProfileText TextFor(int version) => version switch
    {
        FirstProfileVersion => new(
            "2026-09-03",
            "2031-09-03",
            "This content dictionary defines the exact operations in the MathBlocks 0.4.0 standard catalog."),
        SecondProfileVersion => new(
            "2026-11-02",
            "2031-11-02",
            "This content dictionary defines the exact operations in the MathBlocks 0.6.0 standard catalog."),
        _ => throw new ArgumentOutOfRangeException(nameof(version))
    };
}
