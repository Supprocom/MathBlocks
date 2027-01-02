namespace Supprocom.MathBlocks;

internal static partial class MathBlockProbability
{
    // UGG override: UGG7001
    // Why: 35! is the first factorial above the largest single (34! is about 2.95e38).
    private const int FirstInfiniteFactorial = 35;

    /// <summary>Computes the <c>combinatorics.factorial@1</c> mathematical operation.</summary>
    public static float Factorial(int value)
    {
        var result = 1f;
        // 35! is already +infinity in single precision and stays +infinity, so the product stops there.
        for (var index = 2; index <= Math.Min(value, FirstInfiniteFactorial); index++)
            result *= index;
        return result;
    }
}
