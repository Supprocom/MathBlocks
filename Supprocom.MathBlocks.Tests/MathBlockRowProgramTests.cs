using System.Diagnostics;
using System.Reflection;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies that a program whose row operations run together gives what it gives one operation at a time.</summary>
[Collection("SerialTiming")]
public sealed class MathBlockRowProgramTests
{
    private const int CostRows = 864_000;

    // A formula of 8 row operations, in milliseconds on one thread.
    private const double CostBar = 2.0;

    // A row operation with a block, against vector.add.
    private const double BlockBar = 1.5;

    // Division and square root against vector.add: the processor's own instructions are slower than its addition.
    private const double DivisionBar = 4.0;

    private const int Measurements = 25;

    private const int TierPromotionCalls = 40;

    private const int TierPromotionRounds = 2;

    private const int TierPromotionMilliseconds = 250;

    private const int WarmUpRows = 256;

    // A formula over a short column against its operations one at a time: the spread of the measurement.
    private const double ShortColumnBar = 1.1;

    // The rows that one measurement of a short column adds up to, so that it is long against the clock's step.
    private const int ShortColumnRowsMeasured = 100_000;

    // The elementwise formula: each operation takes the result so far (the first takes x), the other argument and the fill.
    private static readonly (string Name, string? Other)[] ElementwiseSteps =
    [
        ("add", "y"), ("multiply", "x"), ("subtract", "y"), ("divide", "x"),
        ("minimum", "y"), ("maximum", "number"), ("absolute", null), ("add", "number"),
    ];

    // A formula of 8 operations that call their function for each row.
    private static readonly (string Name, string? Other)[] EachRowSteps =
    [
        ("natural-logarithm", null), ("cube", null), ("floor", null), ("ceiling", null),
        ("truncate", null), ("round", null), ("sign", null), ("exponential", null),
    ];

    private static readonly MathBlockDomainOptions Options = new() { IncompleteBetaMaximumIterations = 1 };

    private static readonly float[] Special = [0f, -0f, 1f, -1f, 0.5f, 2f, 1e30f, -1e30f, float.MaxValue, float.Epsilon];

    /// <summary>Verifies generated programs of row operations, windows and scalars against one operation at a time.</summary>
    [Theory]
    [InlineData(1, 1)]
    [InlineData(1023, -1)]
    [InlineData(1024, 1)]
    [InlineData(1025, -1)]
    [InlineData(20_000, 1)]
    [InlineData(20_000, -1)]
    [InlineData(0, -1)]
    public void GeneratedProgramsMatchOneOperationAtATime(int rows, int concurrency)
    {
        var random = new Random(31);
        var programs = rows > 2000 ? 12 : 60;
        for (var index = 0; index < programs; index++)
            new Generated(random, rows).Check(concurrency);
    }

    /// <summary>Verifies a form behind an overflow: a row with an argument that is not finite is not computed.</summary>
    [Fact]
    public void AFormBehindAnOverflowDoesNotComputeThatRow()
    {
        var (expression, inputs) = FormBehindAnOverflow();

        var result = expression.EvaluateCoreCLR(inputs);

        Assert.False(result.Outputs["a"].IsValid);
        Assert.False(result.Outputs["b"].IsValid);
        Assert.False(result.Outputs["c"].IsValid);
        Assert.Equal(0b101ul, result.InvalidMask);
        Assert.Equal([false, true], result.Validity["b"].AsBooleanVector().ToArray());
    }

    /// <summary>
    /// Verifies the work by which the chunk of a row program is chosen: a clamp calls its function once for each row, and
    /// no function with a domain context counts an evaluation that did not converge.
    /// </summary>
    [Fact]
    public void TheFunctionsThatIterateAreKnownAsIterating()
    {
        var library = typeof(MathBlockCatalog).Assembly;
        var workOf = library.GetType("Supprocom.MathBlocks.MathBlockRowKernels", throwOnError: true)!
            .GetMethod("WorkOf", BindingFlags.Static | BindingFlags.NonPublic)!;
        var contextType = library.GetType("Supprocom.MathBlocks.MathBlockDomainContext", throwOnError: true)!;
        var nonConverged = contextType.GetProperty("NonConverged", BindingFlags.Instance | BindingFlags.NonPublic)!;
        var options = new MathBlockDomainOptions { IncompleteBetaMaximumIterations = 1, IncompleteBetaTolerance = 0f };

        // The sources whose function takes the context, each called once where its iterations cannot be enough.
        var counting = new List<string>();
        foreach (var operation in MathBlockCatalog.Standard.Operations)
        {
            var kernel = DomainKernel(operation, "UnaryDomainKernel") ?? DomainKernel(operation, "TernaryDomainKernel");
            if (kernel is null)
                continue;
            var context = Activator.CreateInstance(
                contextType, BindingFlags.Instance | BindingFlags.NonPublic, null, [options, true], null)!;
            object[] arguments = operation.Arity == 1 ? [0.3f, context] : [0.3f, 2f, 3f, context];
            _ = kernel.DynamicInvoke(arguments);
            if ((long)nonConverged.GetValue(context)! > 0)
                counting.Add(operation.Identity);
        }

        Assert.Empty(counting);
        Assert.Equal("Iterating", Work("special.regularized-incomplete-beta@1"));
        Assert.Equal("Iterating", Work("scalar.cube-root@1"));
        Assert.Equal("EachRow", Work("scalar.clamp@1"));

        string Work(string identity) => workOf.Invoke(null, [identity])!.ToString()!;

        static Delegate? DomainKernel(MathBlockOperation operation, string name) => (Delegate?)typeof(MathBlockOperation)
            .GetProperty(name, BindingFlags.Instance | BindingFlags.NonPublic)!.GetValue(operation);
    }

    // x = [1e30, 2], a = square(x), b = the form of minimum(a, 1) with fill 0, c = x / b.
    internal static (FusedExpressionHandle Expression, Dictionary<string, MathBlockValue> Inputs) FormBehindAnOverflow()
    {
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var x = builder.Input("x", MathBlockType.Vector(length: 2));
        var one = builder.Constant(MathBlockValue.Scalar(1f));
        var zero = builder.Constant(MathBlockValue.Scalar(0f));
        var square = builder.Apply("vector.square", 1, x);
        var minimum = builder.Apply("elementwise.scalar.minimum", 1, square, one, zero);
        var program = builder
            .Output("a", square)
            .Output("b", minimum)
            .Output("c", builder.Apply("vector.divide", 1, x, minimum))
            .Build();

        return (
            FusedExpressionHandle.Create(program),
            new Dictionary<string, MathBlockValue>(StringComparer.Ordinal) { ["x"] = MathBlockValue.Vector([1e30f, 2f]) });
    }

    /// <summary>Verifies that the positive part of a value that is not a number sets its bit for every row count.</summary>
    [Theory]
    [InlineData(1)]
    [InlineData(3)]
    [InlineData(4)]
    [InlineData(5)]
    [InlineData(1025)]
    public void ThePositivePartBehindAnOverflowSetsItsBit(int rows)
    {
        var (expression, inputs) = PositivePartBehindAnOverflow(rows);

        Assert.Equal(0b111ul, expression.EvaluateCoreCLR(inputs).InvalidMask);
    }

    // The positive part of a - a, where a = square(x) overflows in every row.
    internal static (FusedExpressionHandle Expression, Dictionary<string, MathBlockValue> Inputs) PositivePartBehindAnOverflow(int rows)
    {
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var x = builder.Input("x", MathBlockType.Vector(length: rows));
        var square = builder.Apply("vector.square", 1, x);
        var difference = builder.Apply("vector.subtract", 1, square, square);
        var program = builder.Output("y", builder.Apply("vector.positive-part", 1, difference)).Build();

        return (
            FusedExpressionHandle.Create(program),
            new Dictionary<string, MathBlockValue>(StringComparer.Ordinal)
            {
                ["x"] = MathBlockValue.Vector(Enumerable.Repeat(1e30f, rows)),
            });
    }

    /// <summary>Verifies that the type rule of a row operation is thrown directly, also beside other operations.</summary>
    [Fact]
    public void ATypeRuleOfARowOperationIsThrownDirectly()
    {
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var x = builder.Input("x", MathBlockType.Vector());
        var y = builder.Input("y", MathBlockType.Vector());
        var program = builder
            .Output("sum", builder.Apply("vector.add", 1, x, y))
            .Output("square", builder.Apply("vector.square", 1, x))
            .Build();

        var exception = Assert.Throws<InvalidOperationException>(() => program.Evaluate(
            new Dictionary<string, MathBlockValue>(StringComparer.Ordinal)
            {
                ["x"] = MathBlockValue.Vector([1f, 2f, 3f]),
                ["y"] = MathBlockValue.Vector([1f, 2f]),
            }));

        Assert.Equal("The input row counts must be equal.", exception.Message);
    }

    /// <summary>
    /// Verifies that one execution allocates at most a fixed sum for each node beyond its results, and that a program of
    /// twice the length allocates at most twice as much, with a margin of 10 percent.
    /// </summary>
    [Fact]
    public void MemoryGrowsWithTheLengthOfTheProgram()
    {
        const int Rows = 16;
        const int Nodes = 200;
        const long BytesForEachNode = 4096;

        var before = GC.GetAllocatedBytesForCurrentThread();
        GC.KeepAlive(new float[Rows]);
        var resultBytes = GC.GetAllocatedBytesForCurrentThread() - before;

        var shorter = AllocatedByTurns(Nodes, Rows);
        var longer = AllocatedByTurns(2 * Nodes, Rows);

        Assert.True(shorter <= Nodes * (resultBytes + BytesForEachNode), $"{Nodes} nodes took {shorter} bytes.");
        Assert.True(longer * 10 <= shorter * 22, $"{Nodes} nodes took {shorter} bytes, {2 * Nodes} took {longer}.");
    }

    // The bytes of one execution of a chain of windows and row operations by turns, on one thread.
    private static long AllocatedByTurns(int nodes, int rows)
    {
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var x = builder.Input("x", MathBlockType.Vector(length: rows));
        var window = builder.Constant(MathBlockValue.Scalar(1f));
        var node = x;
        for (var index = 0; index < nodes; index += 2)
            node = builder.Apply("vector.add", 1, builder.Apply("sequence.rolling-sum", 1, node, window), x);
        var program = builder.Output("result", node).Build();
        var inputs = new Dictionary<string, MathBlockValue>(StringComparer.Ordinal)
        {
            ["x"] = MathBlockValue.Vector(Enumerable.Repeat(1f, rows)),
        };
        var worker = new MathBlocksCoreCLRWorker(maximumConcurrency: 1);

        // The first runs fill the caches.
        Assert.True(worker.Execute(program, inputs).Outputs["result"].IsValid);
        worker.Execute(program, inputs);
        var before = GC.GetAllocatedBytesForCurrentThread();
        worker.Execute(program, inputs);
        return GC.GetAllocatedBytesForCurrentThread() - before;
    }

    /// <summary>Measures a formula of 8 elementwise forms, one of 8 vector operations and each row operation with a block, on one thread.</summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void RowOperationsStayWithinTheirCost()
    {
        var x = MathBlockValue.Vector(Enumerable.Range(0, CostRows).Select(row => 1f + (row % 1000)));
        var y = MathBlockValue.Vector(Enumerable.Range(0, CostRows).Select(row => 2f + (row % 777)));
        var flags = MathBlockValue.BooleanVector(Enumerable.Range(0, CostRows).Select(row => row % 3 == 0));
        var number = MathBlockValue.Scalar(1.5f);
        var inputs = new Dictionary<string, MathBlockValue>(StringComparer.Ordinal) { ["x"] = x, ["y"] = y };
        var worker = new MathBlocksCoreCLRWorker(maximumConcurrency: 1);
        WarmUpRowOperations(worker, number);

        foreach (var (name, program) in new[] { ("elementwise", ElementwiseFormula(CostRows, ElementwiseSteps)), ("vector", VectorFormula(CostRows)) })
        {
            var formula = Milliseconds(() => worker.Execute(program, inputs));
            Assert.True(formula <= CostBar, $"The formula of 8 {name} operations took {formula:F3} ms.");
        }

        var add = Milliseconds(() => MathBlockCatalog.Standard.Get("vector.add").Evaluate([x, y]));
        var operations = RowOperations(x, y, flags, number);

        var slow = new List<string>();
        foreach (var (name, values) in operations)
        {
            var operation = MathBlockCatalog.Standard.Get(name);
            var time = Milliseconds(() => operation.Evaluate(values));
            // The processor divides and takes roots more slowly than it adds.
            var bar = name.EndsWith(".divide", StringComparison.Ordinal) || name.EndsWith(".reciprocal", StringComparison.Ordinal) ||
                name.EndsWith(".square-root", StringComparison.Ordinal)
                ? DivisionBar
                : BlockBar;
            if (time > bar * add)
                slow.Add($"{name} ({values.Length} arguments) {time:F3} ms");
        }

        Assert.True(slow.Count == 0, $"vector.add took {add:F3} ms; above the bar: {string.Join(", ", slow)}.");
    }

    /// <summary>
    /// Measures a formula of 8 elementwise forms with a block, and one of 8 that call their function for each row, over short
    /// columns against the same operations one at a time.
    /// </summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void AFormulaOverAShortColumnCostsNoMoreThanItsOperations()
    {
        // All processors, so that a short column cut into tasks shows.
        var worker = new MathBlocksCoreCLRWorker();
        WarmUpShortColumn(worker);
        var slow = new List<string>();
        foreach (var (kind, formulaSteps) in new[] { ("block", ElementwiseSteps), ("row by row", EachRowSteps) })
        {
            foreach (var rows in new[] { 10, 100, 1000 })
            {
                var inputs = new Dictionary<string, MathBlockValue>(StringComparer.Ordinal)
                {
                    ["x"] = MathBlockValue.Vector(Enumerable.Range(0, rows).Select(row => 1f + row)),
                    ["y"] = MathBlockValue.Vector(Enumerable.Range(0, rows).Select(row => 2f + (row % 777))),
                };
                var number = MathBlockValue.Scalar(1.5f);
                var fill = MathBlockValue.Scalar(0f);
                var steps = formulaSteps.Select(step => (
                    Operation: MathBlockCatalog.Standard.Get($"elementwise.scalar.{step.Name}"),
                    Other: step.Other is null ? (MathBlockValue?)null : string.Equals(step.Other, "number", StringComparison.Ordinal) ? number : inputs[step.Other])).ToArray();
                var program = ElementwiseFormula(rows, formulaSteps);
                var calls = ShortColumnRowsMeasured / rows;

                var formula = double.MaxValue;
                var single = double.MaxValue;
                for (var run = 0; run < Measurements; run++)
                {
                    var watch = Stopwatch.StartNew();
                    for (var call = 0; call < calls; call++)
                        worker.Execute(program, inputs);
                    formula = Math.Min(formula, watch.Elapsed.TotalMilliseconds);

                    watch = Stopwatch.StartNew();
                    for (var call = 0; call < calls; call++)
                    {
                        var value = inputs["x"];
                        foreach (var (operation, other) in steps)
                            value = other is { } argument ? operation.Evaluate([value, argument, fill]) : operation.Evaluate([value, fill]);
                    }

                    single = Math.Min(single, watch.Elapsed.TotalMilliseconds);
                }

                if (formula > ShortColumnBar * single)
                    slow.Add($"{kind}, {rows} rows: {formula:F3} ms against {single:F3} ms");
            }
        }

        Assert.True(slow.Count == 0, $"The formula of 8 operations: {string.Join(", ", slow)}.");
    }

    // Eight elementwise forms with a fill, over two columns and over a column and a number.
    private static MathBlockProgram ElementwiseFormula(int rows, (string Name, string? Other)[] steps)
    {
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var x = builder.Input("x", MathBlockType.Vector(length: rows));
        var y = builder.Input("y", MathBlockType.Vector(length: rows));
        var number = builder.Constant(MathBlockValue.Scalar(1.5f));
        var fill = builder.Constant(MathBlockValue.Scalar(0f));
        var node = x;
        foreach (var (name, other) in steps)
        {
            var identifier = $"elementwise.scalar.{name}";
            node = other is null
                ? builder.Apply(identifier, 1, node, fill)
                : builder.Apply(identifier, 1, node, string.Equals(other, "x", StringComparison.Ordinal) ? x : string.Equals(other, "y", StringComparison.Ordinal) ? y : number, fill);
        }

        return builder.Output("result", node).Build();
    }

    private static MathBlockProgram VectorFormula(int rows)
    {
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var x = builder.Input("x", MathBlockType.Vector(length: rows));
        var y = builder.Input("y", MathBlockType.Vector(length: rows));
        var number = builder.Constant(MathBlockValue.Scalar(1.5f));
        var node = builder.Apply("vector.add", 1, x, y);
        node = builder.Apply("vector.multiply", 1, node, x);
        node = builder.Apply("vector.subtract", 1, node, y);
        node = builder.Apply("vector.absolute", 1, node);
        node = builder.Apply("vector.add-scalar", 1, node, number);
        node = builder.Apply("vector.scale", 1, node, number);
        node = builder.Apply("vector.positive-part", 1, node);
        return builder.Output("result", builder.Apply("vector.add", 1, node, y)).Build();
    }

    private static List<(string Name, MathBlockValue[] Inputs)> RowOperations(
        MathBlockValue x, MathBlockValue y, MathBlockValue flags, MathBlockValue number)
    {
        var operations = new List<(string Name, MathBlockValue[] Inputs)>
        {
            ("vector.absolute", [x]), ("vector.square", [x]), ("vector.square-root", [x]), ("vector.positive-part", [x]),
            ("vector.subtract", [x, y]), ("vector.multiply", [x, y]), ("vector.divide", [x, y]),
            ("vector.add-scalar", [x, number]), ("vector.scale", [x, number]),
            ("vector.equal", [x, y]), ("vector.less-than", [x, y]), ("vector.greater-than", [x, y]),
            ("vector.select", [flags, x, y]),
            ("boolean-vector.and", [flags, flags]), ("boolean-vector.or", [flags, flags]),
            ("boolean-vector.xor", [flags, flags]), ("boolean-vector.not", [flags]),
        };
        foreach (var source in new[] { "absolute", "negate", "positive-part", "reciprocal", "square", "square-root" })
            operations.Add(($"elementwise.scalar.{source}", [x, number]));
        foreach (var source in new[] { "add", "subtract", "multiply", "divide", "minimum", "maximum" })
        {
            operations.Add(($"elementwise.scalar.{source}", [x, y, number]));
            operations.Add(($"elementwise.scalar.{source}", [x, number, number]));
        }

        return operations;
    }

    private static void WarmUpRowOperations(MathBlocksCoreCLRWorker worker, MathBlockValue number)
    {
        var x = MathBlockValue.Vector(Enumerable.Range(0, WarmUpRows).Select(row => 1f + (row % 100)));
        var y = MathBlockValue.Vector(Enumerable.Range(0, WarmUpRows).Select(row => 2f + (row % 77)));
        var flags = MathBlockValue.BooleanVector(Enumerable.Range(0, WarmUpRows).Select(row => row % 3 == 0));
        var inputs = new Dictionary<string, MathBlockValue>(StringComparer.Ordinal) { ["x"] = x, ["y"] = y };
        var elementwise = ElementwiseFormula(WarmUpRows, ElementwiseSteps);
        var vector = VectorFormula(WarmUpRows);
        var addOperation = MathBlockCatalog.Standard.Get("vector.add");
        MathBlockValue[] addInputs = [x, y];
        var operations = RowOperations(x, y, flags, number)
            .Select(item => (Operation: MathBlockCatalog.Standard.Get(item.Name), item.Inputs))
            .ToArray();
        for (var round = 0; round < TierPromotionRounds; round++)
        {
            for (var call = 0; call < TierPromotionCalls; call++)
            {
                _ = worker.Execute(elementwise, inputs);
                _ = worker.Execute(vector, inputs);
                _ = addOperation.Evaluate(addInputs);
                foreach (var (operation, values) in operations)
                    _ = operation.Evaluate(values);
            }

            Thread.Sleep(TierPromotionMilliseconds);
        }
    }

    private static void WarmUpShortColumn(MathBlocksCoreCLRWorker worker)
    {
        var inputs = new Dictionary<string, MathBlockValue>(StringComparer.Ordinal)
        {
            ["x"] = MathBlockValue.Vector(Enumerable.Range(0, WarmUpRows).Select(row => 1f + row)),
            ["y"] = MathBlockValue.Vector(Enumerable.Range(0, WarmUpRows).Select(row => 2f + (row % 77))),
        };
        var number = MathBlockValue.Scalar(1.5f);
        var fill = MathBlockValue.Scalar(0f);
        var pairs = new[] { ElementwiseSteps, EachRowSteps }.Select(formulaSteps => (
            Program: ElementwiseFormula(WarmUpRows, formulaSteps),
            Steps: formulaSteps.Select(step => (
                Operation: MathBlockCatalog.Standard.Get($"elementwise.scalar.{step.Name}"),
                Other: step.Other is null ? (MathBlockValue?)null : string.Equals(step.Other, "number", StringComparison.Ordinal) ? number : inputs[step.Other])).ToArray()))
            .ToArray();
        for (var round = 0; round < TierPromotionRounds; round++)
        {
            for (var call = 0; call < TierPromotionCalls; call++)
            {
                foreach (var (program, steps) in pairs)
                {
                    _ = worker.Execute(program, inputs);
                    var value = inputs["x"];
                    foreach (var (operation, other) in steps)
                        value = other is { } argument ? operation.Evaluate([value, argument, fill]) : operation.Evaluate([value, fill]);
                }
            }

            Thread.Sleep(TierPromotionMilliseconds);
        }
    }

    private static double Milliseconds(Action action)
    {
        action();
        var best = double.MaxValue;
        for (var run = 0; run < Measurements; run++)
        {
            var started = MathBlockWindowCostBarTests.ThreadNanoseconds();
            action();
            best = Math.Min(best, (MathBlockWindowCostBarTests.ThreadNanoseconds() - started) / 1_000_000.0);
        }

        return best;
    }

    // One random program with its inputs, and what each of its nodes gives on its own.
    private sealed class Generated
    {
        private const int Operations = 90;

        private readonly Random random;
        private readonly MathBlockProgramBuilder builder = new(MathBlockCatalog.Standard);
        private readonly Dictionary<string, MathBlockValue> inputs = new(StringComparer.Ordinal);
        private readonly List<(int Node, MathBlockValue Value)> values = [];
        private readonly Dictionary<string, long> counts = new(StringComparer.Ordinal);

        internal Generated(Random random, int rows)
        {
            this.random = random;
            Input("a", MathBlockValue.Vector(Column(rows)));
            Input("b", MathBlockValue.Vector(Column(rows)));
            Input("c", MathBlockValue.Vector(Column(rows + 3)));
            Input("e", MathBlockValue.Vector(Column(0)));
            Input("f", MathBlockValue.BooleanVector(Enumerable.Range(0, rows).Select(_ => random.Next(2) == 0)));
            Input("s", MathBlockValue.Scalar(Special[random.Next(Special.Length)]));
            for (var index = 0; index < Operations; index++)
                Add();
        }

        internal void Check(int concurrency)
        {
            for (var index = 0; index < values.Count; index++)
                builder.Output($"n{index}", values[index].Node);
            var result = new MathBlocksCoreCLRWorker(Options, concurrency).Execute(builder.Build(), inputs);
            for (var index = 0; index < values.Count; index++)
                AssertSame(values[index].Value, result.Outputs[$"n{index}"]);
            Assert.Equal(counts.OrderBy(pair => pair.Key, StringComparer.Ordinal), result.NonConvergedEvaluations.OrderBy(pair => pair.Key, StringComparer.Ordinal));
        }

        private float[] Column(int rows) =>
        [
            .. Enumerable.Range(0, rows).Select(_ => random.Next(50) == 0
                ? Special[random.Next(Special.Length)]
                : (float)((random.NextDouble() * 4) - 1)),
        ];

        private void Input(string name, MathBlockValue value)
        {
            inputs.Add(name, value);
            values.Add((builder.Input(name, value.Type), value));
        }

        private (int Node, MathBlockValue Value) Pick(MathBlockValueKind kind)
        {
            var candidates = values.Where(value => value.Value.Type.Kind == kind).ToList();
            // Recent values more often, so the programs get long chains and results that are read at several depths.
            return random.Next(2) == 0 ? candidates[^(1 + random.Next(Math.Min(3, candidates.Count)))] : candidates[random.Next(candidates.Count)];
        }

        private void Add()
        {
            var x = Pick(MathBlockValueKind.Vector);
            var y = Pick(MathBlockValueKind.Vector);
            var flag = Pick(MathBlockValueKind.BooleanVector);
            var scalar = Pick(MathBlockValueKind.Scalar);
            var one = (builder.Constant(MathBlockValue.Scalar(1f)), MathBlockValue.Scalar(1f));
            switch (random.Next(16))
            {
                case 0: Apply("vector.add", [x, y]); break;
                case 1: Apply("vector.multiply", [x, y]); break;
                case 2: Apply("vector.subtract", [x, y]); break;
                case 3: Apply("vector.divide", [x, y]); break;
                case 4: Apply("vector.positive-part", [x]); break;
                case 5: Apply("vector.sign", [x]); break;
                case 6: Apply("vector.scale", [x, scalar]); break;
                case 7: Apply("vector.less-than", [x, y]); break;
                case 8: Apply("vector.select", [flag, x, y]); break;
                case 9: Apply("boolean-vector.xor", [flag, Pick(MathBlockValueKind.BooleanVector)]); break;
                case 10: Apply("elementwise.scalar.minimum", [x, y, one]); break;
                case 11: Apply("elementwise-valid.scalar.divide", [x, y]); break;
                case 12: Apply("elementwise.special.regularized-incomplete-beta", [x, one, one, one]); break;
                case 13: Apply("sequence.rolling-sum", [x, (builder.Constant(MathBlockValue.Scalar(2f)), MathBlockValue.Scalar(2f))]); break;
                case 14: Apply("vector.sum", [x]); break;
                default: Apply("vector.power", [x, scalar]); break;
            }
        }

        // Adds the node and evaluates it on its own; a node whose types the operation rejects is left out.
        private MathBlockValue? Apply(string name, (int Node, MathBlockValue Value)[] arguments)
        {
            var operation = MathBlockCatalog.Standard.Get(name);
            MathBlockValue[] argumentValues = [.. arguments.Select(argument => argument.Value)];
            int node;
            MathBlockValue value;
            try
            {
                value = operation.Evaluate(argumentValues);
                if (argumentValues.All(argument => argument.IsValid))
                    Count(name, argumentValues);
                node = builder.Apply(name, 1, [.. arguments.Select(argument => argument.Node)]);
            }
            catch (InvalidOperationException)
            {
                return null;
            }

            values.Add((node, value));
            return value;
        }

        // The evaluations that do not converge, from a program of this one operation.
        private void Count(string name, MathBlockValue[] arguments)
        {
            var single = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
            var named = new Dictionary<string, MathBlockValue>(StringComparer.Ordinal);
            var nodes = arguments.Select((argument, index) =>
            {
                named.Add($"i{index}", argument);
                return single.Input($"i{index}", argument.Type);
            }).ToArray();
            var program = single.Output("result", single.Apply(name, 1, nodes)).Build();
            foreach (var (identity, count) in new MathBlocksCoreCLRWorker(Options, 1).Execute(program, named).NonConvergedEvaluations)
                counts[identity] = counts.GetValueOrDefault(identity) + count;
        }

        private static void AssertSame(MathBlockValue expected, MathBlockValue actual)
        {
            Assert.Equal(expected.IsValid, actual.IsValid);
            Assert.Equal(expected.InvalidReason, actual.InvalidReason);
            if (!expected.IsValid)
                return;
            switch (expected.Type.Kind)
            {
                case MathBlockValueKind.Vector:
                    Assert.Equal(
                        expected.AsVector().Select(BitConverter.SingleToInt32Bits),
                        actual.AsVector().Select(BitConverter.SingleToInt32Bits));
                    break;
                case MathBlockValueKind.BooleanVector:
                    Assert.Equal(expected.AsBooleanVector().ToArray(), actual.AsBooleanVector().ToArray());
                    break;
                default:
                    Assert.Equal(BitConverter.SingleToInt32Bits(expected.AsScalar()), BitConverter.SingleToInt32Bits(actual.AsScalar()));
                    break;
            }
        }
    }

    internal sealed class FusedExpressionHandle
    {
        private const BindingFlags MemberFlags = BindingFlags.Instance | BindingFlags.Public | BindingFlags.NonPublic;
        private const BindingFlags StaticFlags = BindingFlags.Static | BindingFlags.Public | BindingFlags.NonPublic;

        private static readonly Type ExpressionType =
            typeof(MathBlockProgram).Assembly.GetType("Supprocom.MathBlocks.MathBlockFusedExpression", throwOnError: true)!;

        private static readonly MethodInfo CreateMethod =
            ExpressionType.GetMethod("Create", StaticFlags, [typeof(MathBlockProgram)])!;

        private static readonly MethodInfo EvaluateMethod =
            ExpressionType.GetMethod(
                "EvaluateCoreCLR",
                MemberFlags,
                [typeof(IReadOnlyDictionary<string, MathBlockValue>), typeof(IReadOnlyDictionary<string, MathBlockValue>), typeof(MathBlockDomainOptions)])!;

        private static readonly MethodInfo CreateCudaResultMethod =
            ExpressionType.GetMethod(
                "CreateCudaResult",
                MemberFlags,
                [typeof(IReadOnlyDictionary<string, MathBlockValue>), typeof(IReadOnlyDictionary<string, MathBlockValue>), typeof(IReadOnlyList<Array>), typeof(IReadOnlyList<int[]>), typeof(ulong)])!;

        private static readonly PropertyInfo ProgramProperty = ExpressionType.GetProperty("Program", MemberFlags)!;
        private static readonly PropertyInfo CudaSourceProperty = ExpressionType.GetProperty("CudaSource", MemberFlags)!;
        private static readonly PropertyInfo CudaKernelNameProperty = ExpressionType.GetProperty("CudaKernelName", MemberFlags)!;
        private static readonly PropertyInfo VectorInputNamesProperty = ExpressionType.GetProperty("VectorInputNames", MemberFlags)!;
        private static readonly PropertyInfo ScalarInputNamesProperty = ExpressionType.GetProperty("ScalarInputNames", MemberFlags)!;
        private static readonly PropertyInfo OutputNamesProperty = ExpressionType.GetProperty("OutputNames", MemberFlags)!;

        private readonly object instance;

        private FusedExpressionHandle(object instance) => this.instance = instance;

        internal MathBlockProgram Program => (MathBlockProgram)ProgramProperty.GetValue(instance)!;
        internal string CudaSource => (string)CudaSourceProperty.GetValue(instance)!;
        internal string CudaKernelName => (string)CudaKernelNameProperty.GetValue(instance)!;
        internal IReadOnlyList<string> VectorInputNames => (IReadOnlyList<string>)VectorInputNamesProperty.GetValue(instance)!;
        internal IReadOnlyList<string> ScalarInputNames => (IReadOnlyList<string>)ScalarInputNamesProperty.GetValue(instance)!;
        internal IReadOnlyList<string> OutputNames => (IReadOnlyList<string>)OutputNamesProperty.GetValue(instance)!;

        internal static FusedExpressionHandle Create(MathBlockProgram program) =>
            new(CreateMethod.Invoke(null, [program])!);

        internal FusedResultHandle EvaluateCoreCLR(
            Dictionary<string, MathBlockValue> inputs,
            Dictionary<string, MathBlockValue>? validity = null,
            MathBlockDomainOptions? domainOptions = null) =>
            new(EvaluateMethod.Invoke(instance, [inputs, validity, domainOptions])!);

        internal FusedResultHandle CreateCudaResult(
            Dictionary<string, MathBlockValue> inputs,
            Dictionary<string, MathBlockValue>? validity,
            Array[] outputs,
            int[][] validityOutputs,
            ulong invalidMask) =>
            new(CreateCudaResultMethod.Invoke(instance, [inputs, validity, outputs, validityOutputs, invalidMask])!);
    }

    internal sealed class FusedResultHandle
    {
        private const BindingFlags MemberFlags = BindingFlags.Instance | BindingFlags.Public | BindingFlags.NonPublic;

        private static readonly Type ResultType =
            typeof(MathBlockProgram).Assembly.GetType("Supprocom.MathBlocks.MathBlockFusedResult", throwOnError: true)!;

        private static readonly PropertyInfo OutputsProperty = ResultType.GetProperty("Outputs", MemberFlags)!;
        private static readonly PropertyInfo ValidityProperty = ResultType.GetProperty("Validity", MemberFlags)!;
        private static readonly PropertyInfo InvalidMaskProperty = ResultType.GetProperty("InvalidMask", MemberFlags)!;
        private static readonly PropertyInfo NonConvergedProperty = ResultType.GetProperty("NonConvergedEvaluations", MemberFlags)!;

        private readonly object instance;

        internal FusedResultHandle(object instance) => this.instance = instance;

        internal IReadOnlyDictionary<string, MathBlockValue> Outputs =>
            (IReadOnlyDictionary<string, MathBlockValue>)OutputsProperty.GetValue(instance)!;

        internal IReadOnlyDictionary<string, MathBlockValue> Validity =>
            (IReadOnlyDictionary<string, MathBlockValue>)ValidityProperty.GetValue(instance)!;

        internal ulong InvalidMask => (ulong)InvalidMaskProperty.GetValue(instance)!;

        internal IReadOnlyDictionary<string, long> NonConvergedEvaluations =>
            (IReadOnlyDictionary<string, long>)NonConvergedProperty.GetValue(instance)!;
    }
}
