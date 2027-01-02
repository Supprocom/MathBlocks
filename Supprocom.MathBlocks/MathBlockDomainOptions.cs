using System.Globalization;

namespace Supprocom.MathBlocks;

/// <summary>Sets operation domain limits. They change which rows are valid, so CoreCLR and CUDA must use the same values.</summary>
/// <remarks>Every default is the value earlier versions hard-coded. A value outside its range throws <see cref="ArgumentOutOfRangeException"/> when the options are loaded, naming the limit that bounds it.</remarks>
[UnnecessaryGuardGuard.Configuration]
public sealed class MathBlockDomainOptions
{
    // The three size limits below are bounded by the widest element, the 8 bytes of a Double value (MathBlockElementLayout.Double), so each holds for both
    // precisions: a Single value is 4 bytes and would fit twice as many, but the limit does not depend on the precision, so a Single result is unchanged.
    // The largest int such that a count of 8-byte values fits int byte offsets: (2^31 - 1) / 8.
    internal const int MaximumVectorLengthInIntBytes = int.MaxValue / MathBlockElementLayout.DoubleElementBytes;
    // The largest square matrix whose n * n 8-byte values fit int byte offsets: floor(sqrt((2^31 - 1) / 8)).
    internal static readonly int MaximumSquareMatrixSizeInIntBytes = (int)MathBlockDoubleWords.SquareRoot(MaximumVectorLengthInIntBytes);
    // The largest power of two that is a valid .NET array length (Array.MaxLength is 2,147,483,591).
    internal const int MaximumSetFunctionValuesInArray = (int.MaxValue >> 1) + 1;
    // The int bit-mask width: a coalition or column mask is 1 << n in an int, so n is the largest for which that is positive.
    internal static readonly int MaximumMaskWidth = int.Log2(int.MaxValue);
    // The explicit-subset scratch is 2^n values of 8 bytes in int byte offsets: one power of two below the longest such vector, which leaves room for the
    // working arrays beside it.
    internal static readonly int MaximumExplicitSubsetSizeInScratch = int.Log2(MaximumVectorLengthInIntBytes) - 1;

    private const MathBlockPrecision DefaultPrecision = MathBlockPrecision.Single;
    private const MathBlockDoubleRoute DefaultDoubleRoute = MathBlockDoubleRoute.Native;
    private const int DefaultMaximumExplicitSubsetSize = 20;
    private const int DefaultMaximumStateCount = 4_096;
    private const int DefaultMaximumGeneratedVectorLength = 1_000_000;
    private const int DefaultMaximumSubmodularSetFunctionValues = 1 << 12;
    private const int DefaultMaximumShapleyCoalitionValues = 1 << 20;
    private const int DefaultMaximumChoquetPlayerCount = 30;
    private const int DefaultMaximumMaximalMinorColumns = 20;
    private const int DefaultMaximumTotallyNonnegativeSize = 8;
    private const int DefaultMaximumMatrixSize = 4_096;
    private const int DefaultMaximumIterationCount = 10_000;
    private const int DefaultIncompleteBetaMaximumIterations = 256;
    private const float DefaultIncompleteBetaTolerance = 2e-6f;
    private const MathBlockNonConvergencePolicy DefaultIncompleteBetaNonConvergence = MathBlockNonConvergencePolicy.Estimate;
    private const int DefaultMatrixExponentialTaylorTerms = 48;
    private const int DefaultCubeRootNewtonSteps = 3;
    private const int DefaultJacobiRotationMultiplier = 64;
    private const MathBlockNonConvergencePolicy DefaultJacobiNonConvergence = MathBlockNonConvergencePolicy.Estimate;

    private readonly MathBlockPrecision? precision;
    private readonly MathBlockDoubleRoute? doubleRoute;
    private readonly int? maximumExplicitSubsetSize;
    private readonly int? maximumStateCount;
    private readonly int? maximumGeneratedVectorLength;
    private readonly int? maximumSubmodularSetFunctionValues;
    private readonly int? maximumShapleyCoalitionValues;
    private readonly int? maximumChoquetPlayerCount;
    private readonly int? maximumMaximalMinorColumns;
    private readonly int? maximumTotallyNonnegativeSize;
    private readonly int? maximumMatrixSize;
    private readonly int? maximumIterationCount;
    private readonly int? incompleteBetaMaximumIterations;
    private readonly float? incompleteBetaTolerance;
    private readonly MathBlockNonConvergencePolicy? incompleteBetaNonConvergence;
    private readonly int? matrixExponentialTaylorTerms;
    private readonly int? cubeRootNewtonSteps;
    private readonly int? jacobiRotationMultiplier;
    private readonly MathBlockNonConvergencePolicy? jacobiNonConvergence;

    /// <summary>Gets the option set with today's domain limits.</summary>
    public static MathBlockDomainOptions Default { get; } = new();

    /// <summary>Gets the precision of the evaluation: <see cref="MathBlockPrecision.Single"/> (the default) or <see cref="MathBlockPrecision.Double"/>.</summary>
    /// <remarks>
    /// Double is IEEE binary64, with bits identical on every route. An operation that does not support the precision fails at plan or creation time
    /// with an exception naming the operation and the precision; it never runs in another precision. Every value of one evaluation has this precision.
    /// The precision is part of the device source and its fingerprint when it is Double; for Single the source is the text of earlier versions.
    /// </remarks>
    internal MathBlockPrecision Precision
    {
        get
        {
            if (precision is { } configured)
                return configured;
            if (MathBlockEvents.Log.IsEnabled())
                MathBlockEvents.Log.ConfigDefaultApplied(nameof(Precision), (long)DefaultPrecision);
            return DefaultPrecision;
        }
        init => precision = value;
    }

    /// <summary>Gets how CUDA computes <see cref="MathBlockPrecision.Double"/>: <see cref="MathBlockDoubleRoute.Native"/> (the default) or <see cref="MathBlockDoubleRoute.Emulated"/>.</summary>
    /// <remarks>
    /// It applies to CUDA only. Native uses the device's fp64; Emulated computes the same bits from 32-bit integer operations, for hardware without usable fp64,
    /// and is slower. CoreCLR always uses the hardware double. The route is ignored, and not part of the source or its fingerprint, when the precision is Single.
    /// </remarks>
    internal MathBlockDoubleRoute DoubleRoute
    {
        get
        {
            if (doubleRoute is { } configured)
                return configured;
            if (MathBlockEvents.Log.IsEnabled())
                MathBlockEvents.Log.ConfigDefaultApplied(nameof(DoubleRoute), (long)DefaultDoubleRoute);
            return DefaultDoubleRoute;
        }
        init => doubleRoute = value;
    }

    /// <summary>Gets the largest size of an explicit subset enumeration: the matrix rows of <c>matrix.principal-minors</c> and the values of <c>combinatorics.nonempty-subset-sums</c>. The range is 1 to 26: the scratch holds 2^n values addressed with int byte offsets.</summary>
    public int MaximumExplicitSubsetSize
    {
        get
        {
            if (maximumExplicitSubsetSize is { } configured)
                return configured;
            if (MathBlockEvents.Log.IsEnabled())
                MathBlockEvents.Log.ConfigDefaultApplied(nameof(MaximumExplicitSubsetSize), DefaultMaximumExplicitSubsetSize);
            return DefaultMaximumExplicitSubsetSize;
        }
        init => maximumExplicitSubsetSize = value;
    }

    /// <summary>Gets the largest state count of <c>state.transition-counts</c>. The range is 1 to 16,383: the count matrix holds n * n doubles addressed with int byte offsets.</summary>
    public int MaximumStateCount
    {
        get
        {
            if (maximumStateCount is { } configured)
                return configured;
            if (MathBlockEvents.Log.IsEnabled())
                MathBlockEvents.Log.ConfigDefaultApplied(nameof(MaximumStateCount), DefaultMaximumStateCount);
            return DefaultMaximumStateCount;
        }
        init => maximumStateCount = value;
    }

    /// <summary>Gets the largest output length of <c>vector.repeat</c> and <c>vector.linspace</c>. The range is 1 to 268,435,455: the vector holds 8-byte values addressed with int byte offsets.</summary>
    public int MaximumGeneratedVectorLength
    {
        get
        {
            if (maximumGeneratedVectorLength is { } configured)
                return configured;
            if (MathBlockEvents.Log.IsEnabled())
                MathBlockEvents.Log.ConfigDefaultApplied(nameof(MaximumGeneratedVectorLength), DefaultMaximumGeneratedVectorLength);
            return DefaultMaximumGeneratedVectorLength;
        }
        init => maximumGeneratedVectorLength = value;
    }

    /// <summary>Gets the largest set-function length of <c>capacity.is-submodular</c>. The range is 1 to 2^30: the length is a power of two and a .NET array length.</summary>
    public int MaximumSubmodularSetFunctionValues
    {
        get
        {
            if (maximumSubmodularSetFunctionValues is { } configured)
                return configured;
            if (MathBlockEvents.Log.IsEnabled())
                MathBlockEvents.Log.ConfigDefaultApplied(nameof(MaximumSubmodularSetFunctionValues), DefaultMaximumSubmodularSetFunctionValues);
            return DefaultMaximumSubmodularSetFunctionValues;
        }
        init => maximumSubmodularSetFunctionValues = value;
    }

    /// <summary>Gets the largest coalition-value length of <c>cooperative.shapley-values</c>. The range is 1 to 2^30: the length is a power of two and a .NET array length.</summary>
    public int MaximumShapleyCoalitionValues
    {
        get
        {
            if (maximumShapleyCoalitionValues is { } configured)
                return configured;
            if (MathBlockEvents.Log.IsEnabled())
                MathBlockEvents.Log.ConfigDefaultApplied(nameof(MaximumShapleyCoalitionValues), DefaultMaximumShapleyCoalitionValues);
            return DefaultMaximumShapleyCoalitionValues;
        }
        init => maximumShapleyCoalitionValues = value;
    }

    /// <summary>Gets the largest player count of <c>capacity.choquet-integral</c>. The range is 1 to 30: a coalition is a bit mask in an int.</summary>
    public int MaximumChoquetPlayerCount
    {
        get
        {
            if (maximumChoquetPlayerCount is { } configured)
                return configured;
            if (MathBlockEvents.Log.IsEnabled())
                MathBlockEvents.Log.ConfigDefaultApplied(nameof(MaximumChoquetPlayerCount), DefaultMaximumChoquetPlayerCount);
            return DefaultMaximumChoquetPlayerCount;
        }
        init => maximumChoquetPlayerCount = value;
    }

    /// <summary>Gets the largest column count of <c>matrix.maximal-minors</c>. The range is 1 to 30: a column subset is a bit mask in an int.</summary>
    public int MaximumMaximalMinorColumns
    {
        get
        {
            if (maximumMaximalMinorColumns is { } configured)
                return configured;
            if (MathBlockEvents.Log.IsEnabled())
                MathBlockEvents.Log.ConfigDefaultApplied(nameof(MaximumMaximalMinorColumns), DefaultMaximumMaximalMinorColumns);
            return DefaultMaximumMaximalMinorColumns;
        }
        init => maximumMaximalMinorColumns = value;
    }

    /// <summary>Gets the largest row and column count of <c>matrix.is-totally-nonnegative</c>. The range is 1 to 30: a row or column subset is a bit mask in an int.</summary>
    public int MaximumTotallyNonnegativeSize
    {
        get
        {
            if (maximumTotallyNonnegativeSize is { } configured)
                return configured;
            if (MathBlockEvents.Log.IsEnabled())
                MathBlockEvents.Log.ConfigDefaultApplied(nameof(MaximumTotallyNonnegativeSize), DefaultMaximumTotallyNonnegativeSize);
            return DefaultMaximumTotallyNonnegativeSize;
        }
        init => maximumTotallyNonnegativeSize = value;
    }

    /// <summary>Gets the largest size of <c>matrix.identity</c>. The range is 1 to 16,383: the matrix holds n * n doubles addressed with int byte offsets.</summary>
    public int MaximumMatrixSize
    {
        get
        {
            if (maximumMatrixSize is { } configured)
                return configured;
            if (MathBlockEvents.Log.IsEnabled())
                MathBlockEvents.Log.ConfigDefaultApplied(nameof(MaximumMatrixSize), DefaultMaximumMatrixSize);
            return DefaultMaximumMatrixSize;
        }
        init => maximumMatrixSize = value;
    }

    /// <summary>Gets the largest iteration count of <c>matrix.perron-vector</c>, <c>matrix.perron-value</c>, <c>matrix.spectral-norm</c>, <c>markov.stationary-distribution</c>, <c>graph.page-rank</c> and <c>transport.sinkhorn-coupling</c>. The range is 1 to 2,147,483,647: the count and its loop counter are ints.</summary>
    public int MaximumIterationCount
    {
        get
        {
            if (maximumIterationCount is { } configured)
                return configured;
            if (MathBlockEvents.Log.IsEnabled())
                MathBlockEvents.Log.ConfigDefaultApplied(nameof(MaximumIterationCount), DefaultMaximumIterationCount);
            return DefaultMaximumIterationCount;
        }
        init => maximumIterationCount = value;
    }

    /// <summary>Gets the largest number of continued-fraction steps of the regularized incomplete beta function. The range is 1 to 2,147,483,646: the loop counter is an int that must not wrap.</summary>
    public int IncompleteBetaMaximumIterations
    {
        get
        {
            if (incompleteBetaMaximumIterations is { } configured)
                return configured;
            if (MathBlockEvents.Log.IsEnabled())
                MathBlockEvents.Log.ConfigDefaultApplied(nameof(IncompleteBetaMaximumIterations), DefaultIncompleteBetaMaximumIterations);
            return DefaultIncompleteBetaMaximumIterations;
        }
        init => incompleteBetaMaximumIterations = value;
    }

    /// <summary>Gets the relative step size at which the incomplete beta continued fraction counts as converged. The range is 0 to 1 and finite.</summary>
    public float IncompleteBetaTolerance
    {
        get
        {
            if (incompleteBetaTolerance is { } configured)
                return configured;
            if (MathBlockEvents.Log.IsEnabled())
                MathBlockEvents.Log.ConfigDefaultApplied(nameof(IncompleteBetaTolerance), BitConverter.SingleToInt32Bits(DefaultIncompleteBetaTolerance));
            return DefaultIncompleteBetaTolerance;
        }
        init => incompleteBetaTolerance = value;
    }

    /// <summary>Gets what the incomplete beta function returns when the continued fraction has not converged at its iteration budget.</summary>
    public MathBlockNonConvergencePolicy IncompleteBetaNonConvergence
    {
        get
        {
            if (incompleteBetaNonConvergence is { } configured)
                return configured;
            if (MathBlockEvents.Log.IsEnabled())
                MathBlockEvents.Log.ConfigDefaultApplied(nameof(IncompleteBetaNonConvergence), (long)DefaultIncompleteBetaNonConvergence);
            return DefaultIncompleteBetaNonConvergence;
        }
        init => incompleteBetaNonConvergence = value;
    }

    /// <summary>Gets the number of Taylor terms of <c>matrix.exponential@1</c> after the matrix is scaled to norm at most 1. The range is 1 to 2,147,483,646.</summary>
    /// <remarks>A free choice, not derived for correct rounding: the remainder after n terms is below 1/(n + 1)!, under 2^-53 from n = 18, and the default 48 is a margin. The count is part of the bit contract between CoreCLR and CUDA, which use the same value.</remarks>
    public int MatrixExponentialTaylorTerms
    {
        get
        {
            if (matrixExponentialTaylorTerms is { } configured)
                return configured;
            if (MathBlockEvents.Log.IsEnabled())
                MathBlockEvents.Log.ConfigDefaultApplied(nameof(MatrixExponentialTaylorTerms), DefaultMatrixExponentialTaylorTerms);
            return DefaultMatrixExponentialTaylorTerms;
        }
        init => matrixExponentialTaylorTerms = value;
    }

    /// <summary>Gets the number of Newton steps of <c>scalar.cube-root@1</c> after the exp(ln(x) / 3) start. The range is 0 to 2,147,483,646.</summary>
    /// <remarks>A free choice, not derived for correct rounding: the start is within about 3e-14 relative (estimated, not measured), and one step squares that error below 2^-53. The count is part of the bit contract between CoreCLR and CUDA, which use the same value in the scalar operation and its elementwise forms.</remarks>
    public int CubeRootNewtonSteps
    {
        get
        {
            if (cubeRootNewtonSteps is { } configured)
                return configured;
            if (MathBlockEvents.Log.IsEnabled())
                MathBlockEvents.Log.ConfigDefaultApplied(nameof(CubeRootNewtonSteps), DefaultCubeRootNewtonSteps);
            return DefaultCubeRootNewtonSteps;
        }
        init => cubeRootNewtonSteps = value;
    }

    /// <summary>Gets the multiplier of the Jacobi eigenvalue rotation budget, which is the multiplier times n times n rotations for an n by n matrix. The range is 1 to 2,147,483,647; the budget is counted in 64-bit integers.</summary>
    public int JacobiRotationMultiplier
    {
        get
        {
            if (jacobiRotationMultiplier is { } configured)
                return configured;
            if (MathBlockEvents.Log.IsEnabled())
                MathBlockEvents.Log.ConfigDefaultApplied(nameof(JacobiRotationMultiplier), DefaultJacobiRotationMultiplier);
            return DefaultJacobiRotationMultiplier;
        }
        init => jacobiRotationMultiplier = value;
    }

    /// <summary>Gets what the Jacobi eigenvalue computation returns when the rotation budget ends before the off-diagonal part is zero.</summary>
    public MathBlockNonConvergencePolicy JacobiNonConvergence
    {
        get
        {
            if (jacobiNonConvergence is { } configured)
                return configured;
            if (MathBlockEvents.Log.IsEnabled())
                MathBlockEvents.Log.ConfigDefaultApplied(nameof(JacobiNonConvergence), (long)DefaultJacobiNonConvergence);
            return DefaultJacobiNonConvergence;
        }
        init => jacobiNonConvergence = value;
    }

    // The options are init-only, so one successful validation holds for the life of the instance.
    private volatile bool validated;

    // Validate once per instance; the span evaluation calls it on every row batch.
    internal void EnsureValid()
    {
        if (validated)
            return;
        Validate();
        validated = true;
    }

    // Throws ArgumentOutOfRangeException naming the option and its real bound when a value is outside its range.
    internal void Validate()
    {
        if (!Enum.IsDefined(Precision))
            throw new ArgumentOutOfRangeException(nameof(Precision), Precision, "Precision is not a defined precision.");
        if (!Enum.IsDefined(DoubleRoute))
            throw new ArgumentOutOfRangeException(nameof(DoubleRoute), DoubleRoute, "DoubleRoute is not a defined route.");
        Require(MaximumExplicitSubsetSize, 1, MaximumExplicitSubsetSizeInScratch, nameof(MaximumExplicitSubsetSize), "the explicit-subset scratch holds 2^n values addressed with int byte offsets");
        Require(MaximumStateCount, 1, MaximumSquareMatrixSizeInIntBytes, nameof(MaximumStateCount), "the count matrix holds n * n doubles addressed with int byte offsets");
        Require(MaximumGeneratedVectorLength, 1, MaximumVectorLengthInIntBytes, nameof(MaximumGeneratedVectorLength), "the vector holds 8-byte values addressed with int byte offsets");
        Require(MaximumSubmodularSetFunctionValues, 1, MaximumSetFunctionValuesInArray, nameof(MaximumSubmodularSetFunctionValues), "the set-function length is a power of two and a .NET array length");
        Require(MaximumShapleyCoalitionValues, 1, MaximumSetFunctionValuesInArray, nameof(MaximumShapleyCoalitionValues), "the coalition-value length is a power of two and a .NET array length");
        Require(MaximumChoquetPlayerCount, 1, MaximumMaskWidth, nameof(MaximumChoquetPlayerCount), "a coalition is a bit mask in an int");
        Require(MaximumMaximalMinorColumns, 1, MaximumMaskWidth, nameof(MaximumMaximalMinorColumns), "a column subset is a bit mask in an int");
        Require(MaximumTotallyNonnegativeSize, 1, MaximumMaskWidth, nameof(MaximumTotallyNonnegativeSize), "a row or column subset is a bit mask in an int");
        Require(MaximumMatrixSize, 1, MaximumSquareMatrixSizeInIntBytes, nameof(MaximumMatrixSize), "the matrix holds n * n doubles addressed with int byte offsets");
        Require(MaximumIterationCount, 1, int.MaxValue, nameof(MaximumIterationCount), "the count and its loop counter are ints");
        Require(IncompleteBetaMaximumIterations, 1, int.MaxValue - 1, nameof(IncompleteBetaMaximumIterations), "the loop counter is an int that must not wrap");
        if (!(IncompleteBetaTolerance >= 0f && IncompleteBetaTolerance <= MathBlockBounds.UnitMaximum))
        {
            throw new ArgumentOutOfRangeException(
                nameof(IncompleteBetaTolerance),
                IncompleteBetaTolerance,
                "IncompleteBetaTolerance must be a number from 0 to 1.");
        }
        if (!Enum.IsDefined(IncompleteBetaNonConvergence))
        {
            throw new ArgumentOutOfRangeException(
                nameof(IncompleteBetaNonConvergence),
                IncompleteBetaNonConvergence,
                "IncompleteBetaNonConvergence is not a defined policy.");
        }
        Require(MatrixExponentialTaylorTerms, 1, int.MaxValue - 1, nameof(MatrixExponentialTaylorTerms), "the term counter is an int that must not wrap");
        Require(CubeRootNewtonSteps, 0, int.MaxValue - 1, nameof(CubeRootNewtonSteps), "the step counter is an int that must not wrap");
        Require(JacobiRotationMultiplier, 1, int.MaxValue, nameof(JacobiRotationMultiplier), "the budget is counted in 64-bit integers, so the multiplier is an int");
        if (!Enum.IsDefined(JacobiNonConvergence))
        {
            throw new ArgumentOutOfRangeException(
                nameof(JacobiNonConvergence),
                JacobiNonConvergence,
                "JacobiNonConvergence is not a defined policy.");
        }
    }

    private static void Require(int value, int minimum, int maximum, string name, string reason)
    {
        if (value < minimum || value > maximum)
        {
            throw new ArgumentOutOfRangeException(
                name,
                value,
                string.Create(
                    CultureInfo.InvariantCulture,
                    $"{name} must be from {minimum:N0} to {maximum:N0}: {reason}."));
        }
    }
}
