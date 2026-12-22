namespace Supprocom.MathBlocks;

/// <summary>The ends of the domains that the definitions of the functions give their arguments.</summary>
internal static class MathBlockBounds
{
    // UGG override: UGG7001
    // Why: the upper end of the unit interval: probabilities, smoothing factors, damping factors, and the arguments of the Bernstein basis
    // and the incomplete beta function.
    internal const float UnitMaximum = 1f;

    // UGG override: UGG7001
    // Why: the arcsine and arccosine are defined for arguments from minus this to this.
    internal const float SineMagnitude = 1f;

    // UGG override: UGG7001
    // Why: the smallest order, iteration count, window width or offset that the operations accept.
    internal const float UnitMinimum = 1f;
}
