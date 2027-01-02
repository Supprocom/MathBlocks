namespace Supprocom.MathBlocks;

internal static partial class MathBlockProbability
{
    /// <summary>Computes the <c>combinatorics.nonempty-subset-sums@1</c> mathematical operation.</summary>
    public static float[] NonemptySubsetSums(IReadOnlyList<float> values)
    {
        ArgumentNullException.ThrowIfNull(values);
        var result = new float[(1 << values.Count) - 1];
        NonemptySubsetSumsSpan(MathBlockSpans.AsSpan(values), result);
        return result;
    }

    internal static void NonemptySubsetSumsSpan(ReadOnlySpan<float> values, Span<float> output)
    {
        for (var mask = 1; mask <= output.Length; mask++)
        {
            var sum = 0f;
            for (var index = 0; index < values.Length; index++)
            {
                if ((mask & (1 << index)) != 0)
                    sum += values[index];
            }

            output[mask - 1] = sum;
        }
    }
}
