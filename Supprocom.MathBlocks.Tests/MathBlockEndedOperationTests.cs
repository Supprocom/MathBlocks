namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies that a saved program with an operation that a release stopped supporting is refused with what replaces it.</summary>
public sealed class MathBlockEndedOperationTests
{
    /// <summary>Checks the message for a version that is gone, in OpenMath and in both formula formats.</summary>
    /// <param name="identifier">The operation.</param>
    /// <param name="ended">The version that is gone.</param>
    /// <param name="current">The version that replaces it.</param>
    [Theory]
    [InlineData("statistics.pseudomedian", 1, 2)]
    [InlineData("window.statistics.pseudomedian", 1, 2)]
    [InlineData("window-valid.statistics.pseudomedian", 1, 2)]
    [InlineData("window.statistics.theil-sen-slope", 1, 2)]
    [InlineData("window-valid.statistics.theil-sen-slope", 1, 2)]
    [InlineData("transport.minimum-assignment", 1, 2)]
    public void ASavedVersionThatIsGoneNamesTheOneThatReplacesIt(string identifier, int ended, int current)
    {
        var message = $"OpenMath operation '{identifier}@{ended}' is not registered; available version(s): {current}.";
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var inputs = MathBlockCatalog.Standard.Get(identifier, current).RegressionCases[0].Inputs
            .Select((value, index) => builder.Input($"x{index}", value.Type))
            .ToArray();
        var program = builder.Output("result", builder.Apply(identifier, current, inputs)).Build();

        var saved = Saved(MathBlockFormulaInterchange.Export(program, MathBlockFormulaFormat.OpenMath));
        Assert.Equal(message, Assert.Throws<FormatException>(() => MathBlockFormulaInterchange.Import(saved)).Message);
        foreach (var format in Enum.GetValues<MathBlockFormulaFormat>())
        {
            var formula = Saved(MathBlockFormulaInterchange.Export(program, format, "result"));
            Assert.Contains(message, Assert.Throws<FormatException>(() => MathBlockFormulaInterchange.Import(formula)).Message, StringComparison.Ordinal);
        }

        string Saved(string document)
        {
            var name = $"op.{identifier}.v";
            Assert.Contains($"{name}{current}", document, StringComparison.Ordinal);
            return document.Replace($"{name}{current}", $"{name}{ended}", StringComparison.Ordinal);
        }
    }
}
