namespace Supprocom.MathBlocks;

/// <summary>Describes one limit of the library or of one operation in a machine-readable form.</summary>
/// <param name="Name">The stable limit name, such as <c>domain.maximum-matrix-size</c>.</param>
/// <param name="Operation">The operation or form identity the limit belongs to, or null when it is global.</param>
/// <param name="Kind">How the limit is set.</param>
/// <param name="Device">The execution target the limit applies to.</param>
/// <param name="Minimum">The smallest accepted value, or null when there is none.</param>
/// <param name="Maximum">The largest accepted value, or null when there is none.</param>
/// <param name="Value">The resolved current value, or null when it depends on the inputs.</param>
/// <param name="Unit">The unit of the values, such as <c>bytes</c>, <c>rows</c> or <c>nodes</c>.</param>
/// <param name="Option">The option property that sets the limit, such as <c>MathBlockDomainOptions.MaximumMatrixSize</c>, or null.</param>
/// <param name="DrivenBy">The names of the limits a derived value follows from; empty otherwise.</param>
/// <param name="Rule">One sentence: the derivation, or the domain rule.</param>
public sealed record MathBlockLimit(
    string Name,
    string? Operation,
    MathBlockLimitKind Kind,
    MathBlockLimitDevice Device,
    long? Minimum,
    long? Maximum,
    long? Value,
    string Unit,
    string? Option,
    IReadOnlyList<string> DrivenBy,
    string Rule)
{
    /// <summary>Tests whether another limit has the same fields and driving limit names.</summary>
    public bool Equals(MathBlockLimit? other) =>
        other is not null &&
        string.Equals(Name, other.Name, StringComparison.Ordinal) &&
        string.Equals(Operation, other.Operation, StringComparison.Ordinal) &&
        Kind == other.Kind &&
        Device == other.Device &&
        Minimum == other.Minimum &&
        Maximum == other.Maximum &&
        Value == other.Value &&
        string.Equals(Unit, other.Unit, StringComparison.Ordinal) &&
        string.Equals(Option, other.Option, StringComparison.Ordinal) &&
        DrivenByEquals(DrivenBy, other.DrivenBy) &&
        string.Equals(Rule, other.Rule, StringComparison.Ordinal);

    /// <summary>Gets a hash code of the limit fields and driving limit names.</summary>
    public override int GetHashCode()
    {
        var hash = new HashCode();
        hash.Add(Name, StringComparer.Ordinal);
        hash.Add(Operation, StringComparer.Ordinal);
        hash.Add(Kind);
        hash.Add(Device);
        hash.Add(Minimum);
        hash.Add(Maximum);
        hash.Add(Value);
        hash.Add(Unit, StringComparer.Ordinal);
        hash.Add(Option, StringComparer.Ordinal);
        for (var index = 0; index < DrivenBy.Count; index++)
            hash.Add(DrivenBy[index], StringComparer.Ordinal);
        hash.Add(Rule, StringComparer.Ordinal);
        return hash.ToHashCode();
    }

    private static bool DrivenByEquals(IReadOnlyList<string> left, IReadOnlyList<string> right)
    {
        if (ReferenceEquals(left, right))
            return true;
        if (left.Count != right.Count)
            return false;
        for (var index = 0; index < left.Count; index++)
        {
            if (!string.Equals(left[index], right[index], StringComparison.Ordinal))
                return false;
        }
        return true;
    }
}
