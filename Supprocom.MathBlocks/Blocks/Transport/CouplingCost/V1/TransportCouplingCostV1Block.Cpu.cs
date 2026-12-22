namespace Supprocom.MathBlocks;

public static partial class MathBlockTransport
{
    /// <summary>Computes the <c>transport.coupling-cost@1</c> mathematical operation. A coupling and a cost of different shapes are an <see cref="ArgumentException"/>.</summary>
    public static float CouplingCost(MathBlockMatrix coupling, MathBlockMatrix cost)
    {
        ArgumentNullException.ThrowIfNull(cost);
        ArgumentNullException.ThrowIfNull(coupling);
        MathBlockGuard.RequireSameShape(coupling, cost, nameof(cost));
        var sum = 0f;
        for (var row = 0; row < coupling.Rows; row++)
            for (var column = 0; column < coupling.Columns; column++)
                sum += coupling[row, column] * cost[row, column];
        return sum;
    }
}
