
namespace Supprocom.MathBlocks;

internal static partial class MathBlockStructure
{
    /// <summary>Computes the <c>matrix.stack-rows@1</c> mathematical operation. Inputs whose lengths do not fit are an <see cref="ArgumentException"/>.</summary>
    public static MathBlockMatrix StackRows(IReadOnlyList<float> first, IReadOnlyList<float> second)
    {
        ArgumentNullException.ThrowIfNull(first);
        ArgumentNullException.ThrowIfNull(second);
        MathBlockGuard.RequireAtLeast(second.Count, first.Count, nameof(second));
        var result = new float[first.Count * 2];
        for (var index = 0; index < first.Count; index++)
        {
            result[index] = first[index];
            result[first.Count + index] = second[index];
        }

        return new MathBlockMatrix(MathBlockSampleSizes.Pair, first.Count, result, true);
    }
}
