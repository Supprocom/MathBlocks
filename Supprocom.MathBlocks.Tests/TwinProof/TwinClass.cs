namespace Supprocom.MathBlocks.Tests.TwinProof;

/// <summary>
/// The input classes of the proof matrix. Every class is a separate input set of the same size. Mixed takes row r from the base class at index r modulo eight, so every
/// 32-row warp holds four rows of each of the eight base classes. SubnormalResult has normal inputs whose result is subnormal.
/// </summary>
internal enum TwinClass
{
    Typical,
    Counts,
    Extreme,
    NearOverflow,
    Subnormal,
    SubnormalResult,
    Invalid,
    DomainEdge,
    Mixed
}
