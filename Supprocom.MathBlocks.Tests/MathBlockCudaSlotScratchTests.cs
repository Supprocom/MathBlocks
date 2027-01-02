using System.Runtime.InteropServices;
using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies the size and offsets of a slot on the host and in the device source, and what the codec refuses. Needs no device.</summary>
public sealed class MathBlockCudaSlotScratchTests
{
    // A slot of an earlier layout (48 bytes, no scratch size) fails to compile against these.
#pragma warning disable MA0136
    private const string LayoutAssertions = """
        static_assert(sizeof(MathBlockSlot) == 56, "slot size");
        static_assert(__builtin_offsetof(MathBlockSlot, scalar_value) == 0, "scalar_value");
        static_assert(__builtin_offsetof(MathBlockSlot, data_pointer) == 8, "data_pointer");
        static_assert(__builtin_offsetof(MathBlockSlot, scratch_pointer) == 16, "scratch_pointer");
        static_assert(__builtin_offsetof(MathBlockSlot, boolean_value) == 24, "boolean_value");
        static_assert(__builtin_offsetof(MathBlockSlot, rows) == 32, "rows");
        static_assert(__builtin_offsetof(MathBlockSlot, columns) == 36, "columns");
        static_assert(__builtin_offsetof(MathBlockSlot, count) == 40, "count");
        static_assert(__builtin_offsetof(MathBlockSlot, capacity) == 44, "capacity");
        static_assert(__builtin_offsetof(MathBlockSlot, scratch_bytes) == 48, "scratch_bytes");
        static_assert(__builtin_offsetof(MathBlockSlot, needed_scratch_units) == 52, "needed_scratch_units");
        extern "C" __global__ void slot_layout_kernel(int* output) { output[0] = 1; }
        """;
#pragma warning restore MA0136

    /// <summary>Verifies the host struct and the device struct of a slot have the same size and offsets.</summary>
    [Fact]
    public void TheSlotHasTheSameLayoutOnBothSides()
    {
        Assert.Equal(56, MathBlockCudaSlotLayout.Size);
        Assert.Equal(56, Marshal.SizeOf<MathBlockCudaSlotDescriptor>());
        Assert.Equal(48, (int)Marshal.OffsetOf<MathBlockCudaSlotDescriptor>(nameof(MathBlockCudaSlotDescriptor.ScratchBytes)));
        Assert.Equal(48, MathBlockCudaSlotLayout.ScratchBytesOffset);
        Assert.NotEmpty(MathBlockCudaTestPtx.CompileFor(LayoutAssertions, "mathblocks-slot-layout.cu", MathBlockDomainOptions.Default, "compute_80"));
    }

    /// <summary>Verifies a header holds the scratch size it was given, and a size above 0 without a pointer is refused.</summary>
    [Fact]
    public void TheHeaderHoldsTheScratchSize()
    {
        var arena = Marshal.AllocHGlobal(MathBlockCudaSlotLayout.Size);
        try
        {
            MathBlockCudaValueCodec.WriteHeader(arena, 0, 0UL, 4096UL, 24, 1, MathBlockType.Scalar(), valid: false);
            Assert.Equal(24, Marshal.ReadInt32(arena, MathBlockCudaSlotLayout.ScratchBytesOffset));
            Assert.Equal(0, Marshal.ReadInt32(arena, MathBlockCudaSlotLayout.ScratchBytesOffset + sizeof(int)));
            Assert.Throws<ArgumentException>(() => MathBlockCudaValueCodec.WriteHeader(arena, 0, 0UL, 0UL, 8, 1, MathBlockType.Scalar(), valid: false));
            Assert.Throws<ArgumentOutOfRangeException>(() => MathBlockCudaValueCodec.WriteHeader(arena, 0, 0UL, 4096UL, -1, 1, MathBlockType.Scalar(), valid: false));
        }
        finally
        {
            Marshal.FreeHGlobal(arena);
        }
    }
}
