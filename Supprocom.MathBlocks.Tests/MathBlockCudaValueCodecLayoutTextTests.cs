using System.Runtime.InteropServices;
using System.Text.RegularExpressions;
using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Ties the published layout text (<see cref="MathBlockCudaValueCodec.SchemaDefinition"/>) to the bytes the codec really writes:
/// the element widths the text names must equal the widths of <see cref="MathBlockCudaValueCodec.GetPayloadByteCount"/> and of
/// the bytes <see cref="MathBlockCudaValueCodec.WriteValue"/> produces for each value kind.
/// </summary>
public sealed partial class MathBlockCudaValueCodecLayoutTextTests
{
    /// <summary>Gets the schema keys of the value kinds whose payload holds floating-point numbers.</summary>
    public static TheoryData<string> Kinds => new() { "scalar", "vector", "matrix", "complex", "complex-vector", "complex-matrix", "point-set" };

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

    private static byte[] Write(MathBlockValue value, int capacity, int payloadBytes)
    {
        var byteCount = MathBlockCudaSlotLayout.Size + payloadBytes;
        var arena = Marshal.AllocHGlobal(byteCount);
        try
        {
            Marshal.Copy(new byte[byteCount], 0, arena, byteCount);
            MathBlockCudaValueCodec.WriteValue(arena, 0, payloadBytes == 0 ? -1 : MathBlockCudaSlotLayout.Size, 0UL, 0UL, capacity, value);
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
