
namespace Supprocom.MathBlocks;

public static partial class MathBlockAdvanced
{
    /// <summary>Computes the <c>inequality.gini-coefficient@1</c> mathematical operation.</summary>
    public static unsafe float GiniCoefficient(IReadOnlyList<float> values)
    {
        ArgumentNullException.ThrowIfNull(values);
        var sorted = MathBlockVectorMath.Sort(values);
        fixed (float* first = sorted)
            return MathBlockSortedColumns.Gini(first, sorted.Length, MathBlockVectorMath.Sum(values));
    }
}
