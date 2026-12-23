namespace Supprocom.MathBlocks;

// A window kernel over two series, or a Boolean one, that also evaluates the masked form: a row is computed from the
// present rows of its window. presence holds 0 or 1 per row.
internal abstract class MathBlockWindowPresentSeriesKernel : MathBlockWindowKernel
{
    internal abstract void RunPresent(
        ReadOnlySpan<MathBlockValue> inputs,
        ReadOnlySpan<int> present,
        int width,
        int maxMissing,
        float fill,
        Span<float> values,
        Span<bool> valid);
}
