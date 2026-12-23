namespace Supprocom.MathBlocks;

public static partial class MathBlockTransport
{
    /// <summary>Computes the <c>transport.minimum-assignment@1</c> mathematical operation. A matrix that is not square is an <see cref="ArgumentException"/>.</summary>
    public static float[] MinimumAssignment(MathBlockMatrix cost)
    {
        ArgumentNullException.ThrowIfNull(cost);
        MathBlockGuard.RequireSquare(cost, nameof(cost));
        var size = cost.Rows;
        var stateCount = 1 << size;
        var values = MathBlockCollectionPrimitives.Repeat(Math.PositiveInfinity, stateCount);
        var previousMask = new int[stateCount];
        var chosenColumn = new int[stateCount];
        values[0] = 0f;
        for (var mask = 0; mask < stateCount; mask++)
        {
            var row = Math.PopulationCount((uint)mask);
            // UGG override: UGG3105
            // Why: a full mask has no next row, and a partial cost that is not finite cannot start an assignment with a finite total.
            if (row >= size || !Math.IsFinite(values[mask]))
                continue;
            for (var column = 0; column < size; column++)
            {
                if ((mask & (1 << column)) != 0)
                    continue;
                var next = mask | (1 << column);
                var candidate = values[mask] + cost[row, column];
                if (candidate >= values[next])
                    continue;
                values[next] = candidate;
                previousMask[next] = mask;
                chosenColumn[next] = column;
            }
        }

        var result = new float[size];
        var current = stateCount - 1;
        for (var row = size - 1; row >= 0; row--)
        {
            result[row] = chosenColumn[current];
            current = previousMask[current];
        }

        return result;
    }
}
