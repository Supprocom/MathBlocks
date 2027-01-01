namespace Supprocom.MathBlocks;

// Computes one block of rows. Returns whether every row is computed.
internal delegate bool MathBlockRowKernel(in MathBlockRowBlock block);
