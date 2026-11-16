namespace Supprocom.MathBlocks.Tests.TwinProof;

/// <summary>The two extreme domain option sets of the twin proof: no identity honours any option, so results must not move between them and the defaults.</summary>
internal static class TwinOptions
{
    /// <summary>Gets the option set with every limit at its smallest legal value and both non-convergence policies set to Invalid.</summary>
    internal static MathBlockDomainOptions Smallest() => new()
    {
        MaximumExplicitSubsetSize = 1,
        MaximumStateCount = 1,
        MaximumGeneratedVectorLength = 1,
        MaximumSubmodularSetFunctionValues = 1,
        MaximumShapleyCoalitionValues = 1,
        MaximumChoquetPlayerCount = 1,
        MaximumMaximalMinorColumns = 1,
        MaximumTotallyNonnegativeSize = 1,
        MaximumMatrixSize = 1,
        MaximumIterationCount = 1,
        IncompleteBetaMaximumIterations = 1,
        IncompleteBetaTolerance = 0d,
        IncompleteBetaNonConvergence = MathBlockNonConvergencePolicy.Invalid,
        MatrixExponentialTaylorTerms = 1,
        CubeRootNewtonSteps = 0,
        JacobiRotationMultiplier = 1,
        JacobiNonConvergence = MathBlockNonConvergencePolicy.Invalid
    };

    /// <summary>Gets the option set with every limit at its largest legal value, or at 100 where the range is open.</summary>
    internal static MathBlockDomainOptions Largest() => new()
    {
        MaximumExplicitSubsetSize = 26,
        MaximumStateCount = 16_383,
        MaximumGeneratedVectorLength = 268_435_455,
        MaximumSubmodularSetFunctionValues = 1 << 30,
        MaximumShapleyCoalitionValues = 1 << 30,
        MaximumChoquetPlayerCount = 30,
        MaximumMaximalMinorColumns = 30,
        MaximumTotallyNonnegativeSize = 30,
        MaximumMatrixSize = 16_383,
        MaximumIterationCount = int.MaxValue,
        IncompleteBetaMaximumIterations = int.MaxValue - 1,
        IncompleteBetaTolerance = 1d,
        MatrixExponentialTaylorTerms = int.MaxValue - 1,
        CubeRootNewtonSteps = 100,
        JacobiRotationMultiplier = int.MaxValue
    };
}
