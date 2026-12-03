using System.Globalization;
using System.Text;
using System.Text.Json;

namespace Supprocom.MathBlocks.Tests.PrecisionProof;

/// <summary>
/// Reads real market columns from the cbtf 1-second frames (one JSON object per line, as <c>Proof.ProofRealData</c> reads them) under strict limits. A path outside the allowed folders
/// (/home/claude/data/patternresearcher, /home/claude/data/cbtf, after links are followed), a path with a segment naming 2025 or 2026 below the folder, a file named for a day on or after 2024-12-20,
/// and any row dated 2025 or later, or without a date that can be read, make the loader throw; rows dated from 2024-12-20 to 2024-12-31 inside an earlier file are dropped.
/// Listing a folder reads names only.
/// </summary>
internal sealed class RealDataLoader : IRealColumnSource
{
    /// <summary>The first day that must not be read.</summary>
    internal static readonly DateOnly Cutoff = new(2024, 12, 20);

    /// <summary>The folder of the frames that the default load reads.</summary>
    internal const string FramesFolder = "/home/claude/data/cbtf/frames-1s";

    private const string TimeMarker = "\"OpenTimeUtc\":\"";
    private const string CloseField = "UsdtSpotClosePrice";
    private const string VolumeField = "UsdtSpotBaseVolume";
    private const int DefaultFiles = 2;
    private const int DefaultRowsPerFile = 60_000;

    private static readonly string[] DefaultRoots = ["/home/claude/data/patternresearcher", "/home/claude/data/cbtf"];

    private readonly string[] roots;
    private readonly string folder;
    private readonly int fileCount;
    private readonly int rowsPerFile;

    /// <summary>Creates a loader over the default folders and frames.</summary>
    internal RealDataLoader()
        : this(DefaultRoots, FramesFolder, DefaultFiles, DefaultRowsPerFile)
    {
    }

    /// <summary>Creates a loader over given allowed roots (tests use their own), the folder to read the files of, and the limits.</summary>
    internal RealDataLoader(string[] roots, string folder, int fileCount, int rowsPerFile)
    {
        this.roots = new string[roots.Length];
        for (var index = 0; index < this.roots.Length; index++)
            this.roots[index] = Path.GetFullPath(roots[index]);
        this.folder = folder;
        this.fileCount = fileCount;
        this.rowsPerFile = rowsPerFile;
    }

    /// <summary>Loads the default columns, or returns null when the data is not on this machine.</summary>
    internal static RealColumns? LoadDefault() => new RealDataLoader().Load();

    /// <summary>Loads the first files of the folder, in name order, that are dated before the cutoff.</summary>
    public RealColumns? Load()
    {
        var folderPath = RequireAllowed(folder);
        if (!Directory.Exists(folderPath))
            return null;
        var files = Directory.GetFiles(folderPath, "CBTF-1s-*.jsonl");
        Array.Sort(files, StringComparer.Ordinal);
        var chosen = new List<string>();
        for (var index = 0; index < files.Length && chosen.Count < fileCount; index++)
        {
            if (FileDay(files[index]) is { } day && day < Cutoff)
                chosen.Add(files[index]);
        }

        return chosen.Count == 0 ? null : Read([.. chosen]);
    }

    /// <summary>Reads the given files; each is checked before it is opened.</summary>
    internal RealColumns Read(string[] paths)
    {
        var close = new List<double>();
        var volume = new List<double>();
        var stamps = new List<string>();
        for (var index = 0; index < paths.Length; index++)
        {
            var path = RequireAllowed(paths[index]);
            var day = FileDay(path) ?? throw new InvalidOperationException("The file name " + Path.GetFileName(path) + " has no date; it is not read.");
            if (day >= Cutoff)
                throw new InvalidOperationException("The file " + Path.GetFileName(path) + " is dated " + day.ToString("yyyy-MM-dd", CultureInfo.InvariantCulture) + ", on or after the cutoff; it is not read.");
            ReadFile(path, close, volume, stamps);
        }

        return new RealColumns([.. close], [.. volume], paths, stamps.Count > 0 ? stamps[0] : string.Empty, stamps.Count > 0 ? stamps[^1] : string.Empty);
    }

    /// <summary>
    /// Returns the full path when it is inside an allowed folder (links followed), and throws otherwise. Segments below the folder that name 2025 or 2026 are refused.
    /// </summary>
    internal string RequireAllowed(string path)
    {
        var full = Path.GetFullPath(path);
        Check(full);
        FileSystemInfo? info = Directory.Exists(full) ? new DirectoryInfo(full) : new FileInfo(full);
        while (info is not null && IsBelowRoot(info.FullName))
        {
            if (info.Exists && info.LinkTarget is not null && info.ResolveLinkTarget(returnFinalTarget: true) is { } target)
                Check(Path.GetFullPath(target.FullName));
            info = info is FileInfo file ? file.Directory : ((DirectoryInfo)info).Parent;
        }

        return full;
    }

    /// <summary>The day in a file name of the form CBTF-1s-yyyy-MM-dd.jsonl, or null.</summary>
    internal static DateOnly? FileDay(string path)
    {
        var name = Path.GetFileNameWithoutExtension(path);
        return name.Length >= 10 && DateOnly.TryParseExact(name[^10..], "yyyy-MM-dd", CultureInfo.InvariantCulture, DateTimeStyles.None, out var day) ? day : null;
    }

    private bool IsBelowRoot(string full)
    {
        for (var index = 0; index < roots.Length; index++)
        {
            if (full.StartsWith(roots[index].TrimEnd(Path.DirectorySeparatorChar) + Path.DirectorySeparatorChar, StringComparison.Ordinal))
                return true;
        }

        return false;
    }

    private void Check(string full)
    {
        for (var index = 0; index < roots.Length; index++)
        {
            var root = roots[index].TrimEnd(Path.DirectorySeparatorChar);
            if (string.Equals(full, root, StringComparison.Ordinal))
                return;
            if (!full.StartsWith(root + Path.DirectorySeparatorChar, StringComparison.Ordinal))
                continue;
            var below = full[(root.Length + 1)..];
            if (below.Contains("2025", StringComparison.Ordinal) || below.Contains("2026", StringComparison.Ordinal))
                throw new InvalidOperationException("The path " + full + " has a segment dated 2025 or 2026; it is not read.");
            return;
        }

        throw new InvalidOperationException("The path " + full + " is outside the allowed folders; it is not read.");
    }

    private void ReadFile(string path, List<double> close, List<double> volume, List<string> stamps)
    {
        using var reader = new StreamReader(path, Encoding.UTF8);
        var taken = 0;
        while (taken < rowsPerFile && reader.ReadLine() is { } line)
        {
            var day = RowDay(line) ?? throw new InvalidOperationException("A row of " + Path.GetFileName(path) + " has no readable date; the file is refused.");
            if (day.Year >= 2025)
                throw new InvalidOperationException("A row of " + Path.GetFileName(path) + " is dated " + day.Year.ToString(CultureInfo.InvariantCulture) + "; the file is refused.");
            if (day >= Cutoff)
                continue;
            if (!TryColumns(line, out var closing, out var traded, out var stamp))
                continue;
            close.Add(closing);
            volume.Add(traded);
            stamps.Add(stamp);
            taken++;
        }
    }

    // The date of the row, read from the text before the row is parsed.
    private static DateOnly? RowDay(string line)
    {
        var start = line.IndexOf(TimeMarker, StringComparison.Ordinal);
        if (start < 0 || line.Length < start + TimeMarker.Length + 10)
            return null;
        return DateOnly.TryParseExact(line.AsSpan(start + TimeMarker.Length, 10), "yyyy-MM-dd", CultureInfo.InvariantCulture, DateTimeStyles.None, out var day) ? day : null;
    }

    private static bool TryColumns(string line, out double close, out double volume, out string stamp)
    {
        close = 0d;
        volume = 0d;
        stamp = string.Empty;
        using var document = JsonDocument.Parse(line);
        var root = document.RootElement;
        if (!root.TryGetProperty(CloseField, out var closeElement) || closeElement.ValueKind != JsonValueKind.Number || !closeElement.TryGetDouble(out close) || !double.IsFinite(close))
            return false;
        if (!root.TryGetProperty(VolumeField, out var volumeElement) || volumeElement.ValueKind != JsonValueKind.Number || !volumeElement.TryGetDouble(out volume) || !double.IsFinite(volume))
            return false;
        stamp = root.TryGetProperty("OpenTimeUtc", out var opened) ? opened.GetString() ?? string.Empty : string.Empty;
        return true;
    }
}
