using System.Runtime.CompilerServices;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Finds the root folder of the repository for the tests that read its files.</summary>
internal static class RepositoryRoot
{
    /// <summary>
    /// The nearest folder that holds MathBlocks.slnx, searched upwards from this source file, then from the current folder, then from the output folder.
    /// The solution file is there in a clone and in a git worktree alike.
    /// </summary>
    internal static string Find([CallerFilePath] string sourceFile = "")
    {
        foreach (var start in new[] { Path.GetDirectoryName(sourceFile)!, Directory.GetCurrentDirectory(), AppContext.BaseDirectory })
        {
            var directory = new DirectoryInfo(start);
            while (directory is not null)
            {
                if (File.Exists(Path.Combine(directory.FullName, "MathBlocks.slnx")))
                    return directory.FullName;
                directory = directory.Parent;
            }
        }

        throw new DirectoryNotFoundException("The repository root containing MathBlocks.slnx was not found.");
    }
}
