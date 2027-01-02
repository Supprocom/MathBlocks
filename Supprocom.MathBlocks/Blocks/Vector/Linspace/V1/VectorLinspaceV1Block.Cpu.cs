namespace Supprocom.MathBlocks;

internal static partial class MathBlockVectorMath
{
    /// <summary>Computes the <c>vector.linspace@1</c> mathematical operation.</summary>
    public static float[] Linspace(float start, float end, int count)
    {
        var result = new float[count];
        LinspaceSpan(start, end, result);
        return result;
    }

    // Fills the output with evenly spaced values from start to end; one value alone is start.
    internal static void LinspaceSpan(float start, float end, Span<float> output)
    {
        var count = output.Length;
        if (count == MathBlockSampleSizes.Single)
        {
            output[0] = start;
            return;
        }

        var step = (end - start) / (count - 1);
        for (var index = 0; index < count; index++)
            output[index] = index == count - 1 ? end : start + step * index;
    }
}
