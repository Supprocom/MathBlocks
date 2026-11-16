namespace Supprocom.MathBlocks.Tests.TwinProof;

/// <summary>The rows that a route produced for one identity pair: the value form's value of each row (the fill where the row is not computed) and the sibling's validity of each row.</summary>
/// <param name="values">The value form's rows.</param>
/// <param name="valid">The sibling's rows.</param>
internal sealed class TwinRows(double[] values, bool[] valid)
{
    /// <summary>Gets the value form's rows.</summary>
    internal double[] Values { get; } = values;

    /// <summary>Gets the sibling's rows.</summary>
    internal bool[] Valid { get; } = valid;
}
