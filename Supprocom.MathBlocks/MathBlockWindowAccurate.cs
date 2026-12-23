namespace Supprocom.MathBlocks;

// The CoreCLR pass of the window-accurate.* forms: the segments of MathBlockWindowAccurateSegment, one after another,
// which states the method and the error bounds. The device runs the same segments, one per thread.
//
// A row is computed when its result is finite. A window whose values all compare equal has variance +0 exactly. The
// sample forms need w >= 2.
internal static unsafe class MathBlockWindowAccurate
{
    internal static void Run(
        ReadOnlySpan<float> x,
        int count,
        int width,
        MathBlockWindowAccurateStatistic statistic,
        float fill,
        Span<float> values,
        Span<bool> valid)
    {
        var kind = statistic switch
        {
            MathBlockWindowAccurateStatistic.Sum => MathBlockWindowAccurateSegment.Sum,
            MathBlockWindowAccurateStatistic.Mean => MathBlockWindowAccurateSegment.Mean,
            _ => MathBlockWindowAccurateSegment.Moment
        };
        var sample = statistic is MathBlockWindowAccurateStatistic.SampleVariance
            or MathBlockWindowAccurateStatistic.SampleStandardDeviation;
        var deviation = statistic is MathBlockWindowAccurateStatistic.PopulationStandardDeviation
            or MathBlockWindowAccurateStatistic.SampleStandardDeviation;
        var divisor = sample ? width - 1f : width;
        var scratch = new float[MathBlockWindowAccurateSegment.ScratchValues(kind, width)];
        var rows = new float[width];
        fixed (float* series = x)
        fixed (float* held = scratch)
        fixed (float* segmentRows = rows)
        {
            for (var segment = 0; (long)segment * width < count; segment++)
            {
                MathBlockWindowAccurateSegment.Run(series, count, width, segment, kind, held, 1, segmentRows);
                var begin = segment * width;
                for (var index = 0; index < width && index < count - begin; index++)
                {
                    var result = rows[index];
                    if (kind == MathBlockWindowAccurateSegment.Moment)
                    {
                        result /= divisor;
                        if (deviation)
                            result = Math.Sqrt(result);
                    }

                    MathBlockRowStore.Store(values, valid, begin + index, fill, result, float.IsFinite(result));
                }
            }
        }
    }
}
