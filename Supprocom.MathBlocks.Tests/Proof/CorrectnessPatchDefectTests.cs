using System.Globalization;
using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests.Proof;

/// <summary>
/// The defects of 0.7.1's device route that the 0.7.2 correctness patch fixes, one Fact each, every one comparing the device (MathBlocksCUDAProgram, the graph route) with CoreCLR.
/// D3: vector.linspace with count 1 gives the start value. D4: vector.normalize-l1 and vector.normalize-l2 of a 0-row vector give a valid empty vector. D5: a row of the operand that is NaN,
/// +infinity or -infinity makes the result invalid. A vector value cannot hold such a row (MathBlockValue.Vector throws), so each bad row is made inside the program: the operand is the quotient
/// of two inputs, and 0/0 is NaN, 1/0 is +infinity and -1/0 is -infinity at the row (a scalar operand is the quotient of two scalars). The control run of every case has no bad row and must agree
/// with CoreCLR and be valid, so that an invalid result of a bad-row case is the effect of the bad row alone.
/// </summary>
public sealed class CorrectnessPatchDefectTests
{
    private const int Rows = 129;
    private const string Linspace = "vector.linspace@1";

    private static readonly string[] RowParallel =
    [
        .. ProductRouteBlocks.Arithmetic, .. ProductRouteBlocks.DomainArithmetic, .. LogicBlocks.VectorComparisons, LogicBlocks.VectorSelect
    ];

    private static readonly string[] AppendAndPrepend = ["vector.append@1", "vector.prepend@1"];
    private static readonly string[] SliceAndGather = ["vector.slice@1", "vector.gather@1"];

    // The numerator over a zero denominator: zero is NaN, one is +infinity, minus one is -infinity.
    private static readonly string[] KindNames = ["NaN", "+infinity", "-infinity"];
    private static readonly float[] Numerators = [0f, 1f, -1f];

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

    /// <summary>D5: a NaN row in any vector operand of a row-parallel vector block makes the result invalid.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void D5ANaNRowInAnOperandMakesTheResultInvalidOnTheDevice() => CheckRowParallel(0);

    /// <summary>D5: a +infinity row in any vector operand of a row-parallel vector block makes the result invalid.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void D5APositiveInfinityRowInAnOperandMakesTheResultInvalidOnTheDevice() => CheckRowParallel(1);

    /// <summary>D5: a -infinity row in any vector operand of a row-parallel vector block makes the result invalid.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void D5ANegativeInfinityRowInAnOperandMakesTheResultInvalidOnTheDevice() => CheckRowParallel(2);

    /// <summary>D5: append and prepend with a NaN, +infinity or -infinity scalar give an invalid result.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void D5AppendAndPrependOfANonFiniteScalarAreInvalidOnTheDevice()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var failures = new List<string>();
        for (var index = 0; index < AppendAndPrepend.Length; index++)
        {
            var identity = AppendAndPrepend[index];
            using var run = new BadOperandRun(identity, Prototype(identity), 1);
            for (var kind = 0; kind < Numerators.Length; kind++)
                run.Check(failures, kind, 0);
        }

        ProofBar.Fail("D5 append and prepend of a non-finite scalar", failures);
    }

    /// <summary>D5: slice and gather with a NaN, +infinity or -infinity row in an operand give an invalid result (the slice takes every row; the gather reads every row once).</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void D5SliceAndGatherOfANonFiniteOperandRowAreInvalidOnTheDevice()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var failures = new List<string>();
        for (var index = 0; index < SliceAndGather.Length; index++)
        {
            var identity = SliceAndGather[index];
            var prototype = Prototype(identity);
            for (var operand = 0; operand < prototype.Length; operand++)
            {
                if (prototype[operand].Type.Kind != MathBlockValueKind.Vector)
                    continue;
                CheckOperand(failures, identity, prototype, operand);
            }
        }

        ProofBar.Fail("D5 slice and gather of a non-finite operand row", failures);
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

    private static void CheckRowParallel(int kind)
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var failures = new List<string>();
        for (var index = 0; index < RowParallel.Length; index++)
        {
            var identity = RowParallel[index];
            var prototype = Prototype(identity);
            for (var operand = 0; operand < prototype.Length; operand++)
            {
                if (prototype[operand].Type.Kind == MathBlockValueKind.Vector)
                    CheckOperand(failures, identity, prototype, operand, kind);
            }
        }

        ProofBar.Fail("D5 " + KindNames[kind] + " row in an operand", failures);
    }

    private static void CheckOperand(List<string> failures, string identity, MathBlockValue[] prototype, int operand, int onlyKind = -1)
    {
        using var run = new BadOperandRun(identity, prototype, operand);
        int[] badRows = [0, Rows / 2, Rows - 1];
        for (var kind = 0; kind < Numerators.Length; kind++)
        {
            if (onlyKind >= 0 && kind != onlyKind)
                continue;
            for (var rowIndex = 0; rowIndex < badRows.Length; rowIndex++)
                run.Check(failures, kind, badRows[rowIndex]);
        }
    }

    // Typical operands of the block at Rows rows; the slice takes every row and the gather reads every row once, so that a bad row is read wherever it is.
    private static MathBlockValue[] Prototype(string identity)
    {
        var operands = ProductRouteBlocks.Required(identity, ProductRouteBlocks.Typical, Rows);
        switch (identity)
        {
            case "vector.slice@1":
                operands[1] = MathBlockValue.Scalar(0f);
                operands[2] = MathBlockValue.Scalar(Rows);
                break;
            case "vector.gather@1":
                var indices = new float[Rows];
                for (var row = 0; row < Rows; row++)
                    indices[row] = Rows - 1 - row;
                operands[1] = MathBlockValue.Vector(indices, MathBlockUnit.Dimensionless);
                break;
            default:
                break;
        }

        return operands;
    }

    private static void AddDifference(List<string> failures, string label, MathBlockValue expected, MathBlockValue actual)
    {
        var difference = LogicBlocks.Difference(expected, actual);
        if (difference is not null)
            failures.Add($"{label}: {difference}");
    }

    /// <summary>
    /// One block compiled through MathBlocksCUDAProgram with one operand produced inside the program as the quotient of two inputs (a vector divide or a scalar divide), so that the divide
    /// can give the bad row. The other operands are inputs.
    /// </summary>
    private sealed class BadOperandRun : IDisposable
    {
        private const string Result = "result";
        private const string Numerator = "numerator";
        private const string Denominator = "denominator";

        private readonly string identity;
        private readonly MathBlockValue[] prototype;
        private readonly int operand;
        private readonly MathBlockProgram program;
        private readonly MathBlocksCUDAProgram compiled;
        private bool controlRun;

        internal BadOperandRun(string identity, MathBlockValue[] prototype, int operand)
        {
            this.identity = identity;
            this.prototype = prototype;
            this.operand = operand;
            var operation = MathBlockCatalog.Standard.Get(identity[..^2]);
            var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
            var nodes = new int[prototype.Length];
            for (var index = 0; index < nodes.Length; index++)
            {
                if (index != operand)
                    nodes[index] = builder.Input(Name(index), prototype[index].Type);
            }

            var divide = prototype[operand].Type.Kind == MathBlockValueKind.Vector ? "vector.divide" : "scalar.divide";
            nodes[operand] = builder.Apply(divide, 1, builder.Input(Numerator, prototype[operand].Type), builder.Input(Denominator, prototype[operand].Type));
            program = builder.Output(Result, builder.Apply(operation.Identifier, operation.Version, nodes)).Build();
            compiled = new MathBlocksCUDAWorker().Compile(program, Named(-1, 0));
        }

        /// <summary>Runs the control (no bad row) and the bad row of the kind, and adds each disagreement or each device result that is not invalid to the failures.</summary>
        internal void Check(List<string> failures, int kind, int row)
        {
            var where = string.Create(CultureInfo.InvariantCulture, $"{identity} operand {operand} {KindNames[kind]} row {row}");
            if (!controlRun)
            {
                controlRun = true;
                CheckControl(failures, where);
            }

            var named = Named(kind, row);
            var expected = program.Evaluate(named)[Result];
            var actual = Execute(named);
            if (expected.IsValid)
                failures.Add(where + ": CoreCLR is expected to give an invalid result");
            if (actual.IsValid)
                failures.Add(where + ": the device result is valid");
            AddDifference(failures, where, expected, actual);
        }

        public void Dispose() => compiled.Dispose();

        private void CheckControl(List<string> failures, string where)
        {
            var named = Named(-1, 0);
            var expected = program.Evaluate(named)[Result];
            if (!expected.IsValid)
                failures.Add(where + " control: CoreCLR is invalid without a bad row");
            AddDifference(failures, where + " control", expected, Execute(named));
        }

        private MathBlockValue Execute(Dictionary<string, MathBlockValue> named)
        {
            compiled.UploadInputs(named);
            compiled.ExecuteResident();
            compiled.Synchronize();
            return compiled.ReadOutputs()[Result];
        }

        private static string Name(int index) => string.Concat("input-", index.ToString(CultureInfo.InvariantCulture));

        // The inputs of the program; a kind below zero is no bad row. The operand is the prototype value over one, and at the bad row the numerator over a zero denominator.
        private Dictionary<string, MathBlockValue> Named(int kind, int row)
        {
            var named = new Dictionary<string, MathBlockValue>(StringComparer.Ordinal);
            for (var index = 0; index < prototype.Length; index++)
            {
                if (index != operand)
                    named.Add(Name(index), prototype[index]);
            }

            if (prototype[operand].Type.Kind == MathBlockValueKind.Vector)
            {
                var numerators = prototype[operand].AsVector().ToArray();
                var denominators = new float[numerators.Length];
                Array.Fill(denominators, 1f);
                if (kind >= 0)
                {
                    numerators[row] = Numerators[kind];
                    denominators[row] = 0f;
                }

                named.Add(Numerator, MathBlockValue.Vector(numerators, MathBlockUnit.Dimensionless));
                named.Add(Denominator, MathBlockValue.Vector(denominators, MathBlockUnit.Dimensionless));
            }
            else
            {
                named.Add(Numerator, MathBlockValue.Scalar(kind >= 0 ? Numerators[kind] : prototype[operand].AsScalar()));
                named.Add(Denominator, MathBlockValue.Scalar(kind >= 0 ? 0f : 1f));
            }

            return named;
        }
    }
}
