using System.Text;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Exchanges long documents containing surrogate-pair characters at every alignment across buffer boundaries.</summary>
public sealed class MathBlockReadBufferBoundaryTests
{
    // One character of two UTF-16 units and four UTF-8 bytes. A run of them longer than a buffer crosses its boundary
    // inside a character for every start offset but the aligned one, so the four offsets below cover every alignment.
    private const string WideCharacter = "\U0001F600";
    private const int WideCharacters = 5_000;

    /// <summary>Verifies full OpenMath exchange preserves surrogate-pair characters at every alignment.</summary>
    [Theory]
    [InlineData(0)]
    [InlineData(1)]
    [InlineData(2)]
    [InlineData(3)]
    public void OpenMathReadersKeepCharactersAcrossBufferBoundaries(int offset)
    {
        var name = LongName(offset);
        var program = CreateProgram(name);
        var text = MathBlockFormulaInterchange.Export(program, MathBlockFormulaFormat.OpenMath);
        Assert.Contains(name, text, StringComparison.Ordinal);
        var roundTrippedText = Encoding.UTF8.GetString(Encoding.UTF8.GetBytes(text));

        var imported = MathBlockFormulaInterchange.Import(text);
        Assert.True(MathBlockFormulaInterchange.TryImport(roundTrippedText, out var fromUtf8, out var diagnostic));
        Assert.Null(diagnostic);

        foreach (var candidate in new[] { imported, fromUtf8 })
        {
            Assert.True(candidate.Inputs.ContainsKey(name));
            Assert.Equal(program.Fingerprint, candidate.Fingerprint);
        }
    }

    /// <summary>Verifies formula exchange preserves surrogate-pair characters at every alignment across formats.</summary>
    [Theory]
    [InlineData(0)]
    [InlineData(1)]
    [InlineData(2)]
    [InlineData(3)]
    public void FormulaReadersKeepCharactersAcrossBufferBoundaries(int offset)
    {
        var name = LongName(offset);
        var program = CreateProgram(name);
        foreach (var format in new[] { MathBlockFormulaFormat.OpenMath, MathBlockFormulaFormat.ContentMathMl })
        {
            var text = MathBlockFormulaInterchange.Export(program, format, "sum");
            Assert.Contains(name, text, StringComparison.Ordinal);
            var roundTrippedText = Encoding.UTF8.GetString(Encoding.UTF8.GetBytes(text));

            var imported = MathBlockFormulaInterchange.Import(text);
            Assert.True(MathBlockFormulaInterchange.TryImport(roundTrippedText, out var fromUtf8, out var diagnostic));
            Assert.Null(diagnostic);

            foreach (var candidate in new[] { imported, fromUtf8 })
            {
                Assert.True(candidate.Inputs.ContainsKey(name));
                Assert.Equal(program.Fingerprint, candidate.Fingerprint);
            }
        }
    }

    private static string LongName(int offset) =>
        new string('a', offset + 1) + string.Concat(Enumerable.Repeat(WideCharacter, WideCharacters));

    private static MathBlockProgram CreateProgram(string leftName)
    {
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var left = builder.Input(leftName, MathBlockType.Scalar());
        var right = builder.Input("right", MathBlockType.Scalar());
        var sum = builder.Apply("scalar.add", inputs: [left, right]);
        return builder.Output("sum", sum).Build();
    }
}
