namespace Supprocom.MathBlocks.Cuda;

/// <summary>Defines the Math Block Cuda Graph Edge Layout contract.</summary>
public static class MathBlockCudaGraphEdgeLayout
{
    /// <summary>Gets the size value.</summary>
    public const int Size = sizeof(int) + sizeof(int) + sizeof(float);
    /// <summary>Gets the from offset value.</summary>
    public const int FromOffset = 0;
    /// <summary>Gets the to offset value.</summary>
    public const int ToOffset = 4;
    /// <summary>Gets the weight offset value.</summary>
    public const int WeightOffset = 8;
}
