using System.Globalization;

namespace Supprocom.MathBlocks;

/// <summary>Describes which input rows an operation's output reads.</summary>
public sealed class MathBlockCausalityInfo
{
    private MathBlockCausalityInfo(MathBlockCausality kind, int? widthInputIndex)
    {
        Kind = kind;
        WidthInputIndex = widthInputIndex;
    }

    /// <summary>Gets the label for an operation whose output row t reads input row t only.</summary>
    public static MathBlockCausalityInfo Pointwise { get; } = new(MathBlockCausality.Pointwise, null);
    /// <summary>Gets the label for an operation whose output row t reads input rows 0 through t.</summary>
    public static MathBlockCausalityInfo Expanding { get; } = new(MathBlockCausality.Expanding, null);
    /// <summary>Gets the label for an operation whose output can read every input row.</summary>
    public static MathBlockCausalityInfo WholeSeries { get; } = new(MathBlockCausality.WholeSeries, null);
    /// <summary>Gets the label for an operation whose output row t reads input rows after t.</summary>
    public static MathBlockCausalityInfo Forward { get; } = new(MathBlockCausality.Forward, null);
    /// <summary>Gets the label for an operation that has no vector-kind input.</summary>
    public static MathBlockCausalityInfo NotSeries { get; } = new(MathBlockCausality.NotSeries, null);

    /// <summary>Gets the kind value.</summary>
    public MathBlockCausality Kind { get; }

    /// <summary>
    /// Gets the index of the scalar input that holds the window width w of a Trailing operation or the lag k of a Lagged
    /// one; null for every other kind.
    /// </summary>
    public int? WidthInputIndex { get; }

    /// <summary>Creates the label for an operation whose output row t reads input rows t - w + 1 through t.</summary>
    /// <param name="widthInputIndex">The index of the scalar input that holds the window width w.</param>
    public static MathBlockCausalityInfo Trailing(int widthInputIndex)
    {
        ArgumentOutOfRangeException.ThrowIfNegative(widthInputIndex);
        return new MathBlockCausalityInfo(MathBlockCausality.Trailing, widthInputIndex);
    }

    /// <summary>Creates the label for an operation whose output row t reads input rows t - k through t.</summary>
    /// <param name="lagInputIndex">The index of the scalar input that holds the lag k.</param>
    public static MathBlockCausalityInfo Lagged(int lagInputIndex)
    {
        ArgumentOutOfRangeException.ThrowIfNegative(lagInputIndex);
        return new MathBlockCausalityInfo(MathBlockCausality.Lagged, lagInputIndex);
    }

    /// <summary>Gets the number of leading input rows that have no complete window or no row k before them.</summary>
    /// <remarks>
    /// A Trailing operation has width - 1 warm-up rows and a Lagged one has k; every other kind has none. An operation that
    /// omits its warm-up rows, such as <c>sequence.rolling-maximum@1</c> or <c>sequence.difference@1</c>, returns n - WarmUpRows(width) rows, so its output row j
    /// is input row j + WarmUpRows(width). An operation that returns n rows writes its warm-up rows in place.
    /// </remarks>
    /// <param name="width">The window width w of a Trailing operation, or the lag k of a Lagged one.</param>
    public int WarmUpRows(int width)
    {
        ArgumentOutOfRangeException.ThrowIfNegativeOrZero(width);
        return Kind switch
        {
            MathBlockCausality.Trailing => width - 1,
            MathBlockCausality.Lagged => width,
            _ => 0
        };
    }

    /// <summary>Returns the kind name, followed by <c>:</c> and the input index for a Trailing or Lagged label.</summary>
    public override string ToString() =>
        WidthInputIndex is { } index
            ? string.Create(CultureInfo.InvariantCulture, $"{Kind}:{index}")
            : Kind.ToString();

    // The higher the number, the less a program with an operation of this kind promises about the rows it reads. The public
    // values of the kinds are not in this order. NotSeries has no rows and no place in it.
    internal static int Weakness(MathBlockCausality kind) => kind switch
    {
        MathBlockCausality.Pointwise => 0,
        MathBlockCausality.Lagged => 1,
        MathBlockCausality.Trailing => 2,
        MathBlockCausality.Expanding => 3,
        MathBlockCausality.WholeSeries => 4,
        _ => 5
    };
}
