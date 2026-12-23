namespace Supprocom.MathBlocks;

// The kernel of window.vector.median (probability 0.5, as vector.median) and window.vector.quantile (input 1).
internal sealed class MathBlockWindowQuantileKernel(bool median) : MathBlockWindowKernel
{
    internal override void Run(
        object? prepared,
        IReadOnlyList<MathBlockValue> inputs,
        int count,
        int width,
        float fill,
        Span<float> values,
        Span<bool> valid)
    {
        var probability = median ? 0.5f : inputs[1].AsScalar();
        if (probability is not (>= 0f and <= MathBlockBounds.UnitMaximum))
        {
            MathBlockWindowSliceKernel.FillPrefix(count, fill, values, valid);
            return;
        }

        MathBlockOrderRows.Window(
            MathBlockOrderStatistic.Quantile, inputs[0].AsVector().Span, count, width, probability, fill, values, valid);
    }
}
