namespace Supprocom.MathBlocks.Tests.Proof;

/// <summary>
/// Writes the proof tables. A file is written only when the environment variable <c>MATHBLOCKS_PROOF_OUT</c> names a folder; otherwise nothing is written and the tables stay in the test output.
/// </summary>
internal static class ProofReport
{
    private const string FolderVariable = "MATHBLOCKS_PROOF_OUT";

    /// <summary>Writes a text file into the report folder and returns its path, or returns an empty string when no folder is named.</summary>
    internal static string WriteText(string fileName, string text)
    {
        var folder = Environment.GetEnvironmentVariable(FolderVariable);
        if (string.IsNullOrEmpty(folder))
            return string.Empty;
        Directory.CreateDirectory(folder);
        var path = Path.Combine(folder, fileName);
        File.WriteAllText(path, text);
        return path;
    }
}
