using System.Diagnostics;
using System.Globalization;
using System.Text;
using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests.Proof;

/// <summary>
/// Times one-node MathBlocksCUDAProgram graphs of the window forms (quantile at 0.25 and 0.75: 28 variants), per width (MATHBLOCKS_GRAPH_WINDOW_WIDTHS, default 3,21,89,168) and rows
/// (MATHBLOCKS_GRAPH_WINDOW_ROWS, default 4096,262144) and resident launches per sample (MATHBLOCKS_GRAPH_WINDOW_CALLS, default 1; with K above 1 a sample is K launches and one synchronization, recorded as elapsed / K). The small row count shows the per-launch overhead, the large one the per-row cost. Each cell is compiled once, outside the timing; the timed
/// section is the resident graph launch plus the stream synchronization (inputs uploaded once, outputs not downloaded), one warm-up and the median of 15 runs. The TSV is graph-window-timing.tsv.
/// </summary>
[Collection("CudaCard")]
public sealed class GraphRouteWindowTimingTests
{
    private const string WidthsVariable = "MATHBLOCKS_GRAPH_WINDOW_WIDTHS";
    private const string RowsVariable = "MATHBLOCKS_GRAPH_WINDOW_ROWS";
    private const string CallsVariable = "MATHBLOCKS_GRAPH_WINDOW_CALLS";
    private const string QuantileIdentity = "window.vector.quantile@1";
    private const int Runs = 15;

    private static readonly (string Identity, float Probability)[] Forms =
    [
        ("window.information.binary-shannon-entropy@1", float.NaN),
        ("window.information.gini-impurity@1", float.NaN),
        ("window.information.shannon-entropy@1", float.NaN),
        ("window.path.maximum-decline@1", float.NaN),
        ("window.path.maximum-relative-decline@1", float.NaN),
        ("window.path.total-variation@1", float.NaN),
        ("window.path.turning-point-count@1", float.NaN),
        ("window.path.zero-crossing-count@1", float.NaN),
        ("window.statistics.interquartile-range@1", float.NaN),
        ("window.statistics.median-absolute-deviation@1", float.NaN),
        ("window.statistics.population-excess-kurtosis@1", float.NaN),
        ("window.statistics.population-skewness@1", float.NaN),
        ("window.statistics.population-standard-deviation@1", float.NaN),
        ("window.statistics.root-mean-square@1", float.NaN),
        ("window.statistics.sample-standard-deviation@1", float.NaN),
        ("window.vector.arg-maximum@1", float.NaN),
        ("window.vector.arg-minimum@1", float.NaN),
        ("window.vector.geometric-mean@1", float.NaN),
        ("window.vector.l1-norm@1", float.NaN),
        ("window.vector.l2-norm@1", float.NaN),
        ("window.vector.maximum@1", float.NaN),
        ("window.vector.mean@1", float.NaN),
        ("window.vector.median@1", float.NaN),
        ("window.vector.minimum@1", float.NaN),
        (QuantileIdentity, 0.25f),
        (QuantileIdentity, 0.75f),
        ("window.vector.standardize@1", float.NaN),
        ("window.vector.sum@1", float.NaN)
    ];

    /// <summary>Records the wall time of every window form's one-node graph program; asserts only that every cell ran.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    [Trait("Category", "Performance")]
    public void GraphRouteWindowOpsTiming()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var widths = ParseList(WidthsVariable, [3, 21, 89, 168]);
        var rowCounts = ParseList(RowsVariable, [4096, 262144]);
        var calls = ParseList(CallsVariable, [1])[0];
        var table = new StringBuilder(calls == 1 ? "form\twidth\trows\tlaunches\tmedian_ns\tns_per_row\n" : "form\twidth\trows\tlaunches\tmedian_ns\tns_per_row\tcalls_per_sample\n");
        Console.WriteLine(string.Concat("calls per sample: ", calls.ToString(CultureInfo.InvariantCulture)));
        var ran = 0;
        var expected = Forms.Length * widths.Length * rowCounts.Length;
        var worker = new MathBlocksCUDAWorker();
        foreach (var rows in rowCounts)
        {
            var series = MathBlockValue.Vector(VectorBlockCalls.Clean(ProofSets.ForRows(rows, includeSpoof: false)[0].First), MathBlockUnit.Dimensionless);
            var inputs = new Dictionary<string, MathBlockValue>(StringComparer.Ordinal) { ["series"] = series };
            foreach (var (identity, probability) in Forms)
            {
                var label = float.IsNaN(probability) ? identity : string.Concat(identity, "@q", probability.ToString("0.00", CultureInfo.InvariantCulture));
                var summary = new StringBuilder(label).Append(':');
                foreach (var width in widths)
                {
                    var contract = MathBlockCudaDeviceModule.GetOperation(identity);
                    var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
                    var nodes = new List<int> { builder.Input("series", series.Type) };
                    if (!float.IsNaN(probability))
                        nodes.Add(builder.Constant(MathBlockValue.Scalar(probability)));
                    nodes.Add(builder.Constant(MathBlockValue.Scalar(width)));
                    nodes.Add(builder.Constant(MathBlockValue.Scalar(0f)));
                    builder.Output("result", builder.Apply(contract.Identifier, contract.Version, nodes.ToArray()));
                    using var program = worker.Compile(builder.Build(), inputs);
                    var launches = program.Launches.Count;
                    program.UploadInputs(inputs);
                    program.ExecuteResident();
                    program.Synchronize();
                    var times = new double[Runs];
                    for (var run = 0; run < Runs; run++)
                    {
                        var start = Stopwatch.GetTimestamp();
                        for (var call = 0; call < calls; call++)
                            program.ExecuteResident();
                        program.Synchronize();
                        times[run] = Stopwatch.GetElapsedTime(start).TotalNanoseconds / calls;
                    }

                    Array.Sort(times);
                    var median = times[Runs / 2];
                    var perRow = median / rows;
                    table.Append(label).Append('\t').Append(width.ToString(CultureInfo.InvariantCulture)).Append('\t').Append(rows.ToString(CultureInfo.InvariantCulture))
                        .Append('\t').Append(launches.ToString(CultureInfo.InvariantCulture)).Append('\t').Append(median.ToString("F0", CultureInfo.InvariantCulture))
                        .Append('\t').Append(perRow.ToString("F4", CultureInfo.InvariantCulture));
                    if (calls != 1)
                        table.Append('\t').Append(calls.ToString(CultureInfo.InvariantCulture));
                    table.Append('\n');
                    summary.Append(" w").Append(width.ToString(CultureInfo.InvariantCulture)).Append(" r").Append(rows.ToString(CultureInfo.InvariantCulture))
                        .Append(" l").Append(launches.ToString(CultureInfo.InvariantCulture)).Append(' ').Append(median.ToString("F0", CultureInfo.InvariantCulture)).Append("ns;");
                    ran++;
                }

                Console.WriteLine(summary.ToString());
            }
        }

        _ = ProofReport.WriteText("graph-window-timing.tsv", table.ToString());
        Assert.Equal(expected, ran);
    }

    private static int[] ParseList(string variable, int[] defaults)
    {
        var text = Environment.GetEnvironmentVariable(variable);
        if (string.IsNullOrWhiteSpace(text))
            return defaults;
        var parts = text.Split(',', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries);
        var values = new int[parts.Length];
        for (var index = 0; index < parts.Length; index++)
        {
            if (!int.TryParse(parts[index], NumberStyles.Integer, CultureInfo.InvariantCulture, out values[index]) || values[index] < 1)
                throw new InvalidOperationException(string.Concat(variable, " has a malformed value: ", text));
        }

        return values.Length == 0 ? throw new InvalidOperationException(variable + " is empty") : values;
    }
}
