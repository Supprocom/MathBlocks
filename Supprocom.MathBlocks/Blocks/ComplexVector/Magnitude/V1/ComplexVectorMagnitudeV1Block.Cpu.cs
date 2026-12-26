namespace Supprocom.MathBlocks;

internal static partial class PathMathBlocks
{
    internal static class ComplexVectorMagnitudeV1BlockCpu
    {
        internal static MathBlockOperation Create() => CreateComplexProjection("complex-vector.magnitude", [Math.Sqrt(5f), 5f]);
    }
}
