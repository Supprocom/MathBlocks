namespace Supprocom.MathBlocks;

// The kernel of window.vector.geometric-mean: the same per-element natural logarithm into a reused buffer, then
// Exponential of the mean of the logarithms, as MathBlockVectorMath.GeometricMean does. NaturalLogarithm gives
// -infinity for 0 and NaN for a negative value (ScalarMathBlocks.cs, DeterministicNaturalLogarithm); it does not
// throw, so no row is turned invalid by an exception and the row rule alone decides validity.
internal sealed class MathBlockWindowGeometricMeanKernel : MathBlockWindowSliceKernel
{
    [ThreadStatic]
    private static float[]? logarithms;

    protected override float Evaluate(ReadOnlySpan<float> window)
    {
        var buffer = MathBlockWindowScratch.Exact(ref logarithms, window.Length);
        for (var index = 0; index < window.Length; index++)
            buffer[index] = MathBlockScalar.NaturalLogarithm(window[index]);
        return MathBlockScalar.Exponential(MathBlockVectorMath.MeanSpan(buffer));
    }
}
