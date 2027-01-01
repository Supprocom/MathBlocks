namespace Supprocom.MathBlocks;

// The one kind of evaluator inside the library. It gets valid inputs, the output type that the operation's type rule gave
// for them, and the context of the evaluation.
internal delegate MathBlockValue MathBlockResolvedEvaluator(IReadOnlyList<MathBlockValue> inputs, MathBlockType outputType, MathBlockDomainContext context);
