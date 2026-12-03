using System.Text;
using Supprocom.MathBlocks.Tests.Proof;
using Xunit.Abstractions;

namespace Supprocom.MathBlocks.Tests.PrecisionProof;

/// <summary>
/// Runs the cost matrix of <see cref="CostHarness"/> for the operations, precisions and routes the environment names (<see cref="CostSettings"/>) and writes the TSV. It is a measurement, not a proof:
/// it asserts only that something was timed. Without a CUDA device the device routes are skipped with a message; a combination the library does not support yet is skipped with its reason.
/// The TSV goes to MATHBLOCKS_COST_OUT when set, and otherwise to the proof report folder as cost-matrix-&lt;candidate&gt;.tsv (MATHBLOCKS_PROOF_OUT moves that folder).
/// </summary>
public sealed class CostMatrixRunTests(ITestOutputHelper output)
{
    /// <summary>Times the matrix and writes the cost-matrix TSV.</summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void CostMatrixIsTimedAndWritten()
    {
        var settings = CostSettings.FromEnvironment();
        var harness = new CostHarness(settings);
        var rows = harness.Run();
        var text = new StringBuilder(CostRow.Header).Append('\n');
        for (var index = 0; index < rows.Count; index++)
            text.Append(rows[index].Line()).Append('\n');
        var configured = Environment.GetEnvironmentVariable("MATHBLOCKS_COST_OUT");
        var path = string.IsNullOrEmpty(configured)
            ? ProofReport.WriteText("cost-matrix-" + settings.Candidate + ".tsv", text.ToString())
            : ReportOutput.Write(configured, text.ToString());
        output.WriteLine(string.Create(System.Globalization.CultureInfo.InvariantCulture, $"Cost matrix: {rows.Count} rows written to {path}"));
        for (var index = 0; index < harness.Skips.Count; index++)
            output.WriteLine("Skipped " + harness.Skips[index]);
        Assert.NotEmpty(rows);
    }
}
