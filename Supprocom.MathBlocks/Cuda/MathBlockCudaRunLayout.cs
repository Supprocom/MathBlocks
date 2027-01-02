namespace Supprocom.MathBlocks.Cuda;

/// <summary>Defines the Math Block Cuda Run Layout contract.</summary>
public static class MathBlockCudaRunLayout
{
    /// <summary>Gets the size value.</summary>
    public const int Size = sizeof(int) + sizeof(int) + sizeof(float);
    /// <summary>Gets the start offset value.</summary>
    public const int StartOffset = 0;
    /// <summary>Gets the length offset value.</summary>
    public const int LengthOffset = 4;
    /// <summary>Gets the value offset value.</summary>
    public const int ValueOffset = 8;
}
