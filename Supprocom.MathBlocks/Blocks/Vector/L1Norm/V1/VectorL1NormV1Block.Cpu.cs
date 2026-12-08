namespace Supprocom.MathBlocks;

public static partial class MathBlockVectorMath
{
    /// <summary>Computes the <c>vector.l1-norm@1</c> mathematical operation.</summary>
    public static float L1Norm(IReadOnlyList<float> values)
    {
        ArgumentNullException.ThrowIfNull(values);
        if (MathBlockSpans.TryGet(values, out var span))
            return L1NormSpan(span);
        var absolute = new float[values.Count];
        for (var index = 0; index < values.Count; index++)
            absolute[index] = Math.Abs(values[index]);
        return Sum(absolute);
    }

    // The span form of L1Norm: Sum over the absolute values, accumulated in the same order, without the temporary array.
    internal static float L1NormSpan(ReadOnlySpan<float> values)
    {
        var sum = 0f;
        var correction = 0f;
        for (var index = 0; index < values.Length; index++)
        {
            var value = Math.Abs(values[index]);
            var next = sum + value;
            correction += Math.Abs(sum) >= Math.Abs(value) ? sum - next + value : value - next + sum;
            sum = next;
        }

        return sum + correction;
    }
}
