namespace Supprocom.MathBlocks;

/// <summary>Defines the Math Block Regression Case contract.</summary>
public sealed class MathBlockRegressionCase
{
    /// <summary>Defines one input and expected-result case for an operation with the default tolerance.</summary>
    public MathBlockRegressionCase(
        string name,
        IEnumerable<MathBlockValue> inputs,
        MathBlockValue expected)
        : this(name, inputs, expected, 1e-5f)
    {
    }

    /// <summary>Defines one input and expected-result case for an operation.</summary>
    public MathBlockRegressionCase(
        string name,
        IEnumerable<MathBlockValue> inputs,
        MathBlockValue expected,
        float tolerance)
    {
        Name = RequireText(name, nameof(name));
        ArgumentNullException.ThrowIfNull(inputs);
        Inputs = Array.AsReadOnly(MathBlockCollectionPrimitives.CopyEnumerable(inputs));
        Expected = expected;
        if (!Math.IsFinite(tolerance) || tolerance < 0f)
            throw new ArgumentOutOfRangeException(nameof(tolerance));
        Tolerance = tolerance;
    }

    /// <summary>Gets the name value.</summary>
    public string Name { get; }
    /// <summary>Gets the inputs value.</summary>
    public IReadOnlyList<MathBlockValue> Inputs { get; }
    /// <summary>Gets the expected value.</summary>
    public MathBlockValue Expected { get; }
    /// <summary>Gets the tolerance value.</summary>
    public float Tolerance { get; }

    private static string RequireText(string value, string parameterName) =>
        string.IsNullOrWhiteSpace(value)
            ? throw new ArgumentException("A nonempty value is required.", parameterName)
            : value.Trim();
}
