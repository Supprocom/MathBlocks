using System.Buffers;
using System.Runtime.CompilerServices;
using System.Runtime.InteropServices;
using System.Runtime.Intrinsics;

namespace Supprocom.MathBlocks;

// The kernel of the window forms whose value is made of counts over the pairs of the window. The window ending at row t differs
// from the one before by the pairs of row t with the w - 1 rows before it and the pairs of row t - w with the w - 1 rows after
// it, so each row's change of the counts costs 2 * (w - 1) pairs, the rows of one vector at once, and the counts are a running
// sum of whole numbers. The series are read through a copy with w NaNs before them: a NaN compares false with everything, so a
// pair with a row before the series counts nothing and the first rows need no code of their own.
internal abstract class MathBlockWindowPairCountKernel : MathBlockWindowKernel
{
    // The copy of the series for one width: row t is at x[width + t], and Vector256<float>.Count NaNs follow the last row.
    protected static float[] Padded(ReadOnlySpan<float> series, int width)
    {
        var length = checked(width + series.Length + Vector256<float>.Count);
        var buffer = ArrayPool<float>.Shared.Rent(length);
        buffer.AsSpan(0, width).Fill(float.NaN);
        series.CopyTo(buffer.AsSpan(width));
        buffer.AsSpan(width + series.Length, Vector256<float>.Count).Fill(float.NaN);
        return buffer;
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    protected static Vector256<float> Load(float[] buffer, int index)
    {
        // UGG override: UGG4002
        // Why: buffer is allocated by Padded with Vector256<float>.Count trailing NaN floats, so reading one unaligned vector of floats at index is typed and in bounds.
        return Unsafe.ReadUnaligned<Vector256<float>>(ref Unsafe.As<float, byte>(ref Unsafe.Add(ref MemoryMarshal.GetArrayDataReference(buffer), index)));
    }
}
