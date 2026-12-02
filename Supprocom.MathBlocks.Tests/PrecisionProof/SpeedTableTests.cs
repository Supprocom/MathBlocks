namespace Supprocom.MathBlocks.Tests.PrecisionProof;

/// <summary>Contains tests of the speed-table renderer over a synthetic cost-matrix file.</summary>
public sealed class SpeedTableTests : IDisposable
{
    private readonly string folder = Path.Combine(Path.GetTempPath(), "mathblocks-speed-" + Guid.NewGuid().ToString("N"));

    /// <summary>Creates the temporary folder.</summary>
    public SpeedTableTests() => Directory.CreateDirectory(folder);

    /// <summary>The device table shows Single, Double native and Double soft with their ratios; a missing cell shows n/a; other candidates are left out.</summary>
    [Fact]
    public void DeviceTableHasThePrecisionsAndRatios()
    {
        var lines = new List<string> { CostRow.Header };
        lines.Add(new CostRow("scalar.add", "Single", "device", "Typical", 1000, 0.001, 0.001, "3060 Ti", "ref", "events").Line());
        lines.Add(new CostRow("scalar.add", "Single", "device", "Mixed", 1000, 0.002, 0.002, "3060 Ti", "ref", "events").Line());
        lines.Add(new CostRow("scalar.add", "Double", "device", "Typical", 1000, 0.004, 0.004, "3060 Ti", "ref", "events").Line());
        lines.Add(new CostRow("scalar.add", "Double", "device", "Mixed", 1000, 0.004, 0.004, "3060 Ti", "ref", "events").Line());
        lines.Add(new CostRow("scalar.add", "Double", "device-soft", "Typical", 1000, 0.040, 0.040, "3060 Ti", "ref", "events").Line());
        lines.Add(new CostRow("scalar.add", "Double", "device-soft", "Mixed", 1000, 0.040, 0.040, "3060 Ti", "ref", "events").Line());
        lines.Add(new CostRow("scalar.add", "Single", "device", "Typical", 1000, 0.0001, 0.0001, "3060 Ti", "hw", "events").Line());
        lines.Add(new CostRow("scalar.sine", "Single", "device", "Typical", 1000, 0.003, 0.003, "3060 Ti", "ref", "events").Line());
        var path = Path.Combine(folder, "cost.tsv");
        File.WriteAllLines(path, lines);

        var text = SpeedTable.Render([path], "ref");

        Assert.Contains("## 3060 Ti (device), slowest class", text, StringComparison.Ordinal);
        Assert.Contains("| scalar.add | 2.000 | 4.000 | 40.000 | 2.00x | 10.00x |", text, StringComparison.Ordinal);
        Assert.Contains("| scalar.add | 1.000 | 4.000 | 40.000 | 4.00x | 10.00x |", text, StringComparison.Ordinal);
        Assert.Contains("| scalar.sine | 3.000 | n/a | n/a | n/a | n/a |", text, StringComparison.Ordinal);
        Assert.DoesNotContain("0.100", text, StringComparison.Ordinal);
    }

    /// <summary>Removes the temporary folder.</summary>
    public void Dispose() => Directory.Delete(folder, recursive: true);
}
