namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Serializes CPU evaluation timing benchmarks so they do not contend with NVRTC compilation or other parallel test collections.
/// </summary>
[CollectionDefinition("SerialTiming", DisableParallelization = true)]
public sealed class SerialTimingCollection;
