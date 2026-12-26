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
[Collection("CudaCard")]
public sealed class LaneWindowRouteTests
{
    private const string FormsVariable = "MATHBLOCKS_WINDOW_FORMS";
    private const string WidthsVariable = "MATHBLOCKS_WINDOW_WIDTHS";
    private const string GridVariable = "MATHBLOCKS_LANE_GRID";
    private const string ClassesVariable = "MATHBLOCKS_WINDOW_CLASSES";
    private const string RowsVariable = "MATHBLOCKS_WINDOW_ROWS";
    private const string TsvVariable = "MATHBLOCKS_WINDOW_COST_TSV";
    private const string ShardVariable = "MATHBLOCKS_WINDOW_SHARD";
    private const string SkipVariable = "MATHBLOCKS_WINDOW_SKIP_PR_UNFIT";
    private const string CausalityClassesVariable = "MATHBLOCKS_WINDOW_CAUSALITY_CLASSES";
    private const string CausalityFillsVariable = "MATHBLOCKS_WINDOW_CAUSALITY_FILLS";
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

    private static readonly System.Collections.Concurrent.ConcurrentDictionary<string, (long Grid, long Block, long Total)> LaneBytesCache = new(StringComparer.Ordinal);
    private static readonly System.Collections.Concurrent.ConcurrentDictionary<string, (long PerBlock, long Blocks, double Milliseconds, int Rows)> LibraryBlockCache = new(StringComparer.Ordinal);
    private static readonly System.Collections.Concurrent.ConcurrentDictionary<(string ClassName, int Rows), (bool NeedsShift, MathBlockValue DirectValue, float[]? SourceValues)> BaseColumnCache = new();
    private static readonly System.Collections.Concurrent.ConcurrentDictionary<int, MathBlockValue> TypicalPrototypeCache = new();

    // PR device-route window forms: flat150 run specification included list (27) united with PR's default catalog walk (+ window.statistics.pseudomedian, window.vector.rank), 5 Dec 2026.
    // Pseudomedian and rank are in PR's CpuExpensive set (dropped unless IncludeExpensive, which no run sets), so the default list is the 27 forms of the included list (28 variants with quantile at 0.25 and 0.75).
    internal static readonly string[] AllForms =
    [
        "window.information.binary-shannon-entropy@1", "window.information.gini-impurity@1", "window.information.shannon-entropy@1",
        "window.path.maximum-decline@1", "window.path.maximum-relative-decline@1", "window.path.total-variation@1", "window.path.turning-point-count@1", "window.path.zero-crossing-count@1",
        "window.statistics.interquartile-range@1", "window.statistics.median-absolute-deviation@1", "window.statistics.population-excess-kurtosis@1", "window.statistics.population-skewness@1",
        "window.statistics.population-standard-deviation@1", "window.statistics.root-mean-square@1", "window.statistics.sample-standard-deviation@1",
        "window.vector.arg-maximum@1", "window.vector.arg-minimum@1", "window.vector.geometric-mean@1", "window.vector.l1-norm@1", "window.vector.l2-norm@1", "window.vector.maximum@1",
        "window.vector.mean@1", "window.vector.median@1", "window.vector.minimum@1", "window.vector.quantile@1", "window.vector.standardize@1", "window.vector.sum@1"
    ];

    // PR's single-series CpuExpensive forms, admitted when explicitly requested through MATHBLOCKS_WINDOW_FORMS.
    private static readonly string[] AllowedForms = [.. AllForms, "window.statistics.pseudomedian@1", "window.vector.rank@1"];

    // 36 is the widest any PR run has used; 90 and 168 are the owner's timeframe frames.
    private static readonly int[] DefaultWidths = [3, 12, 36, 90, 168];

    // The scratch PR may hold for its 38 candidate lanes: 6 GiB of an 8 GB device, the rest for the payload buffers.
    private const long PrScratchBudgetBytes = 6L * 1024 * 1024 * 1024;
    private const int PrLanes = 38;
    private static readonly int[] DefaultRows = [262_144, 1_048_576];

    // The classes of bars (i) and (ii): the nine classes of the one-block proof (ProofSets.ForRows, first operand cleaned as the host does, seeds 100 + the class index: Typical 100, Counts 101, Extreme 102,
    // NearOverflow 103, Subnormal 104, Invalid 105, DomainEdge 106, Mixed 107, and Spoof) and the lane classes SignedZeros and Ties of ProductRouteBlocks. InvalidOperand (the Invalid class of ProductRouteBlocks: an
    // invalid vector value, not a cleaned column) may be named but is not in the default.
    private static readonly string[] BarClasses = ["Typical", "Counts", "Extreme", "NearOverflow", "Subnormal", "Invalid", "DomainEdge", "Mixed", "Spoof", "SignedZeros", "Ties"];
    private static readonly string[] BarClassNames = [.. BarClasses, "InvalidOperand"];
    private static readonly Split Timing = new();
    private static readonly float[] Probabilities = [0.25f, 0.75f];
    private static readonly float[] ParityFills = [VectorBlockCalls.Fill, float.NaN];
    private static readonly string[] ParityClassNames = [.. ProductRouteBlocks.ParityClasses, ProductRouteBlocks.Spoof];
    private static readonly string[] GrowthClasses = [ProductRouteBlocks.Typical, ProductRouteBlocks.Spoof];

    // The ProofData classes the bars have and the old parity lacked, from the one-block seeds (100 + the class index in ProofSets: Counts 101, Extreme 102, NearOverflow 103, Subnormal 104, DomainEdge 106), cleaned
    // of non-finite rows as the host does; they follow the old parity classes (and Raw) so every old cell keeps its index and its seed.
    private static readonly (string Name, ProofClass Kind, int Seed)[] ProofColumns =
    [
        ("Counts", ProofClass.Counts, 101), ("Extreme", ProofClass.Extreme, 102), ("NearOverflow", ProofClass.NearOverflow, 103), ("Subnormal", ProofClass.Subnormal, 104), ("DomainEdge", ProofClass.DomainEdge, 106)
    ];

    private static readonly string[] CausalClasses = [ProductRouteBlocks.Typical, ProductRouteBlocks.Spoof, .. ProofColumns.Select(column => column.Name)];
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
        classNames.AddRange(ProofColumns.Select(column => column.Name));
        var cellCount = matrix.FitCount * ((classNames.Count * ParityFills.Length) + 1);
        Say(matrix.Describe("parity", string.Join(',', classNames), "-", cellCount));
        Say(string.Create(CultureInfo.InvariantCulture, $"Lane window route parity cells per pair: {(classNames.Count * ParityFills.Length) + 1} ({classNames.Count} classes x {ParityFills.Length} fills + 1 zero-row)"));
        matrix.PrintFit();
        var failures = new List<string>();
        var pinned = 0;
        var compared = 0;
        using var device = new VectorBlockDevice();
        Timing.Reset();
        for (var classIndex = 0; classIndex < classNames.Count; classIndex++)
        {
            for (var formIndex = 0; formIndex < matrix.Forms.Length; formIndex++)
            {
                for (var widthIndex = 0; widthIndex < matrix.Widths.Length; widthIndex++)
                {
                    if (!matrix.At(formIndex, widthIndex).Runs)
                        continue;
                    var form = matrix.Forms[formIndex];
                    var width = matrix.Widths[widthIndex];
                    if (classIndex == 0)
                    {
                        pinned += ZeroRows(device, form, width, failures);
                        compared++;
                    }

                    for (var fillIndex = 0; fillIndex < ParityFills.Length; fillIndex++)
                    {
                        CompareCell(device, matrix.Lanes, form, width, classNames[classIndex], ParityFills[fillIndex], (formIndex * 31) + (widthIndex * 7) + classIndex + fillIndex, failures);
                        compared++;
                    }
                }
            }
        }

        Timing.Print("parity");
        Say(string.Create(CultureInfo.InvariantCulture, $"Lane window route parity: {compared} cells compared, {pinned} zero-row cells refused by the device planner as pinned (D1, row authority), {failures.Count} mismatches"));
        ProofBar.Fail("Lane window route parity", failures);
    }

    /// <summary>
    /// Verifies the scratch-pointer guard of the window kernel (WindowModule.cs, "required > 0 &amp;&amp; output->scratch_pointer == 0" marks the result invalid) on the lane route: for the five forms that need
    /// scratch (interquartile range, median absolute deviation, geometric mean, median, quantile at 0.25 and 0.75) at widths 12 and 89 on the Typical class, the library's scratch is first required to be
    /// above 0. A control with the library's scratch must be valid and match CoreCLR bit for bit; the same cell with 0 scratch bytes (the header then holds scratch_pointer 0) must give an invalid
    /// result for the form and for its validity sibling (the guard calls mathblocks_window_publish with valid false), with no exception and no device fault.
    /// </summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void LaneWindowRouteRefusesAZeroScratchPointer()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        string[] identities = ["window.statistics.interquartile-range@1", "window.statistics.median-absolute-deviation@1", "window.vector.geometric-mean@1", "window.vector.median@1", QuantileIdentity];
        int[] widths = [12, 89];
        var forms = new List<Form>();
        foreach (var identity in AllForms.Where(identity => Array.IndexOf(identities, identity) >= 0))
        {
            if (string.Equals(identity, QuantileIdentity, StringComparison.Ordinal))
                forms.AddRange(Probabilities.Select(probability => new Form(identity, true, probability)));
            else
                forms.Add(new Form(identity, false, 0f));
        }

        var gridValues = EnvInts(GridVariable, [114]);
        if (gridValues.Length != 1)
            throw new InvalidOperationException(GridVariable + " must be one lane count");
        var failures = new List<string>();
        using var device = new VectorBlockDevice();
        foreach (var form in forms.ToArray())
        {
            foreach (var width in widths)
            {
                var label = string.Create(CultureInfo.InvariantCulture, $"{form.Label} width {width}");
                var library = LibraryBlock(form, width).PerBlock;
                var formula = BlockScratchBytes(form, width);
                if (library <= 0 || formula <= 0)
                {
                    failures.Add(string.Create(CultureInfo.InvariantCulture, $"{label}: the library scratch per block is {library} and the block formula {formula}; the form must need scratch"));
                    continue;
                }

                var lanes = FitEqualLanes(gridValues[0], form, width, LongRows, out _, out _);
                if (lanes == 0)
                {
                    failures.Add(label + ": one lane alone needs more than the host budget; the cell was not run");
                    continue;
                }

                ZeroScratchCell(device, form, width, lanes, library, label, failures);
            }
        }

        ProofBar.Fail("Lane window route zero scratch pointer", failures);
    }

    // One cell of the zero-scratch Fact: the control with the library's scratch against CoreCLR, then the same lanes with 0 scratch bytes, which must be invalid for both dispatches.
    private static void ZeroScratchCell(VectorBlockDevice device, Form form, int width, int lanes, long library, string label, List<string> failures)
    {
        var call = Call(form, true);
        var invalidLanes = 0;
        var controlCompared = 0;
        foreach (var scratch in new[] { library, 0L })
        {
            var runs = new VectorBlockRun[lanes];
            var expected = new MathBlockValue[lanes][];
            try
            {
                for (var lane = 0; lane < lanes; lane++)
                {
                    var column = Column(ProductRouteBlocks.Typical, LongRows, lane, 1);
                    var prototype = TypicalPrototype(LongRows);
                    expected[lane] = Evaluate(call, Inputs(form, column, width, VectorBlockCalls.Fill));
                    runs[lane] = new VectorBlockRun(device, call, Inputs(form, column, width, VectorBlockCalls.Fill), Inputs(form, prototype, width, VectorBlockCalls.Fill), [scratch, scratch]);
                }

                using var grid = new LaneGrid(device, runs, call.Contracts.Length, BlockSize);
                grid.Execute();
                for (var lane = 0; lane < lanes; lane++)
                {
                    var actual = runs[lane].Download();
                    for (var step = 0; step < actual.Length; step++)
                    {
                        if (scratch == 0)
                        {
                            if (actual[step].IsValid)
                                failures.Add(string.Create(CultureInfo.InvariantCulture, $"{label} lane {lane} step {call.Contracts[step]}: valid with scratch_pointer 0 (the guard must mark it invalid)"));
                            else
                                invalidLanes++;
                        }
                        else
                        {
                            controlCompared++;
                            if (!expected[lane][step].IsValid)
                                failures.Add(string.Create(CultureInfo.InvariantCulture, $"{label} lane {lane} step {call.Contracts[step]}: the CoreCLR expectation is invalid, the control is vacuous"));
                            var difference = LogicBlocks.Difference(expected[lane][step], actual[step]);
                            if (difference is not null)
                                failures.Add(string.Create(CultureInfo.InvariantCulture, $"{label} lane {lane} step {call.Contracts[step]} control: {difference}"));
                        }
                    }
                }
            }
            catch (Exception exception) when (exception is InvalidOperationException or ArgumentException or NotSupportedException)
            {
                failures.Add(string.Create(CultureInfo.InvariantCulture, $"{label} scratch bytes {scratch}: the harness threw {exception.GetType().Name}: {exception.Message}"));
            }
            finally
            {
                Release(runs);
            }
        }

        Say(string.Create(CultureInfo.InvariantCulture, $"cell {label}: lanes {lanes} rows {LongRows} library scratch {library} bytes, control dispatches compared {controlCompared}, zero-scratch dispatches invalid {invalidLanes} of {lanes * call.Contracts.Length}"));
    }

    /// <summary>
    /// Verifies that a window result row depends only on rows up to itself: per form, width, class and fill, lanes of about 3,000 rows are evaluated on the device, then every row after a cut row t is
    /// replaced by seeded different values and the lanes are evaluated again. Every output row up to t, value bits and the validity sibling's flag, must be identical. The Raw class also writes a NaN or an
    /// infinity into a valid slot: in the prefix (row at most t, in both runs) for the even cuts, and in the perturbed suffix only (a row after t) for the odd cuts. A change of the whole result's validity
    /// caused by a suffix row is reported as its own finding, "whole-vector validity depends on future rows", apart from the violations of row values.
    /// Causality is a property of which rows a kernel reads, so each selectable class (MATHBLOCKS_WINDOW_CAUSALITY_CLASSES, default Typical, Spoof, Counts, Extreme, NearOverflow, Subnormal, DomainEdge;
    /// MATHBLOCKS_WINDOW_CAUSALITY_FILLS "0", "NaN" or "0,NaN", default "0") exercises one code path: Typical = the main path; Raw and NonFinite = the non-finite operand read (validity) path;
    /// NearOverflow = a finite read with a non-finite written result; Ties = equal values (zero-variance and sort-tie branches); DomainEdge = the mixed-sign and extreme mix; Spoof = market columns;
    /// Counts, Extreme and Subnormal = the magnitude classes of the proof; Mixed = every base class in turn; SignedZeros = signs of zero; Invalid = an invalid operand (both runs invalid, nothing to read).
    /// </summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void LaneWindowRouteIsCausal()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var matrix = Matrix.Load();
        var classes = EnvList(CausalityClassesVariable, CausalClasses, AllParityClassNames());
        var fills = CausalityFills();
        var cellCount = matrix.FitCount * classes.Length * fills.Length;
        Say(matrix.Describe("causal", string.Join(',', classes), "-", cellCount));
        Say(string.Create(CultureInfo.InvariantCulture, $"Lane window route causality cells per pair: {classes.Length * fills.Length} ({classes.Length} classes x {fills.Length} fills; fills {string.Join(',', fills.Select(fill => fill.ToString(CultureInfo.InvariantCulture)))})"));
        matrix.PrintFit();
        var failures = new List<string>();
        // A whole-vector validity flip is a reported property, not a failure: it is CoreCLR's rule that a valid vector holds only finite rows, identical on both routes, and no row's value depends on a later row.
        var flips = new Dictionary<string, int>(StringComparer.Ordinal);
        using var device = new VectorBlockDevice();
        var cell = 0;
        var ordinals = new int[matrix.Pairs.Length];
        for (var index = 0; index < ordinals.Length; index++)
        {
            ordinals[index] = cell;
            if (matrix.Pairs[index].Runs)
                cell += 2;
        }

        Timing.Reset();
        for (var formIndex = 0; formIndex < matrix.Forms.Length; formIndex++)
        {
            for (var widthIndex = 0; widthIndex < matrix.Widths.Length; widthIndex++)
            {
                if (!matrix.At(formIndex, widthIndex).Runs)
                    continue;
                var form = matrix.Forms[formIndex];
                var width = matrix.Widths[widthIndex];
                var ordinal = ordinals[(formIndex * matrix.Widths.Length) + widthIndex];
                var call = Call(form, true);
                var requestedCounts = new int[matrix.Lanes];
                for (var lane = 0; lane < matrix.Lanes; lane++)
                    requestedCounts[lane] = LongRows + ((lane * 11) % 101);
                var used = FitLanes(requestedCounts, form, width, out var scratch, out var fullScratch);
                if (used == 0)
                {
                    for (var fillIndex = 0; fillIndex < fills.Length; fillIndex++)
                    {
                        for (var classIndex = 0; classIndex < classes.Length; classIndex++)
                        {
                            var label = string.Create(CultureInfo.InvariantCulture, $"{form.Label} width {width} class {classes[classIndex]} fill {fills[fillIndex]}");
                            Say(string.Create(CultureInfo.InvariantCulture, $"cell {label}: lanes 0 scratch bytes {scratch}{ReductionNote(matrix.Lanes, 0, fullScratch)}"));
                            failures.Add(label + ": one lane alone needs more than the host budget; the cell was not run");
                        }
                    }

                    continue;
                }

                var counts = requestedCounts[..used];
                var scratchOverride = ScratchOverride(form, width, 2);
                for (var fillIndex = 0; fillIndex < fills.Length; fillIndex++)
                {
                    var fill = fills[fillIndex];
                    var runs = new VectorBlockRun[used];
                    try
                    {
                        for (var lane = 0; lane < used; lane++)
                        {
                            var prototype = TypicalPrototype(counts[lane]);
                            runs[lane] = new VectorBlockRun(device, call, Inputs(form, prototype, width, fill), Inputs(form, prototype, width, VectorBlockCalls.Fill), scratchOverride);
                        }

                        using var grid = new LaneGrid(device, runs, call.Contracts.Length, BlockSize);
                        for (var classIndex = 0; classIndex < classes.Length; classIndex++)
                        {
                            var seed = CausalSeed(classes[classIndex], ordinal) + (fillIndex * 3_000_000);
                            CheckCausal(runs, grid, counts, form, width, classes[classIndex], fill, seed, scratch, fullScratch, matrix.Lanes, failures, flips);
                        }
                    }
                    catch (Exception exception) when (exception is InvalidOperationException or ArgumentException or NotSupportedException)
                    {
                        failures.Add(string.Create(CultureInfo.InvariantCulture, $"{form.Label} width {width} fill {fill}: the harness threw {exception.GetType().Name}: {exception.Message}"));
                    }
                    finally
                    {
                        Release(runs);
                    }
                }
            }
        }

        Timing.Print("causal");
        var table = new List<string> { "form\twidth\tclass\tfill\tfinding\tcount" };
        var total = 0;
        foreach (var flip in flips.OrderBy(entry => entry.Key, StringComparer.Ordinal))
        {
            total += flip.Value;
            var line = string.Create(CultureInfo.InvariantCulture, $"{flip.Key}\twhole-vector-validity\t{flip.Value}");
            Say(line);
            table.Add(line);
        }

        WriteTable(".causal", table);
        Say(string.Create(CultureInfo.InvariantCulture, $"row-value violations {failures.Count} (fail), whole-vector validity flips {total} (reported)"));
        ProofBar.Fail("Lane window route causality", failures);
    }

    private const string CudaExactReason = "CUDA IEEE-exact fp32 division and square root (--prec-div=true, --prec-sqrt=true) take a slow path on extreme exponents and special operands (micro-probe 5 Dec 2026: div 2.3-5.1x, sqrt 1.6-2.4x vs Typical). A guarded power-of-two prescale is bit-identical but slower (Typical +27%, extremes worse), so there's no bit-exact faster path. Measured max x 1.15 at 114 lanes, widths 3/21/89.";

    // The bounds above 2.0 that Overwatch accepted on 5 Dec 2026 after a measured run, one per (form label, class); a bound applies only to its (form, class).
    private static readonly CostBound[] CostBounds =
    [
        new("window.vector.standardize@1", "DomainEdge", 3.1, CudaExactReason),
        new("window.vector.standardize@1", "Subnormal", 3.0, CudaExactReason),
        new("window.vector.standardize@1", "Extreme", 2.8, CudaExactReason),
        new("window.vector.standardize@1", "Mixed", 2.7, CudaExactReason),
        new("window.vector.standardize@1", "NearOverflow", 2.7, CudaExactReason),
        new("window.vector.standardize@1", "SignedZeros", 2.5, CudaExactReason),
        new("window.path.maximum-relative-decline@1", "DomainEdge", 2.8, CudaExactReason),
        new("window.path.maximum-relative-decline@1", "Mixed", 2.6, CudaExactReason),
        new("window.path.maximum-relative-decline@1", "NearOverflow", 2.4, CudaExactReason),
        new("window.path.maximum-relative-decline@1", "Subnormal", 2.3, CudaExactReason),
        new("window.statistics.population-excess-kurtosis@1", "DomainEdge", 2.5, CudaExactReason),
        new("window.statistics.population-excess-kurtosis@1", "Subnormal", 2.3, CudaExactReason),
        new("window.statistics.population-excess-kurtosis@1", "Mixed", 2.1, CudaExactReason),
    ];

    private readonly record struct CostBound(string Form, string Class, double Bound, string Reason);

    private static double CostLimitOf(string form, string className)
    {
        for (var index = 0; index < CostBounds.Length; index++)
        {
            if (string.Equals(CostBounds[index].Form, form, StringComparison.Ordinal) && string.Equals(CostBounds[index].Class, className, StringComparison.Ordinal))
                return CostBounds[index].Bound;
        }

        return CostLimit;
    }

    /// <summary>
    /// Verifies bars (i) and (ii) on the window lane route: at L lanes and the first MATHBLOCKS_WINDOW_ROWS value, per form and width, no input class costs more than twice the Typical class (Mixed is
    /// bar (ii)). The time is the whole grid's median of seven launches after a warm-up launch (CUDA events), divided by the rows of one lane. Documented per-class bounds above 2.0 exist for three forms, where measurement showed a cause with no bit-exact fix (Overwatch, 5 Dec 2026): the CUDA exact division and square root slow path; Spoof is never bounded.
    /// </summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    [Trait("Category", "Performance")]
    public void LaneWindowRouteEveryClassCostsAtMostTwiceTypical()
    {
        foreach (var entry in CostBounds)
        {
            if (string.Equals(entry.Class, ProductRouteBlocks.Spoof, StringComparison.Ordinal))
                throw new InvalidOperationException("The bounds table lists Spoof for " + entry.Form + "; Spoof is always held to " + CostLimit.ToString("F1", CultureInfo.InvariantCulture));
            if (string.IsNullOrWhiteSpace(entry.Reason) || !(entry.Bound > 0))
                throw new InvalidOperationException("The bounds entry " + entry.Form + " " + entry.Class + " needs a positive bound and a reason");
        }

        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var matrix = Matrix.Load();
        var rows = matrix.Rows[0];
        var cellCount = matrix.FitCount * matrix.Classes.Length;
        Say(matrix.Describe("cost, bars (i) and (ii)", string.Join(',', matrix.Classes), rows.ToString(CultureInfo.InvariantCulture), cellCount));
        matrix.PrintFit();
        var table = new List<string> { "form\twidth\tclass\trows\tlanes\tns_per_row\tratio_to_typical\tlimit\tscratch_bytes\tnote\tblock_scratch_bytes\tgrid_scratch_bytes\tpr38_block_bytes\tpr38_grid_bytes\tpr38_fits_block\tpr38_fits_grid" };
        var failures = new List<string>();
        var hasTypical = Array.IndexOf(matrix.Classes, ProductRouteBlocks.Typical) >= 0;
        if (!hasTypical)
            failures.Add(ClassesVariable + " has no Typical class, which every ratio is taken against");
        using var device = new VectorBlockDevice();
        var laneCounts = new int[matrix.Pairs.Length];
        var scratches = new long[matrix.Pairs.Length];
        var notes = new string[matrix.Pairs.Length];
        for (var index = 0; index < matrix.Pairs.Length; index++)
        {
            var pair = matrix.Pairs[index];
            notes[index] = string.Empty;
            if (!pair.Runs)
                continue;
            laneCounts[index] = FitEqualLanes(matrix.Lanes, pair.Form, pair.Width, rows, out scratches[index], out var fullScratch);
            notes[index] = ReductionNote(matrix.Lanes, laneCounts[index], fullScratch);
            Say(string.Create(CultureInfo.InvariantCulture, $"cell {pair.Form.Label} width {pair.Width}: lanes {laneCounts[index]} scratch bytes {scratches[index]}{notes[index]}"));
            if (laneCounts[index] == 0)
                failures.Add(string.Create(CultureInfo.InvariantCulture, $"{pair.Form.Label} width {pair.Width}: one lane alone needs more than the {HostBudgetBytes / GigaByte:F1} GB host budget at {rows} rows (scratch for {matrix.Lanes} lanes {fullScratch / GigaByte:F2} GB); the cells were not run"));
        }

        // Class-outer: one class's column is built once and reused for every form and width, then dropped; the ratios are taken after every class has been measured.
        var perRow = new float[matrix.Pairs.Length][];
        for (var index = 0; index < perRow.Length; index++)
            perRow[index] = new float[matrix.Classes.Length];
        var prototype = Column(ProductRouteBlocks.Typical, rows, 0, 0);
        Timing.Reset();
        for (var classIndex = 0; classIndex < matrix.Classes.Length; classIndex++)
        {
            var column = BarColumn(matrix.Classes[classIndex], rows);
            for (var index = 0; index < matrix.Pairs.Length; index++)
            {
                if (matrix.Pairs[index].Runs && laneCounts[index] > 0)
                    perRow[index][classIndex] = TimeGrid(device, laneCounts[index], matrix.Pairs[index].Form, matrix.Pairs[index].Width, column, prototype, rows, matrix.Classes[classIndex]) / rows;
            }
        }

        Timing.Print("cost");
        for (var index = 0; index < matrix.Pairs.Length; index++)
        {
            var pair = matrix.Pairs[index];
            if (!pair.Runs || laneCounts[index] == 0)
                continue;
            var typical = hasTypical ? perRow[index][Array.IndexOf(matrix.Classes, ProductRouteBlocks.Typical)] : float.NaN;
            for (var classIndex = 0; classIndex < matrix.Classes.Length; classIndex++)
            {
                var className = matrix.Classes[classIndex];
                var ratio = perRow[index][classIndex] / typical;
                var limit = CostLimitOf(pair.Form.Label, className);
                var line = string.Create(CultureInfo.InvariantCulture, $"{pair.Form.Label}\t{pair.Width}\t{className}\t{rows}\t{laneCounts[index]}\t{perRow[index][classIndex]:F3}\t{ratio:F2}\t{limit:F2}\t{scratches[index]}\t{(notes[index].Length == 0 ? "-" : notes[index][2..])}\t{pair.BlockScratch}\t{pair.GridScratch}\t{pair.Pr38Block}\t{pair.Pr38Grid}\t{pair.FitsBlock}\t{pair.FitsGrid}");
                Say(line);
                table.Add(line);
                var bar = string.Equals(className, ProductRouteBlocks.Mixed, StringComparison.Ordinal) ? "(ii)" : "(i)";
                if (hasTypical && !string.Equals(className, ProductRouteBlocks.Typical, StringComparison.Ordinal) && !(ratio <= limit))
                    failures.Add(string.Create(CultureInfo.InvariantCulture, $"Bar {bar}: {pair.Form.Label} width {pair.Width} class {className}: {perRow[index][classIndex]:F3} ns/row is {ratio:F2} times Typical {typical:F3} (limit {limit:F2})"));
            }
        }

        AddRefused(matrix, table);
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
        var cellCount = matrix.FitCount * GrowthClasses.Length;
        Say(matrix.Describe("growth, bar (iii)", string.Join(',', GrowthClasses), string.Join(',', matrix.Rows), cellCount));
        matrix.PrintFit();
        var table = new List<string> { "form\twidth\tclass\trows\tlanes\tns_per_row\tratio_to_prior_rows\tscratch_bytes\tnote\tblock_scratch_bytes\tgrid_scratch_bytes\tpr38_block_bytes\tpr38_grid_bytes\tpr38_fits_block\tpr38_fits_grid" };
        var failures = new List<string>();
        using var device = new VectorBlockDevice();
        var laneCounts = new int[matrix.Pairs.Length];
        var notes = new string[matrix.Pairs.Length];
        var scratchSmall = new long[matrix.Pairs.Length];
        var scratchLarge = new long[matrix.Pairs.Length];
        for (var index = 0; index < matrix.Pairs.Length; index++)
        {
            var pair = matrix.Pairs[index];
            notes[index] = string.Empty;
            if (!pair.Runs)
                continue;
            laneCounts[index] = Math.Min(
                FitEqualLanes(matrix.Lanes, pair.Form, pair.Width, matrix.Rows[0], out _, out var smallFull),
                FitEqualLanes(matrix.Lanes, pair.Form, pair.Width, matrix.Rows[1], out _, out var largeFull));
            notes[index] = ReductionNote(matrix.Lanes, laneCounts[index], Math.Max(smallFull, largeFull));
            scratchSmall[index] = LaneBytes(pair.Form, pair.Width, matrix.Rows[0], false).Block * laneCounts[index];
            scratchLarge[index] = LaneBytes(pair.Form, pair.Width, matrix.Rows[1], false).Block * laneCounts[index];
            Say(string.Create(CultureInfo.InvariantCulture, $"cell {pair.Form.Label} width {pair.Width}: lanes {laneCounts[index]} scratch bytes {scratchSmall[index]} and {scratchLarge[index]}{notes[index]}"));
            if (laneCounts[index] == 0)
                failures.Add(string.Create(CultureInfo.InvariantCulture, $"{pair.Form.Label} width {pair.Width}: one lane alone needs more than the {HostBudgetBytes / GigaByte:F1} GB host budget at {matrix.Rows[1]} rows; the cells were not run"));
        }

        // Class-outer, then rows: one column per class and row count is built once, used for every form and width, and dropped.
        var times = new float[GrowthClasses.Length][][];
        Timing.Reset();
        for (var classIndex = 0; classIndex < GrowthClasses.Length; classIndex++)
        {
            times[classIndex] = new float[matrix.Pairs.Length][];
            for (var index = 0; index < matrix.Pairs.Length; index++)
                times[classIndex][index] = new float[2];
            for (var rowIndex = 0; rowIndex < 2; rowIndex++)
            {
                var column = Column(GrowthClasses[classIndex], matrix.Rows[rowIndex], 0, 0);
                var prototype = Column(ProductRouteBlocks.Typical, matrix.Rows[rowIndex], 0, 0);
                for (var index = 0; index < matrix.Pairs.Length; index++)
                {
                    if (matrix.Pairs[index].Runs && laneCounts[index] > 0)
                        times[classIndex][index][rowIndex] = TimeGrid(device, laneCounts[index], matrix.Pairs[index].Form, matrix.Pairs[index].Width, column, prototype, matrix.Rows[rowIndex], GrowthClasses[classIndex]);
                }
            }
        }

        Timing.Print("growth");
        for (var index = 0; index < matrix.Pairs.Length; index++)
        {
            var pair = matrix.Pairs[index];
            if (!pair.Runs || laneCounts[index] == 0)
                continue;
            for (var classIndex = 0; classIndex < GrowthClasses.Length; classIndex++)
            {
                var className = GrowthClasses[classIndex];
                var small = times[classIndex][index][0];
                var large = times[classIndex][index][1];
                var ratio = large / small;
                var note = notes[index].Length == 0 ? "-" : notes[index][2..];
                var first = string.Create(CultureInfo.InvariantCulture, $"{pair.Form.Label}\t{pair.Width}\t{className}\t{matrix.Rows[0]}\t{laneCounts[index]}\t{small / matrix.Rows[0]:F3}\t-\t{scratchSmall[index]}\t{note}\t{pair.BlockScratch}\t{pair.GridScratch}\t{pair.Pr38Block}\t{pair.Pr38Grid}\t{pair.FitsBlock}\t{pair.FitsGrid}");
                var second = string.Create(CultureInfo.InvariantCulture, $"{pair.Form.Label}\t{pair.Width}\t{className}\t{matrix.Rows[1]}\t{laneCounts[index]}\t{large / matrix.Rows[1]:F3}\t{ratio:F2}\t{scratchLarge[index]}\t{note}\t{pair.BlockScratch}\t{pair.GridScratch}\t{pair.Pr38Block}\t{pair.Pr38Grid}\t{pair.FitsBlock}\t{pair.FitsGrid}");
                Say(first);
                Say(second);
                table.Add(first);
                table.Add(second);
                if (!(ratio <= GrowthLimit))
                    failures.Add(string.Create(CultureInfo.InvariantCulture, $"Bar (iii): {pair.Form.Label} width {pair.Width} class {className} at {laneCounts[index]} lanes: {ratio:F2} times the time at {matrix.Rows[0]} rows (limit {GrowthLimit:F2})"));
            }
        }

        AddRefused(matrix, table);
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
        var columns = new MathBlockValue[lanes];
        var expected = new MathBlockValue[lanes][];
        var counts = requestedCounts[..lanes];
        var clock = System.Diagnostics.Stopwatch.StartNew();
        try
        {
            _ = Parallel.For(
                0,
                lanes,
                new ParallelOptions { MaxDegreeOfParallelism = Math.Max(1, Environment.ProcessorCount) },
                lane =>
                {
                    var column = Column(raw ? ProductRouteBlocks.Typical : className, counts[lane], lane, seed);
                    var injected = raw ? MathBlockValue.Invalid(column.Type, "A row is not finite.") : column;
                    columns[lane] = column;
                    expected[lane] = Evaluate(call, Inputs(form, injected, width, fill));
                });

            var scratchOverride = ScratchOverride(form, width, 2);
            for (var lane = 0; lane < lanes; lane++)
            {
                var prototype = TypicalPrototype(counts[lane]);
                runs[lane] = new VectorBlockRun(device, call, Inputs(form, columns[lane], width, fill), Inputs(form, prototype, width, VectorBlockCalls.Fill), scratchOverride);
                if (raw)
                {
                    var row = new[] { 0, counts[lane] / 2, counts[lane] - 1 }[(lane + seed) % 3];
                    var value = BadValues[((lane + seed) / 3) % BadValues.Length];
                    runs[lane].SetInputRow(0, 0, row, value);
                    runs[lane].SetInputRow(1, 0, row, value);
                }
            }

            using var grid = new LaneGrid(device, runs, call.Contracts.Length, BlockSize);
            var prepare = clock.Elapsed.TotalMilliseconds;
            clock.Restart();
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

            Timing.Add(prepare, clock.Elapsed.TotalMilliseconds);
            Say(string.Create(CultureInfo.InvariantCulture, $"timing {label}: prepare {prepare:F0} ms, measure {clock.Elapsed.TotalMilliseconds:F0} ms"));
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

    // One block's scratch of a window form at a real width, read from the library: ONE MathBlocksCUDAProgram with a single node of the form over a column of max(w + 1, 4,096) rows (a real multi-block
    // launch) is compiled and its MathBlockCudaLaunch (MathBlocksCUDAProgram.Launches) gives ScratchBytesPerBlock and Blocks. The library figure is what the lanes are given; the block formula only checks it, and
    // a difference throws with both numbers. Cached per form and width; the program is disposed at once.
    private static (long PerBlock, long Blocks, double Milliseconds, int Rows) LibraryBlock(Form form, int width)
    {
        var key = string.Create(CultureInfo.InvariantCulture, $"{form.Label}|{width}");
        if (LibraryBlockCache.TryGetValue(key, out var cached))
            return cached;
        var rows = Math.Max(width + 1, 4096);
        var contract = MathBlockCudaDeviceModule.GetOperation(form.Identity);
        var series = Column(ProductRouteBlocks.Typical, rows, 0, 0);
        var fill = MathBlockValue.Scalar(VectorBlockCalls.Fill);
        var inputs = new Dictionary<string, MathBlockValue>(StringComparer.Ordinal) { ["series"] = series, ["fill"] = fill };
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var nodes = new List<int> { builder.Input("series", series.Type) };
        if (form.HasProbability)
            nodes.Add(builder.Constant(MathBlockValue.Scalar(form.Probability)));
        nodes.Add(builder.Constant(MathBlockValue.Scalar(width)));
        nodes.Add(builder.Input("fill", fill.Type));
        builder.Output("result", builder.Apply(contract.Identifier, contract.Version, nodes.ToArray()));
        var clock = System.Diagnostics.Stopwatch.StartNew();
        using var program = new MathBlocksCUDAWorker().Compile(builder.Build(), inputs);
        clock.Stop();
        var launches = program.Launches.Where(launch => launch.Operation.Contains(contract.Identifier, StringComparison.Ordinal)).ToArray();
        if (launches.Length != 1)
            throw new InvalidOperationException(form.Label + " width " + width.ToString(CultureInfo.InvariantCulture) + ": expected one window launch, found " + string.Join(';', program.Launches.Select(launch => launch.Operation)));
        var formula = BlockScratchBytes(form, width);
        if (launches[0].ScratchBytesPerBlock != formula)
            throw new InvalidOperationException(string.Create(CultureInfo.InvariantCulture, $"{form.Label} width {width} rows {rows}: the library gives {launches[0].ScratchBytesPerBlock} scratch bytes per block, the block formula {formula}"));
        var result = (launches[0].ScratchBytesPerBlock, (long)launches[0].Blocks, clock.Elapsed.TotalMilliseconds, rows);
        LibraryBlockCache[key] = result;
        return result;
    }

    // The scratch each dispatch of a lane is given: one block's, the library figure (the validity sibling has the same source and the same scratch).
    private static long[] ScratchOverride(Form form, int width, int steps)
    {
        var perBlock = LibraryBlock(form, width).PerBlock;
        var sizes = new long[steps];
        Array.Fill(sizes, perBlock);
        return sizes;
    }

    // The bytes of one lane: Grid is the planner's whole-grid scratch at the real rows (plan only, never allocated, reported); Block is the scratch the lane is given, the library's per-block figure (LibraryBlock); Total is the arena (payloads at the real rows plus the one block's scratch) the harness holds on the host and the device.
    private static (long Grid, long Block, long Total) LaneBytes(Form form, int width, int rows, bool withSibling)
    {
        var key = string.Create(CultureInfo.InvariantCulture, $"{form.Label}|{width}|{rows}|{withSibling}");
        if (LaneBytesCache.TryGetValue(key, out var cached))
            return cached;
        var call = Call(form, withSibling);
        var inputs = Inputs(form, Column(ProductRouteBlocks.Typical, rows, 0, 0), width, VectorBlockCalls.Fill);
        var perBlock = LibraryBlock(form, width).PerBlock;
        long grid = 0;
        long block = 0;
        long total = 0;
        for (var step = 0; step < call.Contracts.Length; step++)
        {
            var contract = MathBlockCudaDeviceModule.GetOperation(call.Contracts[step]);
            var plan = contract.PlanCUDA(inputs[step]);
            grid += plan.ScratchBytes;
            block += perBlock;
            total += perBlock + MathBlockCudaValueCodec.GetPayloadByteCount(plan.OutputType.Kind, plan.OutputCapacity) + (6 * 16);
            for (var index = 0; index < inputs[step].Length; index++)
                total += MathBlockCudaValueCodec.GetPayloadByteCount(inputs[step][index].Type.Kind, MathBlockCudaValueCodec.GetElementCount(inputs[step][index])) + 16;
        }

        var result = (grid, block, total);
        LaneBytesCache[key] = result;
        return result;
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
            fullScratch += bytes.Block;
            if (open && total + bytes.Total <= HostBudgetBytes)
            {
                total += bytes.Total;
                scratch += bytes.Block;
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
        scratch = bytes.Block * fitting;
        fullScratch = bytes.Block * requested;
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

    // The seed of a causality cell, by class identity: the old cells (Typical, Spoof and the ProofData classes) keep the seeds they had.
    private static int CausalSeed(string className, int ordinal)
    {
        if (string.Equals(className, ProductRouteBlocks.Typical, StringComparison.Ordinal))
            return ordinal;
        if (string.Equals(className, ProductRouteBlocks.Spoof, StringComparison.Ordinal))
            return ordinal + 1;
        var proof = Array.FindIndex(ProofColumns, column => string.Equals(column.Name, className, StringComparison.Ordinal));
        if (proof >= 0)
            return 1_000_000 + ((ordinal / 2) * ProofColumns.Length) + proof;
        return 4_000_000 + ((ordinal / 2) * 16) + Array.IndexOf(AllParityClassNames(), className);
    }

    // Every class the parity knows: its 8 (the 7 ParityClasses and Spoof, and Raw) and the ProofData classes.
    private static string[] AllParityClassNames() => [.. ParityClassNames, "Raw", .. ProofColumns.Select(column => column.Name)];

    // The fills of causality: unset is 0 only (the fill PR passes); "0", "NaN" or "0,NaN" otherwise; anything else, an empty value or a repeat fails.
    private static float[] CausalityFills()
    {
        var text = Environment.GetEnvironmentVariable(CausalityFillsVariable);
        if (text is null)
            return [VectorBlockCalls.Fill];
        var items = text.Split(',', StringSplitOptions.TrimEntries);
        var fills = new List<float>();
        for (var index = 0; index < items.Length; index++)
        {
            var fill = items[index] switch
            {
                "0" => VectorBlockCalls.Fill,
                "NaN" => float.NaN,
                _ => throw new InvalidOperationException(CausalityFillsVariable + " holds \"" + items[index] + "\"; it must be 0, NaN or 0,NaN")
            };
            if (Array.IndexOf(items, items[index]) != index)
                throw new InvalidOperationException(CausalityFillsVariable + " names \"" + items[index] + "\" twice");
            fills.Add(fill);
        }

        return [.. fills];
    }

    private static void CheckCausal(
        VectorBlockRun[] runs,
        LaneGrid grid,
        int[] counts,
        Form form,
        int width,
        string className,
        float fill,
        int cell,
        long scratch,
        long fullScratch,
        int requestedLanes,
        List<string> failures,
        Dictionary<string, int> flips)
    {
        var raw = string.Equals(className, "Raw", StringComparison.Ordinal);
        var label = string.Create(CultureInfo.InvariantCulture, $"{form.Label} width {width} class {className} fill {fill}");
        var lanes = counts.Length;
        Say(string.Create(CultureInfo.InvariantCulture, $"cell {label}: lanes {lanes} scratch bytes {scratch}{ReductionNote(requestedLanes, lanes, fullScratch)}"));
        var columns = new MathBlockValue[lanes];
        var parallelOptions = new ParallelOptions { MaxDegreeOfParallelism = Math.Max(1, Environment.ProcessorCount) };
        _ = Parallel.For(
            0,
            lanes,
            parallelOptions,
            lane => columns[lane] = Column(raw ? ProductRouteBlocks.Typical : className, counts[lane], lane, cell));

        // A perturbation that changes no row after the cut proves nothing: count the changed rows of every valid lane and cut.
        var changedRows = 0;
        var unchangedLaneCuts = 0;
        try
        {
            var plain = raw ? null : ExecuteReused(runs, grid, columns, null, null);
            for (var cut = 0; cut < CutFractions.Length; cut++)
            {
                var cuts = new int[lanes];
                var perturbed = new MathBlockValue[lanes];
                var baseRows = new int[lanes];
                var pertRows = new int[lanes];
                var values = new float[lanes];
                var cutIndex = cut;
                _ = Parallel.For(
                    0,
                    lanes,
                    parallelOptions,
                    lane =>
                    {
                        cuts[lane] = Math.Clamp((int)((counts[lane] - 1) * (CutFractions[cutIndex] + (((lane % 5) - 2) * 0.01f))), 0, counts[lane] - 2);
                        perturbed[lane] = Perturb(columns[lane], cuts[lane], (cell * 1009) + (cutIndex * 31) + lane);
                        values[lane] = BadValues[(lane + cutIndex) % BadValues.Length];
                        // Raw: an even cut has the bad row in the prefix of both runs; an odd cut has it in the suffix of the perturbed run only.
                        baseRows[lane] = raw && cutIndex % 2 == 0 ? cuts[lane] / 2 : -1;
                        pertRows[lane] = raw ? (cutIndex % 2 == 0 ? cuts[lane] / 2 : cuts[lane] + 1 + ((counts[lane] - 2 - cuts[lane]) / 2)) : -1;
                        if (columns[lane].IsValid)
                        {
                            var changedHere = ChangedAfter(columns[lane], perturbed[lane], cuts[lane]);
                            _ = Interlocked.Add(ref changedRows, changedHere);
                            if (changedHere == 0)
                                _ = Interlocked.Increment(ref unchangedLaneCuts);
                        }
                    });

                var baseline = raw ? ExecuteReused(runs, grid, columns, baseRows, values) : plain!;
                var changed = ExecuteReused(runs, grid, perturbed, raw ? pertRows : null, raw ? values : null);
                for (var lane = 0; lane < lanes; lane++)
                    CompareUpTo(baseline[lane], changed[lane], cuts[lane], string.Create(CultureInfo.InvariantCulture, $"{label} lane {lane} rows={counts[lane]} cut {cuts[lane]}{(raw ? (cut % 2 == 0 ? " bad row in the prefix" : " bad row in the suffix") : string.Empty)}"), failures, flips, string.Create(CultureInfo.InvariantCulture, $"{form.Label}\t{width}\t{className}\t{fill}"));
            }

            Say(string.Create(CultureInfo.InvariantCulture, $"perturbation {label}: rows changed after the cut {changedRows}, valid lane-cuts with no changed row {unchangedLaneCuts}"));
            if (unchangedLaneCuts > 0)
                failures.Add(string.Create(CultureInfo.InvariantCulture, $"{label}: {unchangedLaneCuts} valid lane-cut(s) changed no row after the cut, so they prove nothing"));
        }
        catch (Exception exception) when (exception is InvalidOperationException or ArgumentException or NotSupportedException)
        {
            failures.Add(label + ": the harness threw " + exception.GetType().Name + ": " + exception.Message);
        }
    }

    // Rewrites operand 0 into the reused lane arenas, executes the grid once, and returns each lane's two outputs.
    private static MathBlockValue[][] ExecuteReused(VectorBlockRun[] runs, LaneGrid grid, MathBlockValue[] columns, int[]? injectRows, float[]? injectValues)
    {
        var clock = System.Diagnostics.Stopwatch.StartNew();
        for (var lane = 0; lane < runs.Length; lane++)
        {
            var injectRow = injectRows is not null ? injectRows[lane] : -1;
            var injectValue = injectValues is not null ? injectValues[lane] : 0f;
            runs[lane].ReplaceFirstVectorInput(columns[lane], injectRow, injectValue);
        }

        var prepare = clock.Elapsed.TotalMilliseconds;
        clock.Restart();
        grid.Execute();
        var outputs = new MathBlockValue[runs.Length][];
        for (var lane = 0; lane < runs.Length; lane++)
            outputs[lane] = runs[lane].Download();
        Timing.Add(prepare, clock.Elapsed.TotalMilliseconds);
        return outputs;
    }

    // Rows up to the cut must be bit-identical, with their validity flags. When the whole result's validity differs between the runs, that is the named finding "whole-vector validity depends on future rows"
    // (no row is compared); when both are invalid there is nothing to read.
    private static void CompareUpTo(MathBlockValue[] before, MathBlockValue[] after, int cut, string label, List<string> failures, Dictionary<string, int> flips, string cellKey)
    {
        if (before[0].IsValid != after[0].IsValid || before[1].IsValid != after[1].IsValid)
        {
            flips[cellKey] = flips.GetValueOrDefault(cellKey) + 1;
            return;
        }

        if (!before[0].IsValid || !before[1].IsValid)
            return;
        var values = before[0].AsVector();
        var valuesAfter = after[0].AsVector();
        var flags = before[1].AsBooleanVector();
        var flagsAfter = after[1].AsBooleanVector();
        if (values.Count != valuesAfter.Count || flags.Count != flagsAfter.Count || values.Count <= cut || flags.Count <= cut)
        {
            failures.Add(string.Create(CultureInfo.InvariantCulture, $"{label}: the output lengths changed or are shorter than the cut ({values.Count}, {valuesAfter.Count}, {flags.Count}, {flagsAfter.Count})"));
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

    // Counts the rows after the cut whose bits differ between the column and its perturbation.
    private static int ChangedAfter(MathBlockValue column, MathBlockValue perturbed, int cut)
    {
        var before = column.AsVector();
        var after = perturbed.AsVector();
        var changed = 0;
        for (var row = cut + 1; row < before.Count; row++)
        {
            if (BitConverter.SingleToInt32Bits(before[row]) != BitConverter.SingleToInt32Bits(after[row]))
                changed++;
        }

        return changed;
    }

    // Replaces every row after the cut with seeded different finite values; an invalid column stays as it is.
    private static MathBlockValue Perturb(MathBlockValue column, int cut, int seed)
    {
        if (!column.IsValid)
            return column;
        var values = column.AsVector().ToArray();
        var random = new Random(seed);
        for (var row = cut + 1; row < values.Length; row++)
        {
            // NearOverflow rows sit near float.MaxValue, so the factor can overflow; clamp to keep the promise of finite values.
            var changed = (values[row] * ((random.NextSingle() * 3f) - 1.5f)) + (random.NextSingle() * 5f) + 0.25f;
            values[row] = Math.Clamp(changed, -float.MaxValue, float.MaxValue);
        }
        return MathBlockValue.Vector(values, MathBlockUnit.Dimensionless);
    }

    // ---- timing ----

    // Builds L lanes on one shared column of the class (built by the caller once per class) and returns the median grid time in nanoseconds (the form alone is dispatched). The prepare time (arenas, upload) and the
    // measure time (warm-up and seven launches) of the cell are printed and added to the totals of the Fact.
    private static float TimeGrid(VectorBlockDevice device, int lanes, Form form, int width, MathBlockValue column, MathBlockValue prototype, int rows, string className)
    {
        var call = Call(form, false);
        var runs = new VectorBlockRun[lanes];
        var clock = System.Diagnostics.Stopwatch.StartNew();
        try
        {
            for (var lane = 0; lane < lanes; lane++)
                runs[lane] = new VectorBlockRun(device, call, [Inputs(form, column, width, VectorBlockCalls.Fill)[0]], [Inputs(form, prototype, width, VectorBlockCalls.Fill)[0]], ScratchOverride(form, width, 1));
            using var grid = new LaneGrid(device, runs, 1, BlockSize);
            var prepare = clock.Elapsed.TotalMilliseconds;
            clock.Restart();
            var nanoseconds = grid.Nanoseconds();
            var measure = clock.Elapsed.TotalMilliseconds;
            Timing.Add(prepare, measure);
            Say(string.Create(CultureInfo.InvariantCulture, $"timing {form.Label} width {width} class {className} rows {rows}: prepare {prepare:F0} ms, measure {measure:F0} ms"));
            return nanoseconds;
        }
        finally
        {
            Release(runs);
        }
    }

    // The column of a bar (i) or (ii) class at the rows: the nine classes of the one-block proof come from ProofSets.ForRows (the first operand, cleaned of non-finite rows as the host does); SignedZeros, Ties and
    // InvalidOperand are the lane classes of ProductRouteBlocks.
    private static MathBlockValue BarColumn(string className, int rows)
    {
        if (string.Equals(className, "InvalidOperand", StringComparison.Ordinal))
            return Column(ProductRouteBlocks.Invalid, rows, 0, 0);
        if (string.Equals(className, ProductRouteBlocks.SignedZeros, StringComparison.Ordinal) || string.Equals(className, ProductRouteBlocks.Ties, StringComparison.Ordinal))
            return Column(className, rows, 0, 0);
        var sets = ProofSets.ForRows(rows, includeSpoof: true);
        for (var index = 0; index < sets.Length; index++)
        {
            if (string.Equals(sets[index].Name, className, StringComparison.Ordinal))
                return MathBlockValue.Vector(VectorBlockCalls.Clean(sets[index].First), MathBlockUnit.Dimensionless);
        }

        throw new InvalidOperationException("The proof sets have no class " + className);
    }

    // The prepare and measure times of the cells of one Fact (the Facts of this class run one after another).
    private sealed class Split
    {
        private double prepare;
        private double measure;

        internal void Reset()
        {
            prepare = 0;
            measure = 0;
        }

        internal void Add(double prepareMilliseconds, double measureMilliseconds)
        {
            prepare += prepareMilliseconds;
            measure += measureMilliseconds;
        }

        internal void Print(string name) =>
            Say(string.Create(CultureInfo.InvariantCulture, $"Lane window route {name} timing totals: prepare {prepare:F0} ms, measure {measure:F0} ms"));
    }

    // The pairs skipped by MATHBLOCKS_WINDOW_SKIP_PR_UNFIT are listed in the report with their bytes; they have no timing.
    private static void AddRefused(Matrix matrix, List<string> table)
    {
        for (var index = 0; index < matrix.Pairs.Length; index++)
        {
            var pair = matrix.Pairs[index];
            if (!pair.Runs)
                table.Add(string.Create(CultureInfo.InvariantCulture, $"{pair.Form.Label}\t{pair.Width}\t-\t{matrix.Rows[0]}\t-\t-\t-\t-\t-\tskipped by {SkipVariable}={matrix.Skip}\t{pair.BlockScratch}\t{pair.GridScratch}\t{pair.Pr38Block}\t{pair.Pr38Grid}\t{pair.FitsBlock}\t{pair.FitsGrid}"));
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

    // The scratch of one 128-thread block of the form: the planner's per-thread elements (WindowCudaBlockCatalog.ScratchDoubles at
    // source = opcode / 2; the catalog is internal) times 4 bytes times the block size, as ResolveWindowLaunch computes
    // blockBytes. The result is 0 for a source without scratch.
    private static long BlockScratchBytes(Form form, int width)
    {
        var catalog = typeof(MathBlockCudaDeviceModule).Assembly.GetType("Supprocom.MathBlocks.Cuda.WindowCudaBlockCatalog", throwOnError: true)!;
        var scratch = catalog.GetMethod("ScratchDoubles", System.Reflection.BindingFlags.Static | System.Reflection.BindingFlags.NonPublic)!;
        var source = MathBlockCudaDeviceModule.GetOperation(form.Identity).Opcode / 2;
        return (long)scratch.Invoke(null, [source, (long)width])! * sizeof(float) * BlockSize;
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

    // One cached Typical prototype column per row count for device arena sizing.
    private static MathBlockValue TypicalPrototype(int rows) =>
        TypicalPrototypeCache.GetOrAdd(rows, static count => Column(ProductRouteBlocks.Typical, count, 0, 0));

    // One column of an input class (the first operand of vector.add on that class, so the classes are the ones of the vector lane proof), made lane-specific by a rotation and a seeded
    // small scale of the Typical and Spoof rows. An invalid class stays invalid.
    private static MathBlockValue Column(string className, int rows, int lane, int seed)
    {
        var baseEntry = BaseColumnCache.GetOrAdd((className, rows), static key =>
        {
            var proof = Array.FindIndex(ProofColumns, column => string.Equals(column.Name, key.ClassName, StringComparison.Ordinal));
            var source = proof >= 0
                ? MathBlockValue.Vector(VectorBlockCalls.Clean(ProofData.Series(ProofColumns[proof].Kind, key.Rows, ProofColumns[proof].Seed, 0, true)), MathBlockUnit.Dimensionless)
                : ProductRouteBlocks.Required(ColumnSource, key.ClassName, key.Rows)[0];
            if (!source.IsValid || key.Rows == 0 || string.Equals(key.ClassName, ProductRouteBlocks.NonFinite, StringComparison.Ordinal))
                return (false, source, null);
            return (true, source, source.AsVector().ToArray());
        });
        if (!baseEntry.NeedsShift)
            return baseEntry.DirectValue;
        var values = baseEntry.SourceValues!;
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

    // Two meanings of "scratch per PR lane", both kept: BlockScratch is one 128-thread block (what PR's lane is, if it sizes its stride from the block); GridScratch is the planner's whole-grid
    // ScratchBytes at the cell's row count (block bytes times grid blocks, capped at the 256 MiB window budget).
    private sealed record Pair(Form Form, int Width, long BlockScratch, long GridScratch, bool Runs)
    {
        internal long Pr38Block => BlockScratch * PrLanes;

        internal long Pr38Grid => GridScratch * PrLanes;

        internal bool FitsBlock => Pr38Block <= PrScratchBudgetBytes;

        internal bool FitsGrid => Pr38Grid <= PrScratchBudgetBytes;
    }

    private sealed record Matrix(Form[] Forms, int[] Widths, int Lanes, string[] Classes, int[] Rows, string Shard, Pair[] Pairs, string Skip)
    {
        internal int FitCount => Pairs.Count(pair => pair.Runs);

        // The pair of a form index and a width index.
        internal Pair At(int formIndex, int widthIndex) => Pairs[(formIndex * Widths.Length) + widthIndex];

        // The PR fit of every pair, by both measures (block: one 128-thread block; grid: the planner's whole-grid scratch), 38 lanes against 6 GiB, and the pairs unfit under each measure. Nothing is skipped
        // unless MATHBLOCKS_WINDOW_SKIP_PR_UNFIT names a measure.
        internal void PrintFit()
        {
            for (var index = 0; index < Pairs.Length; index++)
            {
                var pair = Pairs[index];
                Say(string.Create(CultureInfo.InvariantCulture, $"PR fit {pair.Form.Label} width {pair.Width} rows {Rows[0]}: block_scratch_bytes {pair.BlockScratch} grid_scratch_bytes {pair.GridScratch} pr38_block_bytes {pair.Pr38Block} pr38_grid_bytes {pair.Pr38Grid} pr38_fits_block {pair.FitsBlock} pr38_fits_grid {pair.FitsGrid} runs {pair.Runs}; library per_block {LibraryBlock(pair.Form, pair.Width).PerBlock} blocks {LibraryBlock(pair.Form, pair.Width).Blocks} at {LibraryBlock(pair.Form, pair.Width).Rows} rows, compile {LibraryBlock(pair.Form, pair.Width).Milliseconds:F0} ms"));
            }

            var byBlock = Pairs.Where(pair => !pair.FitsBlock).ToArray();
            var byGrid = Pairs.Where(pair => !pair.FitsGrid).ToArray();
            Say(string.Create(CultureInfo.InvariantCulture, $"PR unfit by the block measure ({byBlock.Length} pairs; budget {PrScratchBudgetBytes} bytes for {PrLanes} lanes; skip mode {Skip}):"));
            for (var index = 0; index < byBlock.Length; index++)
                Say(string.Create(CultureInfo.InvariantCulture, $"  {byBlock[index].Form.Label} width {byBlock[index].Width}: pr38_block_bytes {byBlock[index].Pr38Block}"));
            Say(string.Create(CultureInfo.InvariantCulture, $"PR unfit by the grid measure ({byGrid.Length} pairs):"));
            for (var index = 0; index < byGrid.Length; index++)
                Say(string.Create(CultureInfo.InvariantCulture, $"  {byGrid[index].Form.Label} width {byGrid[index].Width}: pr38_grid_bytes {byGrid[index].Pr38Grid}"));
        }

        internal static Matrix Load()
        {
            var identities = EnvList(FormsVariable, AllForms, AllowedForms);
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
            var classes = EnvList(ClassesVariable, BarClasses, BarClassNames);
            var lanes = EnvInts(GridVariable, [114]);
            if (lanes.Length != 1)
                throw new InvalidOperationException(GridVariable + " must be one lane count");
            var widths = EnvInts(WidthsVariable, DefaultWidths);
            var skip = Environment.GetEnvironmentVariable(SkipVariable) ?? "none";
            if (!string.Equals(skip, "grid", StringComparison.Ordinal) && !string.Equals(skip, "block", StringComparison.Ordinal) && !string.Equals(skip, "none", StringComparison.Ordinal))
                throw new InvalidOperationException(SkipVariable + " must be grid or block (or unset), not \"" + skip + "\"");
            var pairs = new List<Pair>();
            for (var formIndex = 0; formIndex < forms.Count; formIndex++)
            {
                for (var widthIndex = 0; widthIndex < widths.Length; widthIndex++)
                {
                    var bytes = LaneBytes(forms[formIndex], widths[widthIndex], rows[0], false);
                    var grid = bytes.Grid;
                    var block = bytes.Block;
                    var pair = new Pair(forms[formIndex], widths[widthIndex], block, grid, true);
                    var runs = skip switch
                    {
                        "grid" => pair.FitsGrid,
                        "block" => pair.FitsBlock,
                        _ => true
                    };
                    pairs.Add(pair with { Runs = runs });
                }
            }

            return new Matrix([.. forms], widths, lanes[0], classes, rows, shard, [.. pairs], skip);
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
