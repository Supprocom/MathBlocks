namespace Supprocom.MathBlocks;

internal static partial class StructuralMathBlocks
{
    internal static class PointSetFromMatrixV1Block
    {
        internal const string Identity = "point-set.from-matrix@1";
        internal static readonly MathBlockCausalityInfo Causality = MathBlockCausalityInfo.NotSeries;
        internal static MathBlockOperation Create() => CreatePointSetFromMatrix();
        private static MathBlockOperation CreatePointSetFromMatrix() => MathBlockOperationFactory.Create("point-set.from-matrix", 1, types =>
        {
            MathBlockTypeRules.RequireKind(types[0], MathBlockValueKind.Matrix);
            if (types[0].Columns is not 0 and not MathBlockSampleSizes.PlaneCoordinates)
                throw new InvalidOperationException("The matrix must have two columns.");
            return MathBlockType.PointSet(types[0].Unit, types[0].Rows);
        }, inputs => inputs[0].AsMatrix().Columns == MathBlockSampleSizes.PlaneCoordinates ? MathBlockValue.PointSet(MathBlockStructure.PointSetFromMatrix(inputs[0].AsMatrix()), inputs[0].Type.Unit) : inputs[0].AsMatrix().Columns == 0 && inputs[0].AsMatrix().Rows > 0 ? MathBlockValue.PointSet(new MathBlockPointSet(new MathBlockPoint[inputs[0].AsMatrix().Rows], true), inputs[0].Type.Unit) : MathBlockValue.Invalid(MathBlockType.PointSet(inputs[0].Type.Unit), "The matrix must have two columns."), [matrix], MathBlockValue.PointSet(new MathBlockPointSet([new(1f, 2f), new(3f, 4f)])), performanceIterations: 16);
    }
}
