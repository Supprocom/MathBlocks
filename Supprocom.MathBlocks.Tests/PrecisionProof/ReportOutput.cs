namespace Supprocom.MathBlocks.Tests.PrecisionProof;

/// <summary>Writes a report file to a configured path, creating its folder.</summary>
internal static class ReportOutput
{
    /// <summary>Writes the text to the path and returns the full path.</summary>
    internal static string Write(string path, string text)
    {
        var full = Path.GetFullPath(path);
        var folder = Path.GetDirectoryName(full);
        if (!string.IsNullOrEmpty(folder))
            _ = Directory.CreateDirectory(folder);
        File.WriteAllText(full, text);
        return full;
    }
}
