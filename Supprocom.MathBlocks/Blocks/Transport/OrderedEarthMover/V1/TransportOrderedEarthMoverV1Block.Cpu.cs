namespace Supprocom.MathBlocks;

public static partial class MathBlockTransport
{
    /// <summary>Computes the <c>transport.ordered-earth-mover@1</c> mathematical operation. Inputs whose lengths do not fit are an <see cref="ArgumentException"/>.</summary>
    public static float OrderedEarthMoverDistance(IReadOnlyList<float> leftMass, IReadOnlyList<float> rightMass)
    {
        ArgumentNullException.ThrowIfNull(leftMass);
        ArgumentNullException.ThrowIfNull(rightMass);
        MathBlockGuard.RequireCount(rightMass.Count, leftMass.Count, nameof(rightMass));
        var cumulative = 0f;
        var result = 0f;
        for (var index = 0; index < leftMass.Count - 1; index++)
        {
            cumulative += leftMass[index] - rightMass[index];
            result += Math.Abs(cumulative);
        }

        return result;
    }
}
