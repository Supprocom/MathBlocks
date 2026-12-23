namespace Supprocom.MathBlocks;

internal static partial class AdvancedMathBlocks
{
    internal static class PathSignatureLevelThreeV1Block
    {
        internal const string Identity = "path.signature-level-three@1";
        internal static readonly MathBlockCausalityInfo Causality = MathBlockCausalityInfo.NotSeries;
        internal static MathBlockOperation Create() => CreateSignatureLevelThree();
        private static MathBlockOperation CreateSignatureLevelThree() => MathBlockOperationFactory.Create("path.signature-level-three", 1, types =>
        {
            MathBlockTypeRules.RequireKind(types[0], MathBlockValueKind.Matrix);
            var length = types[0].Columns == 0 ? 0 : types[0].Columns * types[0].Columns * types[0].Columns;
            return MathBlockType.Vector(types[0].Unit.Pow(new MathRational(3)), length);
        }, inputs => inputs[0].AsMatrix().Rows >= MathBlockSampleSizes.Single ? MathBlockValue.Vector(MathBlockAdvanced.SignatureLevelThree(inputs[0].AsMatrix()), inputs[0].Type.Unit.Pow(new MathRational(3)), true) : MathBlockValue.Invalid(MathBlockType.Vector(inputs[0].Type.Unit.Pow(new MathRational(3)), inputs[0].AsMatrix().Columns * inputs[0].AsMatrix().Columns * inputs[0].AsMatrix().Columns), "The path is empty."), [MathBlockValue.Matrix(new MathBlockMatrix(2, 1, [0f, 2f]))], MathBlockValue.Vector([4f / 3f]), performanceIterations: 4);
    }
}
