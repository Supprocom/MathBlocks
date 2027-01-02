namespace MathBlocks.OpenMath.Fuzz;

[UnnecessaryGuardGuard.Configuration]
internal sealed class FuzzLimits
{
    public static FuzzLimits Default { get; } = new();

    public int MaximumInputBytes { get; init; } = 262_144;

    public int MaximumNodes { get; init; } = 512;

    public int MaximumOutputs { get; init; } = 512;

    public int MaximumValueElements { get; init; } = 4_096;
}
