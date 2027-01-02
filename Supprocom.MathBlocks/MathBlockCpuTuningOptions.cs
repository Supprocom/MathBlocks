namespace Supprocom.MathBlocks;

// Host CPU tile, chunk, flush, and validation tuning defaults. Results do not depend on the tile or chunk sizes.
[UnnecessaryGuardGuard.Configuration]
internal sealed class MathBlockCpuTuningOptions
{
    internal static MathBlockCpuTuningOptions Default { get; } = new();

    internal int FewestGroupRows { get; init; } = 4096;

    internal int FusedRowsPerTask { get; init; } = 8192;

    internal int RowProgramBlockRows { get; init; } = 1024;

    internal int EachRowChunkRows { get; init; } = 1024;

    internal int IteratingChunkRows { get; init; } = 64;

    internal int FlagRun { get; init; } = 1024;

    internal int TargetChunkRows { get; init; } = 512;

    internal int PrefixTileRows { get; init; } = 1024;

    internal int SpearmanExactSlots { get; init; } = 512;

    internal float DistributionSumTolerance { get; init; } = 1e-5f;
}
