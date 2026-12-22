namespace Supprocom.MathBlocks;

public static partial class MathBlockProbability
{
    /// <summary>Computes the <c>combinatorics.factorial@1</c> mathematical operation.</summary>
    public static float Factorial(int value)
    {
        var result = 1f;
        // 35! is already +infinity in single precision and stays +infinity, so no factor above 35 changes the result.
        for (var index = 2; index <= Math.Min(value, 35); index++)
            result *= index;
        return result;
    }
}
