namespace Supprocom.MathBlocks;

/// <summary>Defines the Math Block Transport contract.</summary>
public static partial class MathBlockTransport
{
    /// <summary>Computes the <c>transport.assignment-cost@1</c> mathematical operation. A matrix that is not square, or an assignment whose length is not the number of rows, is an <see cref="ArgumentException"/>.</summary>
    public static float AssignmentCost(MathBlockMatrix cost, IReadOnlyList<float> assignment)
    {
        ArgumentNullException.ThrowIfNull(assignment);
        ArgumentNullException.ThrowIfNull(cost);
        MathBlockGuard.RequireSquare(cost, nameof(cost));
        MathBlockGuard.RequireCount(assignment.Count, cost.Rows, nameof(assignment));
        var result = 0f;
        for (var row = 0; row < cost.Rows; row++)
            result += cost[row, (int)assignment[row]];
        return result;
    }
}
