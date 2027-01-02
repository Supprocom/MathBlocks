namespace Supprocom.MathBlocks;

// Host-only CPU cache-tiling and row-kernel dispatch configuration for MathBlockBatchEvaluator and MathBlockSharedPairEvaluator.
// None of these values change any mathematical result bit; they only control L1 block/tile sizes and row-kernel form dispatch.
[UnnecessaryGuardGuard.Configuration]
internal sealed class MathBlockBatchTuningOptions
{
    internal static MathBlockBatchTuningOptions Default { get; } = new();

    internal int RowBlockRows { get; init; } = 1024;

    internal int PairTileWords { get; init; } = 8;

    internal bool CatalogRowIsForm { get; init; } = true;
}
