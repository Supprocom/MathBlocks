namespace Supprocom.MathBlocks;

/// <summary>Identifies each of the twelve paired window statistics produced together by <see cref="MathBlockSharedPairEvaluator"/>.</summary>
public enum MathBlockPairStatistic
{
    /// <summary><c>statistics.pearson-correlation</c> of series A and series B.</summary>
    PearsonCorrelation = 0,

    /// <summary><c>statistics.linear-r-squared</c> of series A and series B.</summary>
    LinearRSquared = 1,

    /// <summary><c>statistics.population-covariance</c> of series A and series B.</summary>
    PopulationCovariance = 2,

    /// <summary><c>statistics.sample-covariance</c> of series A and series B.</summary>
    SampleCovariance = 3,

    /// <summary><c>statistics.linear-slope</c> of series B on series A.</summary>
    LinearSlope = 4,

    /// <summary><c>statistics.linear-intercept</c> of series B on series A.</summary>
    LinearIntercept = 5,

    /// <summary><c>statistics.weighted-mean</c> of series A with series B as weights.</summary>
    WeightedMean = 6,

    /// <summary><c>statistics.weighted-population-variance</c> of series A with series B as weights.</summary>
    WeightedPopulationVariance = 7,

    /// <summary><c>statistics.linear-slope</c> of series A on series B.</summary>
    SwappedLinearSlope = 8,

    /// <summary><c>statistics.linear-intercept</c> of series A on series B.</summary>
    SwappedLinearIntercept = 9,

    /// <summary><c>statistics.weighted-mean</c> of series B with series A as weights.</summary>
    SwappedWeightedMean = 10,

    /// <summary><c>statistics.weighted-population-variance</c> of series B with series A as weights.</summary>
    SwappedWeightedPopulationVariance = 11
}
