using System.Globalization;
using Supprocom.MathBlocks.Cuda;
using Xunit.Abstractions;

namespace Supprocom.MathBlocks.Tests.Proof;

/// <summary>
/// The defects of 0.7.1's device route that the 0.7.2 correctness patch fixes, one Fact each, every one comparing the device (the harness, the public contract) with CoreCLR.
/// D3: vector.linspace with count 1 gives the start value. D4: vector.normalize-l1 and vector.normalize-l2 of a 0-row vector give a valid empty vector. D5: a row that is NaN, +infinity or -infinity in a
/// valid operand slot (or a scalar that is not finite in a valid scalar slot) makes the result invalid. A CoreCLR vector holds only finite rows, so the graph route cannot make that state; a consumer's
/// own kernel can, by writing raw rows into slots before it calls mathblocks_operation_dispatch. That case is proven on raw valid slots through the one-block device harness (VectorBlockRun), and the expected
/// result is CoreCLR's with that operand invalid.
/// </summary>
[Collection("CudaCard")]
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

    /// <summary>vector.linspace with count 1 returns the start value, as CoreCLR does.</summary>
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
            var run = new ProductRouteRun(Linspace, ProductRouteBlocks.Required(Linspace, ProductRouteBlocks.Typical, 1), chained: false);
            var expected = run.EvaluateCoreCLR(inputs, null);
            var actual = run.Execute(inputs, null);
            var label = string.Create(CultureInfo.InvariantCulture, $"{Linspace} start {starts[index]:R} count 1");
            if (!expected.IsValid || expected.AsVector().ToArray().Length != 1)
                failures.Add(label + ": CoreCLR is expected to give a valid vector of one element");
            AddDifference(failures, label, expected, actual);
        }

        ProofBar.Fail("D3 linspace of one element", failures);
    }

    /// <summary>vector.normalize-l1 of a 0-row vector is a valid empty vector, as on CoreCLR.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void D4NormalizeL1OfAnEmptyVectorIsAValidEmptyVectorOnTheDevice() => CheckEmptyNormalize("vector.normalize-l1@1");

    /// <summary>vector.normalize-l2 of a 0-row vector is a valid empty vector, as on CoreCLR.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void D4NormalizeL2OfAnEmptyVectorIsAValidEmptyVectorOnTheDevice() => CheckEmptyNormalize("vector.normalize-l2@1");

    /// <summary>A row that is NaN, +infinity or -infinity in a valid vector operand slot makes the result invalid, as the invalid operand does on CoreCLR.</summary>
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

    /// <summary>append and prepend with a NaN, +infinity or -infinity scalar in a valid slot give an invalid result.</summary>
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
    /// Edge cases of the operations whose device check is on the result only: add, subtract, multiply, add-scalar and scale. A non-finite operand always gives a non-finite result in IEEE arithmetic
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
            ("vector.add-scalar@1", float.NegativeInfinity, float.PositiveInfinity),
            ("vector.divide@1", float.PositiveInfinity, 2f),
            ("vector.divide@1", float.NaN, 2f),
            ("vector.divide@1", 1f, float.PositiveInfinity),
            ("vector.divide@1", 1f, float.NegativeInfinity)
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
    /// pow(x, 0) = 1 for every x, NaN and the infinities included, so the result check alone keeps such a row valid: this case ensures power keeps
    /// its operand check.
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

    /// <summary>
    /// Verifies every validity check of the window module (<c>WindowModule.cs</c>):
    /// (a) <c>window.vector.standardize@1</c> on values whose squares overflow (<c>[1e25f, -1e25f]</c>, which the window scales before it takes
    /// the variance) gives the CoreCLR row;
    /// (b) <c>window.vector.sum@1</c> overflowing window sum (<c>[3e38f, 3e38f]</c>) writes the fill with <c>row_valid = false</c>;
    /// (c) non-finite scalar parameters/fills in raw valid slots make unmasked and masked window calls invalid;
    /// (d) non-finite series rows in raw valid slots make unmasked and masked window calls invalid on both the general row loop
    /// (<c>a[end]</c> and <c>b[end]</c>) and the sliding owned-range clear (<c>mathblocks_window_clear_owned</c>).
    /// </summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void D5WindowPortValidityChecksMatchCoreCLR()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var failures = new List<string>();
        using var device = new VectorBlockDevice();

        // (a) Overflowing variance in window.vector.standardize@1
        CheckWindowComputedFiniteParity(
            device,
            "window.vector.standardize@1",
            "window-valid.vector.standardize@1",
            [MathBlockValue.Vector([1f, 2f, 1e25f, -1e25f, 3f, 4f]), MathBlockValue.Scalar(2f), MathBlockValue.Scalar(-7f)],
            [MathBlockValue.Vector([1f, 2f, 1e25f, -1e25f, 3f, 4f]), MathBlockValue.Scalar(2f)],
            failures);

        // (b) Overflowing window sum in window.vector.sum@1 and window-masked.vector.sum@1
        CheckWindowComputedFiniteParity(
            device,
            "window.vector.sum@1",
            "window-valid.vector.sum@1",
            [MathBlockValue.Vector([1f, 2f, 3e38f, 3e38f, 1f, 2f]), MathBlockValue.Scalar(2f), MathBlockValue.Scalar(-7f)],
            [MathBlockValue.Vector([1f, 2f, 3e38f, 3e38f, 1f, 2f]), MathBlockValue.Scalar(2f)],
            failures);
        CheckWindowComputedFiniteParity(
            device,
            "window-masked.vector.sum@1",
            "window-masked-valid.vector.sum@1",
            [MathBlockValue.Vector([1f, 2f, 3e38f, 3e38f, 1f, 2f]), MathBlockValue.BooleanVector([true, true, true, true, true, true]), MathBlockValue.Scalar(2f), MathBlockValue.Scalar(0f), MathBlockValue.Scalar(-7f)],
            [MathBlockValue.Vector([1f, 2f, 3e38f, 3e38f, 1f, 2f]), MathBlockValue.BooleanVector([true, true, true, true, true, true]), MathBlockValue.Scalar(2f), MathBlockValue.Scalar(0f)],
            failures);

        // (c) Non-finite scalar parameters, widths, missing counts, and fills in raw valid slots (unmasked & masked)
        CheckWindowRawScalarInvalid(
            device,
            "window.vector.sum@1",
            [MathBlockValue.Vector([1f, 2f, 3f, 4f]), MathBlockValue.Scalar(2f), MathBlockValue.Scalar(0f)],
            scalarInputIndex: 1,
            failures);
        CheckWindowRawScalarInvalid(
            device,
            "window.vector.sum@1",
            [MathBlockValue.Vector([1f, 2f, 3f, 4f]), MathBlockValue.Scalar(2f), MathBlockValue.Scalar(0f)],
            scalarInputIndex: 2,
            failures);
        CheckWindowRawScalarInvalid(
            device,
            "window-masked.vector.sum@1",
            [MathBlockValue.Vector([1f, 2f, 3f, 4f]), MathBlockValue.BooleanVector([true, true, true, true]), MathBlockValue.Scalar(2f), MathBlockValue.Scalar(1f), MathBlockValue.Scalar(0f)],
            scalarInputIndex: 2,
            failures);
        CheckWindowRawScalarInvalid(
            device,
            "window-masked.vector.sum@1",
            [MathBlockValue.Vector([1f, 2f, 3f, 4f]), MathBlockValue.BooleanVector([true, true, true, true]), MathBlockValue.Scalar(2f), MathBlockValue.Scalar(1f), MathBlockValue.Scalar(0f)],
            scalarInputIndex: 3,
            failures);
        CheckWindowRawScalarInvalid(
            device,
            "window-masked.vector.sum@1",
            [MathBlockValue.Vector([1f, 2f, 3f, 4f]), MathBlockValue.BooleanVector([true, true, true, true]), MathBlockValue.Scalar(2f), MathBlockValue.Scalar(1f), MathBlockValue.Scalar(0f)],
            scalarInputIndex: 4,
            failures);
        CheckWindowRawScalarInvalid(
            device,
            "window.path.first-passage-index@1",
            [MathBlockValue.Vector([1f, 2f, 3f, 4f]), MathBlockValue.Scalar(2.5f), MathBlockValue.Boolean(true), MathBlockValue.Scalar(2f), MathBlockValue.Scalar(-1f)],
            scalarInputIndex: 1,
            failures);
        CheckWindowRawScalarInvalid(
            device,
            "window-valid.path.first-passage-index@1",
            [MathBlockValue.Vector([1f, 2f, 3f, 4f]), MathBlockValue.Scalar(2.5f), MathBlockValue.Boolean(true), MathBlockValue.Scalar(2f)],
            scalarInputIndex: 1,
            failures);
        CheckWindowRawScalarInvalid(
            device,
            "window.statistics.autocorrelation@1",
            [MathBlockValue.Vector([1f, 2f, 3f, 4f]), MathBlockValue.Scalar(1f), MathBlockValue.Scalar(3f), MathBlockValue.Scalar(0f)],
            scalarInputIndex: 1,
            failures);
        CheckWindowRawScalarInvalid(
            device,
            "window-masked.statistics.autocorrelation@1",
            [MathBlockValue.Vector([1f, 2f, 3f, 4f]), MathBlockValue.BooleanVector([true, true, true, true]), MathBlockValue.Scalar(1f), MathBlockValue.Scalar(3f), MathBlockValue.Scalar(0f), MathBlockValue.Scalar(0f)],
            scalarInputIndex: 2,
            failures);
        CheckWindowRawScalarInvalid(
            device,
            "window.vector.quantile@1",
            [MathBlockValue.Vector([1f, 2f, 3f, 4f]), MathBlockValue.Scalar(0.5f), MathBlockValue.Scalar(2f), MathBlockValue.Scalar(0f)],
            scalarInputIndex: 1,
            failures);

        // (c2) Valid raw Boolean parameter slot (second_parameter of first-passage-index) whose unused scalar_value field holds NaN/+-Inf stays VALID as on CoreCLR
        CheckWindowRawBooleanSlotIgnoresUnusedScalarField(
            device,
            "window.path.first-passage-index@1",
            [MathBlockValue.Vector([1f, 3f, 2f, 4f]), MathBlockValue.Scalar(2.5f), MathBlockValue.Boolean(true), MathBlockValue.Scalar(2f), MathBlockValue.Scalar(-9f)],
            booleanInputIndex: 2,
            failures);
        CheckWindowRawBooleanSlotIgnoresUnusedScalarField(
            device,
            "window-valid.path.first-passage-index@1",
            [MathBlockValue.Vector([1f, 3f, 2f, 4f]), MathBlockValue.Scalar(2.5f), MathBlockValue.Boolean(true), MathBlockValue.Scalar(2f)],
            booleanInputIndex: 2,
            failures);

        // (d) Non-finite series row in raw valid slot across general a[end], b[end], and sliding clear_owned (unmasked & masked), plus unindexed gather/slice rows
        var x = MathBlockValue.Vector([1f, 2f, 3f, 4f, 5f, 6f]);
        var y = MathBlockValue.Vector([2f, 3f, 5f, 4f, 6f, 8f]);
        var mask = MathBlockValue.BooleanVector([true, false, true, true, true, true]);
        CheckWindowRawRowInvalid(device, "window.vector.sum@1", [x, MathBlockValue.Scalar(2f), MathBlockValue.Scalar(0f)], 0, 2, failures);
        CheckWindowRawRowInvalid(device, "window.statistics.pearson-correlation@1", [x, y, MathBlockValue.Scalar(3f), MathBlockValue.Scalar(0f)], 1, 3, failures);
        CheckWindowRawRowInvalid(device, "window.vector.median@1", [x, MathBlockValue.Scalar(2f), MathBlockValue.Scalar(0f)], 0, 2, failures);
        CheckWindowRawRowInvalid(device, "window-accurate.sum@1", [x, MathBlockValue.Scalar(2f), MathBlockValue.Scalar(0f)], 0, 2, failures);
        CheckWindowRawRowInvalid(device, "window-masked.vector.sum@1", [x, mask, MathBlockValue.Scalar(3f), MathBlockValue.Scalar(1f), MathBlockValue.Scalar(0f)], 0, 1, failures);
        CheckWindowRawRowInvalid(device, "window-masked.statistics.pearson-correlation@1", [x, y, mask, MathBlockValue.Scalar(3f), MathBlockValue.Scalar(1f), MathBlockValue.Scalar(0f)], 1, 1, failures);
        CheckWindowRawRowInvalid(device, "window-masked.vector.maximum@1", [x, mask, MathBlockValue.Scalar(3f), MathBlockValue.Scalar(1f), MathBlockValue.Scalar(0f)], 0, 1, failures);
        CheckWindowRawRowInvalid(device, "vector.gather@1", [x, MathBlockValue.Vector([0f, 2f])], 0, 5, failures);
        CheckWindowRawRowInvalid(device, "vector.slice@1", [x, MathBlockValue.Scalar(0f), MathBlockValue.Scalar(2f)], 0, 5, failures);
        CheckWindowRawRowInvalid(device, "statistics.kendall-tau-b@1", [x, y], 0, 2, failures);
        CheckWindowRawRowInvalid(device, "statistics.kendall-tau-b@1", [x, y], 1, 3, failures);
        var x32 = MathBlockValue.Vector(Enumerable.Range(1, 32).Select(i => (float)i).ToArray());
        var y32 = MathBlockValue.Vector(Enumerable.Range(1, 32).Select(i => (float)((i * 7) % 19)).ToArray());
        using (var zeroScratchRun = new VectorBlockRun(
            device,
            new VectorBlockCall("statistics.kendall-tau-b@1", "plain", "-", 1f, 0f, ["statistics.kendall-tau-b@1"], 1),
            [[x32, y32]],
            [[x32, y32]],
            [0]))
        {
            try
            {
                _ = zeroScratchRun.Execute();
                failures.Add("statistics.kendall-tau-b@1 zero scratch: the device did not refuse the slot.");
            }
            catch (InvalidOperationException exception) when (exception.Message.Contains("working memory", StringComparison.Ordinal))
            {
            }
        }

        FailD5("D5 0.8.0 window port validity checks", failures);
    }

    private static void CheckWindowComputedFiniteParity(
        VectorBlockDevice device,
        string formId,
        string siblingId,
        MathBlockValue[] formInputs,
        MathBlockValue[] siblingInputs,
        List<string> failures)
    {
        var formContract = MathBlockCudaDeviceModule.GetOperation(formId);
        var siblingContract = MathBlockCudaDeviceModule.GetOperation(siblingId);
        var expectedForm = formContract.EvaluateCoreCLR(formInputs);
        var expectedSibling = siblingContract.EvaluateCoreCLR(siblingInputs);
        var perBlock = formContract.PlanCUDA(formInputs, MathBlockDomainOptions.Default, 128).ScratchBytes;
        var call = new VectorBlockCall(formId, "plain", "-", 1f, 0f, [formId, siblingId], 2);
        using var run = new VectorBlockRun(device, call, [formInputs, siblingInputs], [formInputs, siblingInputs], [perBlock, perBlock]);
        var actual = run.Execute();
        AddDifference(failures, formId + " overflow row", expectedForm, actual[0]);
        AddDifference(failures, siblingId + " overflow row", expectedSibling, actual[1]);
    }

    private static void CheckWindowRawScalarInvalid(
        VectorBlockDevice device,
        string identity,
        MathBlockValue[] validInputs,
        int scalarInputIndex,
        List<string> failures)
    {
        var contract = MathBlockCudaDeviceModule.GetOperation(identity);
        var perBlock = contract.PlanCUDA(validInputs, MathBlockDomainOptions.Default, 128).ScratchBytes;
        var call = new VectorBlockCall(identity, "plain", "-", 1f, 0f, [identity], 1);
        foreach (var bad in BadValues)
        {
            using var run = new VectorBlockRun(device, call, [validInputs], [validInputs], [perBlock]);
            run.SetInputScalar(0, scalarInputIndex, bad);
            var actual = run.Execute()[0];
            if (actual.IsValid)
                failures.Add(string.Create(CultureInfo.InvariantCulture, $"{identity} raw scalar[{scalarInputIndex}] {FormatValue(bad)}: device returned valid result."));
        }
    }

    private static void CheckWindowRawBooleanSlotIgnoresUnusedScalarField(
        VectorBlockDevice device,
        string identity,
        MathBlockValue[] validInputs,
        int booleanInputIndex,
        List<string> failures)
    {
        var contract = MathBlockCudaDeviceModule.GetOperation(identity);
        var expected = contract.EvaluateCoreCLR(validInputs);
        if (!expected.IsValid)
        {
            failures.Add($"{identity}: CoreCLR baseline expected valid.");
            return;
        }

        var perBlock = contract.PlanCUDA(validInputs, MathBlockDomainOptions.Default, 128).ScratchBytes;
        var call = new VectorBlockCall(identity, "plain", "-", 1f, 0f, [identity], 1);
        foreach (var bad in BadValues)
        {
            using var run = new VectorBlockRun(device, call, [validInputs], [validInputs], [perBlock]);
            run.SetInputScalar(0, booleanInputIndex, bad);
            var actual = run.Execute()[0];
            AddDifference(failures, string.Create(CultureInfo.InvariantCulture, $"{identity} raw Boolean[{booleanInputIndex}] unused scalar_value={FormatValue(bad)}"), expected, actual);
        }
    }

    private static void CheckWindowRawRowInvalid(
        VectorBlockDevice device,
        string identity,
        MathBlockValue[] validInputs,
        int seriesInputIndex,
        int row,
        List<string> failures)
    {
        var contract = MathBlockCudaDeviceModule.GetOperation(identity);
        var perBlock = contract.PlanCUDA(validInputs, MathBlockDomainOptions.Default, 128).ScratchBytes;
        var call = new VectorBlockCall(identity, "plain", "-", 1f, 0f, [identity], 1);
        foreach (var bad in BadValues)
        {
            var thrown = Record.Exception(() =>
            {
                using var run = new VectorBlockRun(device, call, [validInputs], [validInputs], [perBlock]);
                run.SetInputRow(0, seriesInputIndex, row, bad);
                var actual = run.Execute()[0];
                if (actual.IsValid)
                    failures.Add($"{identity} raw series {seriesInputIndex} row {row} {FormatValue(bad)}: device returned valid result.");
            });
            if (thrown is not null)
                failures.Add($"{identity} raw series {seriesInputIndex} row {row} {FormatValue(bad)}: threw {thrown.GetType().Name}: {thrown.Message}");
        }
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
        var run = new ProductRouteRun(identity, inputs, chained: false);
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
