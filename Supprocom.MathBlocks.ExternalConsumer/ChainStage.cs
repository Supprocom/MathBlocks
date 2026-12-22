namespace Supprocom.MathBlocks.ExternalConsumer;

// The second operation of a chained case: its inputs are the first operation's result (reference -1) or one of the extra values.
// Fallback holds the inputs of the first operation that give a valid result, which the plan of this stage is made for when the case's own result is invalid.
internal sealed record ChainStage(MathBlockCudaOperationContract Contract, int[] References, MathBlockValue[] Extra, MathBlockValue[] Fallback);
