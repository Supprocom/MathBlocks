
namespace Supprocom.MathBlocks;

public static partial class MathBlockAdvanced
{
    /// <summary>Computes the <c>capacity.choquet-integral@1</c> mathematical operation. Inputs whose lengths do not fit are an <see cref="ArgumentException"/>.</summary>
    public static float ChoquetIntegral(IReadOnlyList<float> values, IReadOnlyList<float> capacity)
    {
        ArgumentNullException.ThrowIfNull(capacity);
        ArgumentNullException.ThrowIfNull(values);
        // A capacity has at most int.MaxValue entries, so more values than this have none that fits; a shift would wrap.
        if (values.Count > int.Log2(int.MaxValue))
            throw new ArgumentOutOfRangeException(nameof(values), "There are too many values for a capacity.");
        MathBlockGuard.RequireCount(capacity.Count, 1 << values.Count, nameof(capacity));
        var order = MathBlockCollectionPrimitives.SortedIndices(
            values,
            (left, right) => left < right ? -1 : left > right ? 1 : 0);
        var result = 0f;
        var previous = 0f;
        for (var position = 0; position < order.Length; position++)
        {
            var coalition = 0;
            for (var index = position; index < order.Length; index++)
                coalition |= 1 << order[index];
            result += (values[order[position]] - previous) * capacity[coalition];
            previous = values[order[position]];
        }

        return result;
    }
}
