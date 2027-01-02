namespace Supprocom.MathBlocks.Tests;

/// <summary>The outputs of one harness run and the evaluations on the card that ended without converging, by operation identity.</summary>
internal sealed record MathBlockCudaHarnessResult(
    IReadOnlyDictionary<string, MathBlockValue> Outputs,
    IReadOnlyDictionary<string, long> NonConvergedEvaluations,
    IReadOnlyList<int> NodesThatWrotePastTheirScratch)
{
    /// <summary>Gets the time of the fastest launch of the kernel, from the launch to the end of the synchronisation.</summary>
    internal TimeSpan KernelTime { get; init; }
}
