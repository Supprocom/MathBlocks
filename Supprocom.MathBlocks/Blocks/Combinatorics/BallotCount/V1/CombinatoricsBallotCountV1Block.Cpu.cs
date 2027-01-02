
namespace Supprocom.MathBlocks;

internal static partial class MathBlockAdvanced
{
    /// <summary>Computes the <c>combinatorics.ballot-count@1</c> mathematical operation.</summary>
    public static float BallotCount(int leadingCount, int trailingCount) => MathBlockBinomial.Ballot(leadingCount, trailingCount);
}
