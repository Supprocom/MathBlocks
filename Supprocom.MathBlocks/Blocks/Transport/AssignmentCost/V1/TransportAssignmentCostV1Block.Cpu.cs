namespace Supprocom.MathBlocks;

/// <summary>Defines the Math Block Transport contract.</summary>
internal static partial class MathBlockTransport
{
    /// <summary>Computes the <c>transport.assignment-cost@1</c> mathematical operation. The matrix may be rectangular. An assignment that is too short is refused with an exception.</summary>
    public static float AssignmentCost(MathBlockMatrix cost, IReadOnlyList<float> assignment)
    {
        ArgumentNullException.ThrowIfNull(assignment);
        ArgumentNullException.ThrowIfNull(cost);
        var result = 0f;
        for (var row = 0; row < cost.Rows; row++)
            result += cost[row, (int)assignment[row]];
        return result;
    }
}
