namespace Supprocom.MathBlocks;

// Where a kernel writes a Boolean result: a caller's span holds 1 and 0, a value holds the flags.
internal readonly ref struct MathBlockFlagOutput(Span<float> numbers, Span<bool> flags)
{
    private readonly Span<float> numbers = numbers;
    private readonly Span<bool> flags = flags;

    internal void Set(int index, bool value)
    {
        if (flags.IsEmpty)
            numbers[index] = value ? 1f : 0f;
        else
            flags[index] = value;
    }
}
