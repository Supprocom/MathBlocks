namespace Supprocom.MathBlocks;

internal static partial class GeometryMathBlocks
{
    internal static class GeometryContainsPointV1Block
    {
        internal const string Identity = "geometry.contains-point@1";
        internal static readonly MathBlockCausalityInfo Causality = MathBlockCausalityInfo.NotSeries;
        internal static MathBlockOperation Create() => CreateContains();
        private static MathBlockValue ContainsOrInvalid(IReadOnlyList<MathBlockValue> inputs)
        {
            try
            {
                return MathBlockValue.Boolean(MathBlockGeometry.ContainsPoint(inputs[0].AsPointSet(), inputs[1].AsPointSet()[0]));
            }
            catch (OverflowException)
            {
                return MathBlockValue.Invalid(MathBlockType.Boolean, "An intermediate of the crossing test overflowed.");
            }
        }

        private static MathBlockOperation CreateContains() => MathBlockOperationFactory.Create("geometry.contains-point", 2, types =>
        {
            PointPairLengthType(types);
            return MathBlockType.Boolean;
        }, inputs => inputs[0].AsPointSet().Count >= MathBlockSampleSizes.Triangle && inputs[1].AsPointSet().Count == MathBlockSampleSizes.Single ? ContainsOrInvalid(inputs) : MathBlockValue.Invalid(MathBlockType.Boolean, "The operation requires a polygon and one point."), [square, Singleton(0.5f, 0.5f)], MathBlockValue.Boolean(true), performanceIterations: 8);
    }
}
