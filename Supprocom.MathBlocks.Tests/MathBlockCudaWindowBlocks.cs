namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// The blocks a program of window operations runs over, each operation on the same number: those of the launch that evaluates the rows, the
/// number the launch that writes the headers says it has, and the number the scratch of each operation is sized for.
/// </summary>
internal sealed record MathBlockCudaWindowBlocks(int Rows, int Header, int Scratch)
{
    /// <summary>The same number of blocks for both launches and the scratch.</summary>
    internal static MathBlockCudaWindowBlocks Of(int blocks) => new(blocks, blocks, blocks);
}
