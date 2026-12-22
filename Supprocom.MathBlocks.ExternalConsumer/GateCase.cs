namespace Supprocom.MathBlocks.ExternalConsumer;

// One input set for one operation (or for a chain of two), with what CoreCLR and the CUDA planner say about it.
internal sealed class GateCase
{
    public required string Group { get; init; }
    public required string Label { get; init; }
    public required MathBlockCudaOperationContract Contract { get; init; }
    public required MathBlockValue[] Inputs { get; init; }

    // Valid values the plan is made for; they differ from Inputs only where an input is invalid.
    public required MathBlockValue[] PlanInputs { get; init; }
    public ChainStage? Chain { get; init; }

    // Raw bits written into a vector input's payload after the codec has written the value: a consumer's own kernel can put NaN or
    // infinity into a slot, though no valid MathBlocks vector can hold them.
    public IReadOnlyList<(int Input, int Element, int Bits)> Patches { get; init; } = [];

    public MathBlockCudaOperationPlan? Plan1 { get; set; }
    public MathBlockCudaOperationPlan? Plan2 { get; set; }
    public string? PlanError { get; set; }
    public MathBlockValue Expected { get; set; }
    public string? CoreClrError { get; set; }

    public MathBlockCudaOperationPlan FinalPlan => Chain is null ? Plan1!.Value : Plan2!.Value;
    public bool Launchable => PlanError is null;
    public string Identity => Contract.Identity;
}
