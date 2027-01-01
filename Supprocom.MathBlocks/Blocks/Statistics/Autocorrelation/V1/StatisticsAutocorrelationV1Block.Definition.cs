namespace Supprocom.MathBlocks;

internal static partial class StatisticalMathBlocks
{
    internal static readonly MathBlockFeature StatisticsAutocorrelationV1 = new(
        "statistics.autocorrelation@1", MathBlockCausalityInfo.WholeSeries, MathBlockCudaFamily.Statistics, 0,
        () => CreateAutocorrelation());
    private static MathBlockOperation CreateAutocorrelation() => MathBlockOperationFactory.Create("statistics.autocorrelation", 2, types =>
    {
        MathBlockTypeRules.RequireKind(types[0], MathBlockValueKind.Vector);
        MathBlockTypeRules.RequireKind(types[1], MathBlockValueKind.Scalar);
        MathBlockTypeRules.RequireDimensionless(types[1]);
        return MathBlockType.Scalar();
    }, inputs =>
    {
        var lagValue = inputs[1].AsScalar();
        var values = inputs[0].AsVector();
        return lagValue == Math.Truncate(lagValue) && lagValue > 0f && lagValue < values.Count ? MathBlockValue.Scalar(MathBlockStatistics.Autocorrelation(values, (int)lagValue)) : MathBlockValue.Invalid(MathBlockType.Scalar(), "The lag is outside the operation domain.");
    }, [ascending, MathBlockValue.Scalar(1f)], MathBlockValue.Scalar(1f), 3e-5f, 16);
}
