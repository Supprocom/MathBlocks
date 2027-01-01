using System.Globalization;

namespace Supprocom.MathBlocks.Tests.PrecisionProof;

/// <summary>One row of the cost-matrix TSV: an operation, precision, route and input class, timed over a number of rows. The times are NaN when the combination was skipped or failed.</summary>
/// <param name="Operation">The operation identity.</param>
/// <param name="Precision">Single or Double.</param>
/// <param name="Route">The route name: coreclr, device or device-soft.</param>
/// <param name="ClassName">The input class.</param>
/// <param name="Rows">The number of rows per evaluation.</param>
/// <param name="BestMilliseconds">The fastest evaluation.</param>
/// <param name="MedianMilliseconds">The median evaluation.</param>
/// <param name="Target">The target: the CPU model for CoreCLR, the device name for the device routes.</param>
/// <param name="Candidate">The candidate label, ref for the shipped implementation.</param>
/// <param name="Timer">events when the device time came from CUDA events, wall when from a stopwatch, wall for CoreCLR.</param>
internal sealed record CostRow(
    string Operation,
    string Precision,
    string Route,
    string ClassName,
    int Rows,
    double BestMilliseconds,
    double MedianMilliseconds,
    string Target,
    string Candidate,
    string Timer)
{
    /// <summary>The header line of the cost-matrix file.</summary>
    internal const string Header = "op\tprecision\troute\tclass\trows\tbest_ms\tmedian_ms\tns_per_row\ttarget\tcandidate\ttimer";

    /// <summary>Gets the time per row of the fastest evaluation, in nanoseconds.</summary>
    internal double NanosecondsPerRow => BestMilliseconds * 1_000_000d / Rows;

    /// <summary>Renders the row as a TSV line.</summary>
    internal string Line() => string.Create(
        CultureInfo.InvariantCulture,
        $"{Operation}\t{Precision}\t{Route}\t{ClassName}\t{Rows}\t{BestMilliseconds:G6}\t{MedianMilliseconds:G6}\t{NanosecondsPerRow:G6}\t{Target}\t{Candidate}\t{Timer}");
}
