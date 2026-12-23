namespace Supprocom.MathBlocks;

internal static partial class VectorMathBlocks
{
    internal static class BooleanVectorOrV1BlockCpu
    {
        internal static MathBlockOperation Create() => CreateBooleanVectorBinary("boolean-vector.or", [true, false, true]);
    }
}
