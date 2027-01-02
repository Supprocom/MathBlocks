
namespace Supprocom.MathBlocks;

internal static partial class MathBlockPath
{
    /// <summary>Computes the <c>path.signature-level-one@1</c> mathematical operation.</summary>
    public static float[] SignatureLevelOne(MathBlockMatrix path)
    {
        ArgumentNullException.ThrowIfNull(path);
        var result = new float[path.Columns];
        SignatureLevelOneSpan(path, result);
        return result;
    }

    internal static void SignatureLevelOneSpan(MathBlockMatrix path, Span<float> output)
    {
        // A path without points does not move: its signature is zero.
        for (var column = 0; column < path.Columns; column++)
            output[column] = path.Rows > 0 ? path[path.Rows - 1, column] - path[0, column] : 0f;
    }
}
