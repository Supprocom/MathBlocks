
namespace Supprocom.MathBlocks;

public static partial class MathBlockPath
{
    /// <summary>Computes the <c>path.turning-point-count@1</c> mathematical operation.</summary>
    public static int TurningPointCount(IReadOnlyList<float> values)
    {
        ArgumentNullException.ThrowIfNull(values);
        if (MathBlockSpans.TryGet(values, out var span))
            return TurningPointCountSpan(span);

        var count = 0;
        var previousDirection = 0;
        for (var index = 1; index < values.Count; index++)
        {
            var direction = Math.Sign(values[index] - values[index - 1]);
            if (direction == 0)
                continue;
            if (previousDirection != 0 && direction != previousDirection)
                count++;
            previousDirection = direction;
        }

        return count;
    }

    // The span form of TurningPointCount, shared with the window kernels: the same direction scan in the same order.
    internal static int TurningPointCountSpan(ReadOnlySpan<float> values)
    {
        var count = 0;
        var previousDirection = 0;
        for (var index = 1; index < values.Length; index++)
        {
            var direction = Math.Sign(values[index] - values[index - 1]);
            if (direction == 0)
                continue;
            if (previousDirection != 0 && direction != previousDirection)
                count++;
            previousDirection = direction;
        }

        return count;
    }
}
