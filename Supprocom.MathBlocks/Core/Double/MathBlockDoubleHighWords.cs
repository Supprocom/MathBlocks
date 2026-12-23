namespace Supprocom.MathBlocks;

// The high words of the IEEE doubles that several of the ported kernels compare an argument's magnitude with.
internal static class MathBlockDoubleHighWords
{
    // UGG override: UGG7001
    // Why: the high words of +infinity, 2, 1, 1/2, the smallest normal double, 2^53 and 2^-28: the values at which the ported kernels change
    // their formula. Another value would change which formula an argument gets and with it the promised bits.
    internal const int
        Infinity = 0x7ff00000,
        Two = 0x40000000,
        One = 0x3ff00000,
        Half = 0x3fe00000,
        SmallestNormal = 0x00100000,
        TwoTo53 = 0x43400000,
        TwoToMinus28 = 0x3e300000;

    // The bits of a high word without its sign: int.MaxValue is 0x7fffffff.
    internal const int Magnitude = int.MaxValue;
}
