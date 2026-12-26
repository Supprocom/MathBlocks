using System.Runtime.InteropServices;
using System.Text.RegularExpressions;
using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Ties the published layout text (<see cref="MathBlockCudaValueCodec.SchemaDefinition"/>) to the bytes the codec really writes:
/// the element widths the text names must equal the widths of <see cref="MathBlockCudaValueCodec.GetPayloadByteCount(MathBlockValueKind, int)"/> and of
/// the bytes <see cref="MathBlockCudaValueCodec.WriteValue"/> produces for each value kind.
/// </summary>
public sealed partial class MathBlockCudaValueCodecLayoutTextTests
{
    /// <summary>Gets the schema keys of the value kinds whose payload holds floating-point numbers.</summary>
    public static TheoryData<string> Kinds => new() { "scalar", "vector", "matrix", "complex", "complex-vector", "complex-matrix", "point-set" };

    /// <summary>Verifies the complex entry of the layout text states the capacity a complex result needs, and that the codec gives a complex payload no room at capacity 0.</summary>
    [Fact]
    public void TheComplexEntryStatesThatAComplexResultNeedsACapacityOfAtLeastOne()
    {
        var line = MathBlockCudaValueCodec.SchemaDefinition.Split('\n')
            .Single(candidate => candidate.StartsWith("complex=", StringComparison.Ordinal));
        Assert.Contains("count:1", line, StringComparison.Ordinal);
        Assert.Contains("capacity:at-least-1", line, StringComparison.Ordinal);
        Assert.Equal(0, MathBlockCudaValueCodec.GetPayloadByteCount(MathBlockValueKind.Complex, 0));
        Assert.Equal(2 * sizeof(float), MathBlockCudaValueCodec.GetPayloadByteCount(MathBlockValueKind.Complex, 1));
    }

    [GeneratedRegex(":(?:f32|f64)(?![0-9])", RegexOptions.None, 1000)]
    private static partial Regex FloatFieldPattern();

    /// <summary>Verifies the widths in the layout text equal the widths of the payload size and of the written bytes.</summary>
    [Theory]
    [MemberData(nameof(Kinds))]
    public void TheLayoutTextWidthsAreTheWidthsOfTheWrittenBytes(string key)
    {
        ArgumentNullException.ThrowIfNull(key);
        var widths = WidthsInText(key);
        var (value, numbers) = ValueFor(key);
        var elementWidth = widths.Sum();
        var isScalar = string.Equals(key, "scalar", StringComparison.Ordinal);
        var count = isScalar ? 0 : numbers.Length / widths.Length;
        var capacity = count;

        var payloadBytes = MathBlockCudaValueCodec.GetPayloadByteCount(value.Type.Kind, capacity);
        Assert.Equal(count * elementWidth, isScalar ? 0 : payloadBytes);

        var expected = Encode(numbers, widths);
        var written = Write(value, capacity, payloadBytes);
        var actual = isScalar
            ? written[..expected.Length]
            : written[MathBlockCudaSlotLayout.Size..(MathBlockCudaSlotLayout.Size + payloadBytes)];
        Assert.Equal(Convert.ToHexString(expected), Convert.ToHexString(actual));
    }

    /// <summary>Verifies the slot line names every byte of the 56-byte slot, and each field is at the offset the text gives and the codec writes.</summary>
    [Fact]
    public void TheSlotLineNamesEveryByteAtTheOffsetsTheCodecWrites()
    {
        var line = MathBlockCudaValueCodec.SchemaDefinition.Split('\n').Single(candidate => candidate.StartsWith("slot=", StringComparison.Ordinal));
        var offsets = new Dictionary<string, int>(StringComparer.Ordinal);
        var widths = new Dictionary<string, int>(StringComparer.Ordinal);
        var cursor = 0;
        foreach (var field in line["slot=".Length..].Split(','))
        {
            var parts = field.Split(':');
            var width = parts[1] switch { "f32" or "i32" => 4, "u64" => 8, _ => throw new InvalidOperationException("Unknown slot field type " + parts[1]) };
            Assert.Equal(0, cursor % width);
            offsets[parts[0]] = cursor;
            widths[parts[0]] = width;
            cursor += width;
        }

        Assert.Equal(MathBlockCudaSlotLayout.Size, cursor);
        Assert.Equal(MathBlockCudaSlotLayout.ScalarValueOffset, offsets["scalar"]);
        Assert.Equal(MathBlockCudaSlotLayout.ValidOffset, offsets["valid"]);
        Assert.Equal(MathBlockCudaSlotLayout.DataPointerOffset, offsets["data"]);
        Assert.Equal(MathBlockCudaSlotLayout.ScratchPointerOffset, offsets["scratch"]);
        Assert.Equal(MathBlockCudaSlotLayout.BooleanValueOffset, offsets["boolean"]);
        Assert.Equal(MathBlockCudaSlotLayout.ReservedOffset, offsets["reserved"]);
        Assert.Equal(MathBlockCudaSlotLayout.RowsOffset, offsets["rows"]);
        Assert.Equal(MathBlockCudaSlotLayout.ColumnsOffset, offsets["columns"]);
        Assert.Equal(MathBlockCudaSlotLayout.CountOffset, offsets["count"]);
        Assert.Equal(MathBlockCudaSlotLayout.CapacityOffset, offsets["capacity"]);
        Assert.Equal(MathBlockCudaSlotLayout.ScratchBytesOffset, offsets["scratch-bytes"]);

        var vector = Write(MathBlockValue.Vector([1.5f, 2.5f, 3.5f]), 5, MathBlockCudaValueCodec.GetPayloadByteCount(MathBlockValueKind.Vector, 5), 0x1111222233334444UL, 0x5555666677778888UL);
        Assert.Equal(0, BitConverter.ToInt32(vector, offsets["scalar"]));
        Assert.Equal(1, BitConverter.ToInt32(vector, offsets["valid"]));
        Assert.Equal(0x1111222233334444L, BitConverter.ToInt64(vector, offsets["data"]));
        Assert.Equal(0x5555666677778888L, BitConverter.ToInt64(vector, offsets["scratch"]));
        Assert.Equal(0, BitConverter.ToInt32(vector, offsets["boolean"]));
        Assert.Equal(0, BitConverter.ToInt32(vector, offsets["reserved"]));
        Assert.Equal(3, BitConverter.ToInt32(vector, offsets["rows"]));
        Assert.Equal(1, BitConverter.ToInt32(vector, offsets["columns"]));
        Assert.Equal(3, BitConverter.ToInt32(vector, offsets["count"]));
        Assert.Equal(5, BitConverter.ToInt32(vector, offsets["capacity"]));
        Assert.Equal(0, BitConverter.ToInt32(vector, offsets["scratch-bytes"]));
        Assert.Equal(0, BitConverter.ToInt32(vector, offsets["reserved-after-scratch"]));

        var flag = Write(MathBlockValue.Boolean(true), 0, 0, 0UL, 0UL);
        Assert.Equal(1, BitConverter.ToInt32(flag, offsets["boolean"]));
        Assert.Equal(1, BitConverter.ToInt32(flag, offsets["valid"]));
        Assert.Equal(0, BitConverter.ToInt32(flag, offsets["reserved"]));
        var scalar = Write(MathBlockValue.Scalar(1.5f), 0, 0, 0UL, 0UL);
        Assert.Equal(BitConverter.SingleToInt32Bits(1.5f), BitConverter.ToInt32(scalar, offsets["scalar"]));
        Assert.Equal(0, BitConverter.ToInt32(scalar, offsets["columns"]));
        Assert.Equal(MathBlockCudaSlotLayout.Size, widths.Values.Sum());
    }

    /// <summary>Verifies the columns the text gives for each kind are the columns the codec writes, for an empty value and for one with elements.</summary>
    [Theory]
    [InlineData("scalar", 0)]
    [InlineData("complex", 0)]
    [InlineData("vector", 1)]
    [InlineData("boolean-vector", 1)]
    [InlineData("complex-vector", 1)]
    public void TheColumnsInTheTextAreTheColumnsTheCodecWrites(string key, int columns)
    {
        var line = MathBlockCudaValueCodec.SchemaDefinition.Split('\n').Single(candidate => candidate.StartsWith(key + "=", StringComparison.Ordinal));
        Assert.Contains(",columns:" + columns.ToString(System.Globalization.CultureInfo.InvariantCulture), line, StringComparison.Ordinal);
        MathBlockValue[] values = key switch
        {
            "scalar" => [MathBlockValue.Scalar(1.5f)],
            "complex" => [MathBlockValue.Complex(new Complex(1f, 2f))],
            "vector" => [MathBlockValue.Vector([]), MathBlockValue.Vector([1f, 2f])],
            "boolean-vector" => [MathBlockValue.BooleanVector([]), MathBlockValue.BooleanVector([true, false])],
            _ => [MathBlockValue.ComplexVector([]), MathBlockValue.ComplexVector([new Complex(1f, 2f)])]
        };
        foreach (var value in values)
        {
            var count = MathBlockCudaValueCodec.GetElementCount(value);
            var bytes = Write(value, count, MathBlockCudaValueCodec.GetPayloadByteCount(value.Type.Kind, count), 0UL, 0UL);
            Assert.Equal(columns, BitConverter.ToInt32(bytes, MathBlockCudaSlotLayout.ColumnsOffset));
        }
    }

    private static int[] WidthsInText(string key)
    {
        var line = MathBlockCudaValueCodec.SchemaDefinition.Split('\n')
            .Single(candidate => candidate.StartsWith(key + "=", StringComparison.Ordinal));
        var fields = line[(key.Length + 1)..];
        if (string.Equals(key, "scalar", StringComparison.Ordinal))
            fields = fields.Split(',')[0];
        return [.. FloatFieldPattern().Matches(fields).Select(match => match.Value.EndsWith("f64", StringComparison.Ordinal) ? 8 : 4)];
    }

    private static byte[] Encode(float[] numbers, int[] widths)
    {
        var bytes = new List<byte>();
        for (var index = 0; index < numbers.Length; index++)
        {
            bytes.AddRange(widths[index % widths.Length] == 8
                ? BitConverter.GetBytes((double)numbers[index])
                : BitConverter.GetBytes(numbers[index]));
        }

        return [.. bytes];
    }

    private static byte[] Write(MathBlockValue value, int capacity, int payloadBytes, ulong dataPointer = 0UL, ulong scratchPointer = 0UL)
    {
        var byteCount = MathBlockCudaSlotLayout.Size + payloadBytes;
        var arena = Marshal.AllocHGlobal(byteCount);
        try
        {
            Marshal.Copy(new byte[byteCount], 0, arena, byteCount);
            MathBlockCudaValueCodec.WriteValue(arena, 0, payloadBytes == 0 ? -1 : MathBlockCudaSlotLayout.Size, dataPointer, scratchPointer, capacity, value);
            var bytes = new byte[byteCount];
            Marshal.Copy(arena, bytes, 0, byteCount);
            return bytes;
        }
        finally
        {
            Marshal.FreeHGlobal(arena);
        }
    }

    private static (MathBlockValue Value, float[] Numbers) ValueFor(string key) => key switch
    {
        "scalar" => (MathBlockValue.Scalar(1.5f), [1.5f]),
        "vector" => (MathBlockValue.Vector([1.5f, 2.5f, 3.5f]), [1.5f, 2.5f, 3.5f]),
        "matrix" => (MathBlockValue.Matrix(new MathBlockMatrix(2, 3, [1.5f, 2.5f, 3.5f, 4.5f, 5.5f, 6.5f])), [1.5f, 2.5f, 3.5f, 4.5f, 5.5f, 6.5f]),
        "complex" => (MathBlockValue.Complex(new Complex(1.5f, -2.5f)), [1.5f, -2.5f]),
        "complex-vector" => (MathBlockValue.ComplexVector([new Complex(1.5f, 2.5f), new Complex(3.5f, 4.5f)]), [1.5f, 2.5f, 3.5f, 4.5f]),
        "complex-matrix" => (MathBlockValue.ComplexMatrix(new MathBlockComplexMatrix(1, 2, [new Complex(1.5f, 2.5f), new Complex(3.5f, 4.5f)])), [1.5f, 2.5f, 3.5f, 4.5f]),
        "point-set" => (MathBlockValue.PointSet(new MathBlockPointSet([new MathBlockPoint(1.5f, 2.5f), new MathBlockPoint(3.5f, 4.5f)])), [1.5f, 2.5f, 3.5f, 4.5f]),
        _ => throw new ArgumentOutOfRangeException(nameof(key), key, "No value is defined for this schema key.")
    };
}
