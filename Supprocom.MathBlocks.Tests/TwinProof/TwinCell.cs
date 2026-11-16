namespace Supprocom.MathBlocks.Tests.TwinProof;

/// <summary>
/// One measurement of a timing table: an identity on one route, input class and size, with the time of the comparable 0.6.1-era operation on the same route and class, measured
/// in the same run. The ratios are filled in by <see cref="TwinBar.Annotate"/> once every class of the same identity, route and size has been measured.
/// </summary>
/// <param name="operation">The identity of the twin or sibling.</param>
/// <param name="route">The route: cpu-block, cpu-row or device.</param>
/// <param name="className">The input class name.</param>
/// <param name="parameter">The size label.</param>
/// <param name="width">The number of rows (calls for the per-row route).</param>
/// <param name="nanosecondsPerRow">The measured median time per row, or per call for the per-row route.</param>
/// <param name="referenceName">The identity of the comparable 0.6.1-era operation.</param>
/// <param name="referenceNanosecondsPerRow">The reference's time per row, or per call.</param>
internal sealed class TwinCell(
    string operation,
    string route,
    string className,
    string parameter,
    double width,
    double nanosecondsPerRow,
    string referenceName,
    double referenceNanosecondsPerRow)
{
    /// <summary>Gets the identity of the twin or sibling.</summary>
    internal string Operation { get; } = operation;

    /// <summary>Gets the route.</summary>
    internal string Counts { get; } = route;

    /// <summary>Gets the input class name.</summary>
    internal string ClassName { get; } = className;

    /// <summary>Gets the size label.</summary>
    internal string Parameter { get; } = parameter;

    /// <summary>Gets the number of rows.</summary>
    internal double Width { get; } = width;

    /// <summary>Gets the measured time per row.</summary>
    internal double NanosecondsPerRow { get; } = nanosecondsPerRow;

    /// <summary>Gets the identity of the reference.</summary>
    internal string ReferenceName { get; } = referenceName;

    /// <summary>Gets the reference time per row.</summary>
    internal double ReferenceNanosecondsPerRow { get; } = referenceNanosecondsPerRow;

    /// <summary>Gets or sets the median over the classes of this identity, route and size.</summary>
    internal double MedianNanosecondsPerRow { get; set; }

    /// <summary>Gets or sets the time relative to the median class.</summary>
    internal double MedianRatio { get; set; }

    /// <summary>Gets or sets the time relative to the reference.</summary>
    internal double ReferenceRatio { get; set; }

    /// <summary>Gets the key shared by the classes of one identity, route and size.</summary>
    internal string GroupKey => string.Concat(Operation, "|", Counts, "|", Parameter);

    /// <summary>Gets the key shared by the sizes of one identity, route and class.</summary>
    internal string SeriesKey => string.Concat(Operation, "|", Counts, "|", ClassName);
}
