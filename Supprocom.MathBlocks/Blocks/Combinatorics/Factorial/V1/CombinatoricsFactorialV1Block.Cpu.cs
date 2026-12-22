namespace Supprocom.MathBlocks;

public static partial class MathBlockProbability
{
    /// <summary>Computes the <c>combinatorics.factorial@1</c> mathematical operation.</summary>
    public static double Factorial(int value)
    {
        var result = 1d;
        // 171! is already +infinity in double precision and stays +infinity, so no term above 171 changes the result.
        for (var index = 2; index <= Math.Min(value, 171); index++)
            result *= index;
        return result;
    }
}
