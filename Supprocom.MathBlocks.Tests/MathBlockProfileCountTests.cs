using System.Reflection;
using System.Xml.Linq;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Contains the tests of the operation counts of the published profiles.</summary>
public sealed class MathBlockProfileCountTests
{
    /// <summary>Verifies each profile's operation count is the number of definitions in its published operations file.</summary>
    [Theory]
    [InlineData("v1", "mathblocks_operations1.ocd", "Profile1OperationCount")]
    [InlineData("v2", "mathblocks_operations2.ocd", "Profile2OperationCount")]
    public void TheProfileCountIsThatOfTheOperationsFile(string version, string file, string constant)
    {
        var document = XDocument.Load(Path.Combine(AppContext.BaseDirectory, "openmath", version, file));
        var profiles = typeof(MathBlockCatalog).Assembly.GetType("Supprocom.MathBlocks.MathBlockInterchangeProfiles", throwOnError: true)!;
        var count = (int)profiles.GetField(constant, BindingFlags.Static | BindingFlags.NonPublic)!.GetRawConstantValue()!;

        Assert.Equal(count, document.Descendants().Count(element => string.Equals(element.Name.LocalName, "CDDefinition", StringComparison.Ordinal)));
    }
}
