namespace Supprocom.MathBlocks;

/// <summary>The implementations a bit-level function can have; each is proven bit-identical to the bit-level reference, so a choice changes the speed and no result.</summary>
internal enum MathBlockImplementation
{
    /// <summary>The bit-level reference (MathBlockBits32 and MathBlockBits64).</summary>
    Bits,

    /// <summary>The implementation MathBlockPrimitives had before the bit-level reference (single precision only).</summary>
    Legacy,

    /// <summary>The base library's or the hardware's version.</summary>
    Hardware,

    /// <summary>The hardware version with a bit-level test that returns a NaN operand unchanged.</summary>
    Hybrid,

    /// <summary>A System.Runtime.Intrinsics instruction.</summary>
    Intrinsic
}
