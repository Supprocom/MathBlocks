using System.Runtime.InteropServices;
using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies how a slot whose result did not fit its planned capacity is read, without a CUDA device.</summary>
public sealed class MathBlockCudaCapacityCodecTests
{
    /// <summary>Verifies an invalid slot with a count above its capacity throws and one with a count within it reads as invalid.</summary>
    [Fact]
    public void AnInvalidSlotWithACountAboveItsCapacityThrows()
    {
        var type = MathBlockType.Vector();
        var arena = Marshal.AllocHGlobal(256);
        try
        {
            MathBlockCudaValueCodec.WriteHeader(arena, 0, 0, 0, 0, 3, type, valid: false);
            Marshal.WriteInt32(arena, MathBlockCudaSlotLayout.CountOffset, 5);

            var exception = Assert.Throws<InvalidOperationException>(() => MathBlockCudaValueCodec.ReadValue(arena, 0, -1, type));

            Assert.Contains("at least 5 elements and 3 were planned", exception.Message, StringComparison.Ordinal);
            Marshal.WriteInt32(arena, MathBlockCudaSlotLayout.CountOffset, 3);
            Assert.False(MathBlockCudaValueCodec.ReadValue(arena, 0, -1, type).IsValid);
            Marshal.WriteInt32(arena, MathBlockCudaSlotLayout.CountOffset, 0);
            Assert.False(MathBlockCudaValueCodec.ReadValue(arena, 0, -1, type).IsValid);
        }
        finally
        {
            Marshal.FreeHGlobal(arena);
        }
    }

    /// <summary>Verifies the header of a complex slot with no planned element, that of an always-invalid operation, reads as invalid.</summary>
    [Fact]
    public void AComplexSlotWithoutAPlannedElementReadsAsInvalid()
    {
        var type = MathBlockType.Complex();
        var arena = Marshal.AllocHGlobal(256);
        try
        {
            MathBlockCudaValueCodec.WriteHeader(arena, 0, 0, 0, 0, 0, type, valid: false);

            Assert.False(MathBlockCudaValueCodec.ReadValue(arena, 0, -1, type).IsValid);
        }
        finally
        {
            Marshal.FreeHGlobal(arena);
        }
    }
}
