using System.Globalization;
using System.Security.Cryptography;
using System.Text;
using System.Xml;
using Supprocom.MathBlocks;
using static MathBlocks.ProfileGenerator.ProfileArtifactWriter;

namespace MathBlocks.ProfileGenerator;

/// <summary>Creates the generated artifacts of one Formula Interchange profile version.</summary>
internal static class FormulaProfileArtifacts
{
    // The published formula profile versions.
    internal const int FirstProfileVersion = 1, SecondProfileVersion = 2, ThirdProfileVersion = 3;

    private const string OpenMathVersion = "2.0";
    private const string ContentMathMlVersion = "3.0";
    private const string MappingNamespacePrefix = "https://supprocom.github.io/MathBlocks/formula-mapping/";
    private const string Profile1MappingNamespace = "https://supprocom.github.io/MathBlocks/formula-mapping/1";
    private const string Profile1MappingsResource =
        "Supprocom.MathBlocks.Formula.v1.mathblocks_formula_mappings1.xml";
    private const string OfficialContentDictionaryBase = "http://www.openmath.org/cd";
    private const string PublishedBase =
        "https://raw.githubusercontent.com/Supprocom/MathBlocks/main/formula/v";

    private static readonly (string Name, string Version)[] OfficialDictionaries =
    [
        ("arith1", "3"),
        ("complex1", "3"),
        ("logic1", "4"),
        ("relation1", "3"),
        ("rounding1", "3"),
        ("transc1", "3")
    ];

    // The dictionaries of the standard operators that Profile 3 adds.
    private static readonly (string Name, string Version)[] ThirdProfileDictionaries =
    [
        ("linalg1", "3"),
        ("minmax1", "3"),
        ("s_data1", "3"),
        ("set1", "3")
    ];

    /// <summary>Gets the operation mappings of a profile version at generation time.</summary>
    /// <remarks>
    /// Profile 1 is read from its embedded Profile 1 mapping artifact. Profile 2 maps every
    /// operation of the standard catalog without the Profile 2 descriptor, so that the artifacts
    /// can be generated before its hash locks are updated: an operation keeps its Profile 1 public
    /// content-dictionary symbol, and every other operation gets a symbol in
    /// mathblocks_formula_operations2.
    /// </remarks>
    internal static GeneratedMapping[] Mappings(int version) => version switch
    {
        FirstProfileVersion => LoadProfile1Mappings(),
        SecondProfileVersion => Mappings(version, MathBlockCatalog.Standard.Operations),
        ThirdProfileVersion => [.. Mappings(version, MathBlockCatalog.Standard.Operations).Select(WithStandardOperator)],
        _ => throw new ArgumentOutOfRangeException(nameof(version))
    };

    // Profile 3 writes the standard's operator for the operations of the table.
    private static GeneratedMapping WithStandardOperator(GeneratedMapping mapping)
    {
        if (MathBlockFormulaStandardOperators.Find(mapping.Operation.Identifier) is not { } row)
            return mapping;
        return mapping with
        {
            Classification = row.IsStructured
                ? MappingClassification.CanonicalPatternMapping
                : mapping.Classification,
            Kind = MappingKind.OfficialContentDictionary,
            Symbol = new FormulaSymbol(OfficialContentDictionaryBase, row.Dictionary, row.Name)
        };
    }

    /// <summary>Maps operations for a profile version above 1 by the Profile 2 rule.</summary>
    internal static GeneratedMapping[] Mappings(
        int version,
        IReadOnlyList<MathBlockOperation> operations)
    {
        var official = new Dictionary<string, FormulaSymbol>(StringComparer.Ordinal);
        foreach (var mapping in LoadProfile1Mappings())
        {
            if (mapping.Kind == MappingKind.OfficialContentDictionary)
                official.Add(mapping.Operation.Identity, mapping.Symbol);
        }
        var suffix = version.ToString(CultureInfo.InvariantCulture);
        var contentDictionaryBase = string.Concat(PublishedBase, suffix);
        var operationDictionary = string.Concat("mathblocks_formula_operations", suffix);
        var result = new GeneratedMapping[operations.Count];
        for (var index = 0; index < result.Length; index++)
        {
            var operation = operations[index];
            result[index] = official.TryGetValue(operation.Identity, out var symbol)
                ? new GeneratedMapping(
                    operation,
                    MappingClassification.DirectMapping,
                    MappingKind.OfficialContentDictionary,
                    symbol)
                : new GeneratedMapping(
                    operation,
                    MappingClassification.DirectMapping,
                    MappingKind.MathBlocksExtension,
                    new FormulaSymbol(
                        contentDictionaryBase,
                        operationDictionary,
                        OperationSymbolName(operation)));
        }
        return result;
    }

    /// <summary>Computes the ordered mapping fingerprint that the runtime descriptor publishes.</summary>
    internal static string Fingerprint(int version, IReadOnlyList<GeneratedMapping> mappings)
    {
        var source = new StringBuilder();
        source
            .Append("mathblocks-formula-profile-")
            .Append(version.ToString(CultureInfo.InvariantCulture))
            .Append('\n');
        foreach (var mapping in mappings)
        {
            source
                .Append(mapping.Operation.Identity).Append('|')
                .Append(((int)mapping.Classification).ToString(CultureInfo.InvariantCulture)).Append('|')
                .Append(((int)mapping.Kind).ToString(CultureInfo.InvariantCulture)).Append('|')
                .Append(mapping.Symbol.ContentDictionaryBase).Append('|')
                .Append(mapping.Symbol.Dictionary).Append('|')
                .Append(mapping.Symbol.Name).Append('\n');
        }
        return Convert.ToHexString(SHA256.HashData(Encoding.UTF8.GetBytes(source.ToString())));
    }

    /// <summary>Creates the five generated artifacts of a profile version.</summary>
    internal static GeneratedArtifact[] Create(
        int version,
        IReadOnlyList<GeneratedMapping> mappings)
    {
        var text = TextFor(version);
        var suffix = version.ToString(CultureInfo.InvariantCulture);
        var context = new DictionaryContext(
            string.Concat(PublishedBase, suffix),
            suffix,
            OpenMathVersion,
            text);
        var formulaDictionary = string.Concat("mathblocks_formula", suffix);
        var operationDictionary = string.Concat("mathblocks_formula_operations", suffix);
        var valueDictionary = string.Concat("mathblocks_formula_values", suffix);
        var artifacts = new List<GeneratedArtifact>
        {
            CreateContentDictionary(
                context,
                formulaDictionary,
                "This content dictionary defines exact MathBlocks annotations for interoperable formula expressions.",
                [
                    new(
                        string.Concat("profile", suffix),
                        "attribution",
                        string.Format(
                            CultureInfo.InvariantCulture,
                            "This attribution contains the canonical MathBlocks OpenMath Profile {0} program for the selected formula output.",
                            // Formula Profile 3 carries the OpenMath Profile 2 program.
                            version == ThirdProfileVersion ? "2" : suffix))
                ])
        };

        artifacts.Add(CreateContentDictionary(
            context,
            operationDictionary,
            text.OperationDictionaryDescription,
            OperationDefinitions(
                mappings.Select(mapping => mapping.Operation),
                "exact MathBlocks operation",
                "arguments")));

        artifacts.Add(CreateContentDictionary(
            context,
            valueDictionary,
            "This content dictionary defines exact structured constants in MathBlocks formula expressions.",
            [
                new("vector", "application", "An ordered vector of binary64 values."),
                new("matrix", "application", "A row count, column count, and row-major binary64 matrix values."),
                new("complex", "application", "Real and imaginary binary64 components."),
                new("complex-vector", "application", "An ordered vector of complex values."),
                new("complex-matrix", "application", "A row count, column count, and row-major complex matrix values."),
                new("point-set", "application", "An ordered collection of two-dimensional points."),
                new("point", "application", "Two binary64 coordinates."),
                new("graph", "application", "A vertex count and ordered directed weighted edges."),
                new("edge", "application", "Source, target, and binary64 edge weight."),
                new("run-set", "application", "An ordered collection of runs."),
                new("run", "application", "Start, length, and binary64 run value."),
                new("boolean-vector", "application", "An ordered vector of Boolean values."),
                new("true", "constant", "The Boolean true value."),
                new("false", "constant", "The Boolean false value.")
            ]));

        var official = version == ThirdProfileVersion
            ? OfficialDictionaries.Concat(ThirdProfileDictionaries)
            : OfficialDictionaries;
        artifacts.Add(CreateContentDictionaryGroup(
            context,
            string.Concat("mathblocks_formula_profile", suffix),
            "This group defines lossless MathBlocks formula expressions in OpenMath and Strict Content MathML.",
            [
                .. new[] { formulaDictionary, operationDictionary, valueDictionary }.Select(context.Member),
                .. official.Select(dictionary =>
                    new GroupMember(dictionary.Name, dictionary.Version, OfficialContentDictionaryBase))
            ]));
        artifacts.Add(CreateMappings(context, mappings, Fingerprint(version, mappings)));
        return [.. artifacts];
    }

    private static GeneratedMapping[] LoadProfile1Mappings()
    {
        var byIdentity = new Dictionary<string, MathBlockOperation>(StringComparer.Ordinal);
        foreach (var operation in MathBlockCatalog.Standard.Operations)
            byIdentity.Add(operation.Identity, operation);

        using var stream = typeof(MathBlockCatalog).Assembly.GetManifestResourceStream(Profile1MappingsResource) ??
            throw new InvalidOperationException("An embedded formula profile artifact is missing.");
        using var reader = XmlReader.Create(
            stream,
            new XmlReaderSettings { DtdProcessing = DtdProcessing.Prohibit, XmlResolver = null });
        var result = new List<GeneratedMapping>();
        while (reader.ReadToFollowing("operation", Profile1MappingNamespace))
        {
            var identity = RequireAttribute(reader, "identity");
            if (byIdentity.TryGetValue(identity, out var operation))
            {
                var classification = RequireAttribute(reader, "classification") switch
                {
                    "direct-mapping" => MappingClassification.DirectMapping,
                    "canonical-pattern-mapping" => MappingClassification.CanonicalPatternMapping,
                    "unsupported" => MappingClassification.Unsupported,
                    _ => throw new InvalidOperationException("The formula mapping classification is invalid.")
                };
                var kind = RequireAttribute(reader, "kind") switch
                {
                    "official" => MappingKind.OfficialContentDictionary,
                    "mathblocks-extension" => MappingKind.MathBlocksExtension,
                    _ => throw new InvalidOperationException("The formula mapping kind is invalid.")
                };
                var symbol = new FormulaSymbol(
                    RequireAttribute(reader, "cdbase"),
                    RequireAttribute(reader, "cd"),
                    RequireAttribute(reader, "name"));
                result.Add(new GeneratedMapping(operation, classification, kind, symbol));
            }
        }
        return [.. result];
    }

    private static string RequireAttribute(XmlReader reader, string name) =>
        reader.GetAttribute(name) ??
        throw new InvalidOperationException($"The formula mapping attribute '{name}' is missing.");

    private static GeneratedArtifact CreateMappings(
        DictionaryContext context,
        IReadOnlyList<GeneratedMapping> mappings,
        string fingerprint)
    {
        var mappingNamespace = string.Concat(MappingNamespacePrefix, context.Version);
        return CreateArtifact(
            string.Concat("mathblocks_formula_mappings", context.Version, ".xml"),
            writer =>
            {
                writer.WriteStartElement("operation-mappings", mappingNamespace);
                writer.WriteAttributeString("profile", context.Version);
                writer.WriteAttributeString("openmath", OpenMathVersion);
                writer.WriteAttributeString("content-mathml", ContentMathMlVersion);
                writer.WriteAttributeString("count", mappings.Count.ToString(CultureInfo.InvariantCulture));
                writer.WriteAttributeString("fingerprint", fingerprint);
                foreach (var mapping in mappings)
                {
                    writer.WriteStartElement("operation", mappingNamespace);
                    writer.WriteAttributeString("identity", mapping.Operation.Identity);
                    writer.WriteAttributeString(
                        "arity",
                        mapping.Operation.Arity.ToString(CultureInfo.InvariantCulture));
                    writer.WriteAttributeString(
                        "classification",
                        mapping.Classification switch
                        {
                            MappingClassification.DirectMapping => "direct-mapping",
                            MappingClassification.CanonicalPatternMapping => "canonical-pattern-mapping",
                            MappingClassification.Unsupported => "unsupported",
                            _ => throw new InvalidOperationException(
                                "The formula mapping classification is invalid.")
                        });
                    writer.WriteAttributeString(
                        "kind",
                        mapping.Kind == MappingKind.OfficialContentDictionary
                            ? "official"
                            : "mathblocks-extension");
                    writer.WriteAttributeString("cdbase", mapping.Symbol.ContentDictionaryBase);
                    writer.WriteAttributeString("cd", mapping.Symbol.Dictionary);
                    writer.WriteAttributeString("name", mapping.Symbol.Name);
                    writer.WriteEndElement();
                }
                writer.WriteEndElement();
            });
    }

    // The human-readable text that differs between profile versions.
    private static ProfileText TextFor(int version) => version switch
    {
        FirstProfileVersion => new(
            "2026-09-20",
            "2031-09-20",
            "This content dictionary provides exact extension symbols for every operation in the MathBlocks 0.5.0 standard catalog."),
        SecondProfileVersion => new(
            "2026-11-02",
            "2031-11-02",
            "This content dictionary provides exact extension symbols for every operation in the MathBlocks 0.6.0 standard catalog."),
        ThirdProfileVersion => new(
            "2026-12-28",
            "2031-12-28",
            "This content dictionary provides exact extension symbols for every operation in the MathBlocks 0.7.6 standard catalog."),
        _ => throw new ArgumentOutOfRangeException(nameof(version))
    };

    /// <summary>Classifies how one operation is expressed by a formula vocabulary.</summary>
    internal enum MappingClassification
    {
        /// <summary>No classification has been assigned.</summary>
        None = 0,

        /// <summary>The operation maps to one content-dictionary symbol application.</summary>
        DirectMapping = 1,

        /// <summary>The operation maps to a fixed, normative expression pattern.</summary>
        CanonicalPatternMapping = 2,

        /// <summary>The operation cannot be represented by the vocabulary.</summary>
        Unsupported = 3
    }

    /// <summary>Identifies how a MathBlocks operation is represented in a formula.</summary>
    internal enum MappingKind
    {
        /// <summary>No formula symbol mapping has been selected.</summary>
        None = 0,

        /// <summary>The operation uses an established OpenMath content-dictionary symbol.</summary>
        OfficialContentDictionary = 1,

        /// <summary>The operation uses an exact symbol from the versioned MathBlocks dictionary.</summary>
        MathBlocksExtension = 2
    }

    /// <summary>Identifies one OpenMath content-dictionary symbol.</summary>
    internal readonly record struct FormulaSymbol(
        string ContentDictionaryBase,
        string Dictionary,
        string Name);

    /// <summary>Contains one operation mapping as the generator writes it.</summary>
    internal sealed record GeneratedMapping(
        MathBlockOperation Operation,
        MappingClassification Classification,
        MappingKind Kind,
        FormulaSymbol Symbol);
}
