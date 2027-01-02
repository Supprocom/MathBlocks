namespace Supprocom.MathBlocks;

internal static partial class MathBlockTransport
{
    /// <summary>Computes the <c>transport.coupling-cost@1</c> mathematical operation. A cost smaller than the coupling is refused with an exception.</summary>
    public static float CouplingCost(MathBlockMatrix coupling, MathBlockMatrix cost)
    {
        ArgumentNullException.ThrowIfNull(cost);
        ArgumentNullException.ThrowIfNull(coupling);
        var sum = 0f;
        for (var row = 0; row < coupling.Rows; row++)
            for (var column = 0; column < coupling.Columns; column++)
                sum += coupling[row, column] * cost[row, column];
        return sum;
    }
}
