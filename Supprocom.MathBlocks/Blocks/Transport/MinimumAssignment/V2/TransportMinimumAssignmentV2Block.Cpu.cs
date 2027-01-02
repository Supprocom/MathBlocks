namespace Supprocom.MathBlocks;

internal static partial class MathBlockTransport
{
    /// <summary>Computes the <c>transport.minimum-assignment@2</c> mathematical operation. A matrix with fewer columns than rows is an <see cref="ArgumentException"/>.</summary>
    /// <remarks>The time grows with the cube of the number of rows, and the memory beside the costs with the number of rows.</remarks>
    public static float[] MinimumAssignment(MathBlockMatrix cost)
    {
        ArgumentNullException.ThrowIfNull(cost);
        MathBlockGuard.RequireNotTall(cost, nameof(cost));
        var result = new float[cost.Rows];
        MinimumAssignmentSpan(cost, new float[MathBlockAssignment.ArraysPerRow * (cost.Rows + 1)], result);
        return result;
    }

    // The assignment over the leading rows x rows values; work holds MathBlockAssignment.ArraysPerRow * (rows + 1) values.
    internal static unsafe void MinimumAssignmentSpan(MathBlockMatrix cost, Span<float> work, Span<float> output)
    {
        var size = cost.Rows;
        var largest = 0f;
        for (var row = 0; row < size; row++)
        {
            for (var column = 0; column < size; column++)
            {
                var magnitude = MathBlockBits32.Abs(cost[row, column]);
                largest = magnitude > largest ? magnitude : largest;
            }
        }

        var intScratch = new int[MathBlockAssignment.ScratchUnitsPerRow * (size + 1)];
        fixed (float* values = cost.Span)
        fixed (float* scratch = work)
        fixed (int* indices = intScratch)
        fixed (float* result = output)
        {
            MathBlockAssignment.Assign(values, size, cost.Columns, MathBlockScale.Of(largest, MathBlockAssignment.HighExponent), scratch, indices, result);
        }
    }
}
