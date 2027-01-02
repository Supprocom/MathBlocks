using System.Runtime.CompilerServices;

namespace Supprocom.MathBlocks;

internal static partial class MathBlockVectorMath
{
    /// <summary>Computes the <c>vector.mean@1</c> mathematical operation.</summary>
    public static float Mean(IReadOnlyList<float> values)
    {
        ArgumentNullException.ThrowIfNull(values);
        return MeanSpan(MathBlockSpans.AsSpan(values));
    }

    // The span form of Mean: SumSpan divided by the length.
    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    internal static float MeanSpan(ReadOnlySpan<float> values) => SumSpan(values) / values.Length;
}
