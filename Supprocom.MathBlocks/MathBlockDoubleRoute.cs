namespace Supprocom.MathBlocks;

/// <summary>Selects how CUDA computes <see cref="MathBlockPrecision.Double"/>.</summary>
/// <remarks>It applies to CUDA only; CoreCLR always uses the hardware double. Both routes give the same bits as IEEE binary64.</remarks>
internal enum MathBlockDoubleRoute
{
    /// <summary>The device's own fp64 arithmetic.</summary>
    Native = 0,

    /// <summary>The same bits computed from 32-bit integer operations, for hardware without usable fp64; it is slower.</summary>
    Emulated = 1
}
