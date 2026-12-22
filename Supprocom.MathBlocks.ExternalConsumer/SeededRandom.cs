namespace Supprocom.MathBlocks.ExternalConsumer;

// The gate's inputs come from a fixed seed so every run builds the same cases; this is test data, not security, so the
// pseudo-random generator is the right tool.
internal sealed class SeededRandom(int seed)
{
    private readonly Random random = new(seed);

#pragma warning disable CA5394
    public int Next(int maximum) => random.Next(maximum);

    public int Next(int minimum, int maximum) => random.Next(minimum, maximum);

    public long NextInt64(long minimum, long maximum) => random.NextInt64(minimum, maximum);

    public float NextSingle() => random.NextSingle();
#pragma warning restore CA5394
}
