namespace Supprocom.MathBlocks;

internal static partial class GeometryMathBlocks
{
    internal static class GeometryHalfspaceDepthV1Block
    {
        internal const string Identity = "geometry.halfspace-depth@1";
        internal static readonly MathBlockCausalityInfo Causality = MathBlockCausalityInfo.NotSeries;
        internal static MathBlockOperation Create() => CreateHalfspaceDepth();
        private static MathBlockOperation CreateHalfspaceDepth() => MathBlockOperationFactory.Create("geometry.halfspace-depth", 2, types =>
        {
            PointPairLengthType(types);
            return MathBlockType.Scalar();
        }, inputs => inputs[0].AsPointSet().Count > 0 && inputs[1].AsPointSet().Count == MathBlockSampleSizes.Single ? MathBlockValue.Scalar(MathBlockGeometry.HalfspaceDepth(inputs[0].AsPointSet(), inputs[1].AsPointSet()[0])) : MathBlockValue.Invalid(MathBlockType.Scalar(), "The operation requires a sample and one point."), [square, Singleton(0.5f, 0.5f)], MathBlockValue.Scalar(0.5f), performanceIterations: 4);
    }
}
