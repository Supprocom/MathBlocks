namespace Supprocom.MathBlocks;

// The source numbers of the window forms, one list for the host and the device: a window.* or window-accurate.* form has the
// opcode 2 * source + sibling (sibling 1 for its validity form), and the generated feature table is in this order.
internal static class MathBlockWindowSource
{
    private enum SourceId
    {
        Autocorrelation = 0,
        CentralMoment = 1,
        DistanceCorrelation = 2,
        InterquartileRange = 3,
        KendallTauB = 4,
        LinearIntercept = 5,
        LinearRSquared = 6,
        LinearSlope = 7,
        MedianAbsoluteDeviation = 8,
        PearsonCorrelation = 9,
        PopulationCovariance = 10,
        PopulationExcessKurtosis = 11,
        PopulationSkewness = 12,
        PopulationStandardDeviation = 13,
        PopulationVariance = 14,
        Pseudomedian = 15,
        RawMoment = 16,
        RootMeanSquare = 17,
        SampleCovariance = 18,
        SampleStandardDeviation = 19,
        SampleVariance = 20,
        SpearmanCorrelation = 21,
        TheilSenSlope = 22,
        WeightedMean = 23,
        WeightedPopulationVariance = 24,
        LongestTrueRun = 25,
        MaximumDecline = 26,
        MaximumRelativeDecline = 27,
        PowerVariation = 28,
        QuadraticVariation = 29,
        RecurrenceRate = 30,
        TotalVariation = 31,
        TurningPointCount = 32,
        ZeroCrossingCount = 33,
        FirstPassageIndex = 34,
        ShannonEntropy = 35,
        RenyiEntropy = 36,
        TsallisEntropy = 37,
        GiniImpurity = 38,
        BinaryShannonEntropy = 39,
        Sum = 40,
        Mean = 41,
        Minimum = 42,
        Maximum = 43,
        GeometricMean = 44,
        L1Norm = 45,
        L2Norm = 46,
        Median = 47,
        Quantile = 48,
        ArgMaximum = 49,
        ArgMinimum = 50,
        Rank = 51,
        Standardize = 52,
        AccurateSum = 53,
        AccurateMean = 54,
        AccuratePopulationVariance = 55,
        AccurateSampleVariance = 56,
        AccuratePopulationStandardDeviation = 57,
        AccurateSampleStandardDeviation = 58,
        FirstMasked = 59
    }

    internal const int Autocorrelation = (int)SourceId.Autocorrelation;
    internal const int CentralMoment = (int)SourceId.CentralMoment;
    internal const int DistanceCorrelation = (int)SourceId.DistanceCorrelation;
    internal const int InterquartileRange = (int)SourceId.InterquartileRange;
    internal const int KendallTauB = (int)SourceId.KendallTauB;
    internal const int LinearIntercept = (int)SourceId.LinearIntercept;
    internal const int LinearRSquared = (int)SourceId.LinearRSquared;
    internal const int LinearSlope = (int)SourceId.LinearSlope;
    internal const int MedianAbsoluteDeviation = (int)SourceId.MedianAbsoluteDeviation;
    internal const int PearsonCorrelation = (int)SourceId.PearsonCorrelation;
    internal const int PopulationCovariance = (int)SourceId.PopulationCovariance;
    internal const int PopulationExcessKurtosis = (int)SourceId.PopulationExcessKurtosis;
    internal const int PopulationSkewness = (int)SourceId.PopulationSkewness;
    internal const int PopulationStandardDeviation = (int)SourceId.PopulationStandardDeviation;
    internal const int PopulationVariance = (int)SourceId.PopulationVariance;
    internal const int Pseudomedian = (int)SourceId.Pseudomedian;
    internal const int RawMoment = (int)SourceId.RawMoment;
    internal const int RootMeanSquare = (int)SourceId.RootMeanSquare;
    internal const int SampleCovariance = (int)SourceId.SampleCovariance;
    internal const int SampleStandardDeviation = (int)SourceId.SampleStandardDeviation;
    internal const int SampleVariance = (int)SourceId.SampleVariance;
    internal const int SpearmanCorrelation = (int)SourceId.SpearmanCorrelation;
    internal const int TheilSenSlope = (int)SourceId.TheilSenSlope;
    internal const int WeightedMean = (int)SourceId.WeightedMean;
    internal const int WeightedPopulationVariance = (int)SourceId.WeightedPopulationVariance;
    internal const int LongestTrueRun = (int)SourceId.LongestTrueRun;
    internal const int MaximumDecline = (int)SourceId.MaximumDecline;
    internal const int MaximumRelativeDecline = (int)SourceId.MaximumRelativeDecline;
    internal const int PowerVariation = (int)SourceId.PowerVariation;
    internal const int QuadraticVariation = (int)SourceId.QuadraticVariation;
    internal const int RecurrenceRate = (int)SourceId.RecurrenceRate;
    internal const int TotalVariation = (int)SourceId.TotalVariation;
    internal const int TurningPointCount = (int)SourceId.TurningPointCount;
    internal const int ZeroCrossingCount = (int)SourceId.ZeroCrossingCount;
    internal const int FirstPassageIndex = (int)SourceId.FirstPassageIndex;
    internal const int ShannonEntropy = (int)SourceId.ShannonEntropy;
    internal const int RenyiEntropy = (int)SourceId.RenyiEntropy;
    internal const int TsallisEntropy = (int)SourceId.TsallisEntropy;
    internal const int GiniImpurity = (int)SourceId.GiniImpurity;
    internal const int BinaryShannonEntropy = (int)SourceId.BinaryShannonEntropy;
    internal const int Sum = (int)SourceId.Sum;
    internal const int Mean = (int)SourceId.Mean;
    internal const int Minimum = (int)SourceId.Minimum;
    internal const int Maximum = (int)SourceId.Maximum;
    internal const int GeometricMean = (int)SourceId.GeometricMean;
    internal const int L1Norm = (int)SourceId.L1Norm;
    internal const int L2Norm = (int)SourceId.L2Norm;
    internal const int Median = (int)SourceId.Median;
    internal const int Quantile = (int)SourceId.Quantile;
    internal const int ArgMaximum = (int)SourceId.ArgMaximum;
    internal const int ArgMinimum = (int)SourceId.ArgMinimum;
    internal const int Rank = (int)SourceId.Rank;
    internal const int Standardize = (int)SourceId.Standardize;
    internal const int AccurateSum = (int)SourceId.AccurateSum;
    internal const int AccurateMean = (int)SourceId.AccurateMean;
    internal const int AccuratePopulationVariance = (int)SourceId.AccuratePopulationVariance;
    internal const int AccurateSampleVariance = (int)SourceId.AccurateSampleVariance;
    internal const int AccuratePopulationStandardDeviation = (int)SourceId.AccuratePopulationStandardDeviation;
    internal const int AccurateSampleStandardDeviation = (int)SourceId.AccurateSampleStandardDeviation;

    // The number of the first window-masked form in the opcodes, after the sources above.
    internal const int FirstMasked = (int)SourceId.FirstMasked;

    // Whether the source with this number has a window-masked form: the accurate sources and the seven named here have none.
    public static bool HasMaskedForm(int source)
    {
        switch ((SourceId)source)
        {
            case SourceId.DistanceCorrelation:
            case SourceId.KendallTauB:
            case SourceId.Pseudomedian:
            case SourceId.SpearmanCorrelation:
            case SourceId.TheilSenSlope:
            case SourceId.RecurrenceRate:
            case SourceId.FirstPassageIndex:
            case SourceId.AccurateSum:
            case SourceId.AccurateMean:
            case SourceId.AccuratePopulationVariance:
            case SourceId.AccurateSampleVariance:
            case SourceId.AccuratePopulationStandardDeviation:
            case SourceId.AccurateSampleStandardDeviation:
                return false;
            default:
                if (source < (int)SourceId.AccurateSum)
                    return true;
                MathBlockTrace.RecordBranch(374);
                return false;
        }
    }

    // The sources that sort a group of rows once per block and slide each thread's set of ranks over it.
    public static bool IsOrderStatistic(int source)
    {
        return source == InterquartileRange || source == MedianAbsoluteDeviation || source == Median || source == Pseudomedian ||
            source == Quantile || source == Rank;
    }

    // The sources whose rows add stored per-value terms: a logarithm or a power that depends only on the value.
    public static bool HasTerms(int source)
    {
        return source == RawMoment || source == PowerVariation || source == ShannonEntropy || source == RenyiEntropy ||
            source == TsallisEntropy || source == GiniImpurity || source == BinaryShannonEntropy || source == GeometricMean;
    }

    // The number of series the source reads.
    public static int SeriesCount(int source)
    {
        switch (source)
        {
            case DistanceCorrelation:
            case KendallTauB:
            case LinearIntercept:
            case LinearRSquared:
            case LinearSlope:
            case PearsonCorrelation:
            case PopulationCovariance:
            case SampleCovariance:
            case SpearmanCorrelation:
            case TheilSenSlope:
            case WeightedMean:
            case WeightedPopulationVariance:
                return 2;
            default:
                return 1;
        }
    }
}
