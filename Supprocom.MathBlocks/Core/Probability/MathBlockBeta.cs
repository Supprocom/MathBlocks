namespace Supprocom.MathBlocks;

// The regularized incomplete beta function I_x(a, b) at a fixed cost, one source for CoreCLR and the card.
//
// With F = x^a y^b / B(a, b), y = 1 - x and N = a + b, the substitution t / (1 - t) = x e^-v / y gives
// I_x(a, b) = F J, J = integral over v from 0 of exp(-g(v)), g(v) = a v + N ln(y + x e^-v), taken with twenty
// Gauss-Legendre points to the v where g reaches 17.
internal static unsafe class MathBlockBeta
{
    // The value at a fixed cost. The method's own largest relative error, without the rounding of floats, is 4e-8 for
    // a, b >= 0.5 and 1.6e-5 over a and b from 1e-6 to 300; at the mean of shapes as far apart as 1 and 1e-6 it is 2e-4.
    // Where the result is 1 minus the other side's value, it has only the digits which that difference leaves.
    // In floats the relative error is at most 1.4e-4 for shapes from 0.5 to 1,000,000, reached by results around 1e-33, and
    // 2e-2 with a shape near 1e-6 next to the upper end of x.
    public static float Regularized(float x, float a, float b)
    {
        if (x == 0.0f)
            return 0.0f;
        if (x == 1.0f)
            return 1.0f;
        // Outside the domain there is no value.
        // UGG override: UGG7001
        // Why: x is a probability and both shapes are positive.
        if (!(x > 0.0f && x < 1.0f && a > 0.0f && b > 0.0f))
            return System.BitConverter.Int32BitsToSingle(0x7fc00000);
        // Above the mean the other tail is the small one: I_x(a, b) = 1 - I_(1-x)(b, a). The smaller of x and y stays exact.
        bool exchanged = x > a / (a + b);
        float value = exchanged ? Tail(1.0f - x, x, b, a) : Tail(x, 1.0f - x, a, b);
        return exchanged ? 1.0f - value : value;
    }

    // I_x(a, b) for x at or below the mean, with y = 1 - x.
    private static float Tail(float x, float y, float a, float b)
    {
        // A shape below 1 is lifted by 1 for the Stirling form, through Gamma(a) = Gamma(a + 1) / a.
        // UGG override: UGG7001
        // Why: the Stirling correction of a real number is taken from 1 on.
        bool liftA = a < 1.0f;
        // UGG override: UGG7001
        // Why: as for a.
        bool liftB = b < 1.0f;
        float upperA = liftA ? a + 1.0f : a;
        float upperB = liftB ? b + 1.0f : b;
        float total = upperA + upperB;
        float excess = Excess(x, y, upperA, upperB);
        float ratioA = x * (total / upperA);
        float ratioB = y * (total / upperB);
        float gapA = excess / upperA;
        float gapB = -excess / upperB;
        // a ln(N x / A) + b ln(N y / B), where N x - A = excess: the linear parts cancel but for a lifted shape.
        float exponent = MathBlockStirling.Real(total) - MathBlockStirling.Real(upperA) - MathBlockStirling.Real(upperB)
            - a * MathBlockStirling.LogGap(gapA, ratioA) - b * MathBlockStirling.LogGap(gapB, ratioB)
            - (liftA ? gapA : 0.0f) - (liftB ? gapB : 0.0f);
        float scale = MathBlockProbabilityCalls.SquareRoot(upperA / total * upperB / 6.2831855f);
        // For a lifted a the factor a is left out: front is then F / a, which is the first term of the step below.
        float factorA = liftA ? total / upperA / (a + b) : 1.0f;
        float factorB = liftB ? b / (liftA ? a + b + 1.0f : a + b) * (total / upperB) : 1.0f;
        float front = scale * factorA * factorB * MathBlockProbabilityCalls.Exponential(exponent);

        // I_x(a, b) = x^a y^b / (a B(a, b)) + I_x(a + 1, b), so the integral is always taken with a >= 1.
        float add = liftA ? front : 0.0f;
        front = liftA ? front * x * (a + b) : front;

        float rise = -Excess(x, y, upperA, b);
        float sum = upperA + b;
        float slope = rise > 0.0f ? rise : 0.0f;
        float curve = sum * x * y;
        // UGG override: UGG7001
        // Why: 34 is twice the 17 at which the range ends.
        float end = 34.0f / (slope + MathBlockProbabilityCalls.SquareRoot(slope * slope + 34.0f * curve));
        // g is convex, so one Newton step puts the end beyond the true one. g'(v) = (a y - b x e^-v) / (y + x e^-v).
        float decay = MathBlockProbabilityCalls.Exponential(-end);
        float change = MathBlockStirling.ExponentialGap(-end) - end;
        end += (17.0f - Exponent(end, x, y, upperA, b, rise)) / ((rise - b * x * change) / (y + x * decay));

        System.ReadOnlySpan<float> points = stackalloc float[20]
        {
            0.00343570043f, 0.0180140361f, 0.0438827872f, 0.0804415122f, 0.12683405f, 0.181973159f, 0.2445665f,
            0.313146949f, 0.386107087f, 0.461736739f, 0.538263261f, 0.613892913f, 0.686853051f, 0.7554335f,
            0.818026841f, 0.873165965f, 0.919558465f, 0.956117213f, 0.981985986f, 0.996564329f
        };
        System.ReadOnlySpan<float> weights = stackalloc float[20]
        {
            0.0088070035f, 0.0203007143f, 0.0313360244f, 0.0416383706f, 0.0509650595f, 0.0590972677f, 0.0658443198f,
            0.0710480511f, 0.0745864958f, 0.0763766915f, 0.0763766915f, 0.0745864958f, 0.0710480511f, 0.0658443198f,
            0.0590972677f, 0.0509650595f, 0.0416383706f, 0.0313360244f, 0.0203007143f, 0.0088070035f
        };
        float integral = 0.0f;
        // UGG override: UGG7001
        // Why: the twenty points of the rule.
        for (int index = 0; index < 20; index++)
            integral += weights[index] * MathBlockProbabilityCalls.Exponential(-Exponent(end * points[index], x, y, upperA, b, rise));
        return add + front * (end * integral);
    }

    // (a + b) x - a = b x - a y, from the exact one of x and y, with the errors of the two products and of their sum.
    private static float Excess(float x, float y, float a, float b)
    {
        bool small = x <= y;
        float exact = small ? x : y;
        float first = a * exact;
        float second = b * exact;
        float sum = first + second;
        float added = sum - first;
        float error = (first - (sum - added)) + (second - added)
            + MathBlockBinomial.ProductError(a, exact, first) + MathBlockBinomial.ProductError(b, exact, second);
        return small ? (sum - a) + error : (b - sum) - error;
    }

    // g(v) = a v + (a + b) ln(y + x e^-v), with rise = g'(0) = a y - b x. The two large terms cancel near 0, so:
    // for x <= y, with u = -v and m = e^u - 1: g = rise v + (a + b) (x (e^u - 1 - u) - LogGap(x m));
    // for x > y, as g(v) = -b v + (a + b) ln(1 + y m) with m = e^v - 1: g = rise v + (a + b) (y (e^v - 1 - v) - LogGap(y m)).
    // Both lose at most one bit, as the factor in front is the smaller of x and y. Where y m is not small the second form
    // has no cancellation to avoid, and g is taken as it stands.
    private static float Exponent(float v, float x, float y, float a, float b, float rise)
    {
        float total = a + b;
        if (x <= y)
        {
            float gap = MathBlockStirling.ExponentialGap(-v);
            float z = x * (gap - v);
            return rise * v + total * (x * gap - MathBlockStirling.LogGap(z, y + x * MathBlockProbabilityCalls.Exponential(-v)));
        }

        float growth = MathBlockStirling.ExponentialGap(v);
        float product = y * (growth + v);
        // UGG override: UGG7001
        // Why: below 0.3 the logarithm's gap is taken from its series.
        if (product < 0.3f)
            return rise * v + total * (y * growth - MathBlockStirling.LogGap(product, 1.0f + product));
        return a * v + total * MathBlockProbabilityCalls.Logarithm(y + x * MathBlockProbabilityCalls.Exponential(-v));
    }
}
