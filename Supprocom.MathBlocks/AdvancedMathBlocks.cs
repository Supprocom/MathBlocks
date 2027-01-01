
namespace Supprocom.MathBlocks;

/// <summary>Defines the Math Block Advanced contract.</summary>
public static partial class MathBlockAdvanced
{

    private static float[] ShapeEnvelope(IReadOnlyList<float> values, bool concave)
    {
        var count = values.Count;
        var result = new float[count];
        ShapeEnvelopeSpan(MathBlockSpans.AsSpan(values), new int[count], result, concave);
        return result;
    }

    // The hull holds the indices of the envelope's corners; a single value gives zero.
    internal static void ShapeEnvelopeSpan(ReadOnlySpan<float> values, Span<int> hull, Span<float> output, bool concave)
    {
        if (values.Length == MathBlockSampleSizes.Single)
        {
            output[0] = 0f;
            return;
        }

        var hullCount = 0;
        for (var index = 0; index < values.Length; index++)
        {
            hull[hullCount++] = index;
            while (hullCount >= MathBlockSampleSizes.Triangle)
            {
                var first = hull[hullCount - 3];
                var middle = hull[hullCount - 2];
                var last = hull[hullCount - 1];
                var firstSlope = (values[middle] - values[first]) / (middle - first);
                var secondSlope = (values[last] - values[middle]) / (last - middle);
                if (concave ? firstSlope >= secondSlope : firstSlope <= secondSlope)
                    break;
                hull[hullCount - 2] = last;
                hullCount--;
            }
        }

        for (var segment = 1; segment < hullCount; segment++)
        {
            var start = hull[segment - 1];
            var end = hull[segment];
            for (var index = start; index <= end; index++)
            {
                var weight = (float)(index - start) / (end - start);
                output[index] = values[start] * (1f - weight) + values[end] * weight;
            }
        }
    }

    private static IEnumerable<int[]> Combinations(int count, int size)
    {
        var indices = MathBlockCollectionPrimitives.Range(size);
        while (true)
        {
            yield return MathBlockCollectionPrimitives.Copy(indices);
            var position = size - 1;
            while (position >= 0 && indices[position] == count - size + position)
                position--;
            if (position < 0)
                yield break;
            indices[position]++;
            for (var index = position + 1; index < size; index++)
                indices[index] = indices[index - 1] + 1;
        }
    }

    private static MathBlockMatrix Submatrix(
        MathBlockMatrix matrix,
        int[] rows,
        int[] columns)
    {
        var values = new float[rows.Length * columns.Length];
        for (var row = 0; row < rows.Length; row++)
            for (var column = 0; column < columns.Length; column++)
                values[row * columns.Length + column] = matrix[rows[row], columns[column]];
        return new MathBlockMatrix(rows.Length, columns.Length, values, true);
    }
}
