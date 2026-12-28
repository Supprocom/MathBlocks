using System.Reflection;
using System.Text;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Contains the tests of input one longer than a first buffer, and of the general diagnostic codes.</summary>
public sealed class MathBlockBufferSizeTests
{
    private const string Unlisted = "A message that is in no list.";

    private static readonly int BufferSize = (int)typeof(MathBlockOpenMath)
        .GetField("ReadBufferSize", BindingFlags.Static | BindingFlags.NonPublic)!.GetRawConstantValue()!;

    private static MathBlockProgram Program()
    {
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        return builder.Output("result", builder.Constant(MathBlockValue.Scalar(1f))).Build();
    }

    // The document padded with spaces to the buffer size, then one character that no document may end with.
    private static string OneOver(string document) => document + new string(' ', BufferSize - document.Length) + "x";

    /// <summary>Verifies the OpenMath readers see the character after a full buffer.</summary>
    [Fact]
    public void TheOpenMathReadersReadPastOneBuffer()
    {
        var document = OneOver(MathBlockOpenMath.Export(Program()));
        var whole = document[..^1];

        Assert.Equal(BufferSize + 1, document.Length);
        using (var reader = new StringReader(whole))
            Assert.NotNull(MathBlockOpenMath.Read(reader));
        using (var reader = new StringReader(document))
            Assert.Throws<FormatException>(() => MathBlockOpenMath.Read(reader));
        using (var stream = new MemoryStream(Encoding.UTF8.GetBytes(whole)))
            Assert.NotNull(MathBlockOpenMath.ReadUtf8(stream));
        using (var stream = new MemoryStream(Encoding.UTF8.GetBytes(document)))
            Assert.Throws<FormatException>(() => MathBlockOpenMath.ReadUtf8(stream));
    }

    /// <summary>Verifies the formula readers give a document one longer than the buffer the outcome of the whole string.</summary>
    [Fact]
    public void TheFormulaReadersReadPastOneBuffer()
    {
        var document = OneOver(MathBlockFormulaInterchange.Export(Program(), "result", MathBlockFormulaFormat.OpenMath));
        var expected = Message(() => MathBlockFormulaInterchange.Import(document, MathBlockFormulaFormat.OpenMath));

        Assert.Equal(BufferSize + 1, document.Length);
        Assert.NotEqual(expected, Message(() => MathBlockFormulaInterchange.Import(document[..^1], MathBlockFormulaFormat.OpenMath)), StringComparer.Ordinal);
        using (var reader = new StringReader(document))
            Assert.Equal(expected, Message(() => MathBlockFormulaInterchange.Read(reader, MathBlockFormulaFormat.OpenMath)));
        using (var stream = new MemoryStream(Encoding.UTF8.GetBytes(document)))
            Assert.Equal(expected, Message(() => MathBlockFormulaInterchange.ReadUtf8(stream, MathBlockFormulaFormat.OpenMath)));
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

    /// <summary>Verifies a number one limb longer than the first capacity keeps every bit.</summary>
    [Fact]
    public void ANumberOneLimbLongerThanTheFirstCapacityKeepsItsBits()
    {
        var natural = typeof(MathBlockFormulaInterchange).GetNestedType("Natural", BindingFlags.NonPublic)!;
        var number = Activator.CreateInstance(natural, nonPublic: true)!;
        var multiplyAdd = natural.GetMethod("MultiplyAdd")!;

        _ = multiplyAdd.Invoke(number, [1u, 1u]);
        for (var step = 0; step < 5; step++)
            _ = multiplyAdd.Invoke(number, [1u << 31, 0u]);

        // 2^155: five limbs of 32 bits.
        Assert.Equal(156, (int)natural.GetProperty("BitLength")!.GetValue(number)!);
    }

    /// <summary>Verifies a failure that no list names gets the general code, with its own message.</summary>
    [Theory]
    [InlineData(typeof(MathBlockFormulaInterchange), "CreateDiagnostic", typeof(FormatException))]
    [InlineData(typeof(MathBlockOpenMath), "CreateDiagnostic", typeof(FormatException))]
    [InlineData(typeof(MathBlockOpenMath), "CreateProgramDiagnostic", typeof(InvalidOperationException))]
    public void AnUnlistedMessageGetsTheGeneralCode(Type owner, string method, Type failure)
    {
        ArgumentNullException.ThrowIfNull(owner);
        var create = owner.GetMethod(method, BindingFlags.Static | BindingFlags.NonPublic, [failure])!;

        var diagnostic = create.Invoke(null, [Activator.CreateInstance(failure, Unlisted)])!;

        Assert.Equal("InvalidProgram", diagnostic.GetType().GetProperty("Code")!.GetValue(diagnostic)!.ToString());
        Assert.Equal(Unlisted, diagnostic.GetType().GetProperty("Message")!.GetValue(diagnostic));
    }
}
