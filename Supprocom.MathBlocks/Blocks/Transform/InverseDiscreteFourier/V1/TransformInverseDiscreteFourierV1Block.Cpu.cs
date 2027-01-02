
namespace Supprocom.MathBlocks;

internal static partial class MathBlockPath
{
    /// <summary>Computes the <c>transform.inverse-discrete-fourier@1</c> mathematical operation.</summary>
    public static Complex[] InverseDiscreteFourierTransform(IReadOnlyList<Complex> values)
    {
        ArgumentNullException.ThrowIfNull(values);
        var result = new Complex[values.Count];
        for (var index = 0; index < values.Count; index++)
        {
            var sum = new Complex(0f, 0f);
            for (var frequency = 0; frequency < values.Count; frequency++)
            {
                var angle = 2f * Math.PI * frequency * index / values.Count;
                sum = MathBlockComplex.Add(sum, MathBlockComplex.Multiply(values[frequency], MathBlockComplex.FromPolar(1f, angle)));
            }

            result[index] = MathBlockComplex.Divide(sum, new Complex(values.Count, 0f));
        }

        return result;
    }
}
