namespace Supprocom.MathBlocks.Tests.PrecisionProof;

/// <summary>Contains tests of the strict real-data loader over temporary folders that stand in for the allowed ones: what it reads, and everything it must refuse.</summary>
public sealed class RealDataLoaderTests : IDisposable
{
    private readonly string root = Path.Combine(Path.GetTempPath(), "mathblocks-real-" + Guid.NewGuid().ToString("N"));
    private readonly string frames;
    private readonly string outside = Path.Combine(Path.GetTempPath(), "mathblocks-real-outside-" + Guid.NewGuid().ToString("N"));

    /// <summary>Creates the allowed folder and a folder outside it.</summary>
    public RealDataLoaderTests()
    {
        frames = Path.Combine(root, "frames-1s");
        Directory.CreateDirectory(frames);
        Directory.CreateDirectory(outside);
    }

    /// <summary>Rows before the cutoff are read in file order; rows from 2024-12-20 to the end of 2024 inside an earlier file are dropped.</summary>
    [Fact]
    public void ReadsRowsBeforeTheCutoffOnly()
    {
        var path = WriteFile(frames, "CBTF-1s-2024-12-19.jsonl", Row("2024-12-19T23:59:58Z", 1.5, 10), Row("2024-12-19T23:59:59Z", 2.5, 20), Row("2024-12-20T00:00:00Z", 3.5, 30));

        var columns = Loader().Read([path]);

        Assert.Equal([1.5, 2.5], columns.Close);
        Assert.Equal([10d, 20d], columns.Volume);
        Assert.StartsWith("2024-12-19T23:59:58", columns.First, StringComparison.Ordinal);
    }

    /// <summary>The default load takes the files dated before the cutoff, in name order, and never lists the others as candidates.</summary>
    [Fact]
    public void LoadTakesOnlyFilesBeforeTheCutoff()
    {
        _ = WriteFile(frames, "CBTF-1s-2024-12-18.jsonl", Row("2024-12-18T00:00:00Z", 1, 1));
        _ = WriteFile(frames, "CBTF-1s-2024-12-19.jsonl", Row("2024-12-19T00:00:00Z", 2, 2));
        _ = WriteFile(frames, "CBTF-1s-2024-12-20.jsonl", Row("2024-12-20T00:00:00Z", 3, 3));
        _ = WriteFile(frames, "CBTF-1s-2025-01-01.jsonl", Row("2025-01-01T00:00:00Z", 4, 4));

        var columns = new RealDataLoader([root], frames, 10, 100).Load();

        Assert.NotNull(columns);
        Assert.Equal([1d, 2d], columns.Close);
    }

    /// <summary>A row dated 2025 or 2026 makes the loader throw, even in a file with an earlier name.</summary>
    [Theory]
    [InlineData("2025-01-01T00:00:00Z")]
    [InlineData("2026-03-04T00:00:00Z")]
    public void RowOfTheForbiddenYearsThrows(string stamp)
    {
        var path = WriteFile(frames, "CBTF-1s-2024-12-01.jsonl", Row("2024-12-01T00:00:00Z", 1, 1), Row(stamp, 2, 2));

        _ = Assert.Throws<InvalidOperationException>(() => Loader().Read([path]));
    }

    /// <summary>A file named for a day on or after the cutoff is refused before it is opened.</summary>
    [Theory]
    [InlineData("CBTF-1s-2024-12-20.jsonl")]
    [InlineData("CBTF-1s-2025-02-01.jsonl")]
    [InlineData("CBTF-1s-2026-02-01.jsonl")]
    public void FileDatedOnOrAfterTheCutoffThrows(string name)
    {
        var path = WriteFile(frames, name, Row("2024-12-01T00:00:00Z", 1, 1));

        _ = Assert.Throws<InvalidOperationException>(() => Loader().Read([path]));
    }

    /// <summary>A path outside the allowed folders is refused, whether given directly or through ..</summary>
    [Fact]
    public void PathOutsideTheAllowedFoldersThrows()
    {
        var path = WriteFile(outside, "CBTF-1s-2024-12-01.jsonl", Row("2024-12-01T00:00:00Z", 1, 1));
        var sneaky = Path.Combine(frames, "..", "..", Path.GetFileName(outside), "CBTF-1s-2024-12-01.jsonl");

        _ = Assert.Throws<InvalidOperationException>(() => Loader().Read([path]));
        _ = Assert.Throws<InvalidOperationException>(() => Loader().Read([sneaky]));
        _ = Assert.Throws<InvalidOperationException>(() => new RealDataLoader([root], outside, 1, 1).Load());
    }

    /// <summary>A folder named for 2025 or 2026 below the allowed one is refused.</summary>
    [Fact]
    public void FolderNamedForAForbiddenYearThrows()
    {
        var dated = Path.Combine(root, "2026-10-27");
        Directory.CreateDirectory(dated);
        var path = WriteFile(dated, "CBTF-1s-2024-12-01.jsonl", Row("2024-12-01T00:00:00Z", 1, 1));

        _ = Assert.Throws<InvalidOperationException>(() => Loader().Read([path]));
    }

    /// <summary>A link inside the allowed folder that points outside it is refused.</summary>
    [Fact]
    public void LinkOutOfTheAllowedFolderThrows()
    {
        var target = WriteFile(outside, "CBTF-1s-2024-12-01.jsonl", Row("2024-12-01T00:00:00Z", 1, 1));
        var link = Path.Combine(frames, "CBTF-1s-2024-12-02.jsonl");
        File.CreateSymbolicLink(link, target);

        _ = Assert.Throws<InvalidOperationException>(() => Loader().Read([link]));
    }

    /// <summary>A row without a readable date refuses the file.</summary>
    [Fact]
    public void RowWithoutADateThrows()
    {
        var path = WriteFile(frames, "CBTF-1s-2024-12-01.jsonl", "{\"UsdtSpotClosePrice\":1,\"UsdtSpotBaseVolume\":1}");

        _ = Assert.Throws<InvalidOperationException>(() => Loader().Read([path]));
    }

    /// <summary>The default folders are the two the owner allows, and the cutoff is 2024-12-20.</summary>
    [Fact]
    public void DefaultsAreTheAllowedFoldersAndTheCutoff()
    {
        Assert.Equal(new DateOnly(2024, 12, 20), RealDataLoader.Cutoff);
        var loader = new RealDataLoader();
        Assert.Equal("/home/claude/data/cbtf/frames-1s/x", loader.RequireAllowed("/home/claude/data/cbtf/frames-1s/x"));
        _ = Assert.Throws<InvalidOperationException>(() => loader.RequireAllowed("/home/claude/data/patternresearcher/2026-10-27/x"));
        _ = Assert.Throws<InvalidOperationException>(() => loader.RequireAllowed("/home/claude/data/pr-expert/x"));
        _ = Assert.Throws<InvalidOperationException>(() => loader.RequireAllowed("/etc/passwd"));
    }

    /// <summary>Removes the temporary folders.</summary>
    public void Dispose()
    {
        Directory.Delete(root, recursive: true);
        Directory.Delete(outside, recursive: true);
    }

    private static string Row(string stamp, double close, double volume) =>
        string.Create(System.Globalization.CultureInfo.InvariantCulture, $"{{\"OpenTimeUtc\":\"{stamp}\",\"UsdtSpotClosePrice\":{close:R},\"UsdtSpotBaseVolume\":{volume:R}}}");

    private static string WriteFile(string folder, string name, params string[] lines)
    {
        var path = Path.Combine(folder, name);
        File.WriteAllLines(path, lines);
        return path;
    }

    private RealDataLoader Loader() => new([root], frames, 10, 100);
}
