namespace Supprocom.MathBlocks.Tests;

/// <summary>The outcome of one proof: the operand tuples compared, the results that differ, those of them where both are NaN, and the first difference.</summary>
internal readonly record struct MathBlockBitsProof(long Inputs, long Mismatches, long NaNPayloadOnly, string First);
