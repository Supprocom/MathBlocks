using System.Globalization;

namespace Supprocom.MathBlocks.Tests.Proof;

/// <summary>
/// The speed proof of the six sequence operations on CoreCLR over 100,000 rows: every input class (including the spoof market columns) against three counts classes (all
/// contiguous, a gap every 10 rows, series starts every 1000 rows) across the configured parameter range, in nanoseconds per row.
/// A -valid sibling is timed on the Typical, Mixed, Invalid and AllFalse classes only. The numbers go to l3-timing-&lt;group&gt;.tsv. Each cell is the median of 15 timed evaluations
/// (see <see cref="ProofTiming"/> for the evaluations that count).
/// </summary>
[Collection("SerialTiming")]
public sealed class SequenceTimingTests
{
    private const int Rows = 100_000;
    private const int GapPeriod = 10;
    private const int SeriesPeriod = 1000;

    // The number of timed evaluations behind every cell (after one warm-up).
    private const int Samples = 15;
    private const int TierPromotionCalls = 40;
    private const int TierPromotionRounds = 2;
    private const int TierPromotionMilliseconds = 250;
    private const int WarmUpRows = 256;
    private const string SumOverOffsets = "sum-over-offsets";
    private const string MixedClass = nameof(ProofClass.Mixed);

    private static readonly Type VectorMathType =
        typeof(MathBlockCatalog).Assembly.GetType("Supprocom.MathBlocks.MathBlockVectorMath", throwOnError: true)!;

    private static readonly string[] SiblingClasses = [nameof(ProofClass.Typical), nameof(ProofClass.Mixed), nameof(ProofClass.Invalid), nameof(ProofClass.AllFalse)];

    /// <summary>Times lead and lag against vector.gather@1 and checks bars (i), (iii) and (iv).</summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void LeadAndLagAreConsistentlyFastAndWithinTwiceGather() => Measure("shift", ["lead", SequenceOps.Lag], SequenceOps.ShiftTiming);

    /// <summary>Times first-true-offset against sequence.rolling-sum@1 and checks bars (iii) and (iv), with the full-scan bound in place of bar (i).</summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void FirstTrueOffsetIsWithinAQuarterOfItsFullScanAndTwiceRollingSum() => Measure("first-true", [SequenceOps.FirstTrue], SequenceOps.SpanTiming);

    /// <summary>Times sum-over-offsets and maximum-over-offsets against sequence.rolling-sum@1 and sequence.rolling-maximum@1 and checks bars (i), (iii) and (iv).</summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void SumAndMaximumOverOffsetsAreConsistentlyFastAndWithinTwiceRolling() => Measure("offsets", ["sum-over-offsets", "maximum-over-offsets"], SequenceOps.SpanTiming);

    /// <summary>Times the prefix difference against vector.cumulative-sum@1 and checks bars (i), (iii) and (iv).</summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void PrefixDifferenceIsConsistentlyFastAndWithinTwiceCumulativeSum() => Measure("prefix", ["prefix-difference-over-offsets"], SequenceOps.SpanTiming);

    private static void Measure(string table, string[] names, ProofParameter[] parameters)
    {
        var firstTrue = Array.IndexOf(names, SequenceOps.FirstTrue) >= 0;
        var sets = ProofSets.ForSequences(Rows, includeSpoof: true, includeAllFalse: firstTrue);
        var counts = new MathBlockValue[ProofCounts.TimingKinds];
        for (var kind = 0; kind < counts.Length; kind++)
            counts[kind] = MathBlockValue.Vector(ProofCounts.Build(kind, Rows, GapPeriod, SeriesPeriod));
        WarmUpOperations(names, parameters, firstTrue);
        var cells = new List<ProofCell>();
        var bands = new System.Text.StringBuilder("operation\tclass\tcounts\tparameter\trows_decided_by_prefix_sums\trows_in_the_band_added_in_order\n");
        for (var nameIndex = 0; nameIndex < names.Length; nameIndex++)
        {
            for (var sibling = 0; sibling < 2; sibling++)
                MeasureOperation(names[nameIndex], sibling == 1, sets, counts, parameters, cells, bands);
        }

        ProofBar.Annotate(cells);
        _ = ProofReport.WriteText(string.Concat("l3-timing-", table, ".tsv"), ProofBar.Render(cells, Samples));
        if (string.Equals(table, "offsets", StringComparison.Ordinal))
            _ = ProofReport.WriteText("l3-band-offsets.tsv", bands.ToString());
        // Every bar is evaluated, and the test fails once with the failures of all of them.
        List<(string Bar, List<string> Failures)> bars =
        [
            (ProofBar.WorstClassBar, ProofBar.CollectWorstClassWithinTwiceMedian(cells, cell => !cell.Operation.Contains(SequenceOps.FirstTrue, StringComparison.Ordinal) && !IsMixedSumValid(cell))),
            (ProofBar.GrowthBar, ProofBar.CollectLinearGrowth(cells)),
            (ProofBar.ReferenceBar, ProofBar.CollectMedianClassWithinTwiceReference(cells, cell => !IsWideFixedOrderSum(cell)))
        ];
        if (cells.Exists(cell => cell.SameClassReferenceNanosecondsPerRow > 0f))
            bars.Add((ProofBar.SameClassBar, ProofBar.CollectWithinTwiceSameClassReference(cells)));
        if (firstTrue)
        {
            bars.Add((ProofBar.FullScanBar, ProofBar.CollectWithinFullScan(cells, _ => true)));
            _ = ProofReport.WriteText("l3-fullscan-cells.tsv", ProofBar.FullScanCellsOverTheLimit(cells, _ => true));
        }
        ProofBar.FailAll(bars);
    }

    // Every cell is the median of Samples timed evaluations, timed back to back with its comparison cells: first its reference (the baseline operation), then, for first-true-offset,
    // the all-false full scan at the same counts class and parameter, then the cell itself, so that the three see the same load. One measurement per cell is the result.
    private static void MeasureOperation(
        string name,
        bool sibling,
        ProofSet[] sets,
        MathBlockValue[] counts,
        ProofParameter[] parameters,
        List<ProofCell> cells,
        System.Text.StringBuilder bands)
    {
        var operation = SequenceOps.Operation(name, sibling);
        var typical = sets[0].First;
        var firstTrue = string.Equals(name, SequenceOps.FirstTrue, StringComparison.Ordinal);
        var allFalse = Array.Find(sets, set => string.Equals(set.Name, ProofBar.AllFalse, StringComparison.Ordinal));
        for (var setIndex = 0; setIndex < sets.Length; setIndex++)
        {
            var set = sets[setIndex];
            if (sibling && Array.IndexOf(SiblingClasses, set.Name) < 0)
                continue;
            var series = MathBlockValue.Vector(SequenceOps.Series(name, set));
            var availability = MathBlockValue.BooleanVector(set.Available);
            var scanSeries = firstTrue && allFalse is not null ? MathBlockValue.Vector(SequenceOps.Series(name, allFalse)) : series;
            var scanAvailability = firstTrue && allFalse is not null ? MathBlockValue.BooleanVector(allFalse.Available) : availability;
            var scanned = firstTrue && allFalse is not null && !ReferenceEquals(set, allFalse);
            for (var kind = 0; kind < counts.Length; kind++)
            {
                for (var parameterIndex = 0; parameterIndex < parameters.Length; parameterIndex++)
                {
                    var parameter = parameters[parameterIndex];
                    var inputs = SequenceOps.Inputs(name, sibling, series, availability, counts[kind], parameter.First, parameter.Second);
                    var reference = SequenceReference.Measure(name, parameter, typical, Samples);
                    var scan = 0f;
                    if (scanned)
                        scan = TimeOperation(operation, SequenceOps.Inputs(name, sibling, scanSeries, scanAvailability, counts[kind], parameter.First, parameter.Second), set.Name, kind, parameter);
                    var sameClass = sibling && string.Equals(name, SumOverOffsets, StringComparison.Ordinal) && string.Equals(set.Name, MixedClass, StringComparison.Ordinal)
                        ? SequenceReference.Measure(name, parameter, set.First, Samples)
                        : 0f;
                    var nanoseconds = TimeOperation(operation, inputs, set.Name, kind, parameter);
                    if (sibling && string.Equals(name, "sum-over-offsets", StringComparison.Ordinal))
                        RecordBand(bands, operation, inputs, set.Name, ProofCounts.Name(kind, GapPeriod, SeriesPeriod), parameter.Label);
                    cells.Add(new ProofCell(operation.Identifier, set.Name, ProofCounts.Name(kind, GapPeriod, SeriesPeriod), parameter.Label, parameter.Width, nanoseconds, reference, 0f) { FullScanNanosecondsPerRow = scan, SameClassReferenceNanosecondsPerRow = sameClass });
                }
            }
        }
    }

    // sum-over-offsets-valid on the Mixed class (values near the largest double, whose running sums can overflow) is judged against the rolling sum timed on the same data, and is not
    // part of bar (i).
    private static bool IsMixedSumValid(ProofCell cell) =>
        string.Equals(cell.ClassName, MixedClass, StringComparison.Ordinal) && cell.Operation.EndsWith(string.Concat(SumOverOffsets, "-valid"), StringComparison.Ordinal);

    // sum-over-offsets on a span wider than SequenceOps.FixedOrderSumSpanLimit is timed and written to the table, and bar (iii) holds its growth to a line, but it is not held to
    // twice the rolling sum: the order of its additions is its definition, and the rolling sum does not keep one. Its -valid sibling is held to the bar at every width.
    private static bool IsWideFixedOrderSum(ProofCell cell) =>
        cell.Width > SequenceOps.FixedOrderSumSpanLimit && cell.Operation.EndsWith(SumOverOffsets, StringComparison.Ordinal);

    private static float TimeOperation(MathBlockOperation operation, MathBlockValue[] inputs, string className, int kind, ProofParameter parameter)
    {
        var valid = false;
        var nanoseconds = ProofTiming.NanosecondsPerRow(
            () =>
            {
                valid = operation.Evaluate(inputs).IsValid;
            },
            Rows,
            Samples);
        Assert.True(valid, string.Create(CultureInfo.InvariantCulture, $"{operation.Identity} class {className} counts {kind} parameter {parameter.Label} was invalid as a whole."));
        return nanoseconds;
    }

    private static void WarmUpOperations(string[] names, ProofParameter[] parameters, bool firstTrue)
    {
        var warmSets = ProofSets.ForSequences(WarmUpRows, includeSpoof: false, includeAllFalse: firstTrue);
        var warmCounts = MathBlockValue.Vector(ProofCounts.Build(0, WarmUpRows, GapPeriod, SeriesPeriod));
        var warmTypical = warmSets[0].First;
        var warmAvailability = MathBlockValue.BooleanVector(warmSets[0].Available);
        ProofParameter[] sampleParameters = [parameters[0], parameters[^1]];
        var calls = new List<Action>();
        for (var nameIndex = 0; nameIndex < names.Length; nameIndex++)
        {
            var name = names[nameIndex];
            var series = MathBlockValue.Vector(SequenceOps.Series(name, warmSets[0]));
            for (var sibling = 0; sibling < 2; sibling++)
            {
                var operation = SequenceOps.Operation(name, sibling == 1);
                for (var parameterIndex = 0; parameterIndex < sampleParameters.Length; parameterIndex++)
                {
                    var parameter = sampleParameters[parameterIndex];
                    var inputs = SequenceOps.Inputs(name, sibling == 1, series, warmAvailability, warmCounts, parameter.First, parameter.Second);
                    calls.Add(() => _ = operation.Evaluate(inputs));
                }
            }

            calls.Add(ReferenceWarmUpAction(name, sampleParameters[0], warmTypical));
        }

        for (var round = 0; round < TierPromotionRounds; round++)
        {
            for (var call = 0; call < TierPromotionCalls; call++)
            {
                for (var index = 0; index < calls.Count; index++)
                    calls[index]();
            }

            Thread.Sleep(TierPromotionMilliseconds);
        }
    }

    private static Action ReferenceWarmUpAction(string name, ProofParameter parameter, float[] typical)
    {
        var series = MathBlockValue.Vector(typical);
        MathBlockOperation operation;
        MathBlockValue[] inputs;
        switch (name)
        {
            case "lead":
            case SequenceOps.Lag:
                operation = MathBlockCatalog.Standard.Get("vector.gather");
                var shift = string.Equals(name, SequenceOps.Lag, StringComparison.Ordinal) ? -(int)parameter.First : (int)parameter.First;
                var indices = new float[typical.Length];
                for (var row = 0; row < typical.Length; row++)
                    indices[row] = Math.Clamp(row + shift, 0, typical.Length - 1);
                inputs = [series, MathBlockValue.Vector(indices)];
                break;
            case "maximum-over-offsets":
                operation = MathBlockCatalog.Standard.Get("sequence.rolling-maximum");
                inputs = [series, MathBlockValue.Scalar(parameter.Width)];
                break;
            case "prefix-difference-over-offsets":
                operation = MathBlockCatalog.Standard.Get("vector.cumulative-sum");
                inputs = [series];
                break;
            default:
                operation = MathBlockCatalog.Standard.Get("sequence.rolling-sum");
                inputs = [series, MathBlockValue.Scalar(parameter.Width)];
                break;
        }

        return () => _ = operation.Evaluate(inputs);
    }

    // One extra, untimed evaluation: how many rows the prefix sums decided and how many fell in the thin band and were added in order.
    private static void RecordBand(System.Text.StringBuilder bands, MathBlockOperation operation, MathBlockValue[] inputs, string className, string counts, string parameter)
    {
        var decidedBefore = ReadCounter("OverflowDecidedRows");
        var bandBefore = ReadCounter("OverflowBandRows");
        _ = operation.Evaluate(inputs);
        bands.Append(string.Create(CultureInfo.InvariantCulture, $"{operation.Identifier}\t{className}\t{counts}\t{parameter}\t{ReadCounter("OverflowDecidedRows") - decidedBefore}\t{ReadCounter("OverflowBandRows") - bandBefore}\n"));
    }

    private static long ReadCounter(string name) =>
        (long)VectorMathType.GetField(name, System.Reflection.BindingFlags.NonPublic | System.Reflection.BindingFlags.Static)!.GetValue(null)!;
}
