using System.Globalization;
using System.Text;
using System.Xml;
using Supprocom.MathBlocks;

namespace MathBlocks.ProfileGenerator;

/// <summary>Writes the XML artifacts that the OpenMath and Formula Interchange profiles have in common.</summary>
internal static class ProfileArtifactWriter
{
    private const string ContentDictionaryNamespace = "http://www.openmath.org/OpenMathCD";
    private const string ContentDictionaryGroupNamespace = "http://www.openmath.org/OpenMathCDG";

    /// <summary>Creates one XML artifact from the elements that the callback writes.</summary>
    internal static GeneratedArtifact CreateArtifact(string fileName, Action<XmlWriter> writeRoot)
    {
        using var stream = new MemoryStream();
        using (var writer = XmlWriter.Create(
                   stream,
                   new XmlWriterSettings
                   {
                       Encoding = new UTF8Encoding(false),
                       Indent = true,
                       NewLineChars = "\n",
                       NewLineHandling = NewLineHandling.None
                   }))
        {
            writer.WriteStartDocument();
            writeRoot(writer);
            writer.WriteEndDocument();
        }
        return new GeneratedArtifact(fileName, stream.ToArray());
    }

    /// <summary>Creates one content dictionary.</summary>
    internal static GeneratedArtifact CreateContentDictionary(
        DictionaryContext context,
        string name,
        string description,
        IReadOnlyList<SymbolDefinition> definitions) =>
        CreateArtifact(string.Concat(name, ".ocd"), writer =>
        {
            writer.WriteStartElement("CD", ContentDictionaryNamespace);
            writer.WriteAttributeString("version", context.OpenMathVersion);
            WriteElement(writer, ContentDictionaryNamespace, "CDName", name);
            WriteElement(writer, ContentDictionaryNamespace, "CDBase", context.ContentDictionaryBase);
            WriteElement(
                writer,
                ContentDictionaryNamespace,
                "CDURL",
                string.Concat(context.ContentDictionaryBase, "/", name, ".ocd"));
            WriteElement(writer, ContentDictionaryNamespace, "CDReviewDate", context.Text.ReviewDate);
            WriteElement(writer, ContentDictionaryNamespace, "CDStatus", "private");
            WriteElement(writer, ContentDictionaryNamespace, "CDDate", context.Text.Date);
            WriteElement(writer, ContentDictionaryNamespace, "CDVersion", context.Version);
            WriteElement(writer, ContentDictionaryNamespace, "CDRevision", "0");
            WriteElement(writer, ContentDictionaryNamespace, "Description", description);

            for (var index = 0; index < definitions.Count; index++)
            {
                var definition = definitions[index];
                writer.WriteStartElement("CDDefinition", ContentDictionaryNamespace);
                WriteElement(writer, ContentDictionaryNamespace, "Name", definition.Name);
                WriteElement(writer, ContentDictionaryNamespace, "Role", definition.Role);
                WriteElement(writer, ContentDictionaryNamespace, "Description", definition.Description);
                writer.WriteEndElement();
            }

            writer.WriteEndElement();
        });

    /// <summary>Creates one content dictionary group.</summary>
    internal static GeneratedArtifact CreateContentDictionaryGroup(
        DictionaryContext context,
        string name,
        string description,
        IReadOnlyList<GroupMember> members) =>
        CreateArtifact(string.Concat(name, ".cdg"), writer =>
        {
            writer.WriteStartElement("CDGroup", ContentDictionaryGroupNamespace);
            writer.WriteAttributeString("version", context.OpenMathVersion);
            WriteElement(writer, ContentDictionaryGroupNamespace, "CDGroupName", name);
            WriteElement(writer, ContentDictionaryGroupNamespace, "CDGroupVersion", context.Version);
            WriteElement(writer, ContentDictionaryGroupNamespace, "CDGroupRevision", "0");
            WriteElement(
                writer,
                ContentDictionaryGroupNamespace,
                "CDGroupURL",
                string.Concat(context.ContentDictionaryBase, "/", name, ".cdg"));
            WriteElement(writer, ContentDictionaryGroupNamespace, "CDGroupDescription", description);

            foreach (var member in members)
            {
                writer.WriteStartElement("CDGroupMember", ContentDictionaryGroupNamespace);
                WriteElement(writer, ContentDictionaryGroupNamespace, "CDName", member.Name);
                WriteElement(writer, ContentDictionaryGroupNamespace, "CDVersion", member.Version);
                WriteElement(
                    writer,
                    ContentDictionaryGroupNamespace,
                    "CDURL",
                    string.Concat(member.ContentDictionaryBase, "/", member.Name, ".ocd"));
                writer.WriteEndElement();
            }

            writer.WriteEndElement();
        });

    /// <summary>Creates the ordered symbol definitions of a profile's operations.</summary>
    internal static SymbolDefinition[] OperationDefinitions(
        IEnumerable<MathBlockOperation> operations,
        string subject,
        string operands) =>
        [
            .. operations
                .Select(operation => new SymbolDefinition(
                    OperationSymbolName(operation),
                    "application",
                    string.Create(
                        CultureInfo.InvariantCulture,
                        $"This application identifies {subject} {operation.Identity}. It requires {operation.Arity} ordered {operands}.")))
                .OrderBy(definition => definition.Name, StringComparer.Ordinal)
        ];

    /// <summary>Names the symbol of an operation in a generated content dictionary.</summary>
    internal static string OperationSymbolName(MathBlockOperation operation) =>
        string.Concat(
            "op.",
            operation.Identifier,
            ".v",
            operation.Version.ToString(CultureInfo.InvariantCulture));

    private static void WriteElement(XmlWriter writer, string ns, string name, string value)
    {
        writer.WriteStartElement(name, ns);
        writer.WriteString(value);
        writer.WriteEndElement();
    }

    /// <summary>Holds the human-readable text that differs between profile versions.</summary>
    internal sealed record ProfileText(
        string Date,
        string ReviewDate,
        string OperationDictionaryDescription);

    /// <summary>Contains one generated artifact file name and its exact bytes.</summary>
    internal sealed record GeneratedArtifact(string Name, byte[] Content);

    /// <summary>Contains one symbol of a content dictionary.</summary>
    internal sealed record SymbolDefinition(string Name, string Role, string Description);

    /// <summary>Contains one content dictionary that a group lists.</summary>
    internal sealed record GroupMember(string Name, string Version, string ContentDictionaryBase);

    /// <summary>Holds what the dictionaries and the group of one profile version share.</summary>
    internal sealed record DictionaryContext(
        string ContentDictionaryBase,
        string Version,
        string OpenMathVersion,
        ProfileText Text)
    {
        /// <summary>Describes a dictionary of this profile version as a group member.</summary>
        internal GroupMember Member(string name) => new(name, Version, ContentDictionaryBase);
    }
}
