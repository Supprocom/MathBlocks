namespace Supprocom.MathBlocks.Tests.TwinProof;

/// <summary>
/// One scalar source of the twin proof and what each route compares it with. The eight value twins and their ten validity siblings come from the ten sources: minimum and maximum
/// contribute only their siblings to the 18 identities, and their value forms, which are proven already, ride along as the pair.
/// </summary>
/// <param name="Source">The scalar operation without the version, such as <c>scalar.add</c>.</param>
/// <param name="Arity">The number of arguments, 1 or 2.</param>
/// <param name="VectorReference">The 0.6.1-era vector operation with the same arithmetic, which is the CPU block reference.</param>
/// <param name="IsTwin">Whether the value form is one of the eight value twins.</param>
internal sealed record TwinIdentity(string Source, int Arity, string VectorReference, bool IsTwin)
{
    /// <summary>The ten sources, the eight twins first.</summary>
    internal static readonly TwinIdentity[] All =
    [
        new("scalar.absolute", 1, "vector.absolute", true),
        new("scalar.add", 2, "vector.add", true),
        new("scalar.subtract", 2, "vector.subtract", true),
        new("scalar.divide", 2, "vector.divide", true),
        new("scalar.natural-logarithm", 1, "vector.natural-logarithm", true),
        new("scalar.square", 1, "vector.square", true),
        new("scalar.square-root", 1, "vector.square-root", true),
        new("scalar.multiply", 2, "vector.multiply", true),
        new("scalar.minimum", 2, "vector.greater-than", false),
        new("scalar.maximum", 2, "vector.greater-than", false)
    ];

    /// <summary>Gets the identity of the value form, <c>elementwise.&lt;source&gt;@1</c>.</summary>
    internal string FormIdentity => "elementwise." + Source + "@1";

    /// <summary>Gets the identity of the validity sibling, <c>elementwise-valid.&lt;source&gt;@1</c>.</summary>
    internal string SiblingIdentity => "elementwise-valid." + Source + "@1";

    /// <summary>Gets the identity of the scalar operation, the per-row and device reference.</summary>
    internal string ScalarIdentity => Source + "@1";

    /// <summary>Gets the identity of the vector reference with its version.</summary>
    internal string VectorReferenceIdentity => VectorReference + "@1";

    /// <summary>Gets the source's name without its family, for messages.</summary>
    internal string ShortName => Source[(Source.IndexOf('.', StringComparison.Ordinal) + 1)..];
}
