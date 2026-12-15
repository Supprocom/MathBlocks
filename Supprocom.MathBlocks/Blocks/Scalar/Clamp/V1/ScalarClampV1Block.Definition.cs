namespace Supprocom.MathBlocks;

internal static partial class ScalarMathBlocks
{
    internal static class ScalarClampV1Block
    {
        internal const string Identity = "scalar.clamp@1";
        internal static readonly MathBlockCausalityInfo Causality = MathBlockCausalityInfo.NotSeries;
        internal static MathBlockOperation Create() => CreateClamp();
        // A lower limit above the upper limit has no result, so the value is invalid on CoreCLR and CUDA alike.
        private static MathBlockValue EvaluateClamp(IReadOnlyList<MathBlockValue> inputs) =>
            inputs[1].AsScalar() > inputs[2].AsScalar()
                ? MathBlockValue.Invalid(MathBlockType.Scalar(inputs[0].Type.Unit), "The lower limit exceeds the upper limit.")
                : MathBlockValue.Scalar(MathBlockScalar.Clamp(inputs[0].AsScalar(), inputs[1].AsScalar(), inputs[2].AsScalar()), inputs[0].Type.Unit);

        private static MathBlockOperation CreateClamp()
        {
            var operation = MathBlockOperationFactory.Create("scalar.clamp", 3, types =>
            {
                MathBlockTypeRules.RequireKind(types[0], MathBlockValueKind.Scalar);
                MathBlockTypeRules.RequireKind(types[1], MathBlockValueKind.Scalar);
                MathBlockTypeRules.RequireKind(types[2], MathBlockValueKind.Scalar);
                if (types[0].Unit != types[1].Unit || types[0].Unit != types[2].Unit)
                    throw new InvalidOperationException("The input units must be equal.");
                return types[0];
            }, EvaluateClamp, [MathBlockValue.Scalar(5f), MathBlockValue.Scalar(0f), MathBlockValue.Scalar(3f)], MathBlockValue.Scalar(3f), performanceIterations: 512);
            operation.TernaryDomainKernel = static (value, lower, upper, _) => lower > upper ? float.NaN : MathBlockScalar.Clamp(value, lower, upper);
            return operation;
        }
    }
}
