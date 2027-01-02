namespace Supprocom.MathBlocks;

internal static partial class MathBlockVectorMath
{
    /// <summary>Computes the <c>vector.arg-minimum@1</c> mathematical operation.</summary>
    public static int ArgMinimum(IReadOnlyList<float> values)
    {
        ArgumentNullException.ThrowIfNull(values);
        var result = 0;
        for (var index = 1; index < values.Count; index++)
            if (values[index] < values[result])
                result = index;
        return result;
    }
}
