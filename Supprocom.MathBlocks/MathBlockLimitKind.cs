namespace Supprocom.MathBlocks;

/// <summary>Classifies how a limit is set and what exceeding it does.</summary>
public enum MathBlockLimitKind
{
    /// <summary>A configurable option that is not speed-only, such as an OpenMath import limit, CoreCLR worker concurrency or the CUDA block size a plan is made for.</summary>
    Option = 1,
    /// <summary>A value computed from other limits; the record names them and states the derivation.</summary>
    Derived = 2,
    /// <summary>A constant of this version of the library.</summary>
    Fixed = 3,
    /// <summary>Part of an operation's definition; inputs beyond it give invalid rows on every device. A <c>MathBlockDomainOptions</c> value sets the explicit-subset and state-count limits for CoreCLR and CUDA together.</summary>
    Domain = 4
}
