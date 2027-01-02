using System.Runtime.InteropServices;
using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies that a matrix with a zero dimension is written to a slot and read back, without a CUDA device.</summary>
public sealed class MathBlockCudaEmptyMatrixCodecTests
{
    /// <summary>Verifies the shapes 0 x 0, 0 x 3 and 3 x 0.</summary>
    [Theory]
    [InlineData(0, 0)]
    [InlineData(0, 3)]
    [InlineData(3, 0)]
    public void AnEmptyMatrixIsReadBack(int rows, int columns)
    {
        var value = MathBlockCatalog.Standard.Get("matrix.outer-product")
            .Evaluate([MathBlockValue.Vector(new float[rows]), MathBlockValue.Vector(new float[columns])]);
        var arena = Marshal.AllocHGlobal(256);
        try
        {
            MathBlockCudaValueCodec.WriteValue(arena, 0, -1, 0, 0, 0, value);

            var read = MathBlockCudaValueCodec.ReadValue(arena, 0, -1, value.Type);

            Assert.True(read.IsValid);
            Assert.Equal((rows, columns), (read.AsMatrix().Rows, read.AsMatrix().Columns));
        }
        finally
        {
            Marshal.FreeHGlobal(arena);
        }
    }
}
