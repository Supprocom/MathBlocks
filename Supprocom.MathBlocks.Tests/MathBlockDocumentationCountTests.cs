using System.Globalization;
using System.Text.RegularExpressions;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies that standard-catalog operation counts in repository documentation match the catalog.</summary>
public sealed partial class MathBlockDocumentationCountTests
{
    /// <summary>Checks that every standard-catalog operation count mentioned in a document matches the catalog count.</summary>
    /// <param name="relativePath">The repository-relative path of the document to inspect.</param>
    [Theory]
    [InlineData("README.md")]
    [InlineData("docs/cuda-integration.md")]
    [InlineData("docs/programming-model.md")]
    [InlineData("docs/openmath-api.md")]
    [InlineData("docs/formula-interchange-api.md")]
    [InlineData("formula/v2/README.md")]
    [InlineData("formula/v3/README.md")]
    public void DocumentOperationCountsMatchStandardCatalog(string relativePath)
    {
        ArgumentNullException.ThrowIfNull(relativePath);
        var root = FindRepositoryRoot();
        var fullPath = Path.Combine(root, relativePath.Replace('/', Path.DirectorySeparatorChar));
        var normalized = Whitespace().Replace(File.ReadAllText(fullPath), " ");
        var expected = MathBlockCatalog.Standard.Operations.Count;

        Regex[] patterns =
        [
            CatalogOrAllOperationsCount(),
            StandardWordCount(),
            MappingManifestCount(),
            Profile2DirectMappingsCount()
        ];

        var matchedCount = 0;
        var failures = new List<string>();
        foreach (var pattern in patterns)
        {
            foreach (Match match in pattern.Matches(normalized))
            {
                matchedCount++;
                var actual = int.Parse(match.Groups["count"].Value, CultureInfo.InvariantCulture);
                if (actual != expected)
                {
                    failures.Add(string.Create(
                        CultureInfo.InvariantCulture,
                        $"{relativePath}: matched '{match.Value}' ({actual}), expected {expected}."));
                }
            }
        }

        Assert.True(matchedCount > 0, $"No standard-catalog operation count matched in '{relativePath}'.");
        Assert.Empty(failures);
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

    [GeneratedRegex(@"\s+", RegexOptions.CultureInvariant | RegexOptions.ExplicitCapture, 1000)]
    private static partial Regex Whitespace();

    [GeneratedRegex(@"\b(?:standard catalog contains|holds all|maps all|same|for all) (?<count>\d+) (?:versioned|operations)\b", RegexOptions.CultureInvariant | RegexOptions.ExplicitCapture, 1000)]
    private static partial Regex CatalogOrAllOperationsCount();

    [GeneratedRegex(@"\b(?:all|each of the) (?<count>\d+) standard\b", RegexOptions.CultureInvariant | RegexOptions.ExplicitCapture, 1000)]
    private static partial Regex StandardWordCount();

    [GeneratedRegex(@"\bmapping manifest contains exactly (?<count>\d+) entries\b", RegexOptions.CultureInvariant | RegexOptions.ExplicitCapture, 1000)]
    private static partial Regex MappingManifestCount();

    [GeneratedRegex(@"\bProfile 2 has (?<count>\d+) direct mappings\b", RegexOptions.CultureInvariant | RegexOptions.ExplicitCapture, 1000)]
    private static partial Regex Profile2DirectMappingsCount();
}
