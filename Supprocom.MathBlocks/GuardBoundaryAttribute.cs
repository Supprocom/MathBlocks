namespace UnnecessaryGuardGuard;

// Marks a method that turns untyped input into typed values. UnnecessaryGuardGuard matches the attribute by its full name.
[System.AttributeUsage(System.AttributeTargets.Method | System.AttributeTargets.Constructor)]
internal sealed class GuardBoundaryAttribute : System.Attribute
{
}
