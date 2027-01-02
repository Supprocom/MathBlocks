namespace Supprocom.MathBlocks;

internal static partial class MathBlockVectorMath
{
    /// <summary>Computes the <c>vector.normalize-l2@1</c> mathematical operation.</summary>
    public static float[] NormalizeL2(IReadOnlyList<float> values)
    {
        var norm = L2Norm(values);
        return Scale(values, 1f / norm);
    }

    internal static void NormalizeL2Span(ReadOnlySpan<float> values, Span<float> output) =>
        MathBlockSimd.Scale(values, 1f / L2NormSpan(values, MathBlockWindowScratch.Products(values.Length)), output);
}
