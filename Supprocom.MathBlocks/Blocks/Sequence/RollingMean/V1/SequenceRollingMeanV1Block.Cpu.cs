namespace Supprocom.MathBlocks;

internal static partial class MathBlockVectorMath
{
    /// <summary>Computes the <c>sequence.rolling-mean@1</c> mathematical operation.</summary>
    public static float[] RollingMean(IReadOnlyList<float> values, int width)
    {
        var result = RollingSum(values, width);
        MathBlockSimd.Scale(result, 1f / width, result);
        return result;
    }
}
