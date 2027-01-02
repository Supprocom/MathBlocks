namespace Supprocom.MathBlocks;

// Carries the domain options of one CoreCLR execution into the evaluators that read them, and counts the evaluations that
// ended at an iteration budget without converging. The shared default context applies the default options and counts nothing,
// so Evaluate(inputs) keeps its cost and its results.
internal sealed class MathBlockDomainContext
{
    // The thread's context for one evaluation. It is out of this place while it is used, so a kernel that evaluates
    // another operation gets its own.
    [ThreadStatic]
    private static MathBlockDomainContext? idle;

    internal static readonly MathBlockDomainContext Default = new(MathBlockDomainOptions.Default, counting: false);

    private readonly bool counting;
    private long nonConverged;
    private bool ownsOutput;

    internal MathBlockDomainContext(MathBlockDomainOptions options, bool counting = true)
    {
        Options = options;
        this.counting = counting;
    }

    internal MathBlockDomainOptions Options { get; private set; }

    internal long NonConverged => Interlocked.Read(ref nonConverged);

    // The array a span kernel wrote into when the context owns the output; null before the kernel asked for it.
    internal float[]? OwnedOutput { get; private set; }

    // The same for a Boolean result: the kernel writes the flags themselves, and nothing is converted.
    internal bool[]? OwnedFlags { get; private set; }

    // Why a span kernel refused the inputs: a constant text, read by the value evaluation.
    internal string? InvalidReason { get; set; }

    // The thread's context under the given options, or a new one. It counts, and Return puts it back.
    internal static MathBlockDomainContext Rent(MathBlockDomainOptions options)
    {
        var context = idle ?? new MathBlockDomainContext(options);
        idle = null;
        context.Options = options;
        return context;
    }

    // Clears the context, so it holds no result and no options alive, and gives it back to the thread.
    internal void Return()
    {
        Reset(MathBlockDomainOptions.Default);
        idle = this;
    }

    private void Reset(MathBlockDomainOptions options)
    {
        Options = options;
        nonConverged = 0;
        ownsOutput = false;
        OwnedOutput = null;
        OwnedFlags = null;
        InvalidReason = null;
    }

    // The next output is an array of the result's own length, not a caller's span.
    internal void OwnOutput() => ownsOutput = true;

    // A kernel asks for its output here, once it knows the number of rows.
    internal Span<float> Output(Span<float> caller, int rows)
    {
        if (ownsOutput)
        {
            var output = new float[rows];
            OwnedOutput = output;
            return output;
        }

        MathBlockSpanKernels.RequireLength(caller, rows);
        return caller[..rows];
    }

    // Like Output, for kernels that overwrite every element before returning.
    internal Span<float> UninitializedOutput(Span<float> caller, int rows)
    {
        if (ownsOutput)
        {
            var output = GC.AllocateUninitializedArray<float>(rows);
            OwnedOutput = output;
            return output;
        }

        MathBlockSpanKernels.RequireLength(caller, rows);
        return caller[..rows];
    }

    // A kernel whose work ends in an array of its own hands it over: an owned output is that array, and a caller's span
    // gets a copy.
    internal void Deliver(float[] result, Span<float> caller)
    {
        if (ownsOutput)
            OwnedOutput = result;
        else
            result.CopyTo(Output(caller, result.Length));
    }

    internal MathBlockFlagOutput Flags(Span<float> caller, int rows)
    {
        if (ownsOutput)
        {
            var flags = new bool[rows];
            OwnedFlags = flags;
            return new MathBlockFlagOutput(default, flags);
        }

        MathBlockSpanKernels.RequireLength(caller, rows);
        return new MathBlockFlagOutput(caller[..rows], default);
    }

    // Like Flags, for kernels that overwrite every element before returning.
    internal MathBlockFlagOutput UninitializedFlags(Span<float> caller, int rows)
    {
        if (ownsOutput)
        {
            var flags = GC.AllocateUninitializedArray<bool>(rows);
            OwnedFlags = flags;
            return new MathBlockFlagOutput(default, flags);
        }

        MathBlockSpanKernels.RequireLength(caller, rows);
        return new MathBlockFlagOutput(caller[..rows], default);
    }

    // Drops an owned output when fused validation rejects the call after allocation.
    internal void DiscardOwnedOutput()
    {
        OwnedOutput = null;
        OwnedFlags = null;
    }

    internal void RecordNonConvergence()
    {
        if (counting)
            Interlocked.Increment(ref nonConverged);
    }
}
