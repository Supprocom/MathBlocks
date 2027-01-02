using System.Runtime.InteropServices;
using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies the size and offsets of a slot on the host and in the device source, and what the codec refuses. Needs no device.</summary>
public sealed class MathBlockCudaSlotScratchTests
{
    // A slot of an earlier layout (48 bytes, no scratch size) or with any padding fails to compile against these.
    // The 12 field sizes sum to 56 (zero padding), so together with declaration order in MathBlockCudaDeviceModule.Source
    // they fix every field offset without relying on compiler-specific offsetof builtins under headerless NVRTC.
#pragma warning disable MA0136
    private const string LayoutAssertions = """
        static_assert(sizeof(MathBlockSlot) == 56, "slot size");
        static_assert(alignof(MathBlockSlot) == 8, "slot alignment");
        static_assert(sizeof(MathBlockSlot::scalar_value) == 4, "scalar_value");
        static_assert(sizeof(MathBlockSlot::valid) == 4, "valid");
        static_assert(sizeof(MathBlockSlot::data_pointer) == 8, "data_pointer");
        static_assert(sizeof(MathBlockSlot::scratch_pointer) == 8, "scratch_pointer");
        static_assert(sizeof(MathBlockSlot::boolean_value) == 4, "boolean_value");
        static_assert(sizeof(MathBlockSlot::reserved) == 4, "reserved");
        static_assert(sizeof(MathBlockSlot::rows) == 4, "rows");
        static_assert(sizeof(MathBlockSlot::columns) == 4, "columns");
        static_assert(sizeof(MathBlockSlot::count) == 4, "count");
        static_assert(sizeof(MathBlockSlot::capacity) == 4, "capacity");
        static_assert(sizeof(MathBlockSlot::scratch_bytes) == 4, "scratch_bytes");
        static_assert(sizeof(MathBlockSlot::needed_scratch_units) == 4, "needed_scratch_units");
        extern "C" __global__ void slot_layout_kernel(const MathBlockSlot* slot, int* output)
        {
            output[0] = (int)((const char*)&slot->scalar_value - (const char*)slot);
            output[1] = (int)((const char*)&slot->valid - (const char*)slot);
            output[2] = (int)((const char*)&slot->data_pointer - (const char*)slot);
            output[3] = (int)((const char*)&slot->scratch_pointer - (const char*)slot);
            output[4] = (int)((const char*)&slot->boolean_value - (const char*)slot);
            output[5] = (int)((const char*)&slot->reserved - (const char*)slot);
            output[6] = (int)((const char*)&slot->rows - (const char*)slot);
            output[7] = (int)((const char*)&slot->columns - (const char*)slot);
            output[8] = (int)((const char*)&slot->count - (const char*)slot);
            output[9] = (int)((const char*)&slot->capacity - (const char*)slot);
            output[10] = (int)((const char*)&slot->scratch_bytes - (const char*)slot);
            output[11] = (int)((const char*)&slot->needed_scratch_units - (const char*)slot);
        }
        """;
#pragma warning restore MA0136

    private static readonly string[] ExpectedSlotFields =
    [
        "scalar_value;",
        "valid;",
        "data_pointer;",
        "scratch_pointer;",
        "boolean_value;",
        "reserved;",
        "rows;",
        "columns;",
        "count;",
        "capacity;",
        "scratch_bytes;",
        "needed_scratch_units;"
    ];

    /// <summary>Verifies the host struct and the device struct of a slot have the same size and offsets.</summary>
    [Fact]
    [Trait("Category", "NvrtcInteropContract")]
    public void TheSlotHasTheSameLayoutOnBothSides()
    {
        Assert.Equal(56, MathBlockCudaSlotLayout.Size);
        Assert.Equal(56, Marshal.SizeOf<MathBlockCudaSlotDescriptor>());
        Assert.Equal(MathBlockCudaSlotLayout.ScalarValueOffset, (int)Marshal.OffsetOf<MathBlockCudaSlotDescriptor>(nameof(MathBlockCudaSlotDescriptor.ScalarValue)));
        Assert.Equal(MathBlockCudaSlotLayout.ValidOffset, (int)Marshal.OffsetOf<MathBlockCudaSlotDescriptor>(nameof(MathBlockCudaSlotDescriptor.Valid)));
        Assert.Equal(MathBlockCudaSlotLayout.DataPointerOffset, (int)Marshal.OffsetOf<MathBlockCudaSlotDescriptor>(nameof(MathBlockCudaSlotDescriptor.DataPointer)));
        Assert.Equal(MathBlockCudaSlotLayout.ScratchPointerOffset, (int)Marshal.OffsetOf<MathBlockCudaSlotDescriptor>(nameof(MathBlockCudaSlotDescriptor.ScratchPointer)));
        Assert.Equal(MathBlockCudaSlotLayout.BooleanValueOffset, (int)Marshal.OffsetOf<MathBlockCudaSlotDescriptor>(nameof(MathBlockCudaSlotDescriptor.BooleanValue)));
        Assert.Equal(MathBlockCudaSlotLayout.RowsOffset, (int)Marshal.OffsetOf<MathBlockCudaSlotDescriptor>(nameof(MathBlockCudaSlotDescriptor.Rows)));
        Assert.Equal(MathBlockCudaSlotLayout.ColumnsOffset, (int)Marshal.OffsetOf<MathBlockCudaSlotDescriptor>(nameof(MathBlockCudaSlotDescriptor.Columns)));
        Assert.Equal(MathBlockCudaSlotLayout.CountOffset, (int)Marshal.OffsetOf<MathBlockCudaSlotDescriptor>(nameof(MathBlockCudaSlotDescriptor.Count)));
        Assert.Equal(MathBlockCudaSlotLayout.CapacityOffset, (int)Marshal.OffsetOf<MathBlockCudaSlotDescriptor>(nameof(MathBlockCudaSlotDescriptor.Capacity)));
        Assert.Equal(48, (int)Marshal.OffsetOf<MathBlockCudaSlotDescriptor>(nameof(MathBlockCudaSlotDescriptor.ScratchBytes)));
        Assert.Equal(48, MathBlockCudaSlotLayout.ScratchBytesOffset);
        AssertSlotFieldOrder(MathBlockCudaDeviceModule.Source);
        Assert.NotEmpty(MathBlockCudaTestPtx.CompileFor(LayoutAssertions, "mathblocks-slot-layout.cu", MathBlockDomainOptions.Default, "compute_80"));
    }

    /// <summary>Verifies a header holds the scratch size it was given, and a size above 0 without a pointer is refused.</summary>
    [Fact]
    [Trait("Category", "NvrtcInteropContract")]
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

    private static void AssertSlotFieldOrder(string deviceSource)
    {
        var body = ExtractStructBody(deviceSource, "struct MathBlockSlot");
        var previous = -1;
        foreach (var field in ExpectedSlotFields)
        {
            var position = body.IndexOf(field, StringComparison.Ordinal);
            Assert.True(position > previous, $"Expected '{field}' in declaration order in MathBlockSlot.");
            previous = position;
        }
    }

    private static string ExtractStructBody(string source, string header)
    {
        var search = 0;
        while (true)
        {
            var start = source.IndexOf(header, search, StringComparison.Ordinal);
            Assert.True(start >= 0, $"Missing '{header}' definition in CUDA device source.");
            var cursor = start + header.Length;
            while (cursor < source.Length && char.IsWhiteSpace(source[cursor]))
                cursor++;
            if (cursor < source.Length && source[cursor] == '{')
            {
                var close = source.IndexOf('}', cursor + 1);
                Assert.True(close > cursor, $"Unterminated '{header}' definition in CUDA device source.");
                return source[(cursor + 1)..close];
            }

            search = cursor;
        }
    }
}
