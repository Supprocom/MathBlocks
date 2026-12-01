
namespace Supprocom.MathBlocks;

public static partial class MathBlockAdvanced
{
    /// <summary>Computes the <c>statistics.central-moment@1</c> mathematical operation.</summary>
    public static float CentralMoment(IReadOnlyList<float> values, int order)
    {
        ArgumentNullException.ThrowIfNull(values);
        var mean = MathBlockVectorMath.Mean(values);
        var sum = 0f;
        for (var index = 0; index < values.Count; index++)
            sum += MathBlockScalar.Power(values[index] - mean, order);
        return sum / values.Count;
    }
}
