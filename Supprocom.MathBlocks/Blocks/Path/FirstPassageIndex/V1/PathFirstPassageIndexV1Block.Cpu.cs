
namespace Supprocom.MathBlocks;

internal static partial class MathBlockPath
{
    /// <summary>Computes the <c>path.first-passage-index@1</c> mathematical operation.</summary>
    public static int FirstPassageIndex(IReadOnlyList<float> values, float threshold, bool atOrAbove)
    {
        ArgumentNullException.ThrowIfNull(values);
        for (var index = 0; index < values.Count; index++)
            if (atOrAbove ? values[index] >= threshold : values[index] <= threshold)
                return index;
        return -1;
    }
}
