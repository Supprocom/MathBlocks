using System.Globalization;
using Supprocom.MathBlocks.Cuda;
using Xunit.Abstractions;

namespace Supprocom.MathBlocks.Tests.Proof;

/// <summary>
/// The defects of 0.7.1's device route that the 0.7.2 correctness patch fixes, one Fact each, every one comparing the device (MathBlocksCUDAProgram, the graph route) with CoreCLR.
/// D3: vector.linspace with count 1 gives the start value. D4: vector.normalize-l1 and vector.normalize-l2 of a 0-row vector give a valid empty vector. D5: a row that is NaN, +infinity or -infinity in a
/// valid operand slot (or a scalar that is not finite in a valid scalar slot) makes the result invalid. A CoreCLR vector holds only finite rows, so the graph route cannot make that state; a consumer's
/// own kernel can, by writing raw rows into slots before it calls mathblocks_operation_dispatch. D5 is proven on raw valid slots through the one-block device harness (VectorBlockRun), and the expected
/// result is CoreCLR's with that operand invalid.
/// </summary>
public sealed class CorrectnessPatchDefectTests(ITestOutputHelper output)
{
    private const int Rows = 129;
    private const string Linspace = "vector.linspace@1";

    private static readonly string[] D5Operations =
    [
        "vector.absolute@1", "vector.add-scalar@1", "vector.add@1", "vector.subtract@1", "vector.multiply@1", "vector.divide@1", "vector.append@1", "vector.prepend@1",
        "vector.concatenate@1", "vector.slice@1", "vector.gather@1", "vector.exponential@1", "vector.natural-logarithm@1", "vector.square-root@1", "vector.normalize-l1@1",
        "vector.normalize-l2@1", "vector.positive-part@1", "vector.sign@1", "vector.square@1", "vector.power@1", "vector.rank@1", "vector.reverse@1", "vector.scale@1"
    ];

    private static readonly string[] AppendAndPrepend = ["vector.append@1", "vector.prepend@1"];
    private static readonly float[] BadValues = [float.NaN, float.PositiveInfinity, float.NegativeInfinity];

    /// <summary>D3: vector.linspace with count 1 returns the start value, as CoreCLR does.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void D3LinspaceOfOneElementIsTheStartValueOnTheDevice()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var failures = new List<string>();
        float[] starts = [2.5f, -0f, 1e30f, -7f];
        for (var index = 0; index < starts.Length; index++)
        {
            MathBlockValue[] inputs = [MathBlockValue.Scalar(starts[index]), MathBlockValue.Scalar(9f), MathBlockValue.Scalar(1f)];
            using var run = new ProductRouteRun(Linspace, ProductRouteBlocks.Required(Linspace, ProductRouteBlocks.Typical, 1), chained: false);
            var expected = run.EvaluateCoreCLR(inputs, null);
            var actual = run.Execute(inputs, null);
            var label = string.Create(CultureInfo.InvariantCulture, $"{Linspace} start {starts[index]:R} count 1");
            if (!expected.IsValid || expected.AsVector().ToArray().Length != 1)
                failures.Add(label + ": CoreCLR is expected to give a valid vector of one element");
            AddDifference(failures, label, expected, actual);
        }

        ProofBar.Fail("D3 linspace of one element", failures);
    }

    /// <summary>D4: vector.normalize-l1 of a 0-row vector is a valid empty vector, as on CoreCLR.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void D4NormalizeL1OfAnEmptyVectorIsAValidEmptyVectorOnTheDevice() => CheckEmptyNormalize("vector.normalize-l1@1");

    /// <summary>D4: vector.normalize-l2 of a 0-row vector is a valid empty vector, as on CoreCLR.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void D4NormalizeL2OfAnEmptyVectorIsAValidEmptyVectorOnTheDevice() => CheckEmptyNormalize("vector.normalize-l2@1");

    /// <summary>D5: a row that is NaN, +infinity or -infinity in a valid vector operand slot makes the result invalid, as the invalid operand does on CoreCLR.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void D5ANonFiniteRowInAValidOperandSlotMakesTheResultInvalidOnTheDevice()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var failures = new List<string>();
        var tally = new Dictionary<string, Tally>(StringComparer.Ordinal);
        using var device = new VectorBlockDevice();
        for (var index = 0; index < D5Operations.Length; index++)
            CheckRows(device, D5Operations[index], failures, tally);
        PrintTable(tally);
        FailD5("D5 non-finite row in a valid operand slot", failures);
    }

    /// <summary>D5: append and prepend with a NaN, +infinity or -infinity scalar in a valid slot give an invalid result.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void D5ANonFiniteScalarInAValidSlotMakesAppendAndPrependInvalidOnTheDevice()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var failures = new List<string>();
        var tally = new Dictionary<string, Tally>(StringComparer.Ordinal);
        using var device = new VectorBlockDevice();
        for (var index = 0; index < AppendAndPrepend.Length; index++)
            CheckScalars(device, AppendAndPrepend[index], failures, tally);
        PrintTable(tally);
        FailD5("D5 non-finite scalar in a valid slot", failures);
    }

    /// <summary>
    /// D5 edge cases of the operations whose device check is on the result only: add, subtract, multiply, add-scalar and scale. A non-finite operand always gives a non-finite result in IEEE arithmetic
    /// (inf - inf, inf + (-inf), inf * 0 and -inf + inf are NaN; inf with anything else stays infinite), so the result check alone makes every such input invalid, as the invalid operand does on CoreCLR. Each
    /// case is run at rows 0, 64 and 128 on raw valid slots and must be invalid on both routes. vector.divide is deliberately not in the list: it keeps its operand checks, because x / inf is 0 and finite.
    /// </summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void D5EdgeCasesOfTheValueCheckedOperationsAreInvalidOnBothRoutes()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        (string Identity, float First, float Second)[] cases =
        [
            ("vector.subtract@1", float.PositiveInfinity, float.PositiveInfinity),
            ("vector.add@1", float.PositiveInfinity, float.NegativeInfinity),
            ("vector.multiply@1", float.PositiveInfinity, 0f),
            ("vector.scale@1", float.PositiveInfinity, 0f),
            ("vector.add-scalar@1", float.NegativeInfinity, float.PositiveInfinity)
        ];
        var failures = new List<string>();
        var tally = new Dictionary<string, Tally>(StringComparer.Ordinal);
        using var device = new VectorBlockDevice();
        for (var index = 0; index < cases.Length; index++)
            CheckEdgeCase(device, cases[index].Identity, cases[index].First, cases[index].Second, failures, tally);
        PrintTable(tally);
        FailD5("D5 edge cases of the value-checked operations", failures);
    }

    /// <summary>
    /// Verifies vector.power of a non-finite row to the power zero is invalid on CoreCLR (the operand is invalid there) and on the device. IEEE gives
    /// pow(x, 0) = 1 for every x, NaN and the infinities included, so the result check alone keeps such a row valid: this case is why power keeps
    /// its operand check (owner rule, 6 Dec 2026: a new validity check needs a test that is red without it).
    /// </summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void D5PowerOfANonFiniteRowToTheZeroIsInvalidOnBothRoutes()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        float[] values = [float.PositiveInfinity, float.NegativeInfinity, float.NaN];
        var failures = new List<string>();
        var tally = new Dictionary<string, Tally>(StringComparer.Ordinal);
        using var device = new VectorBlockDevice();
        for (var index = 0; index < values.Length; index++)
            CheckEdgeCase(device, "vector.power@1", values[index], 0f, failures, tally);
        PrintTable(tally);
        FailD5("D5 power of a non-finite row to the power zero", failures);
    }

    private static void CheckEdgeCase(VectorBlockDevice device, string identity, float first, float second, List<string> failures, Dictionary<string, Tally> tally)
    {
        var contract = MathBlockCudaDeviceModule.GetOperation(identity);
        var call = new VectorBlockCall(identity, "plain", "-", 1f, 0f, [identity], 1);
        var valid = ProductRouteBlocks.Required(identity, ProductRouteBlocks.Typical, Rows);
        var secondIsScalar = valid[1].Type.Kind == MathBlockValueKind.Scalar;
        var inputs = (MathBlockValue[])valid.Clone();
        if (!float.IsFinite(first))
            inputs[0] = MathBlockValue.Invalid(valid[0].Type, "A row is not finite.");
        if (!float.IsFinite(second))
            inputs[1] = MathBlockValue.Invalid(valid[1].Type, "A row is not finite.");
        var expected = contract.EvaluateCoreCLR(inputs);
        if (expected.IsValid)
            failures.Add(identity + ": CoreCLR result is valid");
        int[] rows = [0, 64, 128];
        for (var rowIndex = 0; rowIndex < rows.Length; rowIndex++)
        {
            var row = rows[rowIndex];
            RecordCase(failures, tally, identity, $"{FormatValue(first)}/{FormatValue(second)}",
                string.Create(CultureInfo.InvariantCulture, $"{identity} row {row} values {first} and {second}"), () =>
                {
                    using var run = new VectorBlockRun(device, call, [valid]);
                    run.SetInputRow(0, 0, row, first);
                    if (secondIsScalar)
                        run.SetInputScalar(0, 1, second);
                    else
                        run.SetInputRow(0, 1, row, second);
                    var actual = run.Execute()[0];
                    if (actual.IsValid)
                        failures.Add(string.Create(CultureInfo.InvariantCulture, $"{identity} row {row}: the device result is valid"));
                    AddDifference(failures, string.Create(CultureInfo.InvariantCulture, $"{identity} row {row} values {first} and {second}"), expected, actual);
                });
        }
    }

    private static void CheckEmptyNormalize(string identity)
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var inputs = ProductRouteBlocks.Required(identity, ProductRouteBlocks.Typical, 0);
        using var run = new ProductRouteRun(identity, inputs, chained: false);
        var expected = run.EvaluateCoreCLR(inputs, null);
        var actual = run.Execute(inputs, null);
        Assert.True(expected.IsValid, identity + ": CoreCLR is expected to give a valid empty vector");
        Assert.Empty(expected.AsVector().ToArray());
        Assert.True(actual.IsValid, identity + ": the device result is invalid");
        Assert.Empty(actual.AsVector().ToArray());
        Assert.Null(LogicBlocks.Difference(expected, actual));
    }

    private static void CheckRows(VectorBlockDevice device, string identity, List<string> failures, Dictionary<string, Tally> tally)
    {
        var contract = MathBlockCudaDeviceModule.GetOperation(identity);
        var call = new VectorBlockCall(identity, "plain", "-", 1f, 0f, [identity], 1);
        var valid = ProductRouteBlocks.Required(identity, ProductRouteBlocks.Typical, Rows);
        for (var operand = 0; operand < valid.Length; operand++)
        {
            if (valid[operand].Type.Kind != MathBlockValueKind.Vector || valid[operand].Type.Rows <= 0)
                continue;
            var own = valid[operand].Type.Rows;
            int[] badRows = [0, own / 2, own - 1];
            var expected = contract.EvaluateCoreCLR(WithInvalid(valid, operand, "A row is not finite."));
            for (var valueIndex = 0; valueIndex < BadValues.Length; valueIndex++)
            {
                for (var rowIndex = 0; rowIndex < badRows.Length; rowIndex++)
                {
                    var operandIndex = operand;
                    var row = badRows[rowIndex];
                    var value = BadValues[valueIndex];
                    var label = string.Create(CultureInfo.InvariantCulture, $"{identity} operand {operandIndex} row {row} value {value}");
                    RecordCase(failures, tally, identity, FormatValue(value), label, () =>
                    {
                        using var run = new VectorBlockRun(device, call, [valid]);
                        run.SetInputRow(0, operandIndex, row, value);
                        AddDifference(failures, label, expected, run.Execute()[0]);
                    });
                }
            }
        }
    }

    private static void CheckScalars(VectorBlockDevice device, string identity, List<string> failures, Dictionary<string, Tally> tally)
    {
        var contract = MathBlockCudaDeviceModule.GetOperation(identity);
        var call = new VectorBlockCall(identity, "plain", "-", 1f, 0f, [identity], 1);
        var valid = ProductRouteBlocks.Required(identity, ProductRouteBlocks.Typical, Rows);
        var scalar = Array.FindIndex(valid, operand => operand.Type.Kind == MathBlockValueKind.Scalar);
        if (scalar < 0)
        {
            failures.Add(identity + ": no scalar operand");
            return;
        }

        var expected = contract.EvaluateCoreCLR(WithInvalid(valid, scalar, "The scalar is not finite."));
        for (var valueIndex = 0; valueIndex < BadValues.Length; valueIndex++)
        {
            var value = BadValues[valueIndex];
            var label = string.Create(CultureInfo.InvariantCulture, $"{identity} scalar operand {scalar} value {value}");
            RecordCase(failures, tally, identity, "scalar " + FormatValue(value), label, () =>
            {
                using var run = new VectorBlockRun(device, call, [valid]);
                run.SetInputScalar(0, scalar, value);
                AddDifference(failures, label, expected, run.Execute()[0]);
            });
        }
    }

    /// <summary>Runs one case and records its failure line. A valid device vector holding a non-finite row makes the harness decode throw ArgumentException; that is the defect, recorded and not an abort.</summary>
    private static void RecordCase(List<string> failures, Dictionary<string, Tally> tally, string identity, string valueName, string label, Action work)
    {
        var before = failures.Count;
        var thrown = Record.Exception(work);
        if (thrown is ArgumentException argument && argument.Message.Contains("finite", StringComparison.Ordinal))
            failures.Add($"{label}: the device returned a VALID result holding a non-finite row (CoreCLR: invalid)");
        else if (thrown is not null)
            failures.Add($"{label}: the harness threw {thrown.GetType().Name}: {thrown.Message}");
        if (!tally.TryGetValue(identity, out var entry))
        {
            entry = new Tally();
            tally[identity] = entry;
        }

        entry.Total++;
        if (failures.Count > before)
        {
            entry.Failed++;
            entry.Values.Add(valueName);
        }
    }

    private void PrintTable(Dictionary<string, Tally> tally)
    {
        foreach (var pair in tally)
            output.WriteLine($"{pair.Key}: {pair.Value.Failed}/{pair.Value.Total} failing ({string.Join(", ", pair.Value.Values)})");
    }

    private static string FormatValue(float value) =>
        float.IsNaN(value) ? "NaN" : float.IsPositiveInfinity(value) ? "+inf" : float.IsNegativeInfinity(value) ? "-inf" : value.ToString("R", CultureInfo.InvariantCulture);

    private static MathBlockValue[] WithInvalid(MathBlockValue[] valid, int operand, string reason)
    {
        var inputs = (MathBlockValue[])valid.Clone();
        inputs[operand] = MathBlockValue.Invalid(valid[operand].Type, reason);
        return inputs;
    }

    private static void FailD5(string bar, List<string> failures) =>
        Assert.True(failures.Count == 0, $"{bar}: {failures.Count} cell(s):\n" + string.Join('\n', failures.Take(60)));

    private static void AddDifference(List<string> failures, string label, MathBlockValue expected, MathBlockValue actual)
    {
        var difference = LogicBlocks.Difference(expected, actual);
        if (difference is not null)
            failures.Add($"{label}: {difference}");
    }

    private sealed class Tally
    {
        public int Total { get; set; }

        public int Failed { get; set; }

        public SortedSet<string> Values { get; } = new(StringComparer.Ordinal);
    }
}
