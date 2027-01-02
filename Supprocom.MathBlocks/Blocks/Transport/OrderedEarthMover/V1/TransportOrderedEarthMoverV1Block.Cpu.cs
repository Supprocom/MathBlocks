namespace Supprocom.MathBlocks;

internal static partial class MathBlockTransport
{
    /// <summary>Computes the <c>transport.ordered-earth-mover@1</c> mathematical operation. A second argument that is too short is refused with an exception.</summary>
    public static float OrderedEarthMoverDistance(IReadOnlyList<float> leftMass, IReadOnlyList<float> rightMass)
    {
        ArgumentNullException.ThrowIfNull(leftMass);
        ArgumentNullException.ThrowIfNull(rightMass);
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
