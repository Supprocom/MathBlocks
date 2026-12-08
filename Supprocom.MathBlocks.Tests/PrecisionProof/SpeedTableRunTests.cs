using Supprocom.MathBlocks.Tests.Proof;
using Xunit.Abstractions;

namespace Supprocom.MathBlocks.Tests.PrecisionProof;

/// <summary>
/// Renders the speed table from the cost-matrix TSVs named by MATHBLOCKS_SPEED_INPUT (comma-separated), for the candidate in MATHBLOCKS_SPEED_CANDIDATE (default ref), to MATHBLOCKS_SPEED_OUT
/// (default speed-table.md in the proof report folder). Without input it does nothing and says so.
/// </summary>
public sealed class SpeedTableRunTests(ITestOutputHelper output)
{
    /// <summary>Writes the Markdown speed table.</summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void SpeedTableIsRendered()
    {
        var inputs = (Environment.GetEnvironmentVariable("MATHBLOCKS_SPEED_INPUT") ?? string.Empty).Split(',', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries);
        if (inputs.Length == 0)
        {
            output.WriteLine("Speed table not built: MATHBLOCKS_SPEED_INPUT names no files.");
            return;
        }

        var candidate = Environment.GetEnvironmentVariable("MATHBLOCKS_SPEED_CANDIDATE") is { Length: > 0 } named ? named : ChoiceRule.ReferenceName;
        var text = SpeedTable.Render(inputs, candidate);
        var configured = Environment.GetEnvironmentVariable("MATHBLOCKS_SPEED_OUT");
        var path = string.IsNullOrEmpty(configured) ? ProofReport.WriteText("speed-table.md", text) : ReportOutput.Write(configured, text);
        output.WriteLine($"Speed table written to {path}");
        Assert.Contains("| op |", text, StringComparison.Ordinal);
    }
}
