using System.ComponentModel;
using System.Diagnostics;
using System.Globalization;
using System.Text;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies tracked repository text files contain no internal process or external product references.</summary>
public sealed class MathBlockRepositoryHygieneTests
{
    private static readonly HashSet<string> BinaryExtensions = new(StringComparer.OrdinalIgnoreCase)
    {
        ".png",
        ".jpg",
        ".jpeg",
        ".gif",
        ".ico",
        ".bmp",
        ".webp",
        ".zip",
        ".gz",
        ".tar",
        ".dll",
        ".exe",
        ".nupkg",
        ".snupkg",
        ".snk",
        ".pdb",
        ".pdf",
        ".woff",
        ".woff2"
    };

    private static readonly HashSet<string> SkippedDirectories = new(StringComparer.OrdinalIgnoreCase)
    {
        ".git",
        "bin",
        "obj"
    };

    /// <summary>Verifies no tracked text file contains forbidden external product or internal process names.</summary>
    [Fact]
    public async Task TrackedTextFilesContainNoForbiddenInternalReferences()
    {
        var root = FindRepositoryRoot();
        string[] forbidden =
        [
            string.Concat("Over", "watch"),
            string.Concat("Pattern", "Researcher")
        ];
        var files = await ListRepositoryFilesAsync(root);
        var offenders = new List<string>();

        foreach (var relativePath in files)
        {
            var fullPath = Path.Combine(root, relativePath.Replace('/', Path.DirectorySeparatorChar));
            if (!File.Exists(fullPath) || IsBinaryExtension(relativePath))
                continue;

            var bytes = await File.ReadAllBytesAsync(fullPath);
            if (bytes.AsSpan().IndexOf((byte)0) >= 0)
                continue;

            ScanText(relativePath, Encoding.UTF8.GetString(bytes), forbidden, offenders);
        }

        Assert.True(
            offenders.Count == 0,
            $"Forbidden references found:{Environment.NewLine}{string.Join(Environment.NewLine, offenders)}");
    }

    private static bool IsBinaryExtension(string path) =>
        BinaryExtensions.Contains(Path.GetExtension(path));

    private static void ScanText(string relativePath, string content, string[] forbidden, List<string> offenders)
    {
        var normalized = relativePath.Replace('\\', '/');
        var remaining = content.AsSpan();
        var lineNumber = 1;

        while (true)
        {
            var lineEnd = remaining.IndexOf('\n');
            var line = lineEnd < 0 ? remaining : remaining[..lineEnd];
            foreach (var term in forbidden)
            {
                if (line.Contains(term.AsSpan(), StringComparison.OrdinalIgnoreCase))
                    offenders.Add(string.Create(CultureInfo.InvariantCulture, $"{normalized}:{lineNumber}: {term}"));
            }

            if (lineEnd < 0)
                break;

            remaining = remaining[(lineEnd + 1)..];
            lineNumber++;
        }
    }

    private static async Task<string[]> ListRepositoryFilesAsync(string root)
    {
        if (Path.Exists(Path.Combine(root, ".git")))
        {
            var tracked = await TryListGitTrackedFilesAsync(root);
            if (tracked is not null)
                return tracked;
        }

        var fallback = new List<string>();
        EnumerateFilesSkippingIgnoredDirectories(root, root, fallback);
        return [.. fallback];
    }

    private static async Task<string[]?> TryListGitTrackedFilesAsync(string root)
    {
        var start = new ProcessStartInfo("git")
        {
            WorkingDirectory = root,
            RedirectStandardOutput = true,
            RedirectStandardError = true,
            StandardOutputEncoding = Encoding.UTF8,
            UseShellExecute = false
        };
        start.ArgumentList.Add("ls-files");
        start.ArgumentList.Add("-z");

        try
        {
            using var process = Process.Start(start);
            if (process is null)
                return null;

            var outputTask = process.StandardOutput.ReadToEndAsync();
            var errorTask = process.StandardError.ReadToEndAsync();
            await process.WaitForExitAsync();
            var output = await outputTask;
            _ = await errorTask;
            return process.ExitCode == 0
                ? output.Split('\0', StringSplitOptions.RemoveEmptyEntries)
                : null;
        }
        catch (Win32Exception)
        {
            return null;
        }
    }

    private static void EnumerateFilesSkippingIgnoredDirectories(string root, string currentDirectory, List<string> results)
    {
        foreach (var file in Directory.EnumerateFiles(currentDirectory))
            results.Add(Path.GetRelativePath(root, file));

        foreach (var directory in Directory.EnumerateDirectories(currentDirectory))
        {
            if (SkippedDirectories.Contains(Path.GetFileName(directory)))
                continue;
            EnumerateFilesSkippingIgnoredDirectories(root, directory, results);
        }
    }

    private static string FindRepositoryRoot()
    {
        var directory = new DirectoryInfo(AppContext.BaseDirectory);
        while (directory is not null)
        {
            if (File.Exists(Path.Combine(directory.FullName, "MathBlocks.slnx")))
                return directory.FullName;
            directory = directory.Parent;
        }

        throw new DirectoryNotFoundException("The repository root containing MathBlocks.slnx was not found.");
    }
}
