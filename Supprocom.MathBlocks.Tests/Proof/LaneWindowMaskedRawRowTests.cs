using System.Globalization;
using Supprocom.MathBlocks.Cuda;
using static Supprocom.MathBlocks.Tests.MathBlockWindowMaskedTestSupport;
using static Supprocom.MathBlocks.Tests.MathBlockWindowTestSupport;

namespace Supprocom.MathBlocks.Tests.Proof;

/// <summary>
/// The device proof of the CoreCLR validity rule of the window-masked forms on the lane route: a non-finite row in a VALID series slot makes the whole result invalid, present or absent, at any K
/// (mathblocks_window_masked_run). A valid vector cannot hold a non-finite value, so the graph route can never put one into a valid slot; only the lane harness can write a raw row (NaN, +inf, -inf)
/// into the series payload of a dispatch planned from valid prototypes, as the unmasked raw-row cells of LaneWindowRouteTests do. Each admitted source's form and validity sibling are compared with
/// the CoreCLR evaluation of the same operand made invalid, for every float series, bad value and row (first, an absent slot, last), and a control with no raw row must equal the valid evaluation.
/// </summary>
[Collection("CudaCard")]
public sealed class LaneWindowMaskedRawRowTests
{
    private const int Length = 64;
    private const int Width = 8;
    private const int Missing = 3;
    private const int AbsentRow = 31;
    private const int BlockSize = 128;
    private const float Fill = -777.25f;
    private const int MaxFailuresShown = 40;

    private static readonly float[] BadValues = [float.NaN, float.PositiveInfinity, float.NegativeInfinity];
    private static readonly int[] Rows = [0, AbsentRow, Length - 1];

    /// <summary>Gets the admitted sources in usage order.</summary>
    public static TheoryData<string> AdmittedSources => [.. Sources];

    /// <summary>
    /// Verifies a non-finite row written into a valid series slot of the form and of its validity sibling gives an invalid result on the device, as on CoreCLR, whether the slot is present or absent.
    /// A Boolean series (path.longest-true-run) has no finiteness, so no row is written into it.
    /// </summary>
    /// <param name="source">The source identity.</param>
    [Theory]
    [Trait("Category", "CudaDevice")]
    [MemberData(nameof(AdmittedSources))]
    public void LaneWindowMaskedFormsAreInvalidForANonFiniteRowInAValidSeriesSlot(string source)
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        using var device = new VectorBlockDevice();
        var presence = Presence(Length);
        var sourceInputs = CreateSourceInputs(source, Length, Width, 7);
        var formInputs = MaskedInputs(source, sourceInputs, presence, Width, Missing, Fill, true);
        var call = new VectorBlockCall($"window-masked.{source}@1", "lane", source, 1f, 0f, [$"window-masked.{source}@1", $"window-masked-valid.{source}@1"], 2);
        var failures = new List<string>();
        CompareCase(device, call, formInputs, null, source, failures);
        // The values of a window: stretches of one series from subnormal to near the largest single.
        var scaled = AtOwnScales(CreateSourceInputs(source, OwnScaleRows, Width, 7));
        CompareCase(device, call, MaskedInputs(source, scaled, Presence(OwnScaleRows), Width, Missing, Fill, true), null, source + " own scales", failures);
        for (var series = 0; series < SeriesCount(source); series++)
        {
            // Flags have no finiteness: a Boolean series takes no raw row.
            if (formInputs[series].Type.Kind != MathBlockValueKind.Vector)
                continue;
            foreach (var value in BadValues)
            {
                foreach (var row in Rows)
                    CompareCase(device, call, formInputs, (series, row, value), source, failures);
            }
        }

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures.Take(MaxFailuresShown)));
    }

    private static bool[] Presence(int length)
    {
        var random = new Random(0x5eed);
        var presence = new bool[length];
        for (var slot = 0; slot < length; slot++)
            presence[slot] = random.Next(100) < 60;
        presence[0] = true;
        presence[length - 1] = true;
        presence[AbsentRow] = false;
        return presence;
    }

    private static MathBlockValue[][] StepInputs(MathBlockValue[] formInputs) => [formInputs, formInputs[..^1]];

    // One case: the CoreCLR evaluation (the series made invalid when a raw row is written) against the device with the raw row; no raw row is the control.
    private static void CompareCase(VectorBlockDevice device, VectorBlockCall call, MathBlockValue[] formInputs, (int Series, int Row, float Value)? raw, string source, List<string> failures)
    {
        var label = raw is null
            ? source + " control"
            : string.Create(CultureInfo.InvariantCulture, $"{source} operand {raw.Value.Series} row {raw.Value.Row} value {raw.Value.Value}");
        var expectedInputs = (MathBlockValue[])formInputs.Clone();
        if (raw is not null)
            expectedInputs[raw.Value.Series] = MathBlockValue.Invalid(formInputs[raw.Value.Series].Type, "A series value is not finite.");
        var expected = Evaluate(call, StepInputs(expectedInputs));
        var exception = Record.Exception(() =>
        {
            using var run = new VectorBlockRun(device, call, StepInputs(formInputs), StepInputs(formInputs));
            if (raw is not null)
            {
                run.SetInputRow(0, raw.Value.Series, raw.Value.Row, raw.Value.Value);
                run.SetInputRow(1, raw.Value.Series, raw.Value.Row, raw.Value.Value);
            }

            using var grid = new LaneGrid(device, [run], call.Contracts.Length, BlockSize);
            grid.Execute();
            CompareSteps(call, expected, run.Download(), label, failures);
        });
        if (exception is not null)
            failures.Add(label + ": the harness threw " + exception.GetType().Name + ": " + exception.Message);
    }

    private static void CompareSteps(VectorBlockCall call, MathBlockValue[] expected, MathBlockValue[] actual, string label, List<string> failures)
    {
        for (var step = 0; step < actual.Length; step++)
        {
            var difference = LogicBlocks.Difference(expected[step], actual[step]);
            if (difference is not null)
                failures.Add($"{label} step {call.Contracts[step]}: {difference}");
        }
    }

    private static MathBlockValue[] Evaluate(VectorBlockCall call, MathBlockValue[][] inputs)
    {
        var outputs = new MathBlockValue[call.Contracts.Length];
        for (var step = 0; step < outputs.Length; step++)
            outputs[step] = MathBlockCudaDeviceModule.GetOperation(call.Contracts[step]).EvaluateCoreCLR(inputs[step]);
        return outputs;
    }
}
