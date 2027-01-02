namespace Supprocom.MathBlocks;

// The source numbers of the window forms, one list for the host and the device: a window.* or window-accurate.* form has the
// opcode 2 * source + sibling (sibling 1 for its validity form), and the generated feature table is in this order.
internal static class MathBlockWindowSource
{
    internal const int Autocorrelation = 0;
    internal const int CentralMoment = 1;
    internal const int DistanceCorrelation = 2;
    internal const int InterquartileRange = 3;
    internal const int KendallTauB = 4;
    internal const int LinearIntercept = 5;
    internal const int LinearRSquared = 6;
    internal const int LinearSlope = 7;
    internal const int MedianAbsoluteDeviation = 8;
    internal const int PearsonCorrelation = 9;
    internal const int PopulationCovariance = 10;
    internal const int PopulationExcessKurtosis = 11;
    internal const int PopulationSkewness = 12;
    internal const int PopulationStandardDeviation = 13;
    internal const int PopulationVariance = 14;
    internal const int Pseudomedian = 15;
    internal const int RawMoment = 16;
    internal const int RootMeanSquare = 17;
    internal const int SampleCovariance = 18;
    internal const int SampleStandardDeviation = 19;
    internal const int SampleVariance = 20;
    internal const int SpearmanCorrelation = 21;
    internal const int TheilSenSlope = 22;
    internal const int WeightedMean = 23;
    internal const int WeightedPopulationVariance = 24;
    internal const int LongestTrueRun = 25;
    internal const int MaximumDecline = 26;
    internal const int MaximumRelativeDecline = 27;
    internal const int PowerVariation = 28;
    internal const int QuadraticVariation = 29;
    internal const int RecurrenceRate = 30;
    internal const int TotalVariation = 31;
    internal const int TurningPointCount = 32;
    internal const int ZeroCrossingCount = 33;
    internal const int FirstPassageIndex = 34;
    internal const int ShannonEntropy = 35;
    internal const int RenyiEntropy = 36;
    internal const int TsallisEntropy = 37;
    internal const int GiniImpurity = 38;
    internal const int BinaryShannonEntropy = 39;
    internal const int Sum = 40;
    internal const int Mean = 41;
    internal const int Minimum = 42;
    internal const int Maximum = 43;
    internal const int GeometricMean = 44;
    internal const int L1Norm = 45;
    internal const int L2Norm = 46;
    internal const int Median = 47;
    internal const int Quantile = 48;
    internal const int ArgMaximum = 49;
    internal const int ArgMinimum = 50;
    internal const int Rank = 51;
    internal const int Standardize = 52;
    // UGG override: UGG7001
    // Why: a number of the list, which the generated device table uses too.
    internal const int AccurateSum = 53;
    internal const int AccurateMean = 54;
    internal const int AccuratePopulationVariance = 55;
    internal const int AccurateSampleVariance = 56;
    internal const int AccuratePopulationStandardDeviation = 57;
    internal const int AccurateSampleStandardDeviation = 58;

    // UGG override: UGG7001
    // Why: a number of the list, which the generated device table uses too.
    // The number of the first window-masked form in the opcodes, after the sources above.
    internal const int FirstMasked = 59;

    // Whether the source with this number has a window-masked form: the accurate sources and the seven named here have none.
    public static bool HasMaskedForm(int source)
    {
        switch (source)
        {
            case DistanceCorrelation:
            case KendallTauB:
            case Pseudomedian:
            case SpearmanCorrelation:
            case TheilSenSlope:
            case RecurrenceRate:
            case FirstPassageIndex:
                return false;
            default:
                return source < AccurateSum;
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
