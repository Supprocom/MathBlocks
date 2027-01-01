namespace Supprocom.MathBlocks;

internal static partial class GeometryMathBlocks
{
    internal static readonly MathBlockFeature GeometryBarycentricCoordinatesV1 = new(
        "geometry.barycentric-coordinates@1", MathBlockCausalityInfo.NotSeries, MathBlockCudaFamily.Geometry, 0,
        () => CreateBarycentric());
    private static MathBlockType BarycentricType(IReadOnlyList<MathBlockType> types)
    {
        PointPairLengthType(types);
        return MathBlockType.Vector(length: 3);
    }

    private static MathBlockOperation CreateBarycentric() => MathBlockOperationFactory.Create("geometry.barycentric-coordinates", 2, BarycentricType, inputs => MathBlockSpanKernels.EvaluateValue("geometry.barycentric-coordinates@1", BarycentricType, inputs, MathBlockDomainOptions.Default), [Singleton(0.25f, 0.25f), MathBlockValue.PointSet(new MathBlockPointSet([new(0f, 0f), new(1f, 0f), new(0f, 1f)]))], MathBlockValue.Vector([0.5f, 0.25f, 0.25f]), performanceIterations: 8);
}
