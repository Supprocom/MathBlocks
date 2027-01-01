namespace Supprocom.MathBlocks.Tests.PrecisionProof;

/// <summary>One input class at one size: the first and second operand columns, as doubles (a Single run casts them back; every Single value is exact in a double).</summary>
/// <param name="Name">The class name.</param>
/// <param name="First">The first operand.</param>
/// <param name="Second">The second operand.</param>
internal sealed record CostInputSet(string Name, double[] First, double[] Second);
