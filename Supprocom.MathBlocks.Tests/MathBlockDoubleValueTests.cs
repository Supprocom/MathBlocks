using System.Runtime.CompilerServices;
using System.Runtime.InteropServices;
using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Contains tests for the storage of <see cref="MathBlockPrecision.Double"/> values and for the double paths of the CUDA value codec.</summary>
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
        var scalar = MathBlockValue.Scalar(0.1d);
        var vector = MathBlockValue.DoubleVector([0.1d, 1e300, -0d]);
        var matrix = MathBlockValue.Matrix(new MathBlockDoubleMatrix(2, 2, [1d, 2d, 3d, 4d]), unit);

        Assert.Equal(MathBlockPrecision.Double, scalar.Precision);
        Assert.Equal(0.1d, scalar.AsDoubleScalar());
        Assert.Equal(MathBlockType.Scalar(), scalar.Type);
        Assert.Equal(BitConverter.DoubleToInt64Bits(-0d), BitConverter.DoubleToInt64Bits(vector.AsDoubleVector()[2]));
        Assert.Equal(3, vector.AsDoubleVector().Count);
        Assert.Equal(MathBlockType.Vector(default, 3), vector.Type);
        Assert.Equal(4d, matrix.AsDoubleMatrix()[1, 1]);
        Assert.Equal(MathBlockType.Matrix(unit, 2, 2), matrix.Type);
        Assert.Equal(MathBlockPrecision.Double, vector.Precision);
        Assert.Equal(MathBlockPrecision.Double, matrix.Precision);
        Assert.Equal([0.1d, 1e300, -0d], vector.AsDoubleVector().ToArray());
    }

    /// <summary>Verifies the float values keep their storage, their accessors and Single precision.</summary>
    [Fact]
    public void SingleValuesAreUnchanged()
    {
        var scalar = MathBlockValue.Scalar(0.1f);
        var vector = MathBlockValue.Vector([1f, 2f]);

        Assert.Equal(MathBlockPrecision.Single, scalar.Precision);
        Assert.Equal(0.1f, scalar.AsScalar());
        Assert.Equal(MathBlockPrecision.Single, vector.Precision);
        Assert.Equal(MathBlockPrecision.Single, MathBlockValue.Boolean(true).Precision);
        Assert.Equal(MathBlockPrecision.Single, MathBlockValue.Invalid(MathBlockType.Scalar(), "no").Precision);
        Assert.Equal(MathBlockPrecision.Single, default(MathBlockValue).Precision);
        Assert.Equal(MathBlockPrecision.Single, MathBlockValue.Scalar(1).Precision);
    }

    /// <summary>Verifies a non-finite double makes the value invalid, as a non-finite float does, and the value keeps its precision.</summary>
    [Theory]
    [InlineData(double.NaN)]
    [InlineData(double.PositiveInfinity)]
    [InlineData(double.NegativeInfinity)]
    public void ANonFiniteDoubleMakesTheValueInvalid(double bad)
    {
        var scalar = MathBlockValue.Scalar(bad);
        var matrix = MathBlockValue.Matrix(new MathBlockDoubleMatrix(1, 1, [1d]));

        Assert.False(scalar.IsValid);
        Assert.Equal(MathBlockPrecision.Double, scalar.Precision);
        Assert.Equal(MathBlockType.Scalar(), scalar.Type);
        Assert.Throws<InvalidOperationException>(() => scalar.AsDoubleScalar());
        Assert.Throws<ArgumentException>(() => MathBlockValue.DoubleVector([1d, bad]));
        Assert.Throws<ArgumentException>(() => new MathBlockDoubleMatrix(1, 1, [bad]));
        Assert.True(matrix.IsValid);
        Assert.True(MathBlockValue.Scalar(double.MaxValue).IsValid);
        Assert.True(MathBlockValue.Scalar(double.Epsilon).IsValid);
    }

    /// <summary>Verifies an accessor of the other precision is an error, not a zero.</summary>
    [Fact]
    public void AnAccessorOfTheOtherPrecisionThrows()
    {
        var doubled = MathBlockValue.Scalar(1d);
        var single = MathBlockValue.Scalar(1f);

        Assert.Throws<InvalidOperationException>(() => doubled.AsScalar());
        Assert.Throws<InvalidOperationException>(() => single.AsDoubleScalar());
        Assert.Throws<InvalidOperationException>(() => MathBlockValue.DoubleVector([1d]).AsVector());
        Assert.Throws<InvalidOperationException>(() => MathBlockValue.Vector([1f]).AsDoubleVector());
        Assert.Throws<InvalidOperationException>(() => MathBlockValue.Matrix(new MathBlockDoubleMatrix(1, 1, [1d])).AsMatrix());
        Assert.Throws<InvalidOperationException>(() => doubled.AsDoubleVector());
    }

    /// <summary>Verifies the approximate comparison of doubles, and that values of two precisions are never equal.</summary>
    [Fact]
    public void ApproximateEqualityComparesWithinThePrecisionOnly()
    {
        Assert.True(MathBlockValue.Scalar(1d).ApproximatelyEquals(MathBlockValue.Scalar(1d + 1e-9), 1e-6f));
        Assert.False(MathBlockValue.Scalar(1d).ApproximatelyEquals(MathBlockValue.Scalar(1.1d), 1e-6f));
        Assert.True(MathBlockValue.DoubleVector([1d, 2d]).ApproximatelyEquals(MathBlockValue.DoubleVector([1d, 2d])));
        Assert.False(MathBlockValue.DoubleVector([1d, 2d]).ApproximatelyEquals(MathBlockValue.DoubleVector([1d])));
        Assert.False(MathBlockValue.Scalar(1d).ApproximatelyEquals(MathBlockValue.Scalar(1f)));
        Assert.False(MathBlockValue.Scalar(1f).ApproximatelyEquals(MathBlockValue.Scalar(1d)));
    }

    /// <summary>Verifies the element layout: 4 and 8 bytes, the int-offset limits, and that the Single values are the constants of the public API.</summary>
    [Fact]
    public void TheElementLayoutGivesTheSingleConstantsAndTheDoubleStrides()
    {
        var type = typeof(MathBlockCatalog).Assembly.GetType("Supprocom.MathBlocks.MathBlockElementLayout", throwOnError: true)!;
        var flags = System.Reflection.BindingFlags.Static | System.Reflection.BindingFlags.NonPublic;
        var layoutFor = type.GetMethod("For", flags)!;
        int Read(MathBlockPrecision precision, string name) =>
            (int)type.GetProperty(name, System.Reflection.BindingFlags.Instance | System.Reflection.BindingFlags.NonPublic)!.GetValue(layoutFor.Invoke(null, [precision]))!;

        Assert.Equal(sizeof(float), Read(MathBlockPrecision.Single, "ElementBytes"));
        Assert.Equal(sizeof(double), Read(MathBlockPrecision.Double, "ElementBytes"));
        Assert.Equal(MathBlockCudaDeviceModule.ElementwiseValidityElementBytes, Read(MathBlockPrecision.Single, "ValidityBytes"));
        Assert.Equal(MathBlockCudaDeviceModule.ElementwiseValidityElementBytes, Read(MathBlockPrecision.Double, "ValidityBytes"));
        Assert.Equal(MathBlockCudaDeviceModule.ElementwiseValueElementBytes, Read(MathBlockPrecision.Single, "ElementBytes"));
        Assert.Equal(8, Read(MathBlockPrecision.Single, "PairBytes"));
        Assert.Equal(16, Read(MathBlockPrecision.Double, "PairBytes"));
        // The domain limits are bounded by the widest element, so they are the constants of earlier versions.
        Assert.Equal(268_435_455, Read(MathBlockPrecision.Double, "MaximumCountInIntBytes"));
        Assert.Equal(16_383, Read(MathBlockPrecision.Double, "MaximumSquareSizeInIntBytes"));
        Assert.Equal(536_870_911, Read(MathBlockPrecision.Single, "MaximumCountInIntBytes"));
        Assert.Equal(23_170, Read(MathBlockPrecision.Single, "MaximumSquareSizeInIntBytes"));
        var options = typeof(MathBlockDomainOptions);
        Assert.Equal(268_435_455, (int)options.GetField("MaximumVectorLengthInIntBytes", flags | System.Reflection.BindingFlags.Static)!.GetRawConstantValue()!);
        Assert.Equal(16_383, (int)options.GetField("MaximumSquareMatrixSizeInIntBytes", flags)!.GetRawConstantValue()!);
    }

    /// <summary>Verifies the codec payload sizes: the Single values are the old formulas, the Double values are twice them for the numbers.</summary>
    [Fact]
    public void TheCodecPayloadSizesFollowThePrecision()
    {
        foreach (var kind in Enum.GetValues<MathBlockValueKind>())
        {
            var single = MathBlockCudaValueCodec.GetPayloadByteCount(kind, 10);
            Assert.Equal(single, MathBlockCudaValueCodec.GetPayloadByteCount(kind, 10, MathBlockPrecision.Single));
        }

        Assert.Equal(40, MathBlockCudaValueCodec.GetPayloadByteCount(MathBlockValueKind.Vector, 10));
        Assert.Equal(40, MathBlockCudaValueCodec.GetPayloadByteCount(MathBlockValueKind.Matrix, 10));
        Assert.Equal(80, MathBlockCudaValueCodec.GetPayloadByteCount(MathBlockValueKind.Complex, 10));
        Assert.Equal(40, MathBlockCudaValueCodec.GetPayloadByteCount(MathBlockValueKind.BooleanVector, 10));
        Assert.Equal(80, MathBlockCudaValueCodec.GetPayloadByteCount(MathBlockValueKind.Vector, 10, MathBlockPrecision.Double));
        Assert.Equal(80, MathBlockCudaValueCodec.GetPayloadByteCount(MathBlockValueKind.Matrix, 10, MathBlockPrecision.Double));
        Assert.Equal(40, MathBlockCudaValueCodec.GetPayloadByteCount(MathBlockValueKind.BooleanVector, 10, MathBlockPrecision.Double));
        Assert.Equal(0, MathBlockCudaValueCodec.GetPayloadByteCount(MathBlockValueKind.Scalar, 10, MathBlockPrecision.Double));
        Assert.Throws<NotSupportedException>(() => MathBlockCudaValueCodec.GetPayloadByteCount(MathBlockValueKind.Complex, 1, MathBlockPrecision.Double));
        Assert.Throws<NotSupportedException>(() => MathBlockCudaValueCodec.GetPayloadByteCount(MathBlockValueKind.Graph, 1, MathBlockPrecision.Double));
    }

    /// <summary>Verifies the codec schema texts: f32 for Single, f64 for Double, and different fingerprints.</summary>
    [Fact]
    public void TheCodecSchemasNameTheirElementTypes()
    {
        Assert.DoesNotContain("f64", MathBlockCudaValueCodec.SchemaDefinition, StringComparison.Ordinal);
        Assert.Contains("vector=payload:f32[count]", MathBlockCudaValueCodec.SchemaDefinition, StringComparison.Ordinal);
        Assert.Contains("scalar=slot.scalar:f32", MathBlockCudaValueCodec.SchemaDefinition, StringComparison.Ordinal);
        Assert.DoesNotContain("f32", MathBlockCudaValueCodec.SchemaDefinitionDouble, StringComparison.Ordinal);
        Assert.Contains("vector=payload:f64[count]", MathBlockCudaValueCodec.SchemaDefinitionDouble, StringComparison.Ordinal);
        Assert.Contains("scalar=slot.scalar:f64", MathBlockCudaValueCodec.SchemaDefinitionDouble, StringComparison.Ordinal);
        Assert.DoesNotContain("\r", MathBlockCudaValueCodec.SchemaDefinitionDouble, StringComparison.Ordinal);
        Assert.Equal(MathBlockCudaValueCodec.SchemaFingerprint, MathBlockCudaValueCodec.SchemaFor(MathBlockPrecision.Single).Fingerprint, StringComparer.Ordinal);
        Assert.NotEqual(MathBlockCudaValueCodec.SchemaFingerprint, MathBlockCudaValueCodec.SchemaFor(MathBlockPrecision.Double).Fingerprint, StringComparer.Ordinal);
        var keys = (string definition) => definition.Split('\n').Select(line => line[..line.IndexOf('=', StringComparison.Ordinal)]).ToArray();
        Assert.Equal(keys(MathBlockCudaValueCodec.SchemaDefinition), keys(MathBlockCudaValueCodec.SchemaDefinitionDouble));
    }

    /// <summary>Verifies a double scalar, vector and matrix survive the codec's write and read with the same bits.</summary>
    [Fact]
    public void DoubleValuesRoundTripThroughTheCodecBitForBit()
    {
        double[] numbers = [0.1d, -0d, double.Epsilon, double.MaxValue, 1d / 3d];
        var arena = Marshal.AllocHGlobal(256);
        try
        {
            var vector = MathBlockValue.DoubleVector(numbers);
            Clear(arena, 256);
            MathBlockCudaValueCodec.WriteValue(arena, 0, MathBlockCudaSlotLayout.Size, 0, 0, numbers.Length, vector);
            var readVector = MathBlockCudaValueCodec.ReadValue(arena, 0, MathBlockCudaSlotLayout.Size, vector.Type, MathBlockPrecision.Double);
            Assert.Equal(numbers.Select(BitConverter.DoubleToInt64Bits), readVector.AsDoubleVector().Select(BitConverter.DoubleToInt64Bits));

            var matrix = MathBlockValue.Matrix(new MathBlockDoubleMatrix(1, 5, numbers));
            Clear(arena, 256);
            MathBlockCudaValueCodec.WriteValue(arena, 0, MathBlockCudaSlotLayout.Size, 0, 0, numbers.Length, matrix);
            var readMatrix = MathBlockCudaValueCodec.ReadValue(arena, 0, MathBlockCudaSlotLayout.Size, matrix.Type, MathBlockPrecision.Double);
            Assert.Equal(1, readMatrix.AsDoubleMatrix().Rows);
            Assert.Equal(numbers.Select(BitConverter.DoubleToInt64Bits), readMatrix.AsDoubleMatrix().ToArray().Select(BitConverter.DoubleToInt64Bits));

            var scalar = MathBlockValue.Scalar(1d / 3d);
            Clear(arena, 256);
            MathBlockCudaValueCodec.WriteValue(arena, 0, -1, 0, 0, 0, scalar);
            Assert.Equal(1d / 3d, BitConverter.Int64BitsToDouble(Marshal.ReadInt64(arena)));
            Assert.Equal(1d / 3d, MathBlockCudaValueCodec.ReadValue(arena, 0, -1, scalar.Type, MathBlockPrecision.Double).AsDoubleScalar());

            var invalid = MathBlockValue.Scalar(double.NaN);
            MathBlockCudaValueCodec.WriteValue(arena, 0, -1, 0, 0, 0, invalid);
            var readInvalid = MathBlockCudaValueCodec.ReadValue(arena, 0, -1, invalid.Type, MathBlockPrecision.Double);
            Assert.False(readInvalid.IsValid);
            Assert.Equal(MathBlockPrecision.Double, readInvalid.Precision);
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
            MathBlockCudaValueCodec.WriteHeader(arena, 0, 0, 0, 0, 0, type, true, MathBlockPrecision.Double);
            Assert.True(MathBlockCudaValueCodec.ReadValue(arena, 0, -1, type, MathBlockPrecision.Double).IsValid);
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
            Assert.Equal(MathBlockPrecision.Single, read.Precision);
            Assert.Equal([0.1f, 2f], read.AsVector().ToArray());
        }
        finally
        {
            Marshal.FreeHGlobal(arena);
        }
    }
}
