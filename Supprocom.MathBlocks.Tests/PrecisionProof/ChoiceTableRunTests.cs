using Supprocom.MathBlocks.Tests.Proof;
using Xunit.Abstractions;

namespace Supprocom.MathBlocks.Tests.PrecisionProof;

/// <summary>
/// Builds the choice table from the files the environment names: MATHBLOCKS_CHOICE_PASS_A and MATHBLOCKS_CHOICE_PASS_B (comma-separated timing TSVs of the two passes, candidate rows and reference rows),
/// MATHBLOCKS_CHOICE_PARITY (comma-separated bit-parity TSVs) and MATHBLOCKS_CHOICE_OUT (the output file; default choice-table.tsv in the proof report folder). Without them it does nothing and says so.
/// </summary>
public sealed class ChoiceTableRunTests(ITestOutputHelper output)
{
    /// <summary>Applies the owner's rule to the two passes and writes the table.</summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void ChoiceTableIsBuiltFromTwoPasses()
    {
        var passA = Paths("MATHBLOCKS_CHOICE_PASS_A");
        var passB = Paths("MATHBLOCKS_CHOICE_PASS_B");
        var parity = Paths("MATHBLOCKS_CHOICE_PARITY");
        if (passA.Length == 0 || passB.Length == 0)
        {
            output.WriteLine("Choice table not built: MATHBLOCKS_CHOICE_PASS_A and MATHBLOCKS_CHOICE_PASS_B name no files.");
            return;
        }

        var entries = ChoiceTableBuilder.Build(passA, passB, parity);
        var text = ChoiceTableBuilder.Render(entries);
        var configured = Environment.GetEnvironmentVariable("MATHBLOCKS_CHOICE_OUT");
        var path = string.IsNullOrEmpty(configured) ? ProofReport.WriteText("choice-table.tsv", text) : ReportOutput.Write(configured, text);
        output.WriteLine(string.Create(System.Globalization.CultureInfo.InvariantCulture, $"Choice table: {entries.Count} rows written to {path}"));
        Assert.NotEmpty(entries);
    }

    private static string[] Paths(string variable) =>
        (Environment.GetEnvironmentVariable(variable) ?? string.Empty).Split(',', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries);
}
