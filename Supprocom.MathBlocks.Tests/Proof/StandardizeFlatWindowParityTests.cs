using System.Globalization;
using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests.Proof;

/// <summary>
/// Measures CoreCLR versus CUDA value-bit and validity parity for <c>window.vector.standardize@1</c> and
/// <c>window-valid.vector.standardize@1</c> on spoof market columns (with 50-to-500-row flat stretches and frequent
/// ties) and slow-field staircase series (flat <c>w = 5</c> runs punctuated by single steps and single-ULP steps), both
/// through the public <see cref="MathBlocksCUDAProgram"/> route and PatternResearcher's lane route.
/// </summary>
[Collection("CudaCard")]
public sealed class StandardizeFlatWindowParityTests
{
    private const string FormIdentity = "window.vector.standardize@1";
    private const string SiblingIdentity = "window-valid.vector.standardize@1";
    private const float SentinelFill = -77.5f;
    private const int BlockSize = 128;

    /// <summary>
    /// Verifies CoreCLR and CUDA agree bit for bit on values and row validity across all four spoof market columns and
    /// slow-field flat/step series at widths 2 and 5 on both the program route and the lane route.
    /// </summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void CoreCLRAndCudaAgreeOnFlatWindowStandardizeValidityAndBits()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var spoof = ProofSpoofMarketData.Get();
        (string Name, float[] Values, bool ExpectFlatAtWidthFive)[] columns =
        [
            ("spoof-close", spoof.Close, true),
            ("spoof-volume", spoof.Volume, false),
            ("spoof-trades", spoof.Trades, false),
            ("spoof-ratio", spoof.Ratio, false),
            ("slow-field-staircase", BuildSlowFieldStaircase(16_384, flatRun: 8), true),
            ("slow-field-ulp-step", BuildUlpStaircase(8_192, flatRun: 7), true),
            ("slow-field-non-dyadic", BuildNonDyadicSlowField(8_192, flatRun: 8), true)
        ];

        var failures = new List<string>();
        using var device = new VectorBlockDevice();
        var worker = new MathBlocksCUDAWorker();
        var totalFlatValidPm1AtFive = 0;
        foreach (var width in new[] { 2, 5 })
        {
            for (var index = 0; index < columns.Length; index++)
            {
                var flatValidPm1 = CheckColumn(
                    device,
                    worker,
                    columns[index].Name,
                    columns[index].Values,
                    width,
                    expectFlatWindows: width == 2 || columns[index].ExpectFlatAtWidthFive,
                    failures);
                if (width == 5)
                    totalFlatValidPm1AtFive += flatValidPm1;
            }
        }

        Assert.True(totalFlatValidPm1AtFive > 0, "Expected non-dyadic w=5 flat windows exercising float32 1-ULP +-1 parity.");
        ProofBar.Fail("Standardize flat-window CoreCLR vs CUDA parity", failures);
    }

    private static int CheckColumn(
        VectorBlockDevice device,
        MathBlocksCUDAWorker worker,
        string name,
        float[] values,
        int width,
        bool expectFlatWindows,
        List<string> failures)
    {
        var series = MathBlockValue.Vector(values);
        var widthScalar = MathBlockValue.Scalar(width);
        var fillScalar = MathBlockValue.Scalar(SentinelFill);
        var formContract = MathBlockCudaDeviceModule.GetOperation(FormIdentity);
        var siblingContract = MathBlockCudaDeviceModule.GetOperation(SiblingIdentity);

        var coreForm = formContract.EvaluateCoreCLR([series, widthScalar, fillScalar]);
        var coreValid = siblingContract.EvaluateCoreCLR([series, widthScalar]);

        var (programForm, programValid) = EvaluateOnProgramRoute(worker, series, width, SentinelFill);
        var (laneForm, laneValid) = EvaluateOnLaneRoute(device, series, width, SentinelFill);

        RecordDifference($"{name} w={width} program form", coreForm, programForm, failures);
        RecordDifference($"{name} w={width} program sibling", coreValid, programValid, failures);
        RecordDifference($"{name} w={width} lane form", coreForm, laneForm, failures);
        RecordDifference($"{name} w={width} lane sibling", coreValid, laneValid, failures);

        var flags = coreValid.AsBooleanVector().ToArray();
        var output = coreForm.AsVector().ToArray();
        var flatWindows = 0;
        var flatInvalid = 0;
        var flatValidUnit = 0;
        var invalidAfterWarmup = 0;
        var validRows = 0;
        var unitBoundHits = 0;
        var stepEdgeHits = 0;
        var edgeMagnitude = MathF.Sqrt(width - 1);
        for (var row = width - 1; row < values.Length; row++)
        {
            var isFlat = IsFlatWindow(values, row, width);
            if (isFlat)
            {
                flatWindows++;
                if (!flags[row])
                    flatInvalid++;
                else if (MathF.Abs(MathF.Abs(output[row]) - 1f) <= 1e-5f)
                    flatValidUnit++;
            }

            if (!flags[row])
            {
                invalidAfterWarmup++;
                continue;
            }

            validRows++;
            var abs = MathF.Abs(output[row]);
            if (MathF.Abs(abs - 1f) <= 1e-5f)
                unitBoundHits++;
            if (MathF.Abs(abs - edgeMagnitude) <= 1e-5f)
                stepEdgeHits++;
        }

        if (expectFlatWindows)
            Assert.True(flatWindows > 0, $"{name} w={width}: expected flat windows in spoof/slow-field series.");
        Assert.Equal(flatWindows, flatInvalid + flatValidUnit);
        Assert.True(validRows > 0, $"{name} w={width}: expected valid non-flat windows.");
        Console.WriteLine(string.Create(
            CultureInfo.InvariantCulture,
            $"standardize-flat-parity\t{name}\tw={width}\trows={values.Length}\tflat_windows={flatWindows}\tflat_invalid={flatInvalid}\tflat_valid_pm1={flatValidUnit}\tinvalid_post_warmup={invalidAfterWarmup}\tvalid_rows={validRows}\tabs_eq_1={unitBoundHits}\tabs_eq_sqrt_w_minus_1={stepEdgeHits}"));
        return flatValidUnit;
    }

    private static (MathBlockValue Form, MathBlockValue Valid) EvaluateOnProgramRoute(
        MathBlocksCUDAWorker worker,
        MathBlockValue series,
        int width,
        float fill)
    {
        var inputs = new Dictionary<string, MathBlockValue>(StringComparer.Ordinal)
        {
            ["x"] = series,
            ["fill"] = MathBlockValue.Scalar(fill)
        };
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var x = builder.Input("x", series.Type);
        var w = builder.Constant(MathBlockValue.Scalar(width));
        var f = builder.Input("fill", MathBlockType.Scalar());
        builder.Output("form", builder.Apply("window.vector.standardize", 1, x, w, f));
        builder.Output("valid", builder.Apply("window-valid.vector.standardize", 1, x, w));
        using var compiled = worker.Compile(builder.Build(), inputs);
        var outputs = compiled.Execute(inputs);
        return (outputs["form"], outputs["valid"]);
    }

    private static (MathBlockValue Form, MathBlockValue Valid) EvaluateOnLaneRoute(
        VectorBlockDevice device,
        MathBlockValue series,
        int width,
        float fill)
    {
        var call = new VectorBlockCall(FormIdentity, "lane", FormIdentity, width, 0f, [FormIdentity, SiblingIdentity], 2);
        MathBlockValue[][] callInputs =
        [
            [series, MathBlockValue.Scalar(width), MathBlockValue.Scalar(fill)],
            [series, MathBlockValue.Scalar(width)]
        ];
        using var run = new VectorBlockRun(device, call, callInputs, callInputs, [0L, 0L]);
        using var grid = new LaneGrid(device, [run], 2, BlockSize);
        grid.Execute();
        var outputs = run.Download();
        return (outputs[0], outputs[1]);
    }

    private static void RecordDifference(string label, MathBlockValue expected, MathBlockValue actual, List<string> failures)
    {
        var difference = LogicBlocks.Difference(expected, actual);
        if (difference is not null)
            failures.Add($"{label}: {difference}");
    }

    private static bool IsFlatWindow(float[] values, int row, int width)
    {
        var first = values[row - width + 1];
        for (var index = 1; index < width; index++)
        {
            if (values[row - width + 1 + index] != first)
                return false;
        }

        return true;
    }

    private static float[] BuildSlowFieldStaircase(int rows, int flatRun)
    {
        var values = new float[rows];
        var level = 100f;
        for (var row = 0; row < rows; row++)
        {
            if (row > 0 && row % flatRun == 0)
                level += (row / flatRun) % 2 == 0 ? 0.25f : -0.125f;
            values[row] = level;
        }

        return values;
    }

    private static float[] BuildUlpStaircase(int rows, int flatRun)
    {
        var values = new float[rows];
        var baseBits = BitConverter.SingleToInt32Bits(40_000f);
        var step = 0;
        for (var row = 0; row < rows; row++)
        {
            if (row > 0 && row % flatRun == 0)
                step = (step + 1) % 5 - 2;
            values[row] = BitConverter.Int32BitsToSingle(baseBits + step);
        }

        return values;
    }

    private static float[] BuildNonDyadicSlowField(int rows, int flatRun)
    {
        ReadOnlySpan<float> levels = [1.0001f, 0.0001f, 0.3f, 1.1f, 1.3f, 1.7f, 100.1f, 100.3f];
        var values = new float[rows];
        var levelIndex = 0;
        for (var row = 0; row < rows; row++)
        {
            if (row > 0 && row % flatRun == 0)
                levelIndex = (levelIndex + 1) % levels.Length;
            values[row] = levels[levelIndex];
        }

        return values;
    }
}
