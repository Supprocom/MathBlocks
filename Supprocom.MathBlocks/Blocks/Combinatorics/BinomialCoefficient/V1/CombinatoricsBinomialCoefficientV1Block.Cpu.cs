namespace Supprocom.MathBlocks;

/// <summary>Defines the Math Block Probability contract.</summary>
internal static partial class MathBlockProbability
{
    /// <summary>Computes the <c>combinatorics.binomial-coefficient@1</c> mathematical operation.</summary>
    public static float BinomialCoefficient(int n, int k) => MathBlockBinomial.Coefficient(n, k);

    // Exact integer binomial count C(n, k) for shape and capacity calculations; throws OverflowException above int.MaxValue.
    internal static int BinomialCount(int n, int k)
    {
        if (k < 0 || k > n)
            return 0;
        if (k > n - k)
            k = n - k;
        var result = 1L;
        for (var index = 1; index <= k; index++)
            result = checked(result * (n - k + index) / index);
        return checked((int)result);
    }
}
