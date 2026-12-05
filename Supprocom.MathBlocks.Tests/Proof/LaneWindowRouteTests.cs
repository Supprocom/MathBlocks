using System.Globalization;
using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests.Proof;

/// <summary>
/// The device proof of the window forms on PatternResearcher's lane route: a grid of L lanes (default 114), each lane a 128-thread block that dispatches a window form on its own whole column
/// (the harness of LaneRouteParityTests and LaneRouteCostTests: VectorBlockDevice, VectorBlockRun and LaneGrid). The operands are (x, width, fill); window.vector.quantile@1 takes (x, q, width, fill),
/// the probability between the series and the width (MathBlocksWindowBatch.Evaluate), and runs at q = 0.25 and 0.75. The fill is 0, the grammar's zero fill slot (VectorBlockCalls.Fill), and the parity
/// also runs the fill NaN (an invalid scalar). Parity and causality dispatch the form and then its validity sibling (window-valid.*), as the vector proof's window calls do.
/// The matrix comes from the environment, and a malformed value fails the test (it never skips):
/// <c>MATHBLOCKS_WINDOW_FORMS</c> (identities, default the 29 forms), <c>MATHBLOCKS_WINDOW_WIDTHS</c> (3,12,30,90,168), <c>MATHBLOCKS_LANE_GRID</c> (114), <c>MATHBLOCKS_WINDOW_CLASSES</c> (bars (i) and (ii); default the
/// classes of the vector lane cost test), <c>MATHBLOCKS_WINDOW_ROWS</c> (the bar (iii) pair, 262144,1048576), <c>MATHBLOCKS_WINDOW_COST_TSV</c> (the report path prefix) and <c>MATHBLOCKS_WINDOW_SHARD</c> ("k/n", forms
/// split across runs, 1/1). The report files are the prefix plus .cost.tsv and .growth.tsv.
/// </summary>
#pragma warning disable MA0051
public sealed class LaneWindowRouteTests
{
    private const string FormsVariable = "MATHBLOCKS_WINDOW_FORMS";
    private const string WidthsVariable = "MATHBLOCKS_WINDOW_WIDTHS";
    private const string GridVariable = "MATHBLOCKS_LANE_GRID";
    private const string ClassesVariable = "MATHBLOCKS_WINDOW_CLASSES";
    private const string RowsVariable = "MATHBLOCKS_WINDOW_ROWS";
    private const string TsvVariable = "MATHBLOCKS_WINDOW_COST_TSV";
    private const string ShardVariable = "MATHBLOCKS_WINDOW_SHARD";
    private const string QuantileIdentity = "window.vector.quantile@1";
    private const string ColumnSource = "vector.add@1";
    private const int BlockSize = 128;
    private const int LongRows = 3000;
    private const float CostLimit = 2f;
    private const float GrowthLimit = 5f;
    private const string RowAuthority = "row authority";

    // The host cap of the test process is 4 GB RSS. The harness keeps a host copy of every lane's arena (payloads and window scratch), so the lanes of one cell are sized before they are built.
    private const long HostBudgetBytes = 2_500_000_000L;
    private const double GigaByte = 1_000_000_000d;

    private static readonly System.Collections.Concurrent.ConcurrentDictionary<string, (long Scratch, long Total)> LaneBytesCache = new(StringComparer.Ordinal);

    // PR device-route window forms: flat150 run specification included list (27) united with PR's default catalog walk (+ window.statistics.pseudomedian, window.vector.rank), 5 Dec 2026
    private static readonly string[] AllForms =
    [
        "window.information.binary-shannon-entropy@1", "window.information.gini-impurity@1", "window.information.shannon-entropy@1",
        "window.path.maximum-decline@1", "window.path.maximum-relative-decline@1", "window.path.total-variation@1", "window.path.turning-point-count@1", "window.path.zero-crossing-count@1",
        "window.statistics.interquartile-range@1", "window.statistics.median-absolute-deviation@1", "window.statistics.population-excess-kurtosis@1", "window.statistics.population-skewness@1",
        "window.statistics.population-standard-deviation@1", "window.statistics.pseudomedian@1", "window.statistics.root-mean-square@1", "window.statistics.sample-standard-deviation@1",
        "window.vector.arg-maximum@1", "window.vector.arg-minimum@1", "window.vector.geometric-mean@1", "window.vector.l1-norm@1", "window.vector.l2-norm@1", "window.vector.maximum@1",
        "window.vector.mean@1", "window.vector.median@1", "window.vector.minimum@1", "window.vector.quantile@1", "window.vector.rank@1", "window.vector.standardize@1", "window.vector.sum@1"
    ];

    private static readonly int[] DefaultWidths = [3, 12, 30, 90, 168];
    private static readonly int[] DefaultRows = [262_144, 1_048_576];
    private static readonly float[] Probabilities = [0.25f, 0.75f];
    private static readonly float[] ParityFills = [VectorBlockCalls.Fill, float.NaN];
    private static readonly string[] ParityClassNames = [.. ProductRouteBlocks.ParityClasses, ProductRouteBlocks.Spoof];
    private static readonly string[] CausalClasses = [ProductRouteBlocks.Typical, ProductRouteBlocks.Spoof];
    private static readonly float[] CutFractions = [0.1f, 0.4f, 0.7f, 0.95f];
    private static readonly float[] BadValues = [float.NaN, float.PositiveInfinity];

    /// <summary>
    /// Verifies bit parity, in values and validity, between CoreCLR and the lane route for every window form, width, input class and fill. Each lane has its own column and its own row count
    /// (1, w-1, w, w+1 and about 3,000 rows, rotated over the lanes), and the raw class writes a NaN or an infinity into a valid slot at the first, middle or last row. A zero-row operand is
    /// taken out of the grid: the device planner refuses it ("row authority", RequireInputShapeRows) and the test pins that refusal as LaneRouteAZeroRowOperandIsRefusedByTheDevicePlannerWhileCoreCLRAcceptsIt
    /// pins D1 for concatenate and slice; a form the planner accepts at zero rows is compared strictly.
    /// </summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void LaneWindowRouteMatchesCoreCLR()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var matrix = Matrix.Load();
        var classNames = new List<string>(ParityClassNames) { "Raw" };
        var cellCount = matrix.Forms.Length * matrix.Widths.Length * (classNames.Count * ParityFills.Length + 1);
        Say(matrix.Describe("parity", string.Join(',', classNames), "-", cellCount));
        var failures = new List<string>();
        var pinned = 0;
        var compared = 0;
        using var device = new VectorBlockDevice();
        for (var formIndex = 0; formIndex < matrix.Forms.Length; formIndex++)
        {
            for (var widthIndex = 0; widthIndex < matrix.Widths.Length; widthIndex++)
            {
                var form = matrix.Forms[formIndex];
                var width = matrix.Widths[widthIndex];
                pinned += ZeroRows(device, form, width, failures);
                compared++;
                for (var classIndex = 0; classIndex < classNames.Count; classIndex++)
                {
                    for (var fillIndex = 0; fillIndex < ParityFills.Length; fillIndex++)
                    {
                        CompareCell(device, matrix.Lanes, form, width, classNames[classIndex], ParityFills[fillIndex], (formIndex * 31) + (widthIndex * 7) + classIndex + fillIndex, failures);
                        compared++;
                    }
                }
            }
        }

        Say(string.Create(CultureInfo.InvariantCulture, $"Lane window route parity: {compared} cells compared, {pinned} zero-row cells refused by the device planner as pinned (D1, row authority), {failures.Count} mismatches"));
        ProofBar.Fail("Lane window route parity", failures);
    }

    /// <summary>
    /// Verifies that a window result row depends only on rows up to itself: per form and width (Typical and Spoof), lanes of about 3,000 rows are evaluated on the device, then every row after a cut
    /// row t is replaced by seeded different values and the lanes are evaluated again. Every output row up to t, value bits and the validity sibling's flag, must be identical.
    /// </summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void LaneWindowRouteIsCausal()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var matrix = Matrix.Load();
        var cellCount = matrix.Forms.Length * matrix.Widths.Length * CausalClasses.Length;
        Say(matrix.Describe("causal", string.Join(',', CausalClasses), "-", cellCount));
        var failures = new List<string>();
        using var device = new VectorBlockDevice();
        var cell = 0;
        for (var formIndex = 0; formIndex < matrix.Forms.Length; formIndex++)
        {
            for (var widthIndex = 0; widthIndex < matrix.Widths.Length; widthIndex++)
            {
                for (var classIndex = 0; classIndex < CausalClasses.Length; classIndex++)
                {
                    CheckCausal(device, matrix.Lanes, matrix.Forms[formIndex], matrix.Widths[widthIndex], CausalClasses[classIndex], cell++, failures);
                }
            }
        }

        Say(string.Create(CultureInfo.InvariantCulture, $"Lane window route causality: {cell} cells checked, {failures.Count} violations"));
        ProofBar.Fail("Lane window route causality", failures);
    }

    /// <summary>
    /// Verifies bars (i) and (ii) on the window lane route: at L lanes and the first MATHBLOCKS_WINDOW_ROWS value, per form and width, no input class costs more than twice the Typical class (Mixed is
    /// bar (ii)). The time is the whole grid's median of seven launches after a warm-up launch (CUDA events), divided by the rows of one lane.
    /// </summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    [Trait("Category", "Performance")]
    public void LaneWindowRouteEveryClassCostsAtMostTwiceTypical()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var matrix = Matrix.Load();
        var rows = matrix.Rows[0];
        var cellCount = matrix.Forms.Length * matrix.Widths.Length * matrix.Classes.Length;
        Say(matrix.Describe("cost, bars (i) and (ii)", string.Join(',', matrix.Classes), rows.ToString(CultureInfo.InvariantCulture), cellCount));
        var table = new List<string> { "form\twidth\tclass\trows\tlanes\tns_per_row\tratio_to_typical\tscratch_bytes\tnote" };
        var failures = new List<string>();
        var hasTypical = Array.IndexOf(matrix.Classes, ProductRouteBlocks.Typical) >= 0;
        if (!hasTypical)
            failures.Add(ClassesVariable + " has no Typical class, which every ratio is taken against");
        using var device = new VectorBlockDevice();
        for (var formIndex = 0; formIndex < matrix.Forms.Length; formIndex++)
        {
            for (var widthIndex = 0; widthIndex < matrix.Widths.Length; widthIndex++)
            {
                var form = matrix.Forms[formIndex];
                var width = matrix.Widths[widthIndex];
                var lanes = FitEqualLanes(matrix.Lanes, form, width, rows, out var scratch, out var fullScratch);
                var note = ReductionNote(matrix.Lanes, lanes, fullScratch);
                Say(string.Create(CultureInfo.InvariantCulture, $"cell {form.Label} width {width}: lanes {lanes} scratch bytes {scratch}{note}"));
                if (lanes == 0)
                {
                    failures.Add(string.Create(CultureInfo.InvariantCulture, $"{form.Label} width {width}: one lane alone needs more than the {HostBudgetBytes / GigaByte:F1} GB host budget at {rows} rows (scratch for {matrix.Lanes} lanes {fullScratch / GigaByte:F2} GB); the cells were not run"));
                    continue;
                }

                var perRow = new float[matrix.Classes.Length];
                for (var classIndex = 0; classIndex < perRow.Length; classIndex++)
                    perRow[classIndex] = TimeGrid(device, lanes, form, width, matrix.Classes[classIndex], rows) / rows;
                var typical = hasTypical ? perRow[Array.IndexOf(matrix.Classes, ProductRouteBlocks.Typical)] : float.NaN;
                for (var classIndex = 0; classIndex < perRow.Length; classIndex++)
                {
                    var className = matrix.Classes[classIndex];
                    var ratio = perRow[classIndex] / typical;
                    var line = string.Create(CultureInfo.InvariantCulture, $"{form.Label}\t{width}\t{className}\t{rows}\t{lanes}\t{perRow[classIndex]:F3}\t{ratio:F2}\t{scratch}\t{(note.Length == 0 ? "-" : note[2..])}");
                    Say(line);
                    table.Add(line);
                    var bar = string.Equals(className, ProductRouteBlocks.Mixed, StringComparison.Ordinal) ? "(ii)" : "(i)";
                    if (hasTypical && !string.Equals(className, ProductRouteBlocks.Typical, StringComparison.Ordinal) && !(ratio <= CostLimit))
                        failures.Add(string.Create(CultureInfo.InvariantCulture, $"Bar {bar}: {form.Label} width {width} class {className}: {perRow[classIndex]:F3} ns/row is {ratio:F2} times Typical {typical:F3} (limit {CostLimit:F2})"));
                }
            }
        }

        WriteTable(".cost", table);
        ProofBar.Fail("Lane window route cost matrix", failures);
    }

    /// <summary>
    /// Verifies bar (iii) on the window lane route: at L lanes, Typical and Spoof, per form and width, the grid with the second MATHBLOCKS_WINDOW_ROWS value (default 1,048,576, four times the rows)
    /// takes at most five times the time of the grid with the first (default 262,144).
    /// </summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    [Trait("Category", "Performance")]
    public void LaneWindowRouteGrowsAtMostFiveTimesWithFourTimesTheRows()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var matrix = Matrix.Load();
        var cellCount = matrix.Forms.Length * matrix.Widths.Length * CausalClasses.Length;
        Say(matrix.Describe("growth, bar (iii)", string.Join(',', CausalClasses), string.Join(',', matrix.Rows), cellCount));
        var table = new List<string> { "form\twidth\tclass\trows\tlanes\tns_per_row\tratio_to_prior_rows\tscratch_bytes\tnote" };
        var failures = new List<string>();
        using var device = new VectorBlockDevice();
        for (var formIndex = 0; formIndex < matrix.Forms.Length; formIndex++)
        {
            for (var widthIndex = 0; widthIndex < matrix.Widths.Length; widthIndex++)
            {
                for (var classIndex = 0; classIndex < CausalClasses.Length; classIndex++)
                {
                    var form = matrix.Forms[formIndex];
                    var width = matrix.Widths[widthIndex];
                    var className = CausalClasses[classIndex];
                    var lanes = Math.Min(
                        FitEqualLanes(matrix.Lanes, form, width, matrix.Rows[0], out _, out var smallFull),
                        FitEqualLanes(matrix.Lanes, form, width, matrix.Rows[1], out _, out var largeFull));
                    var note = ReductionNote(matrix.Lanes, lanes, Math.Max(smallFull, largeFull));
                    var smallScratch = LaneBytes(form, width, matrix.Rows[0], false).Scratch * lanes;
                    var largeScratch = LaneBytes(form, width, matrix.Rows[1], false).Scratch * lanes;
                    Say(string.Create(CultureInfo.InvariantCulture, $"cell {form.Label} width {width} class {className}: lanes {lanes} scratch bytes {smallScratch} and {largeScratch}{note}"));
                    if (lanes == 0)
                    {
                        failures.Add(string.Create(CultureInfo.InvariantCulture, $"{form.Label} width {width} class {className}: one lane alone needs more than the {HostBudgetBytes / GigaByte:F1} GB host budget at {matrix.Rows[1]} rows; the cell was not run"));
                        continue;
                    }

                    var small = TimeGrid(device, lanes, form, width, className, matrix.Rows[0]);
                    var large = TimeGrid(device, lanes, form, width, className, matrix.Rows[1]);
                    var ratio = large / small;
                    var first = string.Create(CultureInfo.InvariantCulture, $"{form.Label}\t{width}\t{className}\t{matrix.Rows[0]}\t{lanes}\t{small / matrix.Rows[0]:F3}\t-\t{smallScratch}\t{(note.Length == 0 ? "-" : note[2..])}");
                    var second = string.Create(CultureInfo.InvariantCulture, $"{form.Label}\t{width}\t{className}\t{matrix.Rows[1]}\t{lanes}\t{large / matrix.Rows[1]:F3}\t{ratio:F2}\t{largeScratch}\t{(note.Length == 0 ? "-" : note[2..])}");
                    Say(first);
                    Say(second);
                    table.Add(first);
                    table.Add(second);
                    if (!(ratio <= GrowthLimit))
                        failures.Add(string.Create(CultureInfo.InvariantCulture, $"Bar (iii): {form.Label} width {width} class {className} at {lanes} lanes: {ratio:F2} times the time at {matrix.Rows[0]} rows (limit {GrowthLimit:F2})"));
                }
            }
        }

        WriteTable(".growth", table);
        ProofBar.Fail("Lane window route growth with rows", failures);
    }

    // ---- parity ----

    // One cell: every lane has its own column and row count; both dispatches (the form, then its validity sibling) are compared with CoreCLR, lane by lane.
    private static void CompareCell(VectorBlockDevice device, int requested, Form form, int width, string className, float fill, int seed, List<string> failures)
    {
        var raw = string.Equals(className, "Raw", StringComparison.Ordinal);
        var label = string.Create(CultureInfo.InvariantCulture, $"{form.Label} width {width} class {className} fill {fill}");
        var call = Call(form, true);
        var requestedCounts = new int[requested];
        for (var lane = 0; lane < requested; lane++)
            requestedCounts[lane] = LaneRows(width, lane + seed);
        var lanes = FitLanes(requestedCounts, form, width, out var scratch, out var fullScratch);
        Say(string.Create(CultureInfo.InvariantCulture, $"cell {label}: lanes {lanes} scratch bytes {scratch}{ReductionNote(requested, lanes, fullScratch)}"));
        if (lanes == 0)
        {
            failures.Add(string.Create(CultureInfo.InvariantCulture, $"{label}: one lane alone needs more than the {HostBudgetBytes / GigaByte:F1} GB host budget (scratch for {requested} lanes {fullScratch / GigaByte:F2} GB); the cell was not run"));
            return;
        }

        var runs = new VectorBlockRun[lanes];
        var expected = new MathBlockValue[lanes][];
        var counts = requestedCounts[..lanes];
        try
        {
            for (var lane = 0; lane < lanes; lane++)
            {
                var column = Column(raw ? ProductRouteBlocks.Typical : className, counts[lane], lane, seed);
                var prototype = Column(ProductRouteBlocks.Typical, counts[lane], 0, 0);
                var injected = column;
                if (raw)
                    injected = MathBlockValue.Invalid(column.Type, "A row is not finite.");
                expected[lane] = Evaluate(call, Inputs(form, injected, width, fill));
                runs[lane] = new VectorBlockRun(device, call, Inputs(form, column, width, fill), Inputs(form, prototype, width, VectorBlockCalls.Fill));
                if (raw)
                {
                    var row = new[] { 0, counts[lane] / 2, counts[lane] - 1 }[(lane + seed) % 3];
                    var value = BadValues[((lane + seed) / 3) % BadValues.Length];
                    runs[lane].SetInputRow(0, 0, row, value);
                    runs[lane].SetInputRow(1, 0, row, value);
                }
            }

            using var grid = new LaneGrid(device, runs, call.Contracts.Length, BlockSize);
            grid.Execute();
            for (var lane = 0; lane < lanes; lane++)
            {
                var actual = runs[lane].Download();
                for (var step = 0; step < actual.Length; step++)
                {
                    var difference = LogicBlocks.Difference(expected[lane][step], actual[step]);
                    if (difference is not null)
                        failures.Add(string.Create(CultureInfo.InvariantCulture, $"{label} lane {lane} rows={counts[lane]} step {call.Contracts[step]}: {difference}"));
                }
            }
        }
        catch (Exception exception) when (exception is InvalidOperationException or ArgumentException or NotSupportedException)
        {
            failures.Add(label + ": the harness threw " + exception.GetType().Name + ": " + exception.Message);
        }
        finally
        {
            Release(runs);
        }
    }

    // ---- host memory sizing ----

    // The scratch bytes and the whole arena bytes (payloads plus scratch, which the harness holds on the host and the device) of one lane, planned from the Typical operands of the same rows.
    private static (long Scratch, long Total) LaneBytes(Form form, int width, int rows, bool withSibling)
    {
        var key = string.Create(CultureInfo.InvariantCulture, $"{form.Label}|{width}|{rows}|{withSibling}");
        return LaneBytesCache.GetOrAdd(key, _ =>
        {
            var call = Call(form, withSibling);
            var inputs = Inputs(form, Column(ProductRouteBlocks.Typical, rows, 0, 0), width, VectorBlockCalls.Fill);
            long scratch = 0;
            long total = 0;
            for (var step = 0; step < call.Contracts.Length; step++)
            {
                var plan = MathBlockCudaDeviceModule.GetOperation(call.Contracts[step]).PlanCUDA(inputs[step]);
                scratch += plan.ScratchBytes;
                total += plan.ScratchBytes + MathBlockCudaValueCodec.GetPayloadByteCount(plan.OutputType.Kind, plan.OutputCapacity) + (6 * 16);
                for (var index = 0; index < inputs[step].Length; index++)
                    total += MathBlockCudaValueCodec.GetPayloadByteCount(inputs[step][index].Type.Kind, MathBlockCudaValueCodec.GetElementCount(inputs[step][index])) + 16;
            }

            return (scratch, total);
        });
    }

    // How many of the lanes (in order) fit the host budget, the scratch bytes of those lanes, and the scratch bytes of all of them.
    private static int FitLanes(int[] counts, Form form, int width, out long scratch, out long fullScratch)
    {
        long total = 0;
        scratch = 0;
        fullScratch = 0;
        var fitting = 0;
        var open = true;
        for (var lane = 0; lane < counts.Length; lane++)
        {
            var bytes = LaneBytes(form, width, counts[lane], true);
            fullScratch += bytes.Scratch;
            if (open && total + bytes.Total <= HostBudgetBytes)
            {
                total += bytes.Total;
                scratch += bytes.Scratch;
                fitting++;
            }
            else
            {
                open = false;
            }
        }

        return fitting;
    }

    // Lanes of equal rows for the timing cells: the requested lanes, or fewer when the arenas would pass the host budget (0 when one lane alone does).
    private static int FitEqualLanes(int requested, Form form, int width, int rows, out long scratch, out long fullScratch)
    {
        var bytes = LaneBytes(form, width, rows, false);
        var fitting = (int)Math.Min(requested, HostBudgetBytes / Math.Max(1L, bytes.Total));
        scratch = bytes.Scratch * fitting;
        fullScratch = bytes.Scratch * requested;
        return fitting;
    }

    private static string ReductionNote(int requested, int used, long fullScratch) =>
        used == requested ? string.Empty : string.Create(CultureInfo.InvariantCulture, $"; lanes reduced from {requested} to {used} (scratch {fullScratch / GigaByte:F2} GB)");

    // A zero-row operand: the device planner refuses it with "row authority" (pinned as the vector zero-row Fact pins D1); a planner that accepts it is compared strictly. Returns 1 for a pinned refusal.
    private static int ZeroRows(VectorBlockDevice device, Form form, int width, List<string> failures)
    {
        var call = Call(form, true);
        var label = string.Create(CultureInfo.InvariantCulture, $"{form.Label} width {width} zero rows");
        var inputs = Inputs(form, Column(ProductRouteBlocks.Typical, 0, 0, 0), width, VectorBlockCalls.Fill);
        MathBlockValue[] expected;
        try
        {
            expected = Evaluate(call, inputs);
        }
        catch (Exception exception) when (exception is InvalidOperationException or ArgumentException or NotSupportedException)
        {
            failures.Add(label + ": CoreCLR threw " + exception.GetType().Name + " on empty operands: " + exception.Message);
            return 0;
        }

        try
        {
            using var run = new VectorBlockRun(device, call, inputs, inputs);
            var actual = run.Execute();
            for (var step = 0; step < actual.Length; step++)
            {
                var difference = LogicBlocks.Difference(expected[step], actual[step]);
                if (difference is not null)
                    failures.Add(label + ": the device planner accepted zero rows and differs from CoreCLR at step " + call.Contracts[step] + ": " + difference);
            }

            return 0;
        }
        catch (InvalidOperationException exception)
        {
            if (exception.Message.Contains(RowAuthority, StringComparison.Ordinal))
                return 1;
            failures.Add(label + ": the device planner threw InvalidOperationException without the text \"" + RowAuthority + "\": " + exception.Message);
            return 0;
        }
    }

    // ---- causality ----

    private static void CheckCausal(VectorBlockDevice device, int lanes, Form form, int width, string className, int cell, List<string> failures)
    {
        var label = string.Create(CultureInfo.InvariantCulture, $"{form.Label} width {width} class {className}");
        var call = Call(form, true);
        var requestedCounts = new int[lanes];
        for (var lane = 0; lane < lanes; lane++)
            requestedCounts[lane] = LongRows + ((lane * 11) % 101);
        var used = FitLanes(requestedCounts, form, width, out var scratch, out var fullScratch);
        Say(string.Create(CultureInfo.InvariantCulture, $"cell {label}: lanes {used} scratch bytes {scratch}{ReductionNote(lanes, used, fullScratch)}"));
        if (used == 0)
        {
            failures.Add(label + ": one lane alone needs more than the host budget; the cell was not run");
            return;
        }

        lanes = used;
        var counts = requestedCounts[..lanes];
        var columns = new MathBlockValue[lanes];
        for (var lane = 0; lane < lanes; lane++)
            columns[lane] = Column(className, counts[lane], lane, cell);

        try
        {
            var baseline = Run(device, call, form, width, columns, counts);
            for (var cut = 0; cut < CutFractions.Length; cut++)
            {
                var cuts = new int[lanes];
                var perturbed = new MathBlockValue[lanes];
                for (var lane = 0; lane < lanes; lane++)
                {
                    cuts[lane] = Math.Clamp((int)((counts[lane] - 1) * (CutFractions[cut] + (((lane % 5) - 2) * 0.01f))), 0, counts[lane] - 2);
                    perturbed[lane] = Perturb(columns[lane], cuts[lane], (cell * 1009) + (cut * 31) + lane);
                }

                var changed = Run(device, call, form, width, perturbed, counts);
                for (var lane = 0; lane < lanes; lane++)
                    CompareUpTo(baseline[lane], changed[lane], cuts[lane], string.Create(CultureInfo.InvariantCulture, $"{label} lane {lane} rows={counts[lane]} cut {cuts[lane]}"), failures);
            }
        }
        catch (Exception exception) when (exception is InvalidOperationException or ArgumentException or NotSupportedException)
        {
            failures.Add(label + ": the harness threw " + exception.GetType().Name + ": " + exception.Message);
        }
    }

    // Runs one grid of lanes (the form, then the validity sibling) on the given columns and returns each lane's two outputs.
    private static MathBlockValue[][] Run(VectorBlockDevice device, VectorBlockCall call, Form form, int width, MathBlockValue[] columns, int[] counts)
    {
        var runs = new VectorBlockRun[columns.Length];
        try
        {
            for (var lane = 0; lane < runs.Length; lane++)
            {
                var prototype = Column(ProductRouteBlocks.Typical, counts[lane], 0, 0);
                runs[lane] = new VectorBlockRun(device, call, Inputs(form, columns[lane], width, VectorBlockCalls.Fill), Inputs(form, prototype, width, VectorBlockCalls.Fill));
            }

            using var grid = new LaneGrid(device, runs, call.Contracts.Length, BlockSize);
            grid.Execute();
            var outputs = new MathBlockValue[runs.Length][];
            for (var lane = 0; lane < runs.Length; lane++)
                outputs[lane] = runs[lane].Download();
            return outputs;
        }
        finally
        {
            Release(runs);
        }
    }

    private static void CompareUpTo(MathBlockValue[] before, MathBlockValue[] after, int cut, string label, List<string> failures)
    {
        if (!before[0].IsValid || !before[1].IsValid)
        {
            failures.Add(label + ": the unperturbed device result is invalid as a whole, so no row can be compared");
            return;
        }

        if (!after[0].IsValid || !after[1].IsValid)
        {
            failures.Add(label + ": the device result became invalid as a whole after perturbing rows after the cut");
            return;
        }

        var values = before[0].AsVector().ToArray();
        var valuesAfter = after[0].AsVector().ToArray();
        var flags = before[1].AsBooleanVector().ToArray();
        var flagsAfter = after[1].AsBooleanVector().ToArray();
        if (values.Length != valuesAfter.Length || flags.Length != flagsAfter.Length || values.Length <= cut || flags.Length <= cut)
        {
            failures.Add(string.Create(CultureInfo.InvariantCulture, $"{label}: the output lengths changed or are shorter than the cut ({values.Length}, {valuesAfter.Length}, {flags.Length}, {flagsAfter.Length})"));
            return;
        }

        for (var row = 0; row <= cut; row++)
        {
            if (BitConverter.SingleToInt32Bits(values[row]) != BitConverter.SingleToInt32Bits(valuesAfter[row]) || flags[row] != flagsAfter[row])
            {
                failures.Add(string.Create(CultureInfo.InvariantCulture, $"{label}: row {row} changed from {values[row]:R} (valid {flags[row]}) to {valuesAfter[row]:R} (valid {flagsAfter[row]})"));
                return;
            }
        }
    }

    // Replaces every row after the cut with seeded different finite values; an invalid column stays as it is.
    private static MathBlockValue Perturb(MathBlockValue column, int cut, int seed)
    {
        if (!column.IsValid)
            return column;
        var values = column.AsVector().ToArray();
        var random = new Random(seed);
        for (var row = cut + 1; row < values.Length; row++)
            values[row] = (values[row] * ((random.NextSingle() * 3f) - 1.5f)) + (random.NextSingle() * 5f) + 0.25f;
        return MathBlockValue.Vector(values, MathBlockUnit.Dimensionless);
    }

    // ---- timing ----

    // Builds L lanes on one shared column of the class and returns the median grid time in nanoseconds (the form alone is dispatched).
    private static float TimeGrid(VectorBlockDevice device, int lanes, Form form, int width, string className, int rows)
    {
        var call = Call(form, false);
        var column = Column(className, rows, 0, 0);
        var prototype = Column(ProductRouteBlocks.Typical, rows, 0, 0);
        var runs = new VectorBlockRun[lanes];
        try
        {
            for (var lane = 0; lane < lanes; lane++)
                runs[lane] = new VectorBlockRun(device, call, [Inputs(form, column, width, VectorBlockCalls.Fill)[0]], [Inputs(form, prototype, width, VectorBlockCalls.Fill)[0]]);
            using var grid = new LaneGrid(device, runs, 1, BlockSize);
            return grid.Nanoseconds();
        }
        finally
        {
            Release(runs);
        }
    }

    private static void WriteTable(string suffix, List<string> table)
    {
        var configured = Environment.GetEnvironmentVariable(TsvVariable);
        var prefix = string.IsNullOrEmpty(configured) ? Path.Combine(AppContext.BaseDirectory, "lane-window-route") : configured;
        var folder = Path.GetDirectoryName(prefix);
        if (!string.IsNullOrEmpty(folder))
            Directory.CreateDirectory(folder);
        File.WriteAllText(prefix + suffix + ".tsv", string.Join('\n', table) + "\n");
    }

    // ---- building blocks ----

    private static void Say(string line) => Console.WriteLine(line);

    private static void Release(VectorBlockRun[] runs)
    {
        for (var lane = 0; lane < runs.Length; lane++)
            runs[lane]?.Dispose();
    }

    private static string Sibling(string identity) => "window-valid." + identity["window.".Length..];

    // The form and, with the sibling, its validity sibling; the harness dispatches them in order.
    private static VectorBlockCall Call(Form form, bool withSibling) =>
        new(form.Identity, "lane", form.Label, 1f, 0f, withSibling ? [form.Identity, Sibling(form.Identity)] : [form.Identity], withSibling ? 2 : 1);

    // The operands of the dispatches: (x, [q,] width, fill) for the form, then (x, [q,] width) for the validity sibling.
    private static MathBlockValue[][] Inputs(Form form, MathBlockValue column, int width, float fill)
    {
        var head = new List<MathBlockValue> { column };
        if (form.HasProbability)
            head.Add(MathBlockValue.Scalar(form.Probability));
        head.Add(MathBlockValue.Scalar(width));
        var sibling = head.ToArray();
        head.Add(MathBlockValue.Scalar(fill));
        return [head.ToArray(), sibling];
    }

    private static MathBlockValue[] Evaluate(VectorBlockCall call, MathBlockValue[][] inputs)
    {
        var outputs = new MathBlockValue[call.Contracts.Length];
        for (var step = 0; step < outputs.Length; step++)
            outputs[step] = MathBlockCudaDeviceModule.GetOperation(call.Contracts[step]).EvaluateCoreCLR(inputs[step]);
        return outputs;
    }

    // The row counts of the lanes: one row, w-1, w, w+1 and about 3,000, rotated over the lanes and varied from lane to lane.
    private static int LaneRows(int width, int index)
    {
        int[] edges = [1, Math.Max(1, width - 1), width, width + 1, LongRows];
        var count = edges[index % edges.Length];
        return count == LongRows ? LongRows + ((index * 13) % 257) : count;
    }

    // One column of an input class (the first operand of vector.add on that class, so the classes are the ones of the vector lane proof), made lane-specific by a rotation and a seeded
    // small scale of the Typical and Spoof rows. An invalid class stays invalid.
    private static MathBlockValue Column(string className, int rows, int lane, int seed)
    {
        var source = ProductRouteBlocks.Required(ColumnSource, className, rows)[0];
        if (!source.IsValid || rows == 0 || string.Equals(className, ProductRouteBlocks.NonFinite, StringComparison.Ordinal))
            return source;
        var values = source.AsVector().ToArray();
        var shifted = new float[rows];
        var offset = (int)((((long)lane * 37) + ((long)seed * 101)) % rows);
        var random = new Random((seed * 7919) + lane);
        var noisy = string.Equals(className, ProductRouteBlocks.Typical, StringComparison.Ordinal) || string.Equals(className, ProductRouteBlocks.Spoof, StringComparison.Ordinal);
        for (var row = 0; row < rows; row++)
        {
            var value = values[(row + offset) % rows];
            shifted[row] = noisy ? value * (1f + ((random.NextSingle() - 0.5f) * 0.02f)) : value;
        }

        return MathBlockValue.Vector(shifted, MathBlockUnit.Dimensionless);
    }

    // ---- the matrix of the environment ----

    private sealed record Form(string Identity, bool HasProbability, float Probability)
    {
        internal string Label => HasProbability ? string.Create(CultureInfo.InvariantCulture, $"{Identity}:q={Probability}") : Identity;
    }

    private sealed record Matrix(Form[] Forms, int[] Widths, int Lanes, string[] Classes, int[] Rows, string Shard)
    {
        internal static Matrix Load()
        {
            var identities = EnvList(FormsVariable, AllForms, AllForms);
            var shard = Environment.GetEnvironmentVariable(ShardVariable) ?? "1/1";
            var parts = shard.Split('/');
            if (parts.Length != 2 || !TryCount(parts[0], out var index) || !TryCount(parts[1], out var total) || index > total)
                throw new InvalidOperationException(ShardVariable + " must be k/n with 1 <= k <= n, not \"" + shard + "\"");
            var forms = new List<Form>();
            for (var position = 0; position < identities.Length; position++)
            {
                if (position % total != index - 1)
                    continue;
                if (string.Equals(identities[position], QuantileIdentity, StringComparison.Ordinal))
                {
                    for (var probe = 0; probe < Probabilities.Length; probe++)
                        forms.Add(new Form(identities[position], true, Probabilities[probe]));
                }
                else
                {
                    forms.Add(new Form(identities[position], false, 0f));
                }
            }

            var rows = EnvInts(RowsVariable, DefaultRows);
            if (rows.Length != 2)
                throw new InvalidOperationException(RowsVariable + " must be exactly two row counts");
            var classes = EnvList(ClassesVariable, ProductRouteBlocks.LaneClasses, ProductRouteBlocks.LaneClasses);
            var lanes = EnvInts(GridVariable, [114]);
            if (lanes.Length != 1)
                throw new InvalidOperationException(GridVariable + " must be one lane count");
            return new Matrix([.. forms], EnvInts(WidthsVariable, DefaultWidths), lanes[0], classes, rows, shard);
        }

        internal string Describe(string name, string classes, string rows, int cells) =>
            string.Create(
                CultureInfo.InvariantCulture,
                $"Lane window route matrix ({name}): forms {string.Join(',', Forms.Select(form => form.Label))}; widths {string.Join(',', Widths)}; classes {classes}; rows {rows}; lanes {Lanes}; shard {Shard}; cells {cells}");
    }

    private static string[] EnvList(string name, string[] defaults, string[] allowed)
    {
        var text = Environment.GetEnvironmentVariable(name);
        if (text is null)
            return defaults;
        var items = text.Split(',', StringSplitOptions.TrimEntries);
        for (var index = 0; index < items.Length; index++)
        {
            if (Array.IndexOf(allowed, items[index]) < 0)
                throw new InvalidOperationException(name + " holds \"" + items[index] + "\", which is not one of " + string.Join(',', allowed));
            if (Array.IndexOf(items, items[index]) != index)
                throw new InvalidOperationException(name + " names \"" + items[index] + "\" twice");
        }

        return items;
    }

    private static int[] EnvInts(string name, int[] defaults)
    {
        var text = Environment.GetEnvironmentVariable(name);
        if (text is null)
            return defaults;
        var items = text.Split(',', StringSplitOptions.TrimEntries);
        var values = new int[items.Length];
        for (var index = 0; index < items.Length; index++)
        {
            if (!TryCount(items[index], out values[index]))
                throw new InvalidOperationException(name + " holds \"" + items[index] + "\", which is not a positive integer");
        }

        return values;
    }

    private static bool TryCount(string text, out int value) => int.TryParse(text, NumberStyles.None, CultureInfo.InvariantCulture, out value) && value > 0;
}
#pragma warning restore MA0051
