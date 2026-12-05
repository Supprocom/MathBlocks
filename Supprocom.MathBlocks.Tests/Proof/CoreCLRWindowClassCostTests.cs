using System.Diagnostics;
using System.Globalization;
using System.Text;
using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests.Proof;

/// <summary>
/// The CoreCLR cost of three window forms per input class, the counterpart of LaneWindowRouteTests' cost matrix on the CoreCLR route: window.vector.standardize@1,
/// window.path.maximum-relative-decline@1 and window.statistics.population-excess-kurtosis@1 at widths 3, 21 and 89 over 262,144 rows. The classes and their columns are the lane cost matrix's default
/// classes (the nine ProofSets classes including Spoof, SignedZeros and Ties); the operands are (x, width, fill 0) and the evaluation is the operation's EvaluateCoreCLR, the reference the lane parity Facts
/// compare against. Per cell: one warm-up, then the median of five timed runs. It reports and asserts only that every cell ran with a finite time above zero. The environment can change the matrix:
/// <c>MATHBLOCKS_WINDOW_FORMS</c> and <c>MATHBLOCKS_WINDOW_WIDTHS</c> (comma lists, as in the lane Facts, without quantile) and <c>MATHBLOCKS_CPU_CLASS_COST_TSV</c> (a file the TSV is also written to) and <c>MATHBLOCKS_CPU_CLASS_COST_ROUTE</c>: "value" (the default) times the contract's value overload, "span" times the allocation-free span overload
/// (EvaluateCoreCLR(ReadOnlySpan, Span, MathBlockDomainOptions)) that reaches the CoreCLR window kernels; the TSV names the route in its last column.
/// </summary>
public sealed class CoreCLRWindowClassCostTests
{
    private const string FormsVariable = "MATHBLOCKS_WINDOW_FORMS";
    private const string WidthsVariable = "MATHBLOCKS_WINDOW_WIDTHS";
    private const string TsvVariable = "MATHBLOCKS_CPU_CLASS_COST_TSV";
    private const string RouteVariable = "MATHBLOCKS_CPU_CLASS_COST_ROUTE";
    private const string ValueRoute = "value";
    private const string SpanRoute = "span";
    private const string QuantileIdentity = "window.vector.quantile@1";
    private const string Typical = "Typical";
    private const int Rows = 262_144;
    private const int Runs = 5;

    private static readonly string[] DefaultForms =
    [
        "window.vector.standardize@1", "window.path.maximum-relative-decline@1", "window.statistics.population-excess-kurtosis@1"
    ];

    private static readonly int[] DefaultWidths = [3, 21, 89];

    // The lane cost matrix's default classes (LaneWindowRouteTests.BarClasses).
    private static readonly string[] Classes = [Typical, "Counts", "Extreme", "NearOverflow", "Subnormal", "Invalid", "DomainEdge", "Mixed", "Spoof", "SignedZeros", "Ties"];

    /// <summary>Times EvaluateCoreCLR of the three window forms per class and writes the per-class ns/row and its ratio to Typical; asserts only that every cell ran with a finite time above zero.</summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void CoreCLRWindowClassCostProfile()
    {
        var forms = ParseForms();
        var widths = ParseWidths();
        var route = ParseRoute();
        var span = string.Equals(route, SpanRoute, StringComparison.Ordinal);
        var output = span ? new float[Rows] : [];
        var domain = new MathBlockDomainOptions();
        var table = new StringBuilder("form\twidth\trows\tclass\tns_per_row\tratio_to_typical\troute\n");
        var expected = forms.Length * widths.Length * Classes.Length;
        var ran = 0;
        var bad = new List<string>();
        var perRow = new double[forms.Length * widths.Length * Classes.Length];
        var sink = 0;
        for (var classIndex = 0; classIndex < Classes.Length; classIndex++)
        {
            var column = ClassColumn(Classes[classIndex]);
            for (var formIndex = 0; formIndex < forms.Length; formIndex++)
            {
                var operation = MathBlockCudaDeviceModule.GetOperation(forms[formIndex]);
                for (var widthIndex = 0; widthIndex < widths.Length; widthIndex++)
                {
                    MathBlockValue[] inputs = [column, MathBlockValue.Scalar(widths[widthIndex]), MathBlockValue.Scalar(VectorBlockCalls.Fill)];
                    sink += Evaluate(operation, inputs, span, output, domain) ? 1 : 0;
                    var times = new double[Runs];
                    for (var run = 0; run < Runs; run++)
                    {
                        var start = Stopwatch.GetTimestamp();
                        sink += Evaluate(operation, inputs, span, output, domain) ? 1 : 0;
                        times[run] = Stopwatch.GetElapsedTime(start).TotalNanoseconds;
                    }

                    Array.Sort(times);
                    var value = times[Runs / 2] / Rows;
                    perRow[(((formIndex * widths.Length) + widthIndex) * Classes.Length) + classIndex] = value;
                    if (!double.IsFinite(value) || value <= 0)
                        bad.Add(string.Create(CultureInfo.InvariantCulture, $"{forms[formIndex]} width {widths[widthIndex]} class {Classes[classIndex]}: time {value}"));
                    ran++;
                }
            }
        }

        for (var formIndex = 0; formIndex < forms.Length; formIndex++)
        {
            for (var widthIndex = 0; widthIndex < widths.Length; widthIndex++)
            {
                var typical = perRow[((formIndex * widths.Length) + widthIndex) * Classes.Length];
                for (var classIndex = 0; classIndex < Classes.Length; classIndex++)
                {
                    var value = perRow[(((formIndex * widths.Length) + widthIndex) * Classes.Length) + classIndex];
                    table.Append(string.Create(CultureInfo.InvariantCulture, $"{forms[formIndex]}\t{widths[widthIndex]}\t{Rows}\t{Classes[classIndex]}\t{value:F3}\t{value / typical:F2}\t{route}\n"));
                }
            }
        }

        var text = table.ToString();
        Console.WriteLine(text);
        Console.WriteLine(string.Create(CultureInfo.InvariantCulture, $"valid results {sink}"));
        var path = Environment.GetEnvironmentVariable(TsvVariable);
        if (!string.IsNullOrEmpty(path))
        {
            var folder = Path.GetDirectoryName(Path.GetFullPath(path));
            if (!string.IsNullOrEmpty(folder))
                Directory.CreateDirectory(folder);
            File.WriteAllText(path, text);
        }

        Assert.Empty(bad);
        Assert.Equal(expected, ran);
    }

    // The column of a class at the rows, as the lane cost matrix builds it (LaneWindowRouteTests.BarColumn): the ProofSets classes (first operand cleaned of non-finite rows as the host does) and the
    // SignedZeros and Ties classes of ProductRouteBlocks.
    private static MathBlockValue ClassColumn(string className)
    {
        if (string.Equals(className, ProductRouteBlocks.SignedZeros, StringComparison.Ordinal) || string.Equals(className, ProductRouteBlocks.Ties, StringComparison.Ordinal))
            return ProductRouteBlocks.Required("vector.add@1", className, Rows)[0];
        var sets = ProofSets.ForRows(Rows, includeSpoof: true);
        for (var index = 0; index < sets.Length; index++)
        {
            if (string.Equals(sets[index].Name, className, StringComparison.Ordinal))
                return MathBlockValue.Vector(VectorBlockCalls.Clean(sets[index].First), MathBlockUnit.Dimensionless);
        }

        throw new InvalidOperationException("The proof sets have no class " + className);
    }

    private static bool Evaluate(MathBlockCudaOperationContract operation, MathBlockValue[] inputs, bool span, float[] output, MathBlockDomainOptions domain) =>
        span ? operation.EvaluateCoreCLR(inputs, output, domain).IsValid : operation.EvaluateCoreCLR(inputs).IsValid;

    private static string ParseRoute()
    {
        var text = Environment.GetEnvironmentVariable(RouteVariable);
        if (string.IsNullOrEmpty(text) || string.Equals(text, ValueRoute, StringComparison.Ordinal))
            return ValueRoute;
        if (string.Equals(text, SpanRoute, StringComparison.Ordinal))
            return SpanRoute;
        throw new InvalidOperationException(RouteVariable + " holds \"" + text + "\"; it is \"" + ValueRoute + "\" or \"" + SpanRoute + "\"");
    }

    private static string[] ParseForms()
    {
        var text = Environment.GetEnvironmentVariable(FormsVariable);
        if (text is null)
            return DefaultForms;
        var items = text.Split(',', StringSplitOptions.TrimEntries);
        for (var index = 0; index < items.Length; index++)
        {
            if (string.Equals(items[index], QuantileIdentity, StringComparison.Ordinal))
                throw new InvalidOperationException(FormsVariable + " names the quantile form, which this profile does not run");
            if (Array.IndexOf(items, items[index]) != index)
                throw new InvalidOperationException(FormsVariable + " names \"" + items[index] + "\" twice");
            _ = MathBlockCudaDeviceModule.GetOperation(items[index]);
        }

        return items;
    }

    private static int[] ParseWidths()
    {
        var text = Environment.GetEnvironmentVariable(WidthsVariable);
        if (text is null)
            return DefaultWidths;
        var items = text.Split(',', StringSplitOptions.TrimEntries);
        var values = new int[items.Length];
        for (var index = 0; index < items.Length; index++)
        {
            if (!int.TryParse(items[index], NumberStyles.None, CultureInfo.InvariantCulture, out values[index]) || values[index] < 1)
                throw new InvalidOperationException(WidthsVariable + " holds \"" + items[index] + "\", which is not a positive integer");
        }

        return values;
    }
}
