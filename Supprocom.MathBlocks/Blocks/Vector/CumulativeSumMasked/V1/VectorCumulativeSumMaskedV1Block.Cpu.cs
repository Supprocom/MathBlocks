namespace Supprocom.MathBlocks;

internal static partial class MathBlockVectorMath
{
    /// <summary>Creates the <c>vector.cumulative-sum-masked@1</c> operation.</summary>
    internal static MathBlockOperation MaskedCumulativeSum() => MathBlockMaskedExpansion.Create(
        "vector.cumulative-sum-masked", MathBlockMaskedExpansion.CumulativeSum, validity: false);
}
