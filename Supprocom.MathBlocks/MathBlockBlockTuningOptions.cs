namespace Supprocom.MathBlocks;

// Host CPU performance and buffer tuning options that affect only execution strategy, never mathematical results.
[UnnecessaryGuardGuard.Configuration]
internal sealed class MathBlockBlockTuningOptions
{
    internal static MathBlockBlockTuningOptions Default { get; } = new();

    public int SumOverOffsetsLaneRows { get; init; } = 32;

    public int KendallTauBMaxStackElements { get; init; } = 256;

    public int VectorSortMaxStackElements { get; init; } = 256;

    public int MergeRunLength { get; init; } = 8;

    public int CollectionInitialCapacity { get; init; } = 4;

    public int IntroSelectCutoff { get; init; } = 16;

    public int FirstRoundingDigits { get; init; } = 64;

    public int OpenMathReadBufferSize { get; init; } = 4096;
}
