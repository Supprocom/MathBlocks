
namespace Supprocom.MathBlocks;

internal static partial class MathBlockAdvanced
{
    /// <summary>Computes the <c>capacity.mobius-transform@1</c> mathematical operation.</summary>
    public static float[] MobiusTransform(IReadOnlyList<float> setFunction)
    {
        ArgumentNullException.ThrowIfNull(setFunction);
        var result = new float[setFunction.Count];
        MobiusTransformSpan(MathBlockSpans.AsSpan(setFunction), result);
        return result;
    }

    internal static void MobiusTransformSpan(ReadOnlySpan<float> setFunction, Span<float> output)
    {
        setFunction.CopyTo(output);
        var count = Math.FloorLog2((uint)setFunction.Length);
        for (var bit = 0; bit < count; bit++)
        {
            for (var mask = 0; mask < output.Length; mask++)
            {
                if ((mask & (1 << bit)) != 0)
                    output[mask] -= output[mask ^ (1 << bit)];
            }
        }
    }
}
