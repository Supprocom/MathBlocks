namespace Supprocom.MathBlocks.Cuda;

// The opcode of an elementwise form or sibling: 2 * source + sibling, plus the mask bits that earlier versions added (bit k set when argument k is a vector) and the kernel ignores.
// A source below 64 keeps the encoding of every earlier version: 2 * source + sibling + 128 * mask, below 1024 for every mask 0 to 7. A larger
// source is 1024 + (2 * source + sibling) + 65536 * mask. The kernel decodes the same way (ElementwiseModule.cs), and the two sides share these constants.
internal static class MathBlockCudaElementwiseOpcode
{
    internal const int LegacySourceCount = 64;
    internal const int LegacyMaskStep = 128;
    // UGG override: UGG7001
    // Why: the first opcode of the wide encoding, fixed by the opcode layout the device source shares.
    internal const int
        WideBase = 1024,
        WideMaskStep = 65_536,
        MaskCount = 8;

    // The largest source index: 2 * source + 1 must stay below the wide mask step, and the largest opcode, with mask 7, below 2^31.
    // UGG override: UGG7001
    // Why: derived from the opcode layout; a larger index has no opcode.
    internal const int MaximumSourceIndex = WideMaskStep / 2 - 1;

    // The number of sources the encoding holds.
    // UGG override: UGG7001
    // Why: the number of sources the opcode encoding holds; a larger index has no opcode.
    internal const int MaximumSourceCount = MaximumSourceIndex + 1;

    // The contract opcode (mask 0) with the mask of vector arguments added.
    internal static int AddMask(int contractOpcode, int mask) =>
        checked(contractOpcode < WideBase ? contractOpcode + LegacyMaskStep * mask : contractOpcode + WideMaskStep * mask);
}
