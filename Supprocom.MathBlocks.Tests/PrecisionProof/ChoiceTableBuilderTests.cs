namespace Supprocom.MathBlocks.Tests.PrecisionProof;

/// <summary>Contains tests of the choice-table builder over temporary pass, parity and table files.</summary>
public sealed class ChoiceTableBuilderTests : IDisposable
{
    private const string Header = "op\tprecision\troute\tclass\trows\tbest_ms\tmedian_ms\tns_per_row\ttarget\tcandidate\ttimer\n";
    private readonly string folder = Path.Combine(Path.GetTempPath(), "mathblocks-choice-" + Guid.NewGuid().ToString("N"));

    /// <summary>Creates the temporary folder.</summary>
    public ChoiceTableBuilderTests() => Directory.CreateDirectory(folder);

    /// <summary>The slowest class of a candidate decides, the winner and the losers are written, and the table has the documented columns.</summary>
    [Fact]
    public void TablesOfTwoPassesAndParityAreCombined()
    {
        var passA = Write("a.tsv", Header + Row("floor", "ref", "Typical", 10d) + Row("floor", "ref", "Mixed", 20d) + Row("floor", "hw", "Typical", 2d) + Row("floor", "hw", "Mixed", 8d) + Row("floor", "bits", "Typical", 1d) + Row("floor", "bits", "Mixed", 1d));
        var passB = Write("b.tsv", Header + Row("floor", "ref", "Typical", 10d) + Row("floor", "ref", "Mixed", 20.5d) + Row("floor", "hw", "Typical", 2d) + Row("floor", "hw", "Mixed", 8.2d) + Row("floor", "bits", "Typical", 1d) + Row("floor", "bits", "Mixed", 1d));
        var parity = Write("p.tsv", "op\tprecision\troute\ttarget\tcandidate\tresult\nfloor\tSingle\tcoreclr\tcpu\thw\tequal\nfloor\tSingle\tcoreclr\tcpu\tbits\tDIFFERENT\n");

        var entries = ChoiceTableBuilder.Build([passA], [passB], [parity]);

        var entry = Assert.Single(entries);
        Assert.Equal("hw", entry.Chosen);
        Assert.Equal(12d, entry.MarginA!.Value, 9);
        Assert.Equal(12.3d, entry.MarginB!.Value, 9);
        var lines = ChoiceTableBuilder.Render(entries).Split('\n', StringSplitOptions.RemoveEmptyEntries);
        Assert.Equal(ChoiceTableBuilder.Header, lines[0]);
        Assert.StartsWith("floor\tSingle\tcoreclr\tcpu\thw\t12\t12.3\t", lines[1], StringComparison.Ordinal);
    }

    /// <summary>A candidate without a parity row is not chosen.</summary>
    [Fact]
    public void CandidateWithoutParityRowKeepsTheReference()
    {
        var pass = Write("a.tsv", Header + Row("floor", "ref", "Typical", 10d) + Row("floor", "hw", "Typical", 1d));
        var parity = Write("p.tsv", "op\tprecision\troute\ttarget\tcandidate\tresult\n");

        var entry = Assert.Single(ChoiceTableBuilder.Build([pass], [pass], [parity]));

        Assert.Equal(ChoiceRule.ReferenceName, entry.Chosen);
    }

    /// <summary>A key with no reference row in a pass cannot be decided.</summary>
    [Fact]
    public void MissingReferenceIsAnError()
    {
        var pass = Write("a.tsv", Header + Row("floor", "hw", "Typical", 1d));
        var parity = Write("p.tsv", "op\tprecision\troute\ttarget\tcandidate\tresult\n");

        _ = Assert.Throws<InvalidDataException>(() => ChoiceTableBuilder.Build([pass], [pass], [parity]));
    }

    /// <summary>A file without a required column is refused with its name.</summary>
    [Fact]
    public void MissingColumnIsAnError()
    {
        var pass = Write("a.tsv", "op\tprecision\n");

        var error = Assert.Throws<InvalidDataException>(() => ChoiceTableBuilder.Build([pass], [pass], []));

        Assert.Contains("route", error.Message, StringComparison.Ordinal);
    }

    /// <summary>Removes the temporary folder.</summary>
    public void Dispose() => Directory.Delete(folder, recursive: true);

    private static string Row(string op, string candidate, string className, double nanoseconds) =>
        string.Create(System.Globalization.CultureInfo.InvariantCulture, $"{op}\tSingle\tcoreclr\t{className}\t1000\t1\t1\t{nanoseconds:G6}\tcpu\t{candidate}\twall\n");

    private string Write(string name, string text)
    {
        var path = Path.Combine(folder, name);
        File.WriteAllText(path, text);
        return path;
    }
}
