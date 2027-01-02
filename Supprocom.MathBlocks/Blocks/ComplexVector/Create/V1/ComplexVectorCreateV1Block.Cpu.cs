
namespace Supprocom.MathBlocks;

internal static partial class MathBlockStructure
{
    /// <summary>Computes the <c>complex-vector.create@1</c> mathematical operation. Inputs whose lengths do not fit are an <see cref="ArgumentException"/>.</summary>
    public static Complex[] ComplexVector(IReadOnlyList<float> real, IReadOnlyList<float> imaginary)
    {
        ArgumentNullException.ThrowIfNull(imaginary);
        ArgumentNullException.ThrowIfNull(real);
        MathBlockGuard.RequireAtLeast(imaginary.Count, real.Count, nameof(imaginary));
        var result = new Complex[real.Count];
        for (var index = 0; index < result.Length; index++)
            result[index] = new Complex(real[index], imaginary[index]);
        return result;
    }
}
