using System.Globalization;

namespace Supprocom.MathBlocks.Tests.TwinProof;

/// <summary>
/// The expected row of a twin, from the contract of the row reference: the row is computed when every argument is finite and the source's result is finite, and its value is the
/// scalar operation's own; a row that is not computed holds the fill. The exact operations are also checked against plain IEEE arithmetic, which the scalar operation must equal.
/// </summary>
internal static class TwinOracle
{
    private static readonly Dictionary<string, MathBlockOperation> Operations = new(StringComparer.Ordinal);

    /// <summary>Returns whether the row is computed, and its value (zero when it is not).</summary>
    internal static bool Expected(TwinIdentity identity, double x, double y, out double value)
    {
        value = 0d;
        if (!double.IsFinite(x) || (identity.Arity == 2 && !double.IsFinite(y)))
            return false;
        var plain = Plain(identity, x, y);
        var computed = double.IsFinite(plain);
        var operation = Operation(identity);
        var inputs = new MathBlockValue[identity.Arity];
        inputs[0] = MathBlockValue.Scalar(x);
        if (identity.Arity == 2)
            inputs[1] = MathBlockValue.Scalar(y);
        var result = operation.Evaluate(inputs);
        if (result.IsValid != computed)
            throw new InvalidOperationException(string.Create(CultureInfo.InvariantCulture, $"{identity.Source}({x:R}, {y:R}): the scalar operation's validity differs from the finite plain result {plain:R}."));
        if (!computed)
            return false;
        value = result.AsScalar();
        return true;
    }

    /// <summary>Returns the plain IEEE (or Math) result of the source on two doubles; for natural-logarithm it is Math.Log, whose finiteness is the validity rule.</summary>
    internal static double Plain(TwinIdentity identity, double x, double y) =>
        identity.Source switch
        {
            "scalar.absolute" => Math.Abs(x),
            "scalar.add" => x + y,
            "scalar.subtract" => x - y,
            "scalar.divide" => x / y,
            "scalar.natural-logarithm" => Math.Log(x),
            "scalar.square" => x * x,
            "scalar.square-root" => Math.Sqrt(x),
            "scalar.multiply" => x * y,
            "scalar.minimum" => Math.Min(x, y),
            "scalar.maximum" => Math.Max(x, y),
            _ => throw new ArgumentOutOfRangeException(nameof(identity), identity.Source, "The source is not one of the ten.")
        };

    /// <summary>Gets whether the source's value is exactly the plain arithmetic of <see cref="Plain"/> in every bit (everything but the logarithm, whose library may differ in the last bit).</summary>
    internal static bool IsExact(TwinIdentity identity) => !string.Equals(identity.Source, "scalar.natural-logarithm", StringComparison.Ordinal);

    private static MathBlockOperation Operation(TwinIdentity identity)
    {
        if (!Operations.TryGetValue(identity.Source, out var operation))
        {
            operation = MathBlockCatalog.Standard.Get(identity.Source);
            Operations.Add(identity.Source, operation);
        }

        return operation;
    }
}
