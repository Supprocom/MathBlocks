namespace Supprocom.MathBlocks;

// The card's body of Supprocom.MathBlocks/Core/Bits/MathBlockBitCount.cs, the same functions: BitOperations.PopCount and
// LeadingZeroCount are the forms the translator maps to __popc, __popcll and __clzll. The library itself does not use
// System.Numerics.BitOperations.
internal static class MathBlockBitCount
{
    public static int Of(uint value) => System.Numerics.BitOperations.PopCount(value);

    public static int Of(ulong value) => System.Numerics.BitOperations.PopCount(value);

    // The number of bits of value up to its highest one bit.
    // UGG override: UGG7001
    // Why: the 64 bits of a ulong.
    public static int Length(ulong value) => 64 - System.Numerics.BitOperations.LeadingZeroCount(value);
}
