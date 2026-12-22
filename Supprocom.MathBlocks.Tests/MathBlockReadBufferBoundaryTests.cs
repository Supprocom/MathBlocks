using System.Text;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Reads documents longer than the readers' buffers, with characters that cross the buffer boundaries.</summary>
public sealed class MathBlockReadBufferBoundaryTests
{
    // One character of two UTF-16 units and four UTF-8 bytes. A run of them longer than a buffer crosses its boundary
    // inside a character for every start offset but the aligned one, so the four offsets below cover every alignment.
    private const string WideCharacter = "\U0001F600";
    private const int WideCharacters = 5_000;

    /// <summary>Verifies the OpenMath character and byte readers keep characters that cross a buffer boundary.</summary>
    [Theory]
    [InlineData(0)]
    [InlineData(1)]
    [InlineData(2)]
    [InlineData(3)]
    public async Task OpenMathReadersKeepCharactersAcrossBufferBoundaries(int offset)
    {
        var name = LongName(offset);
        var program = CreateProgram(name);
        var text = MathBlockOpenMath.Export(program);
        Assert.Contains(name, text, StringComparison.Ordinal);
        var bytes = Encoding.UTF8.GetBytes(text);

        var (fromCharacters, fromStream) = ReadOpenMath(text, bytes);
        using var asyncCharacters = new StringReader(text);
        var fromAsyncCharacters = await MathBlockOpenMath.ReadAsync(asyncCharacters);
        using var asyncStream = new MemoryStream(bytes);
        var fromAsyncStream = await MathBlockOpenMath.ReadUtf8Async(asyncStream);

        foreach (var imported in new[] { fromCharacters, fromAsyncCharacters, fromStream, fromAsyncStream })
        {
            Assert.True(imported.Program.Inputs.ContainsKey(name));
            Assert.Equal(program.Fingerprint, imported.Program.Fingerprint);
        }
    }

    /// <summary>Verifies the formula readers keep characters that cross a buffer boundary.</summary>
    [Theory]
    [InlineData(0)]
    [InlineData(1)]
    [InlineData(2)]
    [InlineData(3)]
    public async Task FormulaReadersKeepCharactersAcrossBufferBoundaries(int offset)
    {
        var name = LongName(offset);
        var program = CreateProgram(name);
        foreach (var format in new[] { MathBlockFormulaFormat.OpenMath, MathBlockFormulaFormat.ContentMathMl })
        {
            var text = MathBlockFormulaInterchange.Export(program, "sum", format);
            Assert.Contains(name, text, StringComparison.Ordinal);
            var bytes = Encoding.UTF8.GetBytes(text);

            var (fromCharacters, fromStream) = ReadFormula(text, bytes, format);
            using var asyncCharacters = new StringReader(text);
            var fromAsyncCharacters = await MathBlockFormulaInterchange.ReadAsync(asyncCharacters, format);
            using var asyncStream = new MemoryStream(bytes);
            var fromAsyncStream = await MathBlockFormulaInterchange.ReadUtf8Async(asyncStream, format);

            foreach (var imported in new[] { fromCharacters, fromAsyncCharacters, fromStream, fromAsyncStream })
            {
                Assert.True(imported.Program.Inputs.ContainsKey(name));
                Assert.Equal(program.Fingerprint, imported.Program.Fingerprint);
            }
        }
    }

    private static (MathBlockOpenMathImportResult Characters, MathBlockOpenMathImportResult Bytes) ReadOpenMath(
        string text,
        byte[] bytes)
    {
        using var characters = new StringReader(text);
        using var stream = new MemoryStream(bytes);
        return (MathBlockOpenMath.Read(characters), MathBlockOpenMath.ReadUtf8(stream));
    }

    private static (MathBlockFormulaImportResult Characters, MathBlockFormulaImportResult Bytes) ReadFormula(
        string text,
        byte[] bytes,
        MathBlockFormulaFormat format)
    {
        using var characters = new StringReader(text);
        using var stream = new MemoryStream(bytes);
        return (MathBlockFormulaInterchange.Read(characters, format), MathBlockFormulaInterchange.ReadUtf8(stream, format));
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
