namespace Supprocom.MathBlocks;

public static partial class MathBlockTransport
{
    /// <summary>Computes the <c>transport.minimum-assignment@1</c> mathematical operation. A matrix with fewer columns than rows is an <see cref="ArgumentException"/>.</summary>
    public static float[] MinimumAssignment(MathBlockMatrix cost)
    {
        ArgumentNullException.ThrowIfNull(cost);
        MathBlockGuard.RequireNotTall(cost, nameof(cost));
        var size = cost.Rows;
        var stateCount = 1 << size;
        var result = new float[size];
        MinimumAssignmentSpan(cost, new float[stateCount], new int[stateCount], new int[stateCount], result);
        return result;
    }

    internal static void MinimumAssignmentSpan(MathBlockMatrix cost, Span<float> values, Span<int> previousMask, Span<int> chosenColumn, Span<float> output)
    {
        var size = cost.Rows;
        var stateCount = values.Length;
        values.Fill(Math.PositiveInfinity);
        previousMask.Clear();
        chosenColumn.Clear();
        values[0] = 0f;
        for (var mask = 0; mask < stateCount; mask++)
        {
            var row = Math.PopulationCount((uint)mask);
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

        var current = stateCount - 1;
        for (var row = size - 1; row >= 0; row--)
        {
            output[row] = chosenColumn[current];
            current = previousMask[current];
        }
    }
}
