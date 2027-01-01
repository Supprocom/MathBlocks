namespace Supprocom.MathBlocks;

// Where a kernel writes a Boolean result: a caller's span holds 1 and 0, a value holds the flags.
internal readonly ref struct MathBlockFlagOutput(Span<float> numbers, Span<bool> flags)
{
    private readonly Span<float> numbers = numbers;
    private readonly Span<bool> flags = flags;

    // The flags themselves, or empty when they are written as numbers.
    internal Span<bool> Flags => flags;

    // Writes a run of flags from the given row on as 1 or 0.
    internal void WriteNumbers(int start, ReadOnlySpan<bool> run)
    {
        for (var index = 0; index < run.Length; index++)
            numbers[start + index] = run[index] ? 1f : 0f;
    }

    internal void Set(int index, bool value)
    {
        if (flags.IsEmpty)
            numbers[index] = value ? 1f : 0f;
        else
            flags[index] = value;
    }
}
