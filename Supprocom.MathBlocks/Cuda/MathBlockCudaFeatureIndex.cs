namespace Supprocom.MathBlocks.Cuda;

internal static class MathBlockCudaFeatureIndex
{
    // These stand before their -valid forms in SupportedIdentities; an ordinal comparison puts the -valid form first.
    private static readonly HashSet<string> beforeTheirValidForm = new(StringComparer.Ordinal)
    {
        "sequence.first-true-offset@1",
        "sequence.lag@1",
        "sequence.lead@1",
        "sequence.maximum-over-offsets@1",
        "sequence.sum-over-offsets@1",
    };

    internal static IReadOnlyCollection<string> SupportedIdentities { get; } =
    [
        .. FeatureIdentities(),
        .. WindowCudaBlockCatalog.Identities,
        .. ElementwiseCudaBlockCatalog.Identities,
    ];

    internal static MathBlockCudaFeature Resolve(string identity) =>
        MathBlockFeatureIndex.ByIdentity.TryGetValue(identity, out var feature)
            ? feature.Kernel
            : ElementwiseCudaBlockCatalog.TryResolve(identity, out var elementwise)
                ? elementwise
                : WindowCudaBlockCatalog.Resolve(identity);

    // The identities of the feature list: by identity, ordinal, then the masked forms in the order of the list.
    private static List<string> FeatureIdentities()
    {
        var identities = new List<string>();
        var masked = new List<string>();
        foreach (var feature in MathBlockFeatureIndex.All)
            (feature.Identity.Contains("-masked", StringComparison.Ordinal) ? masked : identities).Add(feature.Identity);
        identities.Sort((left, right) => string.CompareOrdinal(SortKey(left), SortKey(right)));
        identities.AddRange(masked);
        return identities;
    }

    // A space sorts before the hyphen of -valid.
    private static string SortKey(string identity) =>
        beforeTheirValidForm.Contains(identity) ? identity.Replace('@', ' ') : identity;
}
