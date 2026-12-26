using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks;

/// <summary>Holds the outputs of a fused expression, each output's row validity, and the invalid mask.</summary>
public sealed class MathBlockFusedResult
{
    internal MathBlockFusedResult(
        IReadOnlyDictionary<string, MathBlockValue> outputs,
        IReadOnlyDictionary<string, MathBlockValue> validity,
        ulong invalidMask)
    {
        Outputs = outputs;
        Validity = validity;
        InvalidMask = invalidMask;
    }

    /// <summary>Gets each output by name, equal to the output of the unfused program.</summary>
    public IReadOnlyDictionary<string, MathBlockValue> Outputs { get; }

    /// <summary>Gets each output's row validity by output name, as a Boolean vector.</summary>
    /// <remarks>
    /// Row t is true when row t of every contributing vector input is valid according to its validity input, and no
    /// <c>elementwise.*</c> form on the path to the output holds its fill at row t. An input without a validity input
    /// is valid in every row.
    /// </remarks>
    public IReadOnlyDictionary<string, MathBlockValue> Validity { get; }

    /// <summary>Gets the precision the expression was evaluated in.</summary>
    public MathBlockPrecision Precision { get; internal set; }

    /// <summary>Gets the invalid mask: bit k is set when operation node k produced a nonfinite row.</summary>
    /// <remarks>Operation nodes are numbered in program node order; see <see cref="MathBlockFusedExpression.MaskNodeIndexes"/>.</remarks>
    public ulong InvalidMask { get; }

    internal static readonly IReadOnlyDictionary<string, long> NoNonConverged =
        new System.Collections.ObjectModel.ReadOnlyDictionary<string, long>(new Dictionary<string, long>(StringComparer.Ordinal));

    /// <summary>Gets, by operation identity, the rows that ended without converging; empty when there are none, and always empty for a result from CUDA.</summary>
    /// <remarks>A CUDA launch counts in the module-global array named by <see cref="MathBlockCudaDeviceModule.NonConvergenceCountsSymbol"/>, which the consumer that launched it reads.</remarks>
    public IReadOnlyDictionary<string, long> NonConvergedEvaluations { get; internal set; } = NoNonConverged;
}
