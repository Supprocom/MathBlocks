namespace Supprocom.MathBlocks;

public static partial class MathBlockScalar
{
    /// <summary>Computes the <c>scalar.hyperbolic-sine@1</c> mathematical operation.</summary>
    public static float HyperbolicSine(float value)
    {
        // Odd function: f(-0) = -0 and f(+0) = +0, as IEEE 754 gives it.
        if (value == 0f)
            return value;
        var positive = DeterministicExponential(value);
        var negative = DeterministicExponential(-value);
        var result = (positive - negative) / 2f;
        if (!float.IsInfinity(result))
            return result;
        // exp overflows above 88.72 while sinh is finite up to 89.415: where the formula overflowed, take (h / 2) * h with h = exp(|x| / 2).
        // The CUDA device kernel keeps a branchless select; on CoreCLR skipping the dead third call is bit-identical.
        // Beyond 89.415 the alternative overflows too and the row is invalid.
        var halfExponential = DeterministicExponential(Math.Abs(value) * 0.5f);
        var alternative = (halfExponential * 0.5f) * halfExponential;
        return Math.CopySign(alternative, value);
    }
}
