namespace Supprocom.MathBlocks.Cuda;

/// <summary>Defines the Math Block Cuda Graph Edge Layout contract.</summary>
public static class MathBlockCudaGraphEdgeLayout
{
    /// <summary>Gets the size value.</summary>
    // UGG override: UGG7001
    // Why: the byte size of the edge record the device reads, three 32-bit fields.
    public const int Size = 12;
    /// <summary>Gets the from offset value.</summary>
    public const int FromOffset = 0;
    /// <summary>Gets the to offset value.</summary>
    public const int ToOffset = 4;
    /// <summary>Gets the weight offset value.</summary>
    public const int WeightOffset = 8;
}
