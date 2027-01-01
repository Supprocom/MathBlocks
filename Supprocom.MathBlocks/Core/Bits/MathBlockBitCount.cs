namespace Supprocom.MathBlocks;

// The set bits and the length of a word, by the hardware. The card has its own body of this class,
// MathBlocks.CudaSourceGenerator/TranslationUnits/Shared/MathBlockBitCount.cs: the translator maps only the forms there.
internal static class MathBlockBitCount
{
    public static int Of(uint value) => (int)uint.PopCount(value);

    public static int Of(ulong value) => (int)ulong.PopCount(value);

    // The number of bits of value up to its highest one bit.
    // UGG override: UGG7001
    // Why: the 64 bits of a ulong.
    public static int Length(ulong value) => 64 - (int)ulong.LeadingZeroCount(value);
}
