using System.Runtime.InteropServices;

namespace Supprocom.MathBlocks;

// The byte sizes of the values of one precision. Every place that turns an element count into bytes (the payload and the scratch of the
// device arena, the codec, the fused output columns, the window scratch) takes its element size from here, so the size follows the precision.
// A number that is not the size of a value stays where it is: the 8-byte key and edge descriptors of the scratch, the 8-byte pointers and
// the 4-byte int fields of a slot do not change with the precision.
[StructLayout(LayoutKind.Auto)]
internal readonly struct MathBlockElementLayout
{
    internal const int SingleElementBytes = sizeof(float);
    internal const int DoubleElementBytes = sizeof(double);

    // The bytes of one validity flag or Boolean element: an int32 in both precisions.
    internal const int ValidityElementBytes = sizeof(int);

    private MathBlockElementLayout(MathBlockPrecision precision, int elementBytes)
    {
        Precision = precision;
        ElementBytes = elementBytes;
        ValidityBytes = ValidityElementBytes;
    }

    internal static MathBlockElementLayout Single { get; } = new(MathBlockPrecision.Single, SingleElementBytes);

    internal static MathBlockElementLayout Double { get; } = new(MathBlockPrecision.Double, DoubleElementBytes);

    internal MathBlockPrecision Precision { get; }

    // The bytes of one number: 4 for Single, 8 for Double.
    internal int ElementBytes { get; }

    // The bytes of one validity flag.
    internal int ValidityBytes { get; }

    // The bytes of one complex number or point: two elements.
    internal int PairBytes => 2 * ElementBytes;

    // The largest count of numbers whose byte offsets fit an int.
    internal int MaximumCountInIntBytes => int.MaxValue / ElementBytes;

    // The largest n whose n * n numbers have byte offsets that fit an int.
    internal int MaximumSquareSizeInIntBytes
    {
        get
        {
            var limit = MaximumCountInIntBytes;
            var size = 1;
            while ((long)(size + 1) * (size + 1) <= limit)
                size++;
            return size;
        }
    }

    internal static MathBlockElementLayout For(MathBlockPrecision precision) => precision switch
    {
        MathBlockPrecision.Single => Single,
        MathBlockPrecision.Double => Double,
        _ => throw new ArgumentOutOfRangeException(nameof(precision), precision, "The precision is not defined.")
    };
}
