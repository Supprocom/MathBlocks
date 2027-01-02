
namespace Supprocom.MathBlocks;

internal static partial class MathBlockAdvanced
{
    /// <summary>Computes the <c>inequality.gini-coefficient@1</c> mathematical operation.</summary>
    public static unsafe float GiniCoefficient(IReadOnlyList<float> values)
    {
        ArgumentNullException.ThrowIfNull(values);
        var count = values.Count;
        var sorted = count <= MathBlockVectorMath.MaximumStackSortElements ? stackalloc float[count] : new float[count];
        var spare = count <= MathBlockVectorMath.MaximumStackSortElements ? stackalloc float[count] : new float[count];
        MathBlockVectorMath.SortInto(values, sorted, spare);
        fixed (float* first = sorted)
            return MathBlockSortedColumns.Gini(first, count);
    }
}
