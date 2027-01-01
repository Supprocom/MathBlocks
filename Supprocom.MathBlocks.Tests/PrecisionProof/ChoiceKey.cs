namespace Supprocom.MathBlocks.Tests.PrecisionProof;

/// <summary>What a choice is made for: the operation, the precision, the route (CoreCLR or device) and the target (the CPU model, or the device name and compute capability).</summary>
/// <param name="Operation">The operation identity or function name.</param>
/// <param name="Precision">The precision name, Single or Double.</param>
/// <param name="Route">The route name.</param>
/// <param name="Target">The target name.</param>
internal sealed record ChoiceKey(string Operation, string Precision, string Route, string Target);
