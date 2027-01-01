namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// CoreCLR's elementwise row, for argument rows that a <see cref="MathBlockValue"/> cannot hold (a vector holds finite numbers only). The rows
/// run through the source operation itself, which receives each argument as a scalar value: a non-finite argument is an invalid input and
/// the row is invalid before the source operation is evaluated.
/// </summary>
internal static class MathBlockElementwiseRowReference
{
    /// <summary>Gets whether the row is computed and its value, for the source arguments of one row.</summary>
    internal static (bool Computed, float Value) Row(string sourceIdentifier, params float[] arguments)
    {
        var source = MathBlockCatalog.Standard.Get(sourceIdentifier);
        var rowInputs = arguments.Select(argument => MathBlockValue.Scalar(argument)).ToArray();
        Assert.Equal(source.Arity, rowInputs.Length);
        var result = source.Evaluate(rowInputs);
        return (result.IsValid, result.IsValid ? result.AsScalar() : 0f);
    }
}
