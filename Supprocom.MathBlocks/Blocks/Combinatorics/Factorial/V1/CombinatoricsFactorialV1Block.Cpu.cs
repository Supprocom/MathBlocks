namespace Supprocom.MathBlocks;

internal static partial class MathBlockProbability
{
    /// <summary>Computes the <c>combinatorics.factorial@1</c> mathematical operation.</summary>
    public static float Factorial(int value)
    {
        var result = 1f;
        // 35! is already +infinity in single precision and stays +infinity, so the product stops once it overflows.
        for (var index = 2; index <= value; index++)
        {
            result *= index;
            if (!float.IsFinite(result))
            {
                MathBlockTrace.RecordSaturation(301);
                break;
            }
        }
        return result;
    }
}
