namespace Supprocom.MathBlocks;

// The card's body of Supprocom.MathBlocks/Core/Bits/MathBlockBitCount.cs, the same two functions: BitOperations.PopCount is the form
// the translator maps to __popc and __popcll. The library itself does not use System.Numerics.BitOperations.
internal static class MathBlockBitCount
{
    public static int Of(uint value) => System.Numerics.BitOperations.PopCount(value);

    public static int Of(ulong value) => System.Numerics.BitOperations.PopCount(value);
}
