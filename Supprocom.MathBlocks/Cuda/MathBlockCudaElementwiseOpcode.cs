namespace Supprocom.MathBlocks.Cuda;

// The opcode of an elementwise form or sibling: 2 * source + sibling, plus the mask bits that earlier versions added (bit k set when argument k is a vector) and the kernel ignores.
// A source below 64 keeps the encoding of every earlier version: 2 * source + sibling + 128 * mask, below 1024 for every mask 0 to 7. A larger
// source is 1024 + (2 * source + sibling) + 65536 * mask. The kernel decodes the same way (ElementwiseModule.cs), and the two sides share these constants.
internal static class MathBlockCudaElementwiseOpcode
{
    internal const int LegacySourceCount = 64;
    internal const int LegacyMaskStep = 128;
    internal const int
        MaskCount = MathBlockSampleSizes.Single << MathBlockSampleSizes.Triangle,
        WideBase = LegacyMaskStep * MaskCount,
        WideMaskStep = MathBlockSampleSizes.Single << (sizeof(ushort) * 8);

    internal const int MaximumSourceIndex = (WideMaskStep / MathBlockSampleSizes.Pair) - MathBlockSampleSizes.Single;

    internal const int MaximumSourceCount = MaximumSourceIndex + MathBlockSampleSizes.Single;

    // The contract opcode (mask 0) with the mask of vector arguments added.
    internal static int AddMask(int contractOpcode, int mask)
    {
        if (contractOpcode < WideBase)
            return checked(contractOpcode + LegacyMaskStep * mask);
        MathBlockTrace.RecordBranch(306);
        return checked(contractOpcode + WideMaskStep * mask);
    }
}
