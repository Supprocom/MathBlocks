namespace Supprocom.MathBlocks;

internal static partial class MathBlockVectorMath
{
    /// <summary>Computes the <c>sequence.rolling-variance@1</c> mathematical operation.</summary>
    public static float[] RollingVariance(IReadOnlyList<float> values, int width)
    {
        var deviations = RollingStandardDeviation(values, width);
        for (var index = 0; index < deviations.Length; index++)
            deviations[index] *= deviations[index];
        return deviations;
    }
}
