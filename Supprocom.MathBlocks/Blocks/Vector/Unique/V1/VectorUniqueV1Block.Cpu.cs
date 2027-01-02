
namespace Supprocom.MathBlocks;

internal static partial class MathBlockStructure
{
    /// <summary>Computes the <c>vector.unique@1</c> mathematical operation.</summary>
    public static float[] Unique(IReadOnlyList<float> values)
    {
        ArgumentNullException.ThrowIfNull(values);
        var result = new float[values.Count];
        var count = UniqueSpan(MathBlockSpans.AsSpan(values), result);
        return result[..count];
    }

    // Writes each value at its first occurrence to the output and returns how many there are.
    internal static int UniqueSpan(ReadOnlySpan<float> values, Span<float> output)
    {
        var count = 0;
        for (var index = 0; index < values.Length; index++)
        {
            var found = false;
            for (var prior = 0; prior < count; prior++)
            {
                if (output[prior] != values[index])
                    continue;
                found = true;
                break;
            }

            if (!found)
                output[count++] = values[index];
        }

        return count;
    }
}
