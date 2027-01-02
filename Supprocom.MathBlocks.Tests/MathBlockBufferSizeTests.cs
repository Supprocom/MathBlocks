using System.Reflection;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Contains the tests of input one longer than a first buffer, and of the general diagnostic codes.</summary>
public sealed class MathBlockBufferSizeTests
{
    private const string Unlisted = "A message that is in no list.";

    private static readonly int BufferSize = (int)typeof(MathBlockFormulaInterchange).Assembly
        .GetType("Supprocom.MathBlocks.MathBlockOpenMath", throwOnError: true)!
        .GetField("ReadBufferSize", BindingFlags.Static | BindingFlags.NonPublic)!.GetRawConstantValue()!;

    private static MathBlockProgram Program()
    {
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        return builder.Output("result", builder.Constant(MathBlockValue.Scalar(1f))).Build();
    }

    // The document padded with spaces to the buffer size, then one character that no document may end with.
    private static string OneOver(string document) => document + new string(' ', BufferSize - document.Length) + "x";

    /// <summary>Verifies full OpenMath import sees the character after a full buffer.</summary>
    [Fact]
    public void TheOpenMathReadersReadPastOneBuffer()
    {
        var program = Program();
        var document = OneOver(MathBlockFormulaInterchange.Export(program, MathBlockFormulaFormat.OpenMath));
        var whole = document[..^1];

        Assert.Equal(BufferSize + 1, document.Length);
        Assert.Equal(program.Fingerprint, MathBlockFormulaInterchange.Import(whole).Fingerprint);
        Assert.Throws<FormatException>(() => MathBlockFormulaInterchange.Import(document));
        Assert.False(MathBlockFormulaInterchange.TryImport(document, out var failed, out var diagnostic));
        Assert.Null(failed);
        Assert.NotEmpty(diagnostic.Message);
    }

    /// <summary>Verifies formula import gives a document one longer than the buffer a distinct outcome from the truncated prefix.</summary>
    [Fact]
    public void TheFormulaReadersReadPastOneBuffer()
    {
        var document = OneOver(MathBlockFormulaInterchange.Export(Program(), MathBlockFormulaFormat.OpenMath, "result"));
        var expected = Message(() => MathBlockFormulaInterchange.Import(document));

        Assert.Equal(BufferSize + 1, document.Length);
        Assert.NotEqual(expected, Message(() => MathBlockFormulaInterchange.Import(document[..^1])), StringComparer.Ordinal);
        Assert.False(MathBlockFormulaInterchange.TryImport(document, out var failed, out var diagnostic));
        Assert.Null(failed);
        Assert.Equal(expected, diagnostic.Message);
    }

    private static string Message(Action import) => Assert.Throws<FormatException>(import).Message;

    /// <summary>Verifies a sequence one longer than the first capacity is copied whole.</summary>
    [Fact]
    public void ASequenceOneLongerThanTheFirstCapacityIsCopied()
    {
        var primitives = typeof(MathBlockCatalog).Assembly.GetType("Supprocom.MathBlocks.MathBlockCollectionPrimitives", throwOnError: true)!;
        var capacity = (int)primitives.GetField("InitialCapacity", BindingFlags.Static | BindingFlags.NonPublic)!.GetRawConstantValue()!;
        var copy = primitives.GetMethod("CopyEnumerable")!.MakeGenericMethod(typeof(int));
        var values = Enumerable.Range(0, capacity + 1);

        Assert.Equal(values, (int[])copy.Invoke(null, [values])!);
    }

    /// <summary>Verifies a failure that no list names gets the general code, with its own message.</summary>
    [Theory]
    [InlineData("Supprocom.MathBlocks.MathBlockFormulaInterchange", "CreateDiagnostic", typeof(FormatException))]
    [InlineData("Supprocom.MathBlocks.MathBlockOpenMath", "CreateDiagnostic", typeof(FormatException))]
    public void AnUnlistedMessageGetsTheGeneralCode(string ownerName, string method, Type failure)
    {
        ArgumentException.ThrowIfNullOrEmpty(ownerName);
        var owner = typeof(MathBlockFormulaInterchange).Assembly.GetType(ownerName, throwOnError: true)!;
        var create = owner.GetMethod(method, BindingFlags.Static | BindingFlags.NonPublic, [failure])!;

        var diagnostic = create.Invoke(null, [Activator.CreateInstance(failure, Unlisted)])!;

        Assert.Equal("InvalidProgram", diagnostic.GetType().GetProperty("Code")!.GetValue(diagnostic)!.ToString());
        Assert.Equal(Unlisted, diagnostic.GetType().GetProperty("Message")!.GetValue(diagnostic));
    }
}
