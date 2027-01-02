using System.Globalization;
using static Supprocom.MathBlocks.Tests.MathBlockWindowM2TestSupport;
using static Supprocom.MathBlocks.Tests.MathBlockWindowTestSupport;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Verifies the kernel path of each window form allocates no managed memory per row: the bytes allocated by one Run grow
/// with the length by the output array alone. The direct lift, for contrast, allocates per row on the forms that build
/// arrays for each window, so the measurement can see an allocation.
/// </summary>
public sealed class MathBlockWindowKernelAllocationTests
{
    private const int Width = 8;
    private const int ShortRows = 4_096;
    private const int LongRows = 16_384;
    private const int Seed = 20_261_204;

    // The result is one float[] (4 bytes a row); the allowance doubles it to cover one more per-row array of 4 bytes
    // (a copy of the result or a validity array). Any per-row object or array is at least 24 bytes, so it cannot hide.
    private const int OutputBytesPerRow = 8;

    // Array headers, the type array of each Run and the size classes of the large-object heap.
    private const int SlackBytes = 2_048;

    // The lift builds at least one array of Width floats (32 bytes plus a header) for each row on these forms.
    private const int LiftBytesPerRow = 16;

    // The forms whose lift allocates per row by the plan: the logarithm array (geometric-mean) and the result vector
    // (standardize). root-mean-square and l2-norm reuse MathBlockWindowScratch.Products on their span paths.
    private static readonly string[] AllocatingLiftForms =
    [
        "vector.geometric-mean", "vector.standardize"
    ];

    // The forms whose direct lift reuses MathBlockWindowScratch.Products and allocates nothing per row beyond output.
    private static readonly string[] ZeroAllocationLiftForms =
    [
        "statistics.root-mean-square", "vector.l2-norm"
    ];

    /// <summary>Gets the kernel forms, and path.total-variation, whose rows come from a row path of their own.</summary>
    public static TheoryData<string> Forms =>
    [
        .. MathBlockWindowKernelTestSupport.AllKernelSources,
        "path.total-variation"
    ];

    /// <summary>
    /// Verifies the extra bytes a Run allocates for 4 times the rows are explained by the output array alone (a float
    /// per extra row), so nothing is allocated per row on the kernel path.
    /// </summary>
    /// <param name="source">The source identifier of the form.</param>
    [Theory]
    [MemberData(nameof(Forms))]
    public void KernelRunAllocatesNothingPerRowBeyondItsOutput(string source)
    {
        var form = Form(source);
        var bytes = MeasureGrowth(form, source);
        var allowed = (long)(LongRows - ShortRows) * OutputBytesPerRow + SlackBytes;
        Assert.True(
            bytes <= allowed,
            string.Create(
                CultureInfo.InvariantCulture,
                $"{source}: {bytes} extra bytes for {LongRows - ShortRows} extra rows ({(double)bytes / (LongRows - ShortRows):F1} per row); at most {allowed} ({OutputBytesPerRow} per row plus {SlackBytes}) is output."));
    }

    /// <summary>
    /// Verifies the direct lift allocates per row on the forms that build arrays for each window, which shows the
    /// measurement sees per-row allocation.
    /// </summary>
    [Fact]
    public void DirectLiftAllocatesPerRowOnTheArrayBuildingForms()
    {
        var failures = new List<string>();
        var required = (long)(LongRows - ShortRows) * LiftBytesPerRow;
        foreach (var source in AllocatingLiftForms)
        {
            var bytes = MeasureGrowth(DirectForm(source), source);
            if (bytes < required)
            {
                failures.Add(string.Create(
                    CultureInfo.InvariantCulture,
                    $"{source}: the lift allocated {bytes} extra bytes for {LongRows - ShortRows} extra rows, expected at least {required}"));
            }
        }
        var allowed = (long)(LongRows - ShortRows) * OutputBytesPerRow + SlackBytes;
        foreach (var source in ZeroAllocationLiftForms)
        {
            var bytes = MeasureGrowth(DirectForm(source), source);
            if (bytes > allowed)
            {
                failures.Add(string.Create(
                    CultureInfo.InvariantCulture,
                    $"{source}: the lift allocated {bytes} extra bytes for {LongRows - ShortRows} extra rows, expected at most {allowed}"));
            }
        }
        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures));
    }

    // The difference between the bytes one Run allocates on this thread for LongRows and for ShortRows rows, each the
    // smallest of three Runs after a warm-up Run that has sized the thread-static scratch and compiled the code.
    private static long MeasureGrowth(MathBlockOperation form, string source)
    {
        var shortInputs = FormInputs(CreateSourceInputs(source, ShortRows, Width, Seed), Width, Fill(source));
        var longInputs = FormInputs(CreateSourceInputs(source, LongRows, Width, Seed + 1), Width, Fill(source));
        Run(form, longInputs);
        Run(form, shortInputs);
        return Allocated(form, longInputs) - Allocated(form, shortInputs);
    }

    private static MathBlockValue Fill(string source)
    {
        var inputs = CreateSourceInputs(source, 8, Width, Seed);
        var unit = Form(source).ResolveOutputType(
            [.. inputs.Select(input => input.Type), MathBlockType.Scalar(), MathBlockType.Scalar()]).Unit;
        return MathBlockValue.Scalar(-98_765.25f, unit);
    }

    private static long Allocated(MathBlockOperation form, MathBlockValue[] inputs)
    {
        var smallest = long.MaxValue;
        for (var round = 0; round < 3; round++)
        {
            var before = GC.GetAllocatedBytesForCurrentThread();
            Run(form, inputs);
            smallest = Math.Min(smallest, GC.GetAllocatedBytesForCurrentThread() - before);
        }
        return smallest;
    }

    private static void Run(MathBlockOperation form, MathBlockValue[] inputs)
    {
        var result = form.Evaluate(inputs);
        if (!result.IsValid)
            throw new InvalidOperationException("Whole output invalid: " + result.InvalidReason);
    }
}
