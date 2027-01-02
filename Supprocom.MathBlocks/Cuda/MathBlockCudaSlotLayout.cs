namespace Supprocom.MathBlocks.Cuda;

/// <summary>Defines the Math Block Cuda Slot Layout contract.</summary>
public static class MathBlockCudaSlotLayout
{
    /// <summary>Gets the size value.</summary>
    public const int Size =
        sizeof(float) +
        sizeof(int) +
        sizeof(ulong) +
        sizeof(ulong) +
        sizeof(int) +
        sizeof(int) +
        sizeof(int) +
        sizeof(int) +
        sizeof(int) +
        sizeof(int) +
        sizeof(int) +
        sizeof(int);
    /// <summary>Gets the scalar value offset value.</summary>
    /// <remarks>The scalar cell is 8 bytes (up to <see cref="DataPointerOffset"/>): a <see cref="MathBlockPrecision.Single"/> value holds a float in its first 4 bytes, a <see cref="MathBlockPrecision.Double"/> value holds a double in all 8. No offset depends on the precision.</remarks>
    public const int ScalarValueOffset = 0;
    /// <summary>Gets the offset of the valid flag: the 4 bytes after the scalar value.</summary>
    public const int ValidOffset = 4;
    /// <summary>Gets the data pointer offset value.</summary>
    public const int DataPointerOffset = 8;
    /// <summary>Gets the scratch pointer offset value.</summary>
    public const int ScratchPointerOffset = 16;
    /// <summary>Gets the boolean value offset value.</summary>
    public const int BooleanValueOffset = 24;
    /// <summary>Gets the offset of the reserved 4 bytes. A host writes 0 there and the dispatcher writes 0 there in every output.</summary>
    public const int ReservedOffset = 28;
    // A Double slot's scalar fills offsets 0 to 7, so its valid flag is here.
    internal const int DoubleValidOffset = ReservedOffset;
    /// <summary>Gets the rows offset value.</summary>
    public const int RowsOffset = 32;
    /// <summary>Gets the columns offset value.</summary>
    public const int ColumnsOffset = 36;
    /// <summary>Gets the count offset value.</summary>
    public const int CountOffset = 40;
    /// <summary>Gets the capacity offset value.</summary>
    public const int CapacityOffset = 44;
    /// <summary>Gets the offset of the size of the scratch in bytes. The dispatcher compares it with what the operation needs and gives an invalid result when it is smaller.</summary>
    /// <remarks>The 4 bytes after it receive the needed units of eight bytes when the dispatcher refuses the slot for it, and a negative number in a slot that depends on a result that did not fit; a host writes 0 there.</remarks>
    public const int ScratchBytesOffset = 48;
    internal const int NeededScratchUnitsOffset = 52;
}
