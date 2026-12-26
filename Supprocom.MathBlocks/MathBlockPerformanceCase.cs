namespace Supprocom.MathBlocks;

/// <summary>Defines the Math Block Performance Case contract.</summary>
public sealed class MathBlockPerformanceCase
{
    // UGG override: UGG7001
    // Why: the upper limit a performance case accepts for its latency budget.
    private const float LargestWarmLatencyMicroseconds = 1_000f;

    /// <summary>Defines one measured input case and latency target.</summary>
    public MathBlockPerformanceCase(
        IEnumerable<MathBlockValue> inputs,
        // UGG override: UGG7002
        // Why: the value of a performance case that states none; every caller can pass its own.
        int iterations = 64,
        // UGG override: UGG7002
        // Why: the value of a performance case that states none; every caller can pass its own.
        float maximumWarmLatencyMicroseconds = LargestWarmLatencyMicroseconds)
    {
        ArgumentNullException.ThrowIfNull(inputs);
        Inputs = Array.AsReadOnly(MathBlockCollectionPrimitives.CopyEnumerable(inputs));
        ArgumentOutOfRangeException.ThrowIfNegativeOrZero(iterations);
        if (!Math.IsFinite(maximumWarmLatencyMicroseconds) ||
            maximumWarmLatencyMicroseconds <= 0f ||
            maximumWarmLatencyMicroseconds > LargestWarmLatencyMicroseconds)
        {
            throw new ArgumentOutOfRangeException(nameof(maximumWarmLatencyMicroseconds));
        }
        Iterations = iterations;
        MaximumWarmLatencyMicroseconds = maximumWarmLatencyMicroseconds;
    }

    /// <summary>Gets the inputs value.</summary>
    public IReadOnlyList<MathBlockValue> Inputs { get; }
    /// <summary>Gets the iterations value.</summary>
    public int Iterations { get; }
    /// <summary>Gets the maximum warm latency microseconds value.</summary>
    public float MaximumWarmLatencyMicroseconds { get; }
}
