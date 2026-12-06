
namespace Supprocom.MathBlocks;

public static partial class MathBlockPath
{
    /// <summary>Computes the <c>path.zero-crossing-count@1</c> mathematical operation.</summary>
    public static int ZeroCrossingCount(IReadOnlyList<float> values)
    {
        ArgumentNullException.ThrowIfNull(values);
        if (MathBlockSpans.TryGet(values, out var span))
            return ZeroCrossingCountSpan(span);

        var count = 0;
        var previous = 0;
        for (var index = 0; index < values.Count; index++)
        {
            var current = Math.Sign(values[index]);
            if (current == 0)
                continue;
            if (previous != 0 && current != previous)
                count++;
            previous = current;
        }

        return count;
    }

    // The span form of ZeroCrossingCount, shared with the window kernels: the same counts and the same ArithmeticException on NaN
    // as the Math.Sign loop, but branch-free in the element loop so random-sign data does not mispredict (measured 3.6x on Extreme, w21).
    // (bits >> 31) | 1 is -1 for a set sign bit and +1 otherwise; masking by nonZero makes +0 and -0 give 0 (subnormals count as
    // non-zero, as in Math.Sign). A crossing is exactly sign * previous == -1, whose sign bit is the 1 that is added. previous keeps
    // its value when the sign is 0 and takes the sign otherwise. A NaN has a magnitude above 0x7F800000, which sets the top bit of
    // 0x7F800000 - magnitude; the flag is read after the loop, so a NaN anywhere in the window throws.
    internal static int ZeroCrossingCountSpan(ReadOnlySpan<float> values)
    {
        const int magnitudeMask = 0x7FFFFFFF;
        const int infinityBits = 0x7F800000;
        var count = 0;
        var previous = 0;
        var nan = 0;
        for (var index = 0; index < values.Length; index++)
        {
            var bits = BitConverter.SingleToInt32Bits(values[index]);
            var magnitude = bits & magnitudeMask;
            nan |= infinityBits - magnitude;
            var nonZero = (int)((uint)-magnitude >> 31);
            var sign = ((bits >> 31) | 1) & -nonZero;
            count += (int)((uint)(sign * previous) >> 31);
            var keep = nonZero - 1;
            previous = (sign & ~keep) | (previous & keep);
        }

        if (nan < 0)
            throw new ArithmeticException();
        return count;
    }
}
