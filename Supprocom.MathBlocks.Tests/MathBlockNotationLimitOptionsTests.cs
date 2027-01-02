using System.Text;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Contains tests for the formula-interchange size ceilings.</summary>
public sealed class MathBlockNotationLimitOptionsTests
{
    private const int MaximumStringLength = 0x3FFFFFDF;

    /// <summary>Verifies the interchange defaults are the ceilings earlier versions fixed.</summary>
    [Fact]
    public void InterchangeDefaultsAreTheFixedCeilings()
    {
        var options = MathBlockFormulaInterchangeOptions.Default;

        Assert.Equal(6 * 16 * 1024 * 1024, options.MaximumDocumentCharacters);
        Assert.Equal(16 * 1024, options.MaximumExpressionElements);
        Assert.Equal(256, options.MaximumExpressionDepth);
        Assert.Equal(int.MaxValue, options.MaximumNodes);
        Assert.Equal(int.MaxValue, options.MaximumOutputs);
        Assert.Equal(int.MaxValue, options.MaximumValueElements);
        Assert.False(options.RequireCanonicalSource);
        Assert.Null(options.InputTypes);
        Assert.Null(options.OutputName);
    }

    /// <summary>Verifies an interchange ceiling above its .NET limit is a load error naming the limit.</summary>
    [Fact]
    public void InterchangeCeilingsAboveTheNetLimitAreLoadErrors()
    {
        var source = CreateFormula(MathBlockFormulaFormat.OpenMath);
        var cases = new (MathBlockFormulaInterchangeOptions Options, string Name, string Limit)[]
        {
            (new() { MaximumDocumentCharacters = MaximumStringLength + 1 }, "MaximumDocumentCharacters", "1,073,741,791"),
            (new() { MaximumExpressionElements = int.MaxValue }, "MaximumExpressionElements", "2,147,483,591"),
            (new() { MaximumExpressionDepth = int.MaxValue }, "MaximumExpressionDepth", "2,147,483,591"),
            (new() { MaximumDocumentCharacters = 0 }, "MaximumDocumentCharacters", "1,073,741,791"),
            (new() { MaximumNodes = 0 }, "MaximumNodes", "2,147,483,647"),
            (new() { MaximumOutputs = 0 }, "MaximumOutputs", "2,147,483,647"),
            (new() { MaximumValueElements = 0 }, "MaximumValueElements", "2,147,483,647")
        };

        foreach (var (options, name, limit) in cases)
        {
            var exception = Assert.Throws<ArgumentOutOfRangeException>(() =>
                MathBlockFormulaInterchange.Import(source, options));
            Assert.Equal(name, exception.ParamName);
            Assert.Contains(limit, exception.Message, StringComparison.Ordinal);
        }

        var atTheLimits = new MathBlockFormulaInterchangeOptions
        {
            MaximumDocumentCharacters = MaximumStringLength,
            MaximumExpressionElements = Array.MaxLength,
            MaximumExpressionDepth = Array.MaxLength,
            MaximumNodes = int.MaxValue,
            MaximumOutputs = int.MaxValue,
            MaximumValueElements = int.MaxValue
        };
        Assert.NotNull(MathBlockFormulaInterchange.Import(source, atTheLimits));
        Assert.NotNull(MathBlockFormulaInterchange.Import(source, null));
    }

    /// <summary>Verifies interchange entry points honor a lowered document ceiling and the default result is unchanged.</summary>
    [Theory]
    [InlineData(MathBlockFormulaFormat.OpenMath)]
    [InlineData(MathBlockFormulaFormat.ContentMathMl)]
    public void InterchangeEntryPointsHonorTheDocumentCeilings(MathBlockFormulaFormat format)
    {
        var source = CreateFormula(format);
        var exactCharacters = new MathBlockFormulaInterchangeOptions { MaximumDocumentCharacters = source.Length };
        var shortCharacters = new MathBlockFormulaInterchangeOptions { MaximumDocumentCharacters = source.Length - 1 };
        var expected = MathBlockFormulaInterchange.Import(source).Fingerprint;

        var imported = MathBlockFormulaInterchange.Import(source, exactCharacters);
        Assert.Equal(expected, imported.Fingerprint);
        Assert.Equal(source, MathBlockFormulaInterchange.Export(imported, format, "result"));
        Assert.True(MathBlockFormulaInterchange.TryImport(source, out var tried, out var okDiagnostic, exactCharacters));
        Assert.Null(okDiagnostic);
        Assert.Equal(expected, tried.Fingerprint);

        Assert.Equal(
            "The formula source exceeds the character limit.",
            Assert.Throws<FormatException>(() => MathBlockFormulaInterchange.Import(source, shortCharacters)).Message);
        Assert.False(MathBlockFormulaInterchange.TryImport(source, out var rejected, out var diagnostic, shortCharacters));
        Assert.Null(rejected);
        Assert.Equal(MathBlockFormulaDiagnosticCode.DocumentCharacterLimitExceeded, diagnostic.Code);
    }

    /// <summary>Verifies the node limit option reaches the nested exact-annotation OpenMath import.</summary>
    [Fact]
    public void ExactAnnotationUsesTheOpenMathOptions()
    {
        var source = CreateFormula(MathBlockFormulaFormat.OpenMath);
        var options = new MathBlockFormulaInterchangeOptions { MaximumNodes = 1 };

        var exception = Assert.Throws<FormatException>(() => MathBlockFormulaInterchange.Import(source, options));

        Assert.Equal("The formula exact annotation is invalid.", exception.Message);
    }

    /// <summary>Verifies the visible-expression element and depth ceilings are options.</summary>
    [Theory]
    [InlineData(MathBlockFormulaFormat.OpenMath)]
    [InlineData(MathBlockFormulaFormat.ContentMathMl)]
    public void VisibleExpressionCeilingsAreOptions(MathBlockFormulaFormat format)
    {
        var types = new Dictionary<string, MathBlockType>(StringComparer.Ordinal);
        var wide = CreateWideFormula(format, 40);
        var deep = CreateDeepFormula(format, 300);

        Assert.StartsWith(
            "The formula expression exceeds the element limit. At ",
            Assert.Throws<FormatException>(() => MathBlockFormulaInterchange.Import(
                wide,
                new MathBlockFormulaInterchangeOptions { InputTypes = types, OutputName = "result", MaximumExpressionElements = 8 })).Message,
            StringComparison.Ordinal);
        Assert.NotNull(MathBlockFormulaInterchange.Import(
            wide,
            new MathBlockFormulaInterchangeOptions { InputTypes = types, OutputName = "result", MaximumExpressionElements = 100 }));

        Assert.StartsWith(
            "The formula expression exceeds the nesting limit. At ",
            Assert.Throws<FormatException>(() => MathBlockFormulaInterchange.Import(
                deep,
                new MathBlockFormulaInterchangeOptions { InputTypes = types, OutputName = "result" })).Message,
            StringComparison.Ordinal);
        Assert.NotNull(MathBlockFormulaInterchange.Import(
            deep,
            new MathBlockFormulaInterchangeOptions { InputTypes = types, OutputName = "result", MaximumExpressionDepth = 1_000 }));
    }

    /// <summary>Verifies a depth ceiling the stack cannot honor is a format error, not a stack overflow.</summary>
    [Fact]
    public void DepthBeyondTheStackIsAFormatError()
    {
        var types = new Dictionary<string, MathBlockType>(StringComparer.Ordinal);
        var deep = CreateDeepFormula(MathBlockFormulaFormat.ContentMathMl, 60_000);
        FormatException? caught = null;
        var thread = new Thread(
            () =>
            {
                try
                {
                    MathBlockFormulaInterchange.Import(
                        deep,
                        new MathBlockFormulaInterchangeOptions
                        {
                            InputTypes = types,
                            OutputName = "result",
                            MaximumExpressionDepth = Array.MaxLength,
                            MaximumExpressionElements = Array.MaxLength
                        });
                }
                catch (FormatException exception)
                {
                    caught = exception;
                }
            },
            512 * 1024);
        thread.Start();
        thread.Join();

        Assert.NotNull(caught);
        Assert.StartsWith("The formula expression nests deeper than the stack allows. At ", caught.Message, StringComparison.Ordinal);
    }

    /// <summary>Verifies the OpenMath document ceiling reaches the longest .NET string and no further.</summary>
    [Fact]
    public void OpenMathCeilingsReachTheNetLimits()
    {
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var constant = builder.Constant(MathBlockValue.Scalar(1f));
        var document = MathBlockFormulaInterchange.Export(builder.Output("value", constant).Build(), MathBlockFormulaFormat.OpenMath);

        var raised = new MathBlockFormulaInterchangeOptions { MaximumDocumentCharacters = MaximumStringLength };
        Assert.NotNull(MathBlockFormulaInterchange.Import(document, raised));

        var characters = Assert.Throws<ArgumentOutOfRangeException>(() => MathBlockFormulaInterchange.Import(
            document,
            new MathBlockFormulaInterchangeOptions { MaximumDocumentCharacters = MaximumStringLength + 1 }));

        Assert.Contains("1,073,741,791", characters.Message, StringComparison.Ordinal);
    }

    /// <summary>Verifies a raised OpenMath character ceiling accepts a document a lower ceiling rejected.</summary>
    [Fact]
    public void RaisedOpenMathCeilingPassesTheOldCeiling()
    {
        const int previousOpenMathCeiling = 16 * 1024 * 1024;
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var constant = builder.Constant(MathBlockValue.Scalar(1f));
        var document = MathBlockFormulaInterchange.Export(builder.Output("value", constant).Build(), MathBlockFormulaFormat.OpenMath);
        var padded = document + new string(' ', previousOpenMathCeiling);

        var rejected = Assert.Throws<FormatException>(() => MathBlockFormulaInterchange.Import(
            padded,
            new MathBlockFormulaInterchangeOptions { MaximumDocumentCharacters = previousOpenMathCeiling }));
        var accepted = MathBlockFormulaInterchange.Import(
            padded,
            new MathBlockFormulaInterchangeOptions { MaximumDocumentCharacters = padded.Length });

        Assert.Equal("The formula source exceeds the character limit.", rejected.Message);
        Assert.Equal(MathBlockFormulaInterchange.Import(document).Fingerprint, accepted.Fingerprint);
    }

    private static string CreateFormula(MathBlockFormulaFormat format)
    {
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var left = builder.Input("left", MathBlockType.Scalar());
        var right = builder.Input("right", MathBlockType.Scalar());
        var sum = builder.Apply("scalar.add", 1, left, right);
        return MathBlockFormulaInterchange.Export(builder.Output("result", sum).Build(), format, "result");
    }

    private static string CreateWideFormula(MathBlockFormulaFormat format, int count)
    {
        var result = new StringBuilder();
        if (format == MathBlockFormulaFormat.OpenMath)
        {
            result.Append("<OMOBJ xmlns=\"http://www.openmath.org/OpenMath\"><OMA><OMS cd=\"arith1\" cdbase=\"http://www.openmath.org/cd\" name=\"plus\"/>");
            for (var index = 0; index < count; index++)
                result.Append("<OMI>1</OMI>");
            return result.Append("</OMA></OMOBJ>").ToString();
        }

        result.Append("<math xmlns=\"http://www.w3.org/1998/Math/MathML\"><apply><plus/>");
        for (var index = 0; index < count; index++)
            result.Append("<cn>1</cn>");
        return result.Append("</apply></math>").ToString();
    }

    private static string CreateDeepFormula(MathBlockFormulaFormat format, int levels)
    {
        var result = new StringBuilder();
        if (format == MathBlockFormulaFormat.OpenMath)
        {
            result.Append("<OMOBJ xmlns=\"http://www.openmath.org/OpenMath\">");
            for (var index = 0; index < levels; index++)
                result.Append("<OMA><OMS cd=\"arith1\" cdbase=\"http://www.openmath.org/cd\" name=\"plus\"/>");
            result.Append("<OMI>1</OMI>");
            for (var index = 0; index < levels; index++)
                result.Append("<OMI>1</OMI></OMA>");
            return result.Append("</OMOBJ>").ToString();
        }

        result.Append("<math xmlns=\"http://www.w3.org/1998/Math/MathML\">");
        for (var index = 0; index < levels; index++)
            result.Append("<apply><plus/>");
        result.Append("<cn>1</cn>");
        for (var index = 0; index < levels; index++)
            result.Append("<cn>1</cn></apply>");
        return result.Append("</math>").ToString();
    }
}
