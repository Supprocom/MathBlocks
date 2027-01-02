namespace Supprocom.MathBlocks;

internal static partial class MathBlockVectorMath
{
    /// <summary>Computes the <c>sequence.rolling-quantile@1</c> mathematical operation.</summary>
    public static float[] RollingQuantile(IReadOnlyList<float> values, int width, float probability)
    {
        ArgumentNullException.ThrowIfNull(values);
        ArgumentOutOfRangeException.ThrowIfLessThan(width, 1);
        if (probability is not (>= 0f and <= 1f))
            throw new ArgumentOutOfRangeException(nameof(probability));
        var series = values as float[];
        if (series is null)
        {
            series = new float[values.Count];
            for (var index = 0; index < series.Length; index++)
                series[index] = values[index];
        }

        var result = new float[series.Length - width + 1];
        if (result.Length > 0)
            MathBlockOrderRows.Rolling(series, width, probability, result);
        return result;
    }
}
