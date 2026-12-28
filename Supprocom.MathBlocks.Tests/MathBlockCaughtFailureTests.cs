using System.Collections;
using System.Diagnostics;
using System.Reflection;
using System.Runtime.InteropServices;
using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Contains one test per caught failure and per early answer, with an input that causes it.</summary>
public sealed class MathBlockCaughtFailureTests
{
    private const string ChildVariable = "MATHBLOCKS_NO_DEVICE_CHILD";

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

        var result = operation.Evaluate(series, series);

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

        var result = MathBlockWindowMaskedTestSupport.MaskedForm(source).Evaluate(
            series,
            presence,
            width,
            maxMissing,
            MathBlockValue.Scalar(-9f, MathBlockWindowMaskedTestSupport.FillUnit(source)));
        var valid = MathBlockWindowMaskedTestSupport.MaskedValidity(source).Evaluate(
            series,
            presence,
            width,
            maxMissing);

        Assert.True(result.IsValid, result.InvalidReason);
        Assert.True(valid.IsValid, valid.InvalidReason);
        Assert.Equal([-9f, -9f, float.MaxValue, -9f], result.AsVector().ToArray());
        Assert.Equal([false, false, true, false], valid.AsBooleanVector().ToArray());
    }

    /// <summary>Verifies each failure of a formula export is the validation result with its own code.</summary>
    [Theory]
    [InlineData("", false, MathBlockFormulaDiagnosticCode.InvalidOutputName)]
    [InlineData("missing", false, MathBlockFormulaDiagnosticCode.MissingOutput)]
    [InlineData("result", true, MathBlockFormulaDiagnosticCode.OperationOutsideProfile)]
    public void AFormulaExportFailureIsTheValidationResult(string outputName, bool outsideProfile, MathBlockFormulaDiagnosticCode code)
    {
        var program = outsideProfile ? OutsideProfileProgram() : Constant(1f);
        var result = MathBlockFormulaInterchange.ValidateProgram(program, outputName, MathBlockFormulaFormat.OpenMath);

        Assert.False(result.IsValid);
        Assert.Equal(code, result.Diagnostic!.Code);
    }

    /// <summary>Verifies a program OpenMath cannot write is an invalid validation result.</summary>
    [Fact]
    public void AnOpenMathExportFailureIsTheValidationResult()
    {
        var result = MathBlockOpenMath.ValidateProgram(OutsideProfileProgram());

        Assert.False(result.IsValid);
        Assert.NotNull(result.Diagnostic);
        Assert.Equal(MathBlockOpenMathDiagnosticCode.OperationOutsideProfile, result.Diagnostic.Code);
    }

    /// <summary>Verifies the failure kept in a part of an OpenMath program is thrown by the import.</summary>
    [Fact]
    public void AFailureOfAProgramPartIsThrown()
    {
        var document = MathBlockOpenMath.Export(Constant(1f));
        var start = document.IndexOf("<OMA", StringComparison.Ordinal);
        var damaged = document.Insert(start + "<OMA".Length, " unknown=\"1\"");

        Assert.Throws<FormatException>(() => MathBlockOpenMath.Import(damaged));
    }

    /// <summary>Verifies an application headed by something that is no symbol is a format error.</summary>
    [Fact]
    public void AHeadThatIsNoSymbolIsAFormatError() =>
        Assert.Throws<FormatException>(() => MathBlockFormulaInterchange.Import(
            "<math xmlns=\"http://www.w3.org/1998/Math/MathML\"><apply><plus/><apply><cn>1</cn><cn>1</cn></apply><cn>1</cn></apply></math>",
            MathBlockFormulaFormat.ContentMathMl,
            new Dictionary<string, MathBlockType>(StringComparer.Ordinal),
            "result"));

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
            .Evaluate(MathBlockValue.Vector([5f, 4f, 3f, 2f, 1f]), MathBlockValue.Scalar(3f));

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

    /// <summary>Verifies the input pointers are written as 8-byte addresses at the offset, and nowhere else.</summary>
    [Fact]
    public void TheInputPointersAreWrittenAtTheirOffset()
    {
        const int size = 64, offset = 16;
        const ulong deviceArena = 0x1_0000_0000UL;
        var program = typeof(MathBlockCatalog).Assembly.GetType("Supprocom.MathBlocks.Cuda.MathBlocksCUDAProgram", throwOnError: true)!;
        var write = program.GetMethod("WriteInputPointers", BindingFlags.Static | BindingFlags.NonPublic)!;
        var arena = Marshal.AllocHGlobal(size);
        try
        {
            Marshal.Copy(new byte[size], 0, arena, size);

            _ = write.Invoke(null, [arena, offset, deviceArena, new[] { 0, 128, 256 }, new[] { 2, 1 }]);

            var written = new long[size / sizeof(long)];
            Marshal.Copy(arena, written, 0, written.Length);
            Assert.Equal([0L, 0L, (long)deviceArena + 256, (long)deviceArena + 128, 0L, 0L, 0L, 0L], written);
        }
        finally
        {
            Marshal.FreeHGlobal(arena);
        }
    }

    /// <summary>Verifies the availability probe answers no where no device is visible, in a process of its own.</summary>
    [Fact]
    public async Task WithNoVisibleDeviceCudaIsNotAvailable()
    {
        var marker = Environment.GetEnvironmentVariable(ChildVariable);
        if (marker is not null)
        {
            await ExpectUnavailableAsync(marker);
            return;
        }

        await RunInChildAsync(nameof(WithNoVisibleDeviceCudaIsNotAvailable), "CUDA_VISIBLE_DEVICES", string.Empty);
    }

    /// <summary>Verifies the probe answers no where the driver library lacks the functions: a system library stands in for it.</summary>
    [Fact]
    public async Task WithADriverLibraryWithoutTheFunctionsCudaIsNotAvailable()
    {
        var marker = Environment.GetEnvironmentVariable(ChildVariable);
        if (marker is not null)
        {
            await ExpectUnavailableAsync(marker);
            return;
        }

        // The driver library has this name on Linux only.
        if (!OperatingSystem.IsLinux())
            return;
        var mathematics = File.ReadLines("/proc/self/maps")
            .Select(line => line[(line.LastIndexOf(' ') + 1)..])
            .First(path => path.EndsWith("/libm.so.6", StringComparison.Ordinal));
        var folder = Directory.CreateTempSubdirectory();
        try
        {
            File.Copy(mathematics, Path.Combine(folder.FullName, "libcuda.so.1"));
            await RunInChildAsync(nameof(WithADriverLibraryWithoutTheFunctionsCudaIsNotAvailable), "LD_LIBRARY_PATH", folder.FullName);
        }
        finally
        {
            folder.Delete(recursive: true);
        }
    }

    /// <summary>Verifies the probe's filter takes each way a system or driver fails it, and nothing else.</summary>
    [Theory]
    [InlineData(typeof(DllNotFoundException), true)]
    [InlineData(typeof(EntryPointNotFoundException), true)]
    [InlineData(typeof(BadImageFormatException), true)]
    [InlineData(typeof(InvalidOperationException), true)]
    [InlineData(typeof(ArgumentOutOfRangeException), true)]
    [InlineData(typeof(NullReferenceException), false)]
    public void TheProbeFilterTakesTheFailuresOfSystemAndDriver(Type failure, bool taken)
    {
        var native = typeof(MathBlockCatalog).Assembly.GetType("Supprocom.MathBlocks.Cuda.MathBlocksCudaNative", throwOnError: true)!;
        var filter = native.GetMethod("MeansUnavailable", BindingFlags.Static | BindingFlags.NonPublic)!;

        Assert.Equal(taken, (bool)filter.Invoke(null, [Activator.CreateInstance(failure)])!);
    }

    private static async Task ExpectUnavailableAsync(string marker)
    {
        Assert.False(MathBlocksCUDAWorker.IsAvailable);
        await File.WriteAllTextAsync(marker, "done");
    }

    // Runs one test of this class again in a new process with one environment variable set; the test writes the marker file.
    private static async Task RunInChildAsync(string test, string variable, string value)
    {
        var path = Path.Combine(Path.GetTempPath(), Path.GetRandomFileName());
        var start = new ProcessStartInfo(Environment.GetEnvironmentVariable("DOTNET_HOST_PATH") ?? "dotnet")
        {
            UseShellExecute = false,
            RedirectStandardOutput = true,
            RedirectStandardError = true
        };
        start.ArgumentList.Add("vstest");
        start.ArgumentList.Add(typeof(MathBlockCaughtFailureTests).Assembly.Location);
        start.ArgumentList.Add($"--TestCaseFilter:FullyQualifiedName={typeof(MathBlockCaughtFailureTests).FullName}.{test}");
        start.Environment[ChildVariable] = path;
        start.Environment[variable] = value;
        try
        {
            using var child = Process.Start(start)!;
            var output = child.StandardOutput.ReadToEndAsync();
            var error = child.StandardError.ReadToEndAsync();
            await child.WaitForExitAsync();
            var text = await output + await error;
            Assert.True(child.ExitCode == 0 && File.Exists(path), text[^Math.Min(text.Length, 4000)..]);
        }
        finally
        {
            File.Delete(path);
        }
    }
}
