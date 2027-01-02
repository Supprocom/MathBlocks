using System.Security.Cryptography;
using System.Text;

namespace Supprocom.MathBlocks;

/// <summary>Defines the Math Block Registry contract.</summary>
public sealed class MathBlockRegistry
{
    private readonly Dictionary<string, MathBlockOperation> operations;
    private readonly Lazy<string> causalityFingerprint;

    /// <summary>Indexes versioned operations by identifier.</summary>
    public MathBlockRegistry(IEnumerable<MathBlockOperation> operations)
    {
        ArgumentNullException.ThrowIfNull(operations);
        this.operations = new Dictionary<string, MathBlockOperation>(StringComparer.Ordinal);
        foreach (var operation in operations)
        {
            ArgumentNullException.ThrowIfNull(operation, nameof(operations));
            if (!this.operations.TryAdd(operation.Identity, operation))
                throw new ArgumentException($"Duplicate MathBlock operation '{operation.Identity}'.", nameof(operations));
        }
        if (this.operations.Count == 0)
            throw new ArgumentException("The registry must contain an operation.", nameof(operations));
        var ordered = MathBlockCollectionPrimitives.CopyEnumerable(this.operations.Values);
        MathBlockCollectionPrimitives.StableMergeSort(
            ordered,
            (left, right) => StringComparer.Ordinal.Compare(left.Identity, right.Identity));
        Operations = Array.AsReadOnly(ordered);
        causalityFingerprint = new Lazy<string>(CreateCausalityFingerprint);
    }

    /// <summary>Gets the operations value.</summary>
    public IReadOnlyList<MathBlockOperation> Operations { get; }

    /// <summary>Gets the SHA-256 fingerprint of the registered operations' causality labels.</summary>
    /// <remarks>
    /// The material is one line <c>identity=kind</c> per operation, with <c>:</c> and the width input index appended
    /// for a Trailing label, sorted by ordinal comparison and each ended by a line feed. The value is the lowercase
    /// hexadecimal SHA-256 of its UTF-8 bytes. Operation fingerprints do not include causality labels.
    /// </remarks>
    /// <exception cref="InvalidOperationException">A registered operation has no causality label.</exception>
    public string CausalityFingerprint => causalityFingerprint.Value;

    /// <summary>Gets version 1 of a registered operation by identifier.</summary>
    public MathBlockOperation Get(string identifier) => Get(identifier, MathBlockOperationFactory.FirstVersion);

    /// <summary>Gets a registered operation by identifier and version.</summary>
    public MathBlockOperation Get(string identifier, int version)
    {
        var identity = $"{identifier}@{version}";
        if (operations.TryGetValue(identity, out var operation))
            return operation;

        var available = FindAvailableVersions(identifier);
        if (available.Count == 0)
            throw new KeyNotFoundException($"MathBlock operation '{identity}' is not registered.");

        var builder = new StringBuilder();
        for (var index = 0; index < available.Count; index++)
        {
            if (index > 0)
                builder.Append(", ");
            builder.Append(available[index].ToString(System.Globalization.CultureInfo.InvariantCulture));
        }

        var versions = builder.ToString();
        throw new KeyNotFoundException(
            $"MathBlock operation '{identity}' is not registered. Available version(s) of '{identifier}': {versions}.");
    }

    private List<int> FindAvailableVersions(string identifier)
    {
        var available = new List<int>();
        for (var index = 0; index < Operations.Count; index++)
        {
            var candidate = Operations[index];
            if (string.Equals(candidate.Identifier, identifier, StringComparison.Ordinal) &&
                !available.Contains(candidate.Version))
            {
                available.Add(candidate.Version);
            }
        }

        for (var index = 1; index < available.Count; index++)
        {
            var current = available[index];
            var insert = index - 1;
            while (insert >= 0 && available[insert] > current)
            {
                available[insert + 1] = available[insert];
                insert--;
            }

            available[insert + 1] = current;
        }

        return available;
    }

    private string CreateCausalityFingerprint()
    {
        var lines = MathBlockCollectionPrimitives.Map(
            Operations,
            operation => $"{operation.Identity}={operation.Causality}");
        MathBlockCollectionPrimitives.StableMergeSort(lines, StringComparer.Ordinal.Compare);
        var builder = new StringBuilder();
        foreach (var line in lines)
            builder.Append(line).Append('\n');
        return Convert.ToHexStringLower(SHA256.HashData(Encoding.UTF8.GetBytes(builder.ToString())));
    }
}
