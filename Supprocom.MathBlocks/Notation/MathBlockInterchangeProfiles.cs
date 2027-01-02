using System.Globalization;
using System.Text;
using System.Xml;

namespace Supprocom.MathBlocks;

/// <summary>Defines the operation sets of the published OpenMath and formula profiles.</summary>
internal static class MathBlockInterchangeProfiles
{
    /// <summary>Gets the prefix used by exported operation symbol names.</summary>
    internal const string OperationNamePrefix = "op.";

    /// <summary>Gets the number of standard operations that Profile 1 binds.</summary>
    internal const int Profile1OperationCount = 337;

    /// <summary>Gets the number of active standard operations that Profile 1 resolves.</summary>
    internal const int Profile1ActiveOperationCount = 335;

    /// <summary>Gets the number of standard operations that Profile 2 binds.</summary>
    internal const int Profile2OperationCount = 675;

    private const string OperationVersionMarker = ".v";

    // Operations from MathBlocks 0.5.2 whose version 1 was replaced by a newer contract version.
    private static readonly HashSet<string> RetiredProfile1Identities = new(StringComparer.Ordinal)
    {
        "statistics.pseudomedian@1", "transport.minimum-assignment@1"
    };

    /// <summary>Resolves the frozen Profile 1 identities to exact registry instances.</summary>
    internal static MathBlockOperation[] ResolveProfile1(MathBlockRegistry registry)
    {
        var byIdentity = new Dictionary<string, MathBlockOperation>(StringComparer.Ordinal);
        for (var index = 0; index < registry.Operations.Count; index++)
            byIdentity.Add(registry.Operations[index].Identity, registry.Operations[index]);

        // The published Profile 1 operation dictionary names the 337 operations of MathBlocks
        // 0.5.2 in ordinal order. OpenMath Profile 1 and Formula Interchange Profile 1 bind exactly
        // these identities, whatever else the standard catalog later contains.
        using var stream = typeof(MathBlockInterchangeProfiles).Assembly.GetManifestResourceStream(
            "Supprocom.MathBlocks.OpenMath.v1.mathblocks_operations1.ocd") ??
            throw new InvalidOperationException("An embedded OpenMath profile artifact is missing.");
        using var reader = XmlReader.Create(stream);
        var result = new List<MathBlockOperation>();
        var definitionCount = 0;
        while (reader.ReadToFollowing("Name", "http://www.openmath.org/OpenMathCD"))
        {
            definitionCount++;
            var name = reader.ReadElementContentAsString();
            if (!TryParseOperationSymbolName(name, out var identifier, out var version))
                throw new InvalidOperationException($"The OpenMath profile names '{name}', which is not an operation symbol.");
            var identity = $"{identifier}@{version}";
            if (byIdentity.TryGetValue(identity, out var operation))
            {
                result.Add(operation);
            }
            else if (!RetiredProfile1Identities.Contains(identity))
            {
                throw new InvalidOperationException(
                    $"Profile 1 operation '{identity}' is missing from the standard catalog.");
            }
        }
        if (definitionCount != Profile1OperationCount)
        {
            throw new InvalidOperationException(
                $"Profile 1 requires exactly {Profile1OperationCount} operations.");
        }
        return [.. result];
    }

    /// <summary>Parses an exported operation symbol name of the form <c>op.&lt;identifier&gt;.v&lt;version&gt;</c>.</summary>
    internal static bool TryParseOperationSymbolName(
        string name,
        out string identifier,
        out int version)
    {
        identifier = string.Empty;
        version = 0;
        if (!name.StartsWith(OperationNamePrefix, StringComparison.Ordinal))
            return false;
        var mark = name.LastIndexOf(OperationVersionMarker, StringComparison.Ordinal);
        if (mark <= OperationNamePrefix.Length ||
            !TryReadVersion(name[(mark + OperationVersionMarker.Length)..], out version))
        {
            return false;
        }
        identifier = name[OperationNamePrefix.Length..mark];
        return true;
    }

    /// <summary>Parses a strictly positive invariant decimal operation version.</summary>
    internal static bool TryReadVersion(string text, out int version) =>
        int.TryParse(text, NumberStyles.None, CultureInfo.InvariantCulture, out version) && version > 0;

    /// <summary>Gets the distinct ascending versions registered for an operation identifier.</summary>
    internal static int[] GetRegisteredVersions(MathBlockRegistry registry, string identifier)
    {
        var versions = new List<int>();
        for (var index = 0; index < registry.Operations.Count; index++)
        {
            var candidate = registry.Operations[index];
            if (string.Equals(candidate.Identifier, identifier, StringComparison.Ordinal) &&
                !versions.Contains(candidate.Version))
            {
                versions.Add(candidate.Version);
            }
        }
        for (var index = 1; index < versions.Count; index++)
        {
            var current = versions[index];
            var position = index - 1;
            while (position >= 0 && versions[position] > current)
            {
                versions[position + 1] = versions[position];
                position--;
            }
            versions[position + 1] = current;
        }
        return [.. versions];
    }

    /// <summary>Formats registered operation versions as an invariant comma-separated list.</summary>
    internal static string FormatVersions(int[] versions)
    {
        if (versions.Length == MathBlockSampleSizes.Single)
            return versions[0].ToString(CultureInfo.InvariantCulture);
        var builder = new StringBuilder();
        for (var index = 0; index < versions.Length; index++)
        {
            if (index > 0)
                builder.Append(", ");
            builder.Append(versions[index].ToString(CultureInfo.InvariantCulture));
        }
        return builder.ToString();
    }

    /// <summary>Resolves every registry operation for Profile 2 in registry order.</summary>
    internal static MathBlockOperation[] ResolveProfile2(MathBlockRegistry registry)
    {
        var result = MathBlockCollectionPrimitives.Copy(registry.Operations);
        if (result.Length != Profile2OperationCount)
        {
            throw new InvalidOperationException(
                $"Profile 2 requires exactly {Profile2OperationCount} operations.");
        }
        return result;
    }
}
