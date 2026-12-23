namespace Supprocom.MathBlocks;

// The set bits of a word, by the hardware. The card has its own body of this class,
// MathBlocks.CudaSourceGenerator/TranslationUnits/Shared/MathBlockBitCount.cs: the translator maps only that form to __popc.
internal static class MathBlockBitCount
{
    public static int Of(uint value) => (int)uint.PopCount(value);

    public static int Of(ulong value) => (int)ulong.PopCount(value);
}
