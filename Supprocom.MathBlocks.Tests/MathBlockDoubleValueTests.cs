using System.Runtime.CompilerServices;
using System.Runtime.InteropServices;
using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Contains tests for the storage of Double values and for the double paths of the CUDA value codec.</summary>
public sealed class MathBlockDoubleValueTests
{
    // The size of MathBlockValue: it was this before the double storage was added, and the double payloads live in its reference field.
    private const int MathBlockValueSize = 80;

    private static void Clear(IntPtr arena, int bytes)
    {
        for (var offset = 0; offset < bytes; offset += sizeof(long))
            Marshal.WriteInt64(arena, offset, 0L);
    }

    /// <summary>Verifies the size of a value did not grow.</summary>
    [Fact]
    public void TheSizeOfAValueIsUnchanged()
    {
        Assert.Equal(MathBlockValueSize, Unsafe.SizeOf<MathBlockValue>());
    }

    /// <summary>Verifies the factories, the accessors and the precision of double scalars, vectors and matrices.</summary>
    [Fact]
    public void DoubleFactoriesCarryTheirPayloadAndPrecision()
    {
        var unit = MathBlockUnit.Dimensionless;
        var scalar = InternalPrecisionReflection.DoubleScalar(0.1d);
        var vector = InternalPrecisionReflection.DoubleVector([0.1d, 1e300, -0d]);
        var matrix = InternalPrecisionReflection.DoubleMatrixValue(InternalPrecisionReflection.CreateDoubleMatrix(2, 2, [1d, 2d, 3d, 4d]), unit);

        Assert.Equal(InternalPrecisionReflection.DoublePrecision, InternalPrecisionReflection.GetPrecision(scalar));
        Assert.Equal(0.1d, InternalPrecisionReflection.AsDoubleScalar(scalar));
        Assert.Equal(MathBlockType.Scalar(), scalar.Type);
        Assert.Equal(BitConverter.DoubleToInt64Bits(-0d), BitConverter.DoubleToInt64Bits(InternalPrecisionReflection.AsDoubleVector(vector)[2]));
        Assert.Equal(3, InternalPrecisionReflection.AsDoubleVector(vector).Count);
        Assert.Equal(MathBlockType.Vector(default, 3), vector.Type);
        Assert.Equal(4d, InternalPrecisionReflection.AsDoubleMatrix(matrix)[1, 1]);
        Assert.Equal(MathBlockType.Matrix(unit, 2, 2), matrix.Type);
        Assert.Equal(InternalPrecisionReflection.DoublePrecision, InternalPrecisionReflection.GetPrecision(vector));
        Assert.Equal(InternalPrecisionReflection.DoublePrecision, InternalPrecisionReflection.GetPrecision(matrix));
        Assert.Equal([0.1d, 1e300, -0d], InternalPrecisionReflection.AsDoubleVector(vector).ToArray());
    }

    /// <summary>Verifies the float values keep their storage, their accessors and Single precision.</summary>
    [Fact]
    public void SingleValuesAreUnchanged()
    {
        var scalar = MathBlockValue.Scalar(0.1f);
        var vector = MathBlockValue.Vector([1f, 2f]);

        Assert.Equal(InternalPrecisionReflection.SinglePrecision, InternalPrecisionReflection.GetPrecision(scalar));
        Assert.Equal(0.1f, scalar.AsScalar());
        Assert.Equal(InternalPrecisionReflection.SinglePrecision, InternalPrecisionReflection.GetPrecision(vector));
        Assert.Equal(InternalPrecisionReflection.SinglePrecision, InternalPrecisionReflection.GetPrecision(MathBlockValue.Boolean(true)));
        Assert.Equal(InternalPrecisionReflection.SinglePrecision, InternalPrecisionReflection.GetPrecision(MathBlockValue.Invalid(MathBlockType.Scalar(), "no")));
        Assert.Equal(InternalPrecisionReflection.SinglePrecision, InternalPrecisionReflection.GetPrecision(default(MathBlockValue)));
        Assert.Equal(InternalPrecisionReflection.SinglePrecision, InternalPrecisionReflection.GetPrecision(MathBlockValue.Scalar(1)));
    }

    /// <summary>Verifies a non-finite double makes the value invalid, as a non-finite float does, and the value keeps its precision.</summary>
    [Theory]
    [InlineData(double.NaN)]
    [InlineData(double.PositiveInfinity)]
    [InlineData(double.NegativeInfinity)]
    public void ANonFiniteDoubleMakesTheValueInvalid(double bad)
    {
        var scalar = InternalPrecisionReflection.DoubleScalar(bad);
        var matrix = InternalPrecisionReflection.DoubleMatrixValue(InternalPrecisionReflection.CreateDoubleMatrix(1, 1, [1d]));

        Assert.False(scalar.IsValid);
        Assert.Equal(InternalPrecisionReflection.DoublePrecision, InternalPrecisionReflection.GetPrecision(scalar));
        Assert.Equal(MathBlockType.Scalar(), scalar.Type);
        Assert.Throws<InvalidOperationException>(() => InternalPrecisionReflection.AsDoubleScalar(scalar));
        Assert.Throws<ArgumentException>(() => InternalPrecisionReflection.DoubleVector([1d, bad]));
        Assert.Throws<ArgumentException>(() => InternalPrecisionReflection.CreateDoubleMatrix(1, 1, [bad]));
        Assert.True(matrix.IsValid);
        Assert.True(InternalPrecisionReflection.DoubleScalar(double.MaxValue).IsValid);
        Assert.True(InternalPrecisionReflection.DoubleScalar(double.Epsilon).IsValid);
    }

    /// <summary>Verifies an accessor of the other precision is an error, not a zero.</summary>
    [Fact]
    public void AnAccessorOfTheOtherPrecisionThrows()
    {
        var doubled = InternalPrecisionReflection.DoubleScalar(1d);
        var single = MathBlockValue.Scalar(1f);

        Assert.Throws<InvalidOperationException>(() => doubled.AsScalar());
        Assert.Throws<InvalidOperationException>(() => InternalPrecisionReflection.AsDoubleScalar(single));
        Assert.Throws<InvalidOperationException>(() => InternalPrecisionReflection.DoubleVector([1d]).AsVector());
        Assert.Throws<InvalidOperationException>(() => InternalPrecisionReflection.AsDoubleVector(MathBlockValue.Vector([1f])));
        Assert.Throws<InvalidOperationException>(() => InternalPrecisionReflection.DoubleMatrixValue(InternalPrecisionReflection.CreateDoubleMatrix(1, 1, [1d])).AsMatrix());
        Assert.Throws<InvalidOperationException>(() => InternalPrecisionReflection.AsDoubleVector(doubled));
    }

    /// <summary>Verifies the approximate comparison of doubles, and that values of two precisions are never equal.</summary>
    [Fact]
    public void ApproximateEqualityComparesWithinThePrecisionOnly()
    {
        Assert.True(InternalPrecisionReflection.DoubleScalar(1d).ApproximatelyEquals(InternalPrecisionReflection.DoubleScalar(1d + 1e-9), 1e-6f));
        Assert.False(InternalPrecisionReflection.DoubleScalar(1d).ApproximatelyEquals(InternalPrecisionReflection.DoubleScalar(1.1d), 1e-6f));
        Assert.True(InternalPrecisionReflection.DoubleVector([1d, 2d]).ApproximatelyEquals(InternalPrecisionReflection.DoubleVector([1d, 2d])));
        Assert.False(InternalPrecisionReflection.DoubleVector([1d, 2d]).ApproximatelyEquals(InternalPrecisionReflection.DoubleVector([1d])));
        Assert.False(InternalPrecisionReflection.DoubleScalar(1d).ApproximatelyEquals(MathBlockValue.Scalar(1f)));
        Assert.False(MathBlockValue.Scalar(1f).ApproximatelyEquals(InternalPrecisionReflection.DoubleScalar(1d)));
    }

    /// <summary>Verifies the element layout: 4 and 8 bytes, the int-offset limits, and that the Single values are the constants of the public API.</summary>
    [Fact]
    public void TheElementLayoutGivesTheSingleConstantsAndTheDoubleStrides()
    {
        var type = typeof(MathBlockCatalog).Assembly.GetType("Supprocom.MathBlocks.MathBlockElementLayout", throwOnError: true)!;
        var flags = System.Reflection.BindingFlags.Static | System.Reflection.BindingFlags.NonPublic;
        var layoutFor = type.GetMethod("For", flags)!;
        int Read(object precision, string name) =>
            (int)type.GetProperty(name, System.Reflection.BindingFlags.Instance | System.Reflection.BindingFlags.NonPublic)!.GetValue(layoutFor.Invoke(null, [precision]))!;

        Assert.Equal(sizeof(float), Read(InternalPrecisionReflection.SinglePrecision, "ElementBytes"));
        Assert.Equal(sizeof(double), Read(InternalPrecisionReflection.DoublePrecision, "ElementBytes"));
        Assert.Equal(MathBlockCudaDeviceModule.ElementwiseValidityElementBytes, Read(InternalPrecisionReflection.SinglePrecision, "ValidityBytes"));
        Assert.Equal(MathBlockCudaDeviceModule.ElementwiseValidityElementBytes, Read(InternalPrecisionReflection.DoublePrecision, "ValidityBytes"));
        Assert.Equal(MathBlockCudaDeviceModule.ElementwiseValueElementBytes, Read(InternalPrecisionReflection.SinglePrecision, "ElementBytes"));
        Assert.Equal(8, Read(InternalPrecisionReflection.SinglePrecision, "PairBytes"));
        Assert.Equal(16, Read(InternalPrecisionReflection.DoublePrecision, "PairBytes"));
        // The domain limits are bounded by the widest element, so they are the constants of earlier versions.
        Assert.Equal(268_435_455, Read(InternalPrecisionReflection.DoublePrecision, "MaximumCountInIntBytes"));
        Assert.Equal(16_383, Read(InternalPrecisionReflection.DoublePrecision, "MaximumSquareSizeInIntBytes"));
        Assert.Equal(536_870_911, Read(InternalPrecisionReflection.SinglePrecision, "MaximumCountInIntBytes"));
        Assert.Equal(23_170, Read(InternalPrecisionReflection.SinglePrecision, "MaximumSquareSizeInIntBytes"));
        var options = typeof(MathBlockDomainOptions);
        Assert.Equal(268_435_455, (int)options.GetField("MaximumVectorLengthInIntBytes", flags | System.Reflection.BindingFlags.Static)!.GetRawConstantValue()!);
        Assert.Equal(16_383, (int)options.GetField("MaximumSquareMatrixSizeInIntBytes", flags)!.GetValue(null)!);
    }

    /// <summary>Verifies the codec payload sizes: the Single values are the old formulas, the Double values are twice them for the numbers.</summary>
    [Fact]
    public void TheCodecPayloadSizesFollowThePrecision()
    {
        foreach (var kind in Enum.GetValues<MathBlockValueKind>())
        {
            var single = MathBlockCudaValueCodec.GetPayloadByteCount(kind, 10);
            Assert.Equal(single, InternalPrecisionReflection.GetPayloadByteCount(kind, 10, InternalPrecisionReflection.SinglePrecision));
        }

        Assert.Equal(40, MathBlockCudaValueCodec.GetPayloadByteCount(MathBlockValueKind.Vector, 10));
        Assert.Equal(40, MathBlockCudaValueCodec.GetPayloadByteCount(MathBlockValueKind.Matrix, 10));
        Assert.Equal(80, MathBlockCudaValueCodec.GetPayloadByteCount(MathBlockValueKind.Complex, 10));
        Assert.Equal(40, MathBlockCudaValueCodec.GetPayloadByteCount(MathBlockValueKind.BooleanVector, 10));
        Assert.Equal(80, InternalPrecisionReflection.GetPayloadByteCount(MathBlockValueKind.Vector, 10, InternalPrecisionReflection.DoublePrecision));
        Assert.Equal(80, InternalPrecisionReflection.GetPayloadByteCount(MathBlockValueKind.Matrix, 10, InternalPrecisionReflection.DoublePrecision));
        Assert.Equal(40, InternalPrecisionReflection.GetPayloadByteCount(MathBlockValueKind.BooleanVector, 10, InternalPrecisionReflection.DoublePrecision));
        Assert.Equal(0, InternalPrecisionReflection.GetPayloadByteCount(MathBlockValueKind.Scalar, 10, InternalPrecisionReflection.DoublePrecision));
        Assert.Throws<NotSupportedException>(() => InternalPrecisionReflection.GetPayloadByteCount(MathBlockValueKind.Complex, 1, InternalPrecisionReflection.DoublePrecision));
        Assert.Throws<NotSupportedException>(() => InternalPrecisionReflection.GetPayloadByteCount(MathBlockValueKind.Graph, 1, InternalPrecisionReflection.DoublePrecision));
    }

    /// <summary>Verifies the codec schema texts: f32 for Single, f64 for Double, and different fingerprints.</summary>
    [Fact]
    public void TheCodecSchemasNameTheirElementTypes()
    {
        Assert.DoesNotContain("f64", MathBlockCudaValueCodec.SchemaDefinition, StringComparison.Ordinal);
        Assert.Contains("vector=payload:f32[count]", MathBlockCudaValueCodec.SchemaDefinition, StringComparison.Ordinal);
        Assert.Contains("scalar=slot.scalar:f32", MathBlockCudaValueCodec.SchemaDefinition, StringComparison.Ordinal);
        Assert.DoesNotContain("f32", InternalPrecisionReflection.SchemaDefinitionDouble, StringComparison.Ordinal);
        Assert.Contains("vector=payload:f64[count]", InternalPrecisionReflection.SchemaDefinitionDouble, StringComparison.Ordinal);
        Assert.Contains("scalar=slot.scalar:f64", InternalPrecisionReflection.SchemaDefinitionDouble, StringComparison.Ordinal);
        Assert.DoesNotContain("\r", InternalPrecisionReflection.SchemaDefinitionDouble, StringComparison.Ordinal);
        Assert.Equal(MathBlockCudaValueCodec.SchemaFingerprint, InternalPrecisionReflection.SchemaFor(InternalPrecisionReflection.SinglePrecision).Fingerprint, StringComparer.Ordinal);
        Assert.NotEqual(MathBlockCudaValueCodec.SchemaFingerprint, InternalPrecisionReflection.SchemaFor(InternalPrecisionReflection.DoublePrecision).Fingerprint, StringComparer.Ordinal);
        var keys = (string definition) => definition.Split('\n').Select(line => line[..line.IndexOf('=', StringComparison.Ordinal)]).ToArray();
        Assert.Equal(keys(MathBlockCudaValueCodec.SchemaDefinition), keys(InternalPrecisionReflection.SchemaDefinitionDouble));
    }

    /// <summary>Verifies a double scalar, vector and matrix survive the codec's write and read with the same bits.</summary>
    [Fact]
    public void DoubleValuesRoundTripThroughTheCodecBitForBit()
    {
        double[] numbers = [0.1d, -0d, double.Epsilon, double.MaxValue, 1d / 3d];
        var arena = Marshal.AllocHGlobal(256);
        try
        {
            var vector = InternalPrecisionReflection.DoubleVector(numbers);
            Clear(arena, 256);
            MathBlockCudaValueCodec.WriteValue(arena, 0, MathBlockCudaSlotLayout.Size, 0, 0, numbers.Length, vector);
            var readVector = InternalPrecisionReflection.ReadValue(arena, 0, MathBlockCudaSlotLayout.Size, vector.Type, InternalPrecisionReflection.DoublePrecision);
            Assert.Equal(numbers.Select(BitConverter.DoubleToInt64Bits), InternalPrecisionReflection.AsDoubleVector(readVector).Select(BitConverter.DoubleToInt64Bits));

            var matrix = InternalPrecisionReflection.DoubleMatrixValue(InternalPrecisionReflection.CreateDoubleMatrix(1, 5, numbers));
            Clear(arena, 256);
            MathBlockCudaValueCodec.WriteValue(arena, 0, MathBlockCudaSlotLayout.Size, 0, 0, numbers.Length, matrix);
            var readMatrix = InternalPrecisionReflection.ReadValue(arena, 0, MathBlockCudaSlotLayout.Size, matrix.Type, InternalPrecisionReflection.DoublePrecision);
            Assert.Equal(1, InternalPrecisionReflection.AsDoubleMatrix(readMatrix).Rows);
            Assert.Equal(numbers.Select(BitConverter.DoubleToInt64Bits), InternalPrecisionReflection.AsDoubleMatrix(readMatrix).ToArray().Select(BitConverter.DoubleToInt64Bits));

            var scalar = InternalPrecisionReflection.DoubleScalar(1d / 3d);
            Clear(arena, 256);
            MathBlockCudaValueCodec.WriteValue(arena, 0, -1, 0, 0, 0, scalar);
            Assert.Equal(1d / 3d, BitConverter.Int64BitsToDouble(Marshal.ReadInt64(arena)));
            Assert.Equal(1d / 3d, InternalPrecisionReflection.AsDoubleScalar(InternalPrecisionReflection.ReadValue(arena, 0, -1, scalar.Type, InternalPrecisionReflection.DoublePrecision)));

            var invalid = InternalPrecisionReflection.DoubleScalar(double.NaN);
            MathBlockCudaValueCodec.WriteValue(arena, 0, -1, 0, 0, 0, invalid);
            var readInvalid = InternalPrecisionReflection.ReadValue(arena, 0, -1, invalid.Type, InternalPrecisionReflection.DoublePrecision);
            Assert.False(readInvalid.IsValid);
            Assert.Equal(InternalPrecisionReflection.DoublePrecision, InternalPrecisionReflection.GetPrecision(readInvalid));
        }
        finally
        {
            Marshal.FreeHGlobal(arena);
        }
    }

    /// <summary>Verifies a header written as valid in Double precision reads back as valid.</summary>
    [Fact]
    public void ADoubleHeaderWrittenAsValidReadsAsValid()
    {
        var arena = Marshal.AllocHGlobal(MathBlockCudaSlotLayout.Size);
        try
        {
            Clear(arena, MathBlockCudaSlotLayout.Size);
            var type = MathBlockType.Scalar();
            InternalPrecisionReflection.WriteHeader(arena, 0, 0, 0, 0, 0, type, true, InternalPrecisionReflection.DoublePrecision);
            Assert.True(InternalPrecisionReflection.ReadValue(arena, 0, -1, type, InternalPrecisionReflection.DoublePrecision).IsValid);
        }
        finally
        {
            Marshal.FreeHGlobal(arena);
        }
    }

    /// <summary>Verifies a float value still goes through the codec with the float bytes.</summary>
    [Fact]
    public void SingleValuesStillRoundTripThroughTheCodecAsFloats()
    {
        var arena = Marshal.AllocHGlobal(128);
        try
        {
            var vector = MathBlockValue.Vector([0.1f, 2f]);
            Clear(arena, 128);
            MathBlockCudaValueCodec.WriteValue(arena, 0, MathBlockCudaSlotLayout.Size, 0, 0, 2, vector);
            Assert.Equal(0.1f, BitConverter.Int32BitsToSingle(Marshal.ReadInt32(arena, MathBlockCudaSlotLayout.Size)));
            Assert.Equal(2f, BitConverter.Int32BitsToSingle(Marshal.ReadInt32(arena, MathBlockCudaSlotLayout.Size + 4)));
            var read = MathBlockCudaValueCodec.ReadValue(arena, 0, MathBlockCudaSlotLayout.Size, vector.Type);
            Assert.Equal(InternalPrecisionReflection.SinglePrecision, InternalPrecisionReflection.GetPrecision(read));
            Assert.Equal([0.1f, 2f], read.AsVector().ToArray());
        }
        finally
        {
            Marshal.FreeHGlobal(arena);
        }
    }
}
