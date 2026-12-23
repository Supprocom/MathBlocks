namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// The exact reference of window.statistics.theil-sen-slope: every pair of one window, the values on the window's grid of
/// 2^(E - 51), each slope its quotient in double rounded once, sorted.
/// </summary>
internal static class MathBlockTheilSenReference
{
    public static (bool Valid, float Value) Window(ReadOnlySpan<float> x, ReadOnlySpan<float> y)
    {
        var onX = Grid(x);
        var onY = Grid(y);
        var slopes = new List<double>();
        for (var first = 0; first < onX.Length; first++)
        {
            for (var second = first + 1; second < onX.Length; second++)
            {
                if (onX[second] != onX[first])
                    slopes.Add(((onY[second] - onY[first]) / (onX[second] - onX[first])) + 0.0);
            }
        }

        if (slopes.Count == 0)
            return (false, 0f);
        slopes.Sort();
        var lower = (float)slopes[(slopes.Count - 1) / 2];
        var upper = (float)slopes[slopes.Count / 2];
        var median = (slopes.Count & 1) != 0 ? lower : (lower * 0.5f) + (upper * 0.5f);
        return (float.IsFinite(median), median);
    }

    private static double[] Grid(ReadOnlySpan<float> values)
    {
        var largest = 0;
        foreach (var value in values)
            largest = Math.Max(largest, BitConverter.SingleToInt32Bits(value) & int.MaxValue);
        var exponent = (largest >> 23) - 127;
        var result = new double[values.Length];
        for (var index = 0; index < values.Length; index++)
            result[index] = (Math.Round(values[index] * Math.ScaleB(1.0, 51 - exponent)) * Math.ScaleB(1.0, exponent - 51)) + 0.0;
        return result;
    }
}
