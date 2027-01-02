using System.Diagnostics;
using System.Globalization;
using System.Reflection;
using Xunit.Abstractions;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Verifies bit-identity, NaN validity propagation, zero-allocation execution, shared-pair evaluation,
/// and the two MB-1 speed bars for <see cref="MathBlockBatchEvaluator"/> and <see cref="MathBlockSharedPairEvaluator"/>.
/// </summary>
[Collection("SerialTiming")]
public sealed class MathBlockBatchEvaluatorTests(ITestOutputHelper output)
{
    private const uint QuietNaNBits = 0x7fc0_0000u;

    /// <summary>Verifies row operations and catalog elementwise operations match <see cref="MathBlockProgram"/> bit for bit.</summary>
    [Fact]
    public void RowOperationsAndElementwiseMatchProgramBitForBit()
    {
        const int rows = 521;
        var a = CreateSeries(rows, seed: 11, min: 1.25f, max: 6.5f);
        var b = CreateSeries(rows, seed: 17, min: 0.5f, max: 4.5f);
        var c = CreateSeries(rows, seed: 23, min: -3.0f, max: 3.0f);

        var formula = new MathBlockBatchFormula(
        [
            MathBlockBatchStep.FromColumn(0),
            MathBlockBatchStep.FromColumn(1),
            MathBlockBatchStep.FromColumn(2),
            MathBlockBatchStep.Binary("vector.add@1", 0, 1),
            MathBlockBatchStep.Unary("vector.natural-logarithm@1", 3),
            MathBlockBatchStep.UnaryWithScalar("vector.scale@1", 4, 1.375f),
            MathBlockBatchStep.Unary("elementwise.scalar.hyperbolic-tangent@1", 5),
            MathBlockBatchStep.Binary("vector.greater-than@1", 2, 1),
            MathBlockBatchStep.Ternary("vector.select@1", 7, 6, 0),
            MathBlockBatchStep.Unary("vector.square-root@1", 8)
        ]);

        var evaluator = new MathBlockBatchEvaluator();
        var values = new float[rows];
        var validBits = new ulong[MathBlockBatchEvaluator.RequiredBitsetWords(rows)];
        ReadOnlyMemory<float>[] columns = [a, b, c];
        var validCount = evaluator.Evaluate(formula, columns, rows, values, validBits);

        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var inA = builder.Input("a", MathBlockType.Vector());
        var inB = builder.Input("b", MathBlockType.Vector());
        var inC = builder.Input("c", MathBlockType.Vector());
        var add = builder.Apply("vector.add", 1, inA, inB);
        var log = builder.Apply("vector.natural-logarithm", 1, add);
        var scale = builder.Apply("vector.scale", 1, log, builder.Constant(MathBlockValue.Scalar(1.375f)));
        var tanh = builder.Apply("elementwise.scalar.hyperbolic-tangent", 1, scale, builder.Constant(MathBlockValue.Scalar(-999f)));
        var gt = builder.Apply("vector.greater-than", 1, inC, inB);
        var sel = builder.Apply("vector.select", 1, gt, tanh, inA);
        var sqrt = builder.Apply("vector.square-root", 1, sel);
        var program = builder.Output("out", sqrt).Build();

        var worker = new MathBlocksCoreCLRWorker(maximumConcurrency: 1);
        var expected = worker.Execute(
            program,
            new Dictionary<string, MathBlockValue>(StringComparer.Ordinal)
            {
                ["a"] = MathBlockValue.Vector(a),
                ["b"] = MathBlockValue.Vector(b),
                ["c"] = MathBlockValue.Vector(c)
            }).Outputs["out"].AsVector().ToArray();

        Assert.Equal(rows, validCount);
        for (var row = 0; row < rows; row++)
        {
            Assert.True(IsBitSet(validBits, row));
            Assert.Equal(BitConverter.SingleToUInt32Bits(expected[row]), BitConverter.SingleToUInt32Bits(values[row]));
        }
    }

    /// <summary>Verifies single-series window operations match <see cref="MathBlockCatalog.Standard"/> bit for bit.</summary>
    [Theory]
    [InlineData("window.vector.sum", 1, 12)]
    [InlineData("window.vector.mean", 1, 12)]
    [InlineData("window.vector.mean", 1, 89)]
    [InlineData("window.statistics.population-variance", 1, 12)]
    [InlineData("window.statistics.sample-variance", 1, 12)]
    [InlineData("window.statistics.population-standard-deviation", 1, 89)]
    [InlineData("window.statistics.sample-standard-deviation", 1, 12)]
    [InlineData("window.vector.minimum", 1, 89)]
    [InlineData("window.vector.maximum", 1, 89)]
    [InlineData("window.vector.arg-minimum", 1, 12)]
    [InlineData("window.vector.arg-maximum", 1, 12)]
    [InlineData("window.vector.median", 1, 12)]
    [InlineData("window.statistics.interquartile-range", 1, 12)]
    [InlineData("window.statistics.median-absolute-deviation", 1, 12)]
    [InlineData("window.vector.rank", 1, 12)]
    [InlineData("window-accurate.mean", 1, 12)]
    [InlineData("window-accurate.population-variance", 1, 12)]
    [InlineData("window.vector.l1-norm", 1, 12)]
    [InlineData("window.vector.l2-norm", 1, 12)]
    [InlineData("window.statistics.root-mean-square", 1, 12)]
    [InlineData("window.vector.standardize", 1, 12)]
    [InlineData("window.path.total-variation", 1, 12)]
    [InlineData("window.path.quadratic-variation", 1, 12)]
    [InlineData("window.path.maximum-decline", 1, 12)]
    public void SingleSeriesWindowOperationsMatchCatalogBitForBit(string identifier, int version, int width)
    {
        ArgumentException.ThrowIfNullOrEmpty(identifier);
        const int rows = 317;
        var series = CreateSeries(rows, seed: 31, min: -12.5f, max: 18.5f);
        var identity = string.Create(CultureInfo.InvariantCulture, $"{identifier}@{version}");
        var formula = new MathBlockBatchFormula(
        [
            MathBlockBatchStep.FromColumn(0),
            MathBlockBatchStep.WindowUnary(identity, 0, width)
        ]);

        var evaluator = new MathBlockBatchEvaluator();
        var actualValues = new float[rows];
        var actualValid = new ulong[MathBlockBatchEvaluator.RequiredBitsetWords(rows)];
        ReadOnlyMemory<float>[] columns = [series];
        _ = evaluator.Evaluate(formula, columns, rows, actualValues, actualValid);

        var op = MathBlockCatalog.Standard.Get(identifier, version);
        var validOp = MathBlockCatalog.Standard.Get(ValidSiblingIdentifier(identifier), version);
        var vec = MathBlockValue.Vector(series);
        var widthScalar = MathBlockValue.Scalar(width);
        var expectedValues = op.Evaluate([vec, widthScalar, MathBlockValue.Scalar(-99_999.25f)]).AsVector().ToArray();
        var expectedValid = validOp.Evaluate([vec, widthScalar]).AsBooleanVector().ToArray();

        AssertExactWindowParity(rows, expectedValues, expectedValid, actualValues, actualValid);
    }

    /// <summary>Verifies parameterized quantile window matches <see cref="MathBlockCatalog.Standard"/> bit for bit.</summary>
    [Fact]
    public void QuantileWindowMatchesCatalogBitForBit()
    {
        const int rows = 250;
        const int width = 17;
        const float probability = 0.25f;
        var series = CreateSeries(rows, seed: 41, min: -25f, max: 25f);
        var formula = new MathBlockBatchFormula(
        [
            MathBlockBatchStep.FromColumn(0),
            MathBlockBatchStep.WindowUnary("window.vector.quantile@1", 0, width, probability)
        ]);

        var evaluator = new MathBlockBatchEvaluator();
        var actualValues = new float[rows];
        var actualValid = new ulong[MathBlockBatchEvaluator.RequiredBitsetWords(rows)];
        ReadOnlyMemory<float>[] columns = [series];
        _ = evaluator.Evaluate(formula, columns, rows, actualValues, actualValid);

        var vec = MathBlockValue.Vector(series);
        var probScalar = MathBlockValue.Scalar(probability);
        var widthScalar = MathBlockValue.Scalar(width);
        var expectedValues = MathBlockCatalog.Standard.Get("window.vector.quantile", 1)
            .Evaluate([vec, probScalar, widthScalar, MathBlockValue.Scalar(-99_999.25f)]).AsVector().ToArray();
        var expectedValid = MathBlockCatalog.Standard.Get("window-valid.vector.quantile", 1)
            .Evaluate([vec, probScalar, widthScalar]).AsBooleanVector().ToArray();

        AssertExactWindowParity(rows, expectedValues, expectedValid, actualValues, actualValid);
    }

    /// <summary>Verifies dual-parameter first-passage-index window matches <see cref="MathBlockCatalog.Standard"/> bit for bit.</summary>
    [Fact]
    public void FirstPassageIndexWindowMatchesCatalogBitForBit()
    {
        const int rows = 200;
        const int width = 15;
        const float threshold = 4.0f;
        var series = CreateSeries(rows, seed: 47, min: 1f, max: 5f);
        var formula = new MathBlockBatchFormula(
        [
            MathBlockBatchStep.FromColumn(0),
            MathBlockBatchStep.WindowUnary("window.path.first-passage-index@1", 0, width, threshold, 1f)
        ]);

        var evaluator = new MathBlockBatchEvaluator();
        var actualValues = new float[rows];
        var actualValid = new ulong[MathBlockBatchEvaluator.RequiredBitsetWords(rows)];
        ReadOnlyMemory<float>[] columns = [series];
        _ = evaluator.Evaluate(formula, columns, rows, actualValues, actualValid);

        var vec = MathBlockValue.Vector(series);
        var thresholdScalar = MathBlockValue.Scalar(threshold);
        var atOrAboveBool = MathBlockValue.Boolean(true);
        var widthScalar = MathBlockValue.Scalar(width);
        var expectedValues = MathBlockCatalog.Standard.Get("window.path.first-passage-index", 1)
            .Evaluate([vec, thresholdScalar, atOrAboveBool, widthScalar, MathBlockValue.Scalar(-99_999.25f)]).AsVector().ToArray();
        var expectedValid = MathBlockCatalog.Standard.Get("window-valid.path.first-passage-index", 1)
            .Evaluate([vec, thresholdScalar, atOrAboveBool, widthScalar]).AsBooleanVector().ToArray();

        AssertExactWindowParity(rows, expectedValues, expectedValid, actualValues, actualValid);
    }

    /// <summary>Verifies paired two-series window operations match <see cref="MathBlockCatalog.Standard"/> bit for bit.</summary>
    [Theory]
    [InlineData("window.statistics.pearson-correlation", 1, 12)]
    [InlineData("window.statistics.pearson-correlation", 1, 29)]
    [InlineData("window.statistics.linear-r-squared", 1, 12)]
    [InlineData("window.statistics.population-covariance", 1, 12)]
    [InlineData("window.statistics.sample-covariance", 1, 12)]
    [InlineData("window.statistics.linear-slope", 1, 12)]
    [InlineData("window.statistics.linear-intercept", 1, 12)]
    [InlineData("window.statistics.weighted-mean", 1, 12)]
    [InlineData("window.statistics.weighted-population-variance", 1, 12)]
    [InlineData("window.statistics.spearman-correlation", 1, 12)]
    [InlineData("window.statistics.distance-correlation", 2, 12)]
    [InlineData("window.statistics.distance-correlation", 2, 29)]
    [InlineData("window.statistics.theil-sen-slope", 2, 12)]
    public void PairedWindowOperationsMatchCatalogBitForBit(string identifier, int version, int width)
    {
        ArgumentException.ThrowIfNullOrEmpty(identifier);
        const int rows = 263;
        var left = CreateSeries(rows, seed: 53, min: -9f, max: 14f);
        var right = CreateSeries(rows, seed: 59, min: 0.25f, max: 11f);
        var identity = string.Create(CultureInfo.InvariantCulture, $"{identifier}@{version}");
        var formula = new MathBlockBatchFormula(
        [
            MathBlockBatchStep.FromColumn(0),
            MathBlockBatchStep.FromColumn(1),
            MathBlockBatchStep.WindowBinary(identity, 0, 1, width)
        ]);

        var evaluator = new MathBlockBatchEvaluator();
        var actualValues = new float[rows];
        var actualValid = new ulong[MathBlockBatchEvaluator.RequiredBitsetWords(rows)];
        ReadOnlyMemory<float>[] columns = [left, right];
        _ = evaluator.Evaluate(formula, columns, rows, actualValues, actualValid);

        var leftVec = MathBlockValue.Vector(left);
        var rightVec = MathBlockValue.Vector(right);
        var widthScalar = MathBlockValue.Scalar(width);
        var expectedValues = MathBlockCatalog.Standard.Get(identifier, version)
            .Evaluate([leftVec, rightVec, widthScalar, MathBlockValue.Scalar(-99_999.25f)]).AsVector().ToArray();
        var expectedValid = MathBlockCatalog.Standard.Get(ValidSiblingIdentifier(identifier), version)
            .Evaluate([leftVec, rightVec, widthScalar]).AsBooleanVector().ToArray();

        AssertExactWindowParity(rows, expectedValues, expectedValid, actualValues, actualValid);
    }

    /// <summary>
    /// Verifies all three invalid-row classes (prefix/lag rows, single-row domain errors, and column NaN/Inf gaps)
    /// write canonical quiet NaN (<c>0x7fc00000</c>), mark the row invalid, never silently fall back to 0, and propagate
    /// through downstream row operations and sliding windows.
    /// </summary>
    [Fact]
    public void InvalidRowsProduceQuietNaNAndPropagateThroughRowOpsAndWindows()
    {
        const int rows = 40;
        var colA = new float[rows];
        var colB = new float[rows];
        for (var i = 0; i < rows; i++)
        {
            colA[i] = 2f + (i * 0.25f);
            colB[i] = 1f + (i * 0.1f);
        }

        // Column gaps: NaN at row 12, +Inf at row 18, -Inf at row 24.
        colA[12] = float.NaN;
        colA[18] = float.PositiveInfinity;
        colA[24] = float.NegativeInfinity;
        // Domain failures: divide by 0 at row 15, log(<=0) at row 21, sqrt(<0) at row 28.
        colB[15] = 0f;
        colA[21] = -3f;
        colB[28] = -4f;

        var formula = new MathBlockBatchFormula(
        [
            MathBlockBatchStep.FromColumn(0, lag: 2),
            MathBlockBatchStep.FromColumn(1),
            MathBlockBatchStep.Binary("vector.divide@1", 0, 1),
            MathBlockBatchStep.Unary("vector.natural-logarithm@1", 0),
            MathBlockBatchStep.Unary("vector.square-root@1", 1),
            MathBlockBatchStep.Binary("vector.add@1", 2, 3),
            MathBlockBatchStep.Binary("vector.add@1", 5, 4),
            MathBlockBatchStep.WindowUnary("window.vector.mean@1", 6, 4)
        ]);

        var evaluator = new MathBlockBatchEvaluator();
        var values = new float[rows];
        var validBits = new ulong[MathBlockBatchEvaluator.RequiredBitsetWords(rows)];
        var fireBits = new ulong[MathBlockBatchEvaluator.RequiredBitsetWords(rows)];

        ReadOnlyMemory<float>[] columnMemories = [colA, colB];
        var validCount = evaluator.Evaluate(formula, columnMemories, rows, values, validBits);
        var fireCount = evaluator.EvaluateFireBits(formula, columnMemories, rows, -1e6f, MathBlockBatchComparisonSide.GreaterOrEqual, fireBits);

        Assert.Equal(validCount, fireCount);

        for (var row = 0; row < rows; row++)
        {
            var expectedValid = IsRowWindowValid(row);
            Assert.Equal(expectedValid, IsBitSet(validBits, row));
            Assert.Equal(expectedValid, IsBitSet(fireBits, row));
            if (!expectedValid)
                Assert.Equal(QuietNaNBits, BitConverter.SingleToUInt32Bits(values[row]));
            else
                Assert.True(float.IsFinite(values[row]));
        }
    }

    /// <summary>Verifies that modifying rows beyond <c>rowCount</c> changes zero bits of the evaluated rows.</summary>
    [Fact]
    public void UnusedRowsBeyondRowCountChangeZeroBits()
    {
        const int totalRows = 256;
        const int usedRows = 128;
        var a1 = CreateSeries(totalRows, seed: 71, min: 1f, max: 10f);
        var a2 = (float[])a1.Clone();
        for (var i = usedRows; i < totalRows; i++)
            a2[i] = i % 2 == 0 ? float.NaN : 1e35f;

        var formula = new MathBlockBatchFormula(
        [
            MathBlockBatchStep.FromColumn(0),
            MathBlockBatchStep.WindowUnary("window.vector.mean@1", 0, 12),
            MathBlockBatchStep.WindowUnary("window.vector.maximum@1", 1, 8)
        ]);

        var evaluator = new MathBlockBatchEvaluator();
        var words = MathBlockBatchEvaluator.RequiredBitsetWords(usedRows);
        var out1 = new float[usedRows];
        var out2 = new float[usedRows];
        var validBits1 = new ulong[words];
        var validBits2 = new ulong[words];
        ReadOnlyMemory<float>[] columns1 = [a1];
        ReadOnlyMemory<float>[] columns2 = [a2];
        var count1 = evaluator.Evaluate(formula, columns1, usedRows, out1, validBits1);
        var count2 = evaluator.Evaluate(formula, columns2, usedRows, out2, validBits2);

        Assert.Equal(count1, count2);
        Assert.Equal(validBits1, validBits2);
        for (var row = 0; row < usedRows; row++)
            Assert.Equal(BitConverter.SingleToUInt32Bits(out1[row]), BitConverter.SingleToUInt32Bits(out2[row]));
    }

    /// <summary>Verifies batch evaluation with shared prefixes matches standalone evaluation bit for bit.</summary>
    [Fact]
    public void BatchPrefixSharingMatchesStandaloneEvaluation()
    {
        const int rows = 200;
        var a = CreateSeries(rows, seed: 83, min: 0.5f, max: 9f);
        var b = CreateSeries(rows, seed: 89, min: 0.5f, max: 9f);

        var f0 = new MathBlockBatchFormula(
        [
            MathBlockBatchStep.FromColumn(0),
            MathBlockBatchStep.WindowUnary("window.vector.mean@1", 0, 12),
            MathBlockBatchStep.Unary("vector.square@1", 1)
        ]);
        var f1 = new MathBlockBatchFormula(
        [
            MathBlockBatchStep.FromColumn(0),
            MathBlockBatchStep.WindowUnary("window.vector.mean@1", 0, 12),
            MathBlockBatchStep.FromColumn(1),
            MathBlockBatchStep.Binary("vector.subtract@1", 1, 2)
        ]);

        var evaluator = new MathBlockBatchEvaluator();
        var words = MathBlockBatchEvaluator.RequiredBitsetWords(rows);
        ReadOnlyMemory<float>[] columns = [a, b];
        var out0 = new float[rows];
        var out1 = new float[rows];
        var validBits0 = new ulong[words];
        var validBits1 = new ulong[words];
        var validCounts = new int[2];
        evaluator.EvaluateBatch([f0, f1], columns, rows, [out0, out1], [validBits0, validBits1], validCounts);

        var ref0 = new float[rows];
        var ref1 = new float[rows];
        var refValidBits0 = new ulong[words];
        var refValidBits1 = new ulong[words];
        var refCount0 = evaluator.Evaluate(f0, columns, rows, ref0, refValidBits0);
        var refCount1 = evaluator.Evaluate(f1, columns, rows, ref1, refValidBits1);

        Assert.Equal(refCount0, validCounts[0]);
        Assert.Equal(refCount1, validCounts[1]);
        Assert.Equal(refValidBits0, validBits0);
        Assert.Equal(refValidBits1, validBits1);
        for (var row = 0; row < rows; row++)
        {
            Assert.Equal(BitConverter.SingleToUInt32Bits(ref0[row]), BitConverter.SingleToUInt32Bits(out0[row]));
            Assert.Equal(BitConverter.SingleToUInt32Bits(ref1[row]), BitConverter.SingleToUInt32Bits(out1[row]));
        }
    }

    /// <summary>
    /// Verifies a multi-run formula where lag=0 columns, lag&gt;0 columns, and computed row intermediates from Run 0
    /// are consumed in later runs after intervening window steps matches <see cref="MathBlocksCoreCLRWorker"/>
    /// bit for bit and allocates zero managed bytes after warmup.
    /// </summary>
    [Fact]
    public void MultiRunCrossWindowOperandsMatchCoreClrWorkerBitForBitAndAllocateZeroBytes()
    {
        const int rows = 2117;
        const int lag = 3;
        const int width = 17;
        const int firstValidRow = lag + width - 1;

        var a = CreateSeries(rows, seed: 911, min: 0.5f, max: 25.0f);
        var b = CreateSeries(rows, seed: 919, min: 0.5f, max: 25.0f);
        var c = CreateSeries(rows, seed: 929, min: 0.5f, max: 25.0f);
        var d = CreateSeries(rows, seed: 937, min: 0.5f, max: 25.0f);
        var cLagged = new float[rows];
        for (var row = lag; row < rows; row++)
            cLagged[row] = c[row - lag];

        var formula = new MathBlockBatchFormula(
        [
            MathBlockBatchStep.FromColumn(0),
            MathBlockBatchStep.FromColumn(1),
            MathBlockBatchStep.FromColumn(2, lag),
            MathBlockBatchStep.FromColumn(3),
            MathBlockBatchStep.Binary("vector.subtract@1", 0, 1),
            MathBlockBatchStep.Unary("vector.absolute@1", 4),
            MathBlockBatchStep.Binary("vector.add@1", 0, 2),
            MathBlockBatchStep.WindowUnary("window.vector.mean@1", 5, width),
            MathBlockBatchStep.Binary("vector.add@1", 2, 3),
            MathBlockBatchStep.WindowUnary("window.statistics.population-standard-deviation@1", 8, width),
            MathBlockBatchStep.Binary("vector.divide@1", 7, 9),
            MathBlockBatchStep.Binary("vector.greater-than@1", 3, 1),
            MathBlockBatchStep.Ternary("vector.select@1", 11, 10, 6),
            MathBlockBatchStep.Binary("vector.add@1", 12, 2)
        ]);

        var worker = new MathBlocksCoreCLRWorker(maximumConcurrency: 1);
        var program = BuildMultiRunReferenceProgram(width);
        var expected = worker.Execute(
            program,
            new Dictionary<string, MathBlockValue>(StringComparer.Ordinal)
            {
                ["a"] = MathBlockValue.Vector(a),
                ["b"] = MathBlockValue.Vector(b),
                ["cLag"] = MathBlockValue.Vector(cLagged),
                ["d"] = MathBlockValue.Vector(d)
            }).Outputs["out"].AsVector().ToArray();

        var evaluator = new MathBlockBatchEvaluator();
        evaluator.EnsureCapacity(rows, formula.StepCount);
        ReadOnlyMemory<float>[] columns = [a, b, c, d];
        var values = new float[rows];
        var validBits = new ulong[MathBlockBatchEvaluator.RequiredBitsetWords(rows)];

        // Warmup
        _ = evaluator.Evaluate(formula, columns, rows, values, validBits);

        var beforeAlloc = GC.GetAllocatedBytesForCurrentThread();
        var validCount = evaluator.Evaluate(formula, columns, rows, values, validBits);
        var allocated = GC.GetAllocatedBytesForCurrentThread() - beforeAlloc;

        Assert.Equal(0L, allocated);
        Assert.Equal(rows - firstValidRow, validCount);

        for (var row = 0; row < rows; row++)
        {
            var isValid = row >= firstValidRow;
            Assert.Equal(isValid, IsBitSet(validBits, row));
            var expectedBits = isValid ? BitConverter.SingleToUInt32Bits(expected[row]) : QuietNaNBits;
            Assert.Equal(expectedBits, BitConverter.SingleToUInt32Bits(values[row]));
        }
    }

    /// <summary>
    /// Verifies a zero-lag column step returned directly as the formula result canonicalizes non-finite rows
    /// to quiet NaN (<c>0x7fc00000</c>) in both standalone and prefix-reusing batch evaluation.
    /// </summary>
    [Fact]
    public void ZeroLagColumnResultSanitizesNonFiniteRowsInStandaloneAndBatch()
    {
        const int rows = 70;
        var col = CreateSeries(rows, seed: 941, min: -10f, max: 10f);
        col[5] = float.NaN;
        col[17] = float.PositiveInfinity;
        col[35] = float.NegativeInfinity;

        var squareFormula = new MathBlockBatchFormula(
        [
            MathBlockBatchStep.FromColumn(0),
            MathBlockBatchStep.Unary("vector.square@1", 0)
        ]);
        var columnFormula = new MathBlockBatchFormula(
        [
            MathBlockBatchStep.FromColumn(0)
        ]);

        var evaluator = new MathBlockBatchEvaluator();
        evaluator.EnsureCapacity(rows, squareFormula.StepCount);
        var words = MathBlockBatchEvaluator.RequiredBitsetWords(rows);
        ReadOnlyMemory<float>[] columns = [col];
        var standaloneValues = new float[rows];
        var standaloneValidBits = new ulong[words];
        var standaloneCount = evaluator.Evaluate(columnFormula, columns, rows, standaloneValues, standaloneValidBits);

        var batchOut0 = new float[rows];
        var batchOut1 = new float[rows];
        var batchValidBits0 = new ulong[words];
        var batchValidBits1 = new ulong[words];
        var batchCounts = new int[2];
        evaluator.EvaluateBatch(
            [squareFormula, columnFormula],
            columns,
            rows,
            [batchOut0, batchOut1],
            [batchValidBits0, batchValidBits1],
            batchCounts);

        Assert.Equal(rows - 3, standaloneCount);
        Assert.Equal(rows - 3, batchCounts[1]);
        for (var row = 0; row < rows; row++)
        {
            var isFinite = float.IsFinite(col[row]);
            var expectedBits = isFinite ? BitConverter.SingleToUInt32Bits(col[row]) : QuietNaNBits;
            Assert.Equal(isFinite, IsBitSet(standaloneValidBits, row));
            Assert.Equal(isFinite, IsBitSet(batchValidBits1, row));
            Assert.Equal(expectedBits, BitConverter.SingleToUInt32Bits(standaloneValues[row]));
            Assert.Equal(expectedBits, BitConverter.SingleToUInt32Bits(batchOut1[row]));
        }
    }

    /// <summary>
    /// Verifies <see cref="MathBlockSharedPairEvaluator"/> twelve paired window statistics match the twelve individual
    /// MathBlocks window operations bit for bit on ordinary data, and write quiet NaN (<c>0x7fc00000</c>) on invalid cases.
    /// </summary>
    [Fact]
    public void SharedPairTwelveStatisticsMatchIndividualOperationsBitForBit()
    {
        const int rows = 160;
        const int width = 12;
        var a = CreateSeries(rows, seed: 101, min: 0.5f, max: 12f);
        var b = CreateSeries(rows, seed: 103, min: 0.5f, max: 12f);

        var statCount = MathBlockSharedPairEvaluator.WindowPairStatisticCount;
        Assert.Equal(12, statCount);
        AssertWindowPairInternalsHidden();

        var outputs = new float[statCount][];
        var outputMemories = new Memory<float>[statCount];
        for (var i = 0; i < statCount; i++)
        {
            outputs[i] = new float[rows];
            outputMemories[i] = outputs[i];
        }

        var aKeptSums = new float[rows];
        var aKeptVariances = new float[rows];
        var bKeptSums = new float[rows];
        var bKeptVariances = new float[rows];
        MathBlockSharedPairEvaluator.PrecomputeSeriesWindows(a, rows, width, aKeptSums, aKeptVariances);
        MathBlockSharedPairEvaluator.PrecomputeSeriesWindows(b, rows, width, bKeptSums, bKeptVariances);
        MathBlockSharedPairEvaluator.EvaluateWindowPairAll(
            a,
            b,
            rows,
            width,
            aKeptSums,
            aKeptVariances,
            bKeptSums,
            bKeptVariances,
            outputMemories);

        (string Id, bool Swapped)[] specs =
        [
            ("window.statistics.pearson-correlation", false),
            ("window.statistics.linear-r-squared", false),
            ("window.statistics.population-covariance", false),
            ("window.statistics.sample-covariance", false),
            ("window.statistics.linear-slope", false),
            ("window.statistics.linear-intercept", false),
            ("window.statistics.weighted-mean", false),
            ("window.statistics.weighted-population-variance", false),
            ("window.statistics.linear-slope", true),
            ("window.statistics.linear-intercept", true),
            ("window.statistics.weighted-mean", true),
            ("window.statistics.weighted-population-variance", true)
        ];

        var aVec = MathBlockValue.Vector(a);
        var bVec = MathBlockValue.Vector(b);
        var widthScalar = MathBlockValue.Scalar(width);
        var fillScalar = MathBlockValue.Scalar(-99_999.25f);

        for (var stat = 0; stat < statCount; stat++)
        {
            var firstVec = specs[stat].Swapped ? bVec : aVec;
            var secondVec = specs[stat].Swapped ? aVec : bVec;
            var expected = MathBlockCatalog.Standard.Get(specs[stat].Id, 1)
                .Evaluate([firstVec, secondVec, widthScalar, fillScalar]).AsVector().ToArray();
            var expectedValid = MathBlockCatalog.Standard.Get(ValidSiblingIdentifier(specs[stat].Id), 1)
                .Evaluate([firstVec, secondVec, widthScalar]).AsBooleanVector().ToArray();

            for (var row = 0; row < rows; row++)
            {
                var actualBits = BitConverter.SingleToUInt32Bits(outputs[stat][row]);
                var expectedBits = expectedValid[row] ? BitConverter.SingleToUInt32Bits(expected[row]) : QuietNaNBits;
                Assert.Equal(expectedBits, actualBits);
            }
        }

        // Width exceeding rowCount writes quiet NaN to all 12 slots.
        const int shortRows = width - 1;
        MathBlockSharedPairEvaluator.PrecomputeSeriesWindows(a, shortRows, width, aKeptSums, aKeptVariances);
        MathBlockSharedPairEvaluator.PrecomputeSeriesWindows(b, shortRows, width, bKeptSums, bKeptVariances);
        MathBlockSharedPairEvaluator.EvaluateWindowPairAll(
            a,
            b,
            shortRows,
            width,
            aKeptSums,
            aKeptVariances,
            bKeptSums,
            bKeptVariances,
            outputMemories);
        for (var stat = 0; stat < statCount; stat++)
        {
            for (var row = 0; row < shortRows; row++)
                Assert.Equal(QuietNaNBits, BitConverter.SingleToUInt32Bits(outputs[stat][row]));
        }
    }

    /// <summary>Verifies 64x64-style shared-pair fire-bits evaluation across operations, sides, NaN/Inf, divide-by-zero, and tail rows.</summary>
    [Fact]
    public void SharedPairFireBitsMatchesScalarReferenceAcrossOperationsAndEdges()
    {
        const int leftCount = 4;
        const int rightCount = 4;
        const int rows = 1029;
        var left = new float[leftCount][];
        var right = new float[rightCount][];
        for (var i = 0; i < leftCount; i++)
            left[i] = CreateSeries(rows, seed: 200 + i, min: -5f, max: 5f);
        for (var j = 0; j < rightCount; j++)
            right[j] = CreateSeries(rows, seed: 300 + j, min: -5f, max: 5f);

        left[0][17] = float.NaN;
        left[1][64] = float.PositiveInfinity;
        right[2][129] = float.NegativeInfinity;
        right[3][511] = 0f;
        right[0][rows - 1] = 0f;

        MathBlockSharedPairOperation[] ops =
        [
            MathBlockSharedPairOperation.Add,
            MathBlockSharedPairOperation.Subtract,
            MathBlockSharedPairOperation.Multiply,
            MathBlockSharedPairOperation.Divide,
            MathBlockSharedPairOperation.Minimum,
            MathBlockSharedPairOperation.Maximum,
            MathBlockSharedPairOperation.GreaterThan,
            MathBlockSharedPairOperation.LessThan,
            MathBlockSharedPairOperation.Equal
        ];

        var leftMemories = new ReadOnlyMemory<float>[leftCount];
        var rightMemories = new ReadOnlyMemory<float>[rightCount];
        for (var i = 0; i < leftCount; i++)
            leftMemories[i] = left[i];
        for (var j = 0; j < rightCount; j++)
            rightMemories[j] = right[j];

        var pairCount = leftCount * rightCount;
        var words = MathBlockBatchEvaluator.RequiredBitsetWords(rows);
        var buffers = new ulong[pairCount][];
        var memories = new Memory<ulong>[pairCount];
        for (var i = 0; i < pairCount; i++)
        {
            buffers[i] = new ulong[words];
            memories[i] = buffers[i];
        }

        var cutoffs = new float[pairCount];
        var sides = new MathBlockBatchComparisonSide[pairCount];
        Array.Fill(sides, MathBlockBatchComparisonSide.GreaterOrEqual);
        var evaluator = new MathBlockSharedPairEvaluator();
        var counts = new int[pairCount];
        foreach (var op in ops)
        {
            var cutoff = op >= MathBlockSharedPairOperation.GreaterThan ? 0.5f : 0.25f;
            Array.Fill(cutoffs, cutoff);
            evaluator.EvaluatePairsToFireBits(op, leftMemories, rightMemories, rows, cutoffs, sides, memories, counts);
            AssertPairGridFireBits(op, left, right, rows, cutoff, buffers, counts);
        }
    }

    /// <summary>Verifies zero managed heap allocations after warmup across both evaluators.</summary>
    [Fact]
    public void WarmEvaluationsAllocateZeroManagedBytes()
    {
        const int rows = 2048;
        var col0 = CreateSeries(rows, seed: 401, min: 1f, max: 10f);
        var col1 = CreateSeries(rows, seed: 409, min: 1f, max: 10f);
        ReadOnlyMemory<float>[] columns = [col0, col1];

        var formula = new MathBlockBatchFormula(
        [
            MathBlockBatchStep.FromColumn(0),
            MathBlockBatchStep.FromColumn(1),
            MathBlockBatchStep.Binary("vector.add@1", 0, 1),
            MathBlockBatchStep.WindowUnary("window.vector.mean@1", 2, 12),
            MathBlockBatchStep.WindowUnary("window.statistics.population-standard-deviation@1", 0, 12),
            MathBlockBatchStep.Binary("vector.subtract@1", 3, 4),
            MathBlockBatchStep.Unary("vector.absolute@1", 5),
            MathBlockBatchStep.Unary("vector.square-root@1", 6)
        ]);

        var evaluator = new MathBlockBatchEvaluator();
        evaluator.EnsureCapacity(rows, formula.StepCount);
        var words = MathBlockBatchEvaluator.RequiredBitsetWords(rows);
        var values = new float[rows];
        var validBits = new ulong[words];
        var fireBits = new ulong[words];
        MathBlockBatchFormula[] batchFormulas = [formula];
        Memory<float>[] batchValues = [values];
        Memory<ulong>[] batchValidBits = [validBits];
        var batchCounts = new int[1];

        // Warmup
        _ = evaluator.Evaluate(formula, columns, rows, values, validBits);
        _ = evaluator.EvaluateFireBits(formula, columns, rows, 0.5f, MathBlockBatchComparisonSide.GreaterOrEqual, fireBits);
        evaluator.EvaluateBatch(batchFormulas, columns, rows, batchValues, batchValidBits, batchCounts);

        var beforeEval = GC.GetAllocatedBytesForCurrentThread();
        _ = evaluator.Evaluate(formula, columns, rows, values, validBits);
        _ = evaluator.EvaluateFireBits(formula, columns, rows, 0.5f, MathBlockBatchComparisonSide.GreaterOrEqual, fireBits);
        evaluator.EvaluateBatch(batchFormulas, columns, rows, batchValues, batchValidBits, batchCounts);
        var afterEval = GC.GetAllocatedBytesForCurrentThread();
        Assert.Equal(0L, afterEval - beforeEval);

        AssertSharedPairZeroAllocations(col0, col1, rows);
    }

    /// <summary>
    /// Measures MB-1 Speed Bar 1: 864,000 rows, 8 operations including 2 width-89 windows, nothing shared, on 1 thread.
    /// Target: &gt;= 25 formulas/second (&lt;= 40 ms/formula, ~46 ns/row), 0 bytes allocated per formula.
    /// </summary>
    [Fact]
    public void SpeedBar1FormulaListMeetsTargetAndLogsDiagnostics()
    {
        const int rows = 864_000;
        var col0 = CreateSeries(rows, seed: 501, min: 0.5f, max: 50f);
        var col1 = CreateSeries(rows, seed: 503, min: 0.5f, max: 50f);
        ReadOnlyMemory<float>[] columns = [col0, col1];

        var formula = new MathBlockBatchFormula(
        [
            MathBlockBatchStep.FromColumn(0),
            MathBlockBatchStep.FromColumn(1),
            MathBlockBatchStep.Binary("vector.subtract@1", 0, 1),
            MathBlockBatchStep.Unary("vector.absolute@1", 2),
            MathBlockBatchStep.WindowUnary("window.vector.mean@1", 3, 89),
            MathBlockBatchStep.WindowUnary("window.statistics.population-standard-deviation@1", 0, 89),
            MathBlockBatchStep.Binary("vector.divide@1", 4, 5),
            MathBlockBatchStep.UnaryWithScalar("vector.add-scalar@1", 6, 1.0f),
            MathBlockBatchStep.Unary("vector.square-root@1", 7),
            MathBlockBatchStep.Unary("vector.positive-part@1", 8)
        ]);

        var evaluator = new MathBlockBatchEvaluator();
        evaluator.EnsureCapacity(rows, formula.StepCount);
        var values = new float[rows];
        var validBits = new ulong[MathBlockBatchEvaluator.RequiredBitsetWords(rows)];

        WarmUpBatchEvaluatorTier1(evaluator, formula, col0, col1, columns, rows, values, validBits);

        const int runs = 5;
        var bestTicks = long.MaxValue;
        long totalAllocated = 0;
        for (var run = 0; run < runs; run++)
        {
            var allocBefore = GC.GetAllocatedBytesForCurrentThread();
            var start = Stopwatch.GetTimestamp();
            var validCount = evaluator.Evaluate(formula, columns, rows, values, validBits);
            var elapsed = Stopwatch.GetTimestamp() - start;
            totalAllocated += GC.GetAllocatedBytesForCurrentThread() - allocBefore;
            Assert.Equal(rows - 88, validCount);
            if (elapsed < bestTicks)
                bestTicks = elapsed;
        }

        var bestSeconds = (double)bestTicks / Stopwatch.Frequency;
        var formulasPerSecond = 1.0 / bestSeconds;
        var nsPerRow = (bestSeconds * 1e9) / rows;
        output.WriteLine(string.Create(
            CultureInfo.InvariantCulture,
            $"MB-1 Speed Bar 1 (864k rows, 8 ops incl. 2x width-89 windows): {bestSeconds * 1e3:F2} ms/formula, {nsPerRow:F2} ns/row, {formulasPerSecond:F1} formulas/s, {totalAllocated} bytes alloc"));

        Assert.Equal(0L, totalAllocated);
        Assert.True(
            formulasPerSecond >= 25.0,
            string.Create(CultureInfo.InvariantCulture, $"Expected >= 25 formulas/s, measured {formulasPerSecond:F2} formulas/s ({bestSeconds * 1e3:F2} ms/formula)."));
    }

    /// <summary>
    /// Measures MB-1 Speed Bar 2: 64x64 shared-child pairs over 150,000 rows straight into packed fire bits on 1 thread.
    /// Target: &lt;= 1.0 ns/row/formula (&gt;= 6,000 formulas/s), 0 bytes allocated.
    /// </summary>
    [Fact]
    public void SpeedBar2SharedPairFireBitsMeetsTargetAndLogsDiagnostics()
    {
        const int sideCount = 64;
        const int pairCount = sideCount * sideCount;
        const int rows = 150_000;
        var left = new ReadOnlyMemory<float>[sideCount];
        var right = new ReadOnlyMemory<float>[sideCount];
        for (var i = 0; i < sideCount; i++)
        {
            left[i] = CreateSeries(rows, seed: 600 + i, min: -10f, max: 10f);
            right[i] = CreateSeries(rows, seed: 700 + i, min: -10f, max: 10f);
        }

        var words = MathBlockBatchEvaluator.RequiredBitsetWords(rows);
        var fireBits = new Memory<ulong>[pairCount];
        for (var i = 0; i < pairCount; i++)
            fireBits[i] = new ulong[words];
        var fireCounts = new int[pairCount];
        var cutoffs = new float[pairCount];
        var sides = new MathBlockBatchComparisonSide[pairCount];
        Array.Fill(cutoffs, 0.25f);
        Array.Fill(sides, MathBlockBatchComparisonSide.GreaterOrEqual);

        var evaluator = new MathBlockSharedPairEvaluator();
        evaluator.EnsureCapacity(sideCount, sideCount);

        WarmUpSharedPairFireBitsTier1(evaluator, left, right, rows, cutoffs, sides, fireBits, fireCounts);

        var allocBefore = GC.GetAllocatedBytesForCurrentThread();
        var start = Stopwatch.GetTimestamp();
        evaluator.EvaluatePairsToFireBits(MathBlockSharedPairOperation.Subtract, left, right, rows, cutoffs, sides, fireBits, fireCounts);
        var elapsed = Stopwatch.GetTimestamp() - start;
        var allocated = GC.GetAllocatedBytesForCurrentThread() - allocBefore;

        var seconds = (double)elapsed / Stopwatch.Frequency;
        var formulasPerSecond = pairCount / seconds;
        var nsPerRowPerFormula = (seconds * 1e9) / ((double)rows * pairCount);
        output.WriteLine(string.Create(
            CultureInfo.InvariantCulture,
            $"MB-1 Speed Bar 2 (64x64 pairs, 150k rows -> fire bits): {seconds * 1e3:F2} ms total, {nsPerRowPerFormula:F3} ns/row/formula, {formulasPerSecond:F0} formulas/s, {allocated} bytes alloc"));

        Assert.Equal(0L, allocated);
        Assert.True(
            nsPerRowPerFormula <= 1.0,
            string.Create(CultureInfo.InvariantCulture, $"Expected <= 1.0 ns/row/formula (>= 6000 formulas/s), measured {nsPerRowPerFormula:F3} ns/row/formula ({formulasPerSecond:F0} formulas/s)."));
    }

    private static MathBlockProgram BuildMultiRunReferenceProgram(int width)
    {
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var inA = builder.Input("a", MathBlockType.Vector());
        var inB = builder.Input("b", MathBlockType.Vector());
        var inCLag = builder.Input("cLag", MathBlockType.Vector());
        var inD = builder.Input("d", MathBlockType.Vector());
        var widthNode = builder.Constant(MathBlockValue.Scalar(width));
        var fillNode = builder.Constant(MathBlockValue.Scalar(1f));

        var sub = builder.Apply("vector.subtract", 1, inA, inB);
        var abs = builder.Apply("vector.absolute", 1, sub);
        var aPlusCLag = builder.Apply("vector.add", 1, inA, inCLag);
        var winMean = builder.Apply("window.vector.mean", 1, abs, widthNode, fillNode);
        var cLagPlusD = builder.Apply("vector.add", 1, inCLag, inD);
        var winStd = builder.Apply("window.statistics.population-standard-deviation", 1, cLagPlusD, widthNode, fillNode);
        var ratio = builder.Apply("vector.divide", 1, winMean, winStd);
        var gt = builder.Apply("vector.greater-than", 1, inD, inB);
        var sel = builder.Apply("vector.select", 1, gt, ratio, aPlusCLag);
        var finalVal = builder.Apply("vector.add", 1, sel, inCLag);
        return builder.Output("out", finalVal).Build();
    }

    private static float[] CreateSeries(int count, int seed, float min, float max)
    {
        var random = new Random(seed);
        var data = new float[count];
        var span = max - min;
        for (var i = 0; i < count; i++)
            data[i] = min + (random.NextSingle() * span);
        return data;
    }

    private static string ValidSiblingIdentifier(string identifier)
    {
        if (identifier.StartsWith("window-accurate.", StringComparison.Ordinal))
            return "window-accurate-valid." + identifier["window-accurate.".Length..];
        return "window-valid." + identifier["window.".Length..];
    }

    private static bool IsBitSet(ReadOnlySpan<ulong> bits, int row) =>
        ((bits[row >> 6] >> (row & 63)) & 1UL) != 0UL;

    private static void AssertWindowPairInternalsHidden()
    {
        const BindingFlags publicStatic = BindingFlags.Static | BindingFlags.Public;
        const BindingFlags nonPublicStatic = BindingFlags.Static | BindingFlags.NonPublic;
        var evaluatorType = typeof(MathBlockSharedPairEvaluator);

        Assert.Null(evaluatorType.GetMethod("ComputeWindowPairSeries", publicStatic));
        Assert.NotNull(evaluatorType.GetMethod("ComputeWindowPairSeries", nonPublicStatic));
        Assert.Null(evaluatorType.GetMethod("ComputeWindowPairValues", publicStatic));
        Assert.NotNull(evaluatorType.GetMethod("ComputeWindowPairValues", nonPublicStatic));
        Assert.Null(evaluatorType.GetProperty("WindowPairSeriesKeptCount", publicStatic));
        var keptCountProperty = evaluatorType.GetProperty("WindowPairSeriesKeptCount", nonPublicStatic);
        Assert.NotNull(keptCountProperty);
        Assert.Equal(2, Assert.IsType<int>(keptCountProperty.GetValue(null)));
    }

    private static void AssertSharedPairZeroAllocations(float[] col0, float[] col1, int rows)
    {
        var pairEvaluator = new MathBlockSharedPairEvaluator();
        pairEvaluator.EnsureCapacity(2, 2);
        ReadOnlyMemory<float>[] left = [col0, col1];
        ReadOnlyMemory<float>[] right = [col1, col0];
        var words = MathBlockBatchEvaluator.RequiredBitsetWords(rows);
        Memory<ulong>[] pairFireBits = [new ulong[words], new ulong[words], new ulong[words], new ulong[words]];
        var pairCounts = new int[4];
        var pairCutoffs = new float[4];
        var pairSides = new MathBlockBatchComparisonSide[4];
        Array.Fill(pairSides, MathBlockBatchComparisonSide.GreaterThan);

        var sumsA = new float[rows];
        var varsA = new float[rows];
        var sumsB = new float[rows];
        var varsB = new float[rows];
        var statOutputs = new Memory<float>[MathBlockSharedPairEvaluator.WindowPairStatisticCount];
        for (var i = 0; i < statOutputs.Length; i++)
            statOutputs[i] = new float[rows];

        pairEvaluator.EvaluatePairsToFireBits(MathBlockSharedPairOperation.Subtract, left, right, rows, pairCutoffs, pairSides, pairFireBits, pairCounts);
        MathBlockSharedPairEvaluator.PrecomputeSeriesWindows(col0, rows, 12, sumsA, varsA);
        MathBlockSharedPairEvaluator.PrecomputeSeriesWindows(col1, rows, 12, sumsB, varsB);
        MathBlockSharedPairEvaluator.EvaluateWindowPairAll(col0, col1, rows, 12, sumsA, varsA, sumsB, varsB, statOutputs);

        var beforePair = GC.GetAllocatedBytesForCurrentThread();
        pairEvaluator.EvaluatePairsToFireBits(MathBlockSharedPairOperation.Subtract, left, right, rows, pairCutoffs, pairSides, pairFireBits, pairCounts);
        MathBlockSharedPairEvaluator.PrecomputeSeriesWindows(col0, rows, 12, sumsA, varsA);
        MathBlockSharedPairEvaluator.PrecomputeSeriesWindows(col1, rows, 12, sumsB, varsB);
        MathBlockSharedPairEvaluator.EvaluateWindowPairAll(col0, col1, rows, 12, sumsA, varsA, sumsB, varsB, statOutputs);
        var afterPair = GC.GetAllocatedBytesForCurrentThread();
        Assert.Equal(0L, afterPair - beforePair);
    }

    private static void WarmUpBatchEvaluatorTier1(
        MathBlockBatchEvaluator evaluator,
        MathBlockBatchFormula formula,
        float[] col0,
        float[] col1,
        ReadOnlyMemory<float>[] fullColumns,
        int fullRows,
        float[] values,
        ulong[] validBits)
    {
        const int warmupRows = 512;
        const int tierWarmupCalls = 40;
        const int tierPromotionDelayMs = 120;
        ReadOnlyMemory<float>[] warmColumns = [col0.AsMemory(0, warmupRows), col1.AsMemory(0, warmupRows)];

        for (var round = 0; round < 2; round++)
        {
            for (var call = 0; call < tierWarmupCalls; call++)
                _ = evaluator.Evaluate(formula, warmColumns, warmupRows, values, validBits);
            if (round == 0)
                Thread.Sleep(tierPromotionDelayMs);
        }

        _ = evaluator.Evaluate(formula, fullColumns, fullRows, values, validBits);
    }

    private static void WarmUpSharedPairFireBitsTier1(
        MathBlockSharedPairEvaluator evaluator,
        ReadOnlyMemory<float>[] left,
        ReadOnlyMemory<float>[] right,
        int fullRows,
        float[] cutoffs,
        MathBlockBatchComparisonSide[] sides,
        Memory<ulong>[] fireBits,
        int[] fireCounts)
    {
        const int warmupRows = 512;
        const int warmSideCount = 4;
        const int warmPairCount = warmSideCount * warmSideCount;
        const int tierWarmupCalls = 40;
        const int tierPromotionDelayMs = 120;
        var warmLeft = left.AsSpan(0, warmSideCount);
        var warmRight = right.AsSpan(0, warmSideCount);
        var warmCutoffs = cutoffs.AsSpan(0, warmPairCount);
        var warmSides = sides.AsSpan(0, warmPairCount);
        var warmFireBits = fireBits.AsSpan(0, warmPairCount);
        var warmFireCounts = fireCounts.AsSpan(0, warmPairCount);

        for (var round = 0; round < 2; round++)
        {
            for (var call = 0; call < tierWarmupCalls; call++)
            {
                evaluator.EvaluatePairsToFireBits(
                    MathBlockSharedPairOperation.Subtract,
                    warmLeft,
                    warmRight,
                    warmupRows,
                    warmCutoffs,
                    warmSides,
                    warmFireBits,
                    warmFireCounts);
            }

            if (round == 0)
                Thread.Sleep(tierPromotionDelayMs);
        }

        evaluator.EvaluatePairsToFireBits(
            MathBlockSharedPairOperation.Subtract,
            left,
            right,
            fullRows,
            cutoffs,
            sides,
            fireBits,
            fireCounts);
    }

    private static void AssertExactWindowParity(
        int rows,
        ReadOnlySpan<float> expectedValues,
        ReadOnlySpan<bool> expectedValid,
        ReadOnlySpan<float> actualValues,
        ReadOnlySpan<ulong> actualValidBits)
    {
        for (var row = 0; row < rows; row++)
        {
            Assert.Equal(expectedValid[row], IsBitSet(actualValidBits, row));
            var expectedBits = expectedValid[row] ? BitConverter.SingleToUInt32Bits(expectedValues[row]) : QuietNaNBits;
            var actualBits = BitConverter.SingleToUInt32Bits(actualValues[row]);
            Assert.Equal(expectedBits, actualBits);
        }
    }

    private static bool IsRowWindowValid(int row)
    {
        // Lag 2 invalidates rows 0..1 of step 0; window width 4 ending at row reads rows [row-3 .. row].
        if (row < 5)
            return false;
        for (var t = row - 3; t <= row; t++)
        {
            // Step 0 (lag 2 of colA) is invalid when colA[t-2] is non-finite or <= 0 (for log): t-2 in {12, 18, 21, 24} -> t in {14, 20, 23, 26}.
            // Step 1 (colB) fails divide-by-0 at t=15 and sqrt(<0) at t=28.
            if (t is 14 or 15 or 20 or 23 or 26 or 28)
                return false;
        }

        return true;
    }

    private static void AssertPairGridFireBits(
        MathBlockSharedPairOperation op,
        float[][] left,
        float[][] right,
        int rows,
        float cutoff,
        ulong[][] buffers,
        int[] counts)
    {
        for (var li = 0; li < left.Length; li++)
        {
            for (var ri = 0; ri < right.Length; ri++)
            {
                var pair = (li * right.Length) + ri;
                var expectedHits = 0;
                for (var row = 0; row < rows; row++)
                {
                    var a = left[li][row];
                    var b = right[ri][row];
                    var r = ScalarPairOp(op, a, b);
                    var expectedFire = float.IsFinite(a) && float.IsFinite(b) && float.IsFinite(r) && r >= cutoff;
                    var actualFire = ((buffers[pair][row >> 6] >> (row & 63)) & 1UL) != 0UL;
                    Assert.Equal(expectedFire, actualFire);
                    if (expectedFire)
                        expectedHits++;
                }

                Assert.Equal(expectedHits, counts[pair]);
            }
        }
    }

    private static float ScalarPairOp(MathBlockSharedPairOperation op, float a, float b) => op switch
    {
        MathBlockSharedPairOperation.Add => a + b,
        MathBlockSharedPairOperation.Subtract => a - b,
        MathBlockSharedPairOperation.Multiply => a * b,
        MathBlockSharedPairOperation.Divide => a / b,
        MathBlockSharedPairOperation.Minimum => MathF.Min(a, b),
        MathBlockSharedPairOperation.Maximum => MathF.Max(a, b),
        MathBlockSharedPairOperation.GreaterThan => a > b ? 1f : 0f,
        MathBlockSharedPairOperation.LessThan => a < b ? 1f : 0f,
        MathBlockSharedPairOperation.Equal => a == b ? 1f : 0f,
        _ => throw new ArgumentOutOfRangeException(nameof(op))
    };
}
