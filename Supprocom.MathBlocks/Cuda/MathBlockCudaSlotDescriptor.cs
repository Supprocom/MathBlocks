using System.Runtime.InteropServices;

namespace Supprocom.MathBlocks.Cuda;

/// <summary>Defines the Math Block Cuda Slot Descriptor contract.</summary>
[StructLayout(LayoutKind.Explicit, Size = MathBlockCudaSlotLayout.Size)]
public struct MathBlockCudaSlotDescriptor
{
    /// <summary>Gets the scalar value value.</summary>
    [FieldOffset(MathBlockCudaSlotLayout.ScalarValueOffset)]
    public float ScalarValue;

    /// <summary>Gets the data pointer value.</summary>
    [FieldOffset(MathBlockCudaSlotLayout.DataPointerOffset)]
    public ulong DataPointer;

    /// <summary>Gets the scratch pointer value.</summary>
    [FieldOffset(MathBlockCudaSlotLayout.ScratchPointerOffset)]
    public ulong ScratchPointer;

    /// <summary>Gets the boolean value value.</summary>
    [FieldOffset(MathBlockCudaSlotLayout.BooleanValueOffset)]
    public int BooleanValue;

    /// <summary>Gets the valid value.</summary>
    [FieldOffset(MathBlockCudaSlotLayout.ValidOffset)]
    public int Valid;

    /// <summary>Gets the rows value.</summary>
    [FieldOffset(MathBlockCudaSlotLayout.RowsOffset)]
    public int Rows;

    /// <summary>Gets the columns value.</summary>
    [FieldOffset(MathBlockCudaSlotLayout.ColumnsOffset)]
    public int Columns;

    /// <summary>Gets the count value.</summary>
    [FieldOffset(MathBlockCudaSlotLayout.CountOffset)]
    public int Count;

    /// <summary>Gets the capacity value.</summary>
    [FieldOffset(MathBlockCudaSlotLayout.CapacityOffset)]
    public int Capacity;

    /// <summary>Gets the size of the scratch in bytes.</summary>
    [FieldOffset(MathBlockCudaSlotLayout.ScratchBytesOffset)]
    public int ScratchBytes;

    // The units of eight bytes of scratch the dispatcher needed when it refused the slot for too little, or the negative amount handed on from
    // a slot this one depends on that did not fit; otherwise 0.
    [FieldOffset(MathBlockCudaSlotLayout.NeededScratchUnitsOffset)]
    internal int NeededScratchUnits;
}
