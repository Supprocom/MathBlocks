using System.Collections;
using System.Reflection;
using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Contains one test per caught failure and per early answer, with an input that causes it.</summary>
public sealed class MathBlockCaughtFailureTests
{
    private static MathBlockProgram Constant(float value)
    {
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        return builder.Output("result", builder.Constant(MathBlockValue.Scalar(value))).Build();
    }

    private static MathBlockProgram OutsideProfileProgram()
    {
        var operation = new MathBlockOperation(
            "custom.identity",
            1,
            1,
            types => types[0],
            inputs => inputs[0],
            [new MathBlockRegressionCase("identity", [MathBlockValue.Scalar(1f)], MathBlockValue.Scalar(1f))],
            new MathBlockPerformanceCase([MathBlockValue.Scalar(1f)]));
        var builder = new MathBlockProgramBuilder(new MathBlockRegistry([operation]));
        var input = builder.Input("input", MathBlockType.Scalar());
        return builder.Output("result", builder.Apply(operation.Identifier, operation.Version, input)).Build();
    }

    /// <summary>Verifies a pair-count overflow in the all-pairs Theil-Sen slope operation, an arithmetic failure, gives the invalid result.</summary>
    [Fact]
    public void AnArithmeticFailureIsTheInvalidResult()
    {
        const int count = 65_537;
        var operation = MathBlockCatalog.Standard.Get("statistics.theil-sen-slope", 1);
        var series = MathBlockValue.Vector(new float[count]);

        var result = operation.Evaluate([series, series]);

        Assert.False(result.IsValid);
    }

    /// <summary>Verifies a missing-row maximum of the window width, an argument failure, gives the invalid result through the span evaluation.</summary>
    [Fact]
    public void AnArgumentOutOfRangeIsTheInvalidResult()
    {
        var contract = MathBlockCudaDeviceModule.GetOperation("window-masked.vector.sum@1");
        MathBlockValue[] inputs =
        [
            MathBlockValue.Vector([1f, 2f, 3f]),
            MathBlockValue.BooleanVector([true, true, true]),
            MathBlockValue.Scalar(2f),
            MathBlockValue.Scalar(2f),
            MathBlockValue.Scalar(-9f)
        ];

        var evaluation = contract.EvaluateCoreCLR(inputs, new float[3], MathBlockDomainOptions.Default);

        Assert.False(evaluation.IsValid);
    }

    /// <summary>Verifies a masked window whose arithmetic overflows to a non-finite value gets the fill and is marked invalid.</summary>
    [Fact]
    public void AnOverflowInAMaskedWindowKernelGivesTheFill()
    {
        const string source = "vector.sum";
        var series = MathBlockValue.Vector([1f, 0f, float.MaxValue, float.MaxValue]);
        var presence = MathBlockValue.BooleanVector([true, false, true, true]);
        var width = MathBlockValue.Scalar(3f);
        var maxMissing = MathBlockValue.Scalar(1f);

        var result = MathBlockWindowMaskedTestSupport.MaskedForm(source).Evaluate([
            series,
            presence,
            width,
            maxMissing,
            MathBlockValue.Scalar(-9f, MathBlockWindowMaskedTestSupport.FillUnit(source))]);
        var valid = MathBlockWindowMaskedTestSupport.MaskedValidity(source).Evaluate([
            series,
            presence,
            width,
            maxMissing]);

        Assert.True(result.IsValid, result.InvalidReason);
        Assert.True(valid.IsValid, valid.InvalidReason);
        Assert.Equal([-9f, -9f, float.MaxValue, -9f], result.AsVector().ToArray());
        Assert.Equal([false, false, true, false], valid.AsBooleanVector().ToArray());
    }

    /// <summary>Verifies each failure of a formula export throws its expected exception.</summary>
    [Theory]
    [InlineData("", false, typeof(ArgumentException))]
    [InlineData("missing", false, typeof(KeyNotFoundException))]
    [InlineData("result", true, typeof(InvalidOperationException))]
    public void AFormulaExportFailureIsTheValidationResult(string outputName, bool outsideProfile, Type exceptionType)
    {
        var program = outsideProfile ? OutsideProfileProgram() : Constant(1f);

        Assert.Throws(exceptionType, () => MathBlockFormulaInterchange.Export(program, MathBlockFormulaFormat.OpenMath, outputName));
    }

    /// <summary>Verifies a program OpenMath cannot write fails export with an invalid-operation error naming the operation.</summary>
    [Fact]
    public void AnOpenMathExportFailureIsTheValidationResult()
    {
        var exception = Assert.Throws<InvalidOperationException>(
            () => MathBlockFormulaInterchange.Export(OutsideProfileProgram(), MathBlockFormulaFormat.OpenMath));

        Assert.Contains("custom.identity@1", exception.Message, StringComparison.Ordinal);
    }

    /// <summary>Verifies the failure kept in a part of an OpenMath program is thrown by the import.</summary>
    [Fact]
    public void AFailureOfAProgramPartIsThrown()
    {
        var document = MathBlockFormulaInterchange.Export(Constant(1f), MathBlockFormulaFormat.OpenMath);
        var start = document.IndexOf("<OMA", StringComparison.Ordinal);
        var damaged = document.Insert(start + "<OMA".Length, " unknown=\"1\"");

        Assert.Throws<FormatException>(() => MathBlockFormulaInterchange.Import(damaged));
    }

    /// <summary>Verifies an application headed by something that is no symbol is a format error.</summary>
    [Fact]
    public void AHeadThatIsNoSymbolIsAFormatError() =>
        Assert.Throws<FormatException>(() => MathBlockFormulaInterchange.Import(
            "<math xmlns=\"http://www.w3.org/1998/Math/MathML\"><apply><plus/><apply><cn>1</cn><cn>1</cn></apply><cn>1</cn></apply></math>",
            new MathBlockFormulaInterchangeOptions
            {
                InputTypes = new Dictionary<string, MathBlockType>(StringComparer.Ordinal),
                OutputName = "result"
            }));

    /// <summary>Verifies every operation with a fused row form is in the standard catalog.</summary>
    [Fact]
    public void EveryFusedRowFormIsAStandardOperation()
    {
        var table = typeof(MathBlockCatalog).Assembly.GetType("Supprocom.MathBlocks.MathBlockFusedOperations", throwOnError: true)!;
        var identities = (IDictionary)table.GetField("byIdentity", BindingFlags.Static | BindingFlags.NonPublic)!.GetValue(null)!;

        Assert.NotEmpty(identities);
        foreach (string identity in identities.Keys)
            Assert.NotNull(MathBlockDomainWiringTests.Operation(identity));
    }

    /// <summary>Verifies a window form resolves its type past a source argument that is no series.</summary>
    [Fact]
    public void AnArgumentThatIsNoSeriesHasNoKindToCheck()
    {
        var form = MathBlockWindowTestSupport.Form("vector.quantile");
        var inputs = form.RegressionCases[0].Inputs;

        var type = form.ResolveOutputType([.. inputs.Select(input => input.Type)]);

        Assert.Equal(MathBlockValueKind.Scalar, inputs[1].Type.Kind);
        Assert.Equal(MathBlockValueKind.Vector, type.Kind);
    }

    /// <summary>Verifies a window that starts before or ends after the whole series gives every row the fill, marked invalid.</summary>
    [Theory]
    [InlineData(-6f, 0f)]
    [InlineData(0f, 5f)]
    public void AWindowOutsideTheSeriesFillsEveryRow(float start, float end)
    {
        var inputs = PrefixDifferenceCases.FormInputs(
            PrefixDifferenceCases.Sequence(5), [true, true, true, true, true], PrefixDifferenceCases.Sequence(5, 0f), start, end);

        var values = PrefixDifferenceCases.Operation(PrefixDifferenceCases.Form).Evaluate(inputs);
        var valid = PrefixDifferenceCases.Operation(PrefixDifferenceCases.Validity).Evaluate(PrefixDifferenceCases.ValidityInputs(inputs));

        Assert.Equal(Enumerable.Repeat(PrefixDifferenceCases.Fill, 5), values.AsVector().ToArray());
        Assert.Equal(new bool[5], valid.AsBooleanVector().ToArray());
    }

    /// <summary>Verifies the validity rows of a window extreme, asked for alone.</summary>
    [Fact]
    public void TheValidityRowsAloneAreWritten()
    {
        var valid = MathBlockWindowTestSupport.Validity("vector.maximum")
            .Evaluate([MathBlockValue.Vector([5f, 4f, 3f, 2f, 1f]), MathBlockValue.Scalar(3f)]);

        Assert.Equal([false, false, true, true, true], valid.AsBooleanVector().ToArray());
    }

    /// <summary>Verifies a Single read of a Double scalar is refused: the inline shortcut is not taken for a boxed value.</summary>
    [Fact]
    public void ASingleReadOfADoubleScalarIsRefused()
    {
        var scalarMethod = typeof(MathBlockValue).GetMethod(
            "Scalar",
            BindingFlags.Public | BindingFlags.NonPublic | BindingFlags.Static,
            [typeof(double)])!;
        var scalar = (MathBlockValue)scalarMethod.Invoke(null, [1.5d])!;

        Assert.Throws<InvalidOperationException>(() => scalar.AsScalar());
        Assert.Equal(1.5f, MathBlockValue.Scalar(1.5f).AsScalar());
    }
}
