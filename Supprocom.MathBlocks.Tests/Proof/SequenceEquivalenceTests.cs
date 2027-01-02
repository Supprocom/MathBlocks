using System.Globalization;
using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests.Proof;

/// <summary>
/// The sum-over-offsets, maximum-over-offsets, first-true-offset and prefix-difference-over-offsets operations and their -valid siblings on CoreCLR against the independent
/// evaluation of the design in <see cref="SequenceOracle"/>: every row's value bits and validity over the proof class matrix, over random series with random availability,
/// counts and spans, and over short series cut into segments with spans that start before the series or a segment and end inside, at and past a segment's end.
/// </summary>
public sealed class SequenceEquivalenceTests
{
    private const string Sum = "sum-over-offsets";
    private const string Maximum = "maximum-over-offsets";
    private const string PrefixDifference = "prefix-difference-over-offsets";
    private const string Form = "sequence.prefix-difference-over-offsets@1";
    private const string Valid = "sequence.prefix-difference-over-offsets-valid@1";
    private const int MaximumFailures = 20;
    private const int MixRows = 1500;

    private static readonly Type VectorMathType =
        typeof(MathBlockCatalog).Assembly.GetType("Supprocom.MathBlocks.MathBlockVectorMath", throwOnError: true)!;

    private static readonly int[] SegmentLengths = [1, 2, 3, 5, 11, 1000];

    // The counts that the random series of sum and maximum, and of the prefix difference, take in turn.
    private static readonly ProofCounts.Shape[] OffsetShapes = [ProofCounts.Shape.Restarts, ProofCounts.Shape.RestartsAboveZero, ProofCounts.Shape.Small];
    private static readonly ProofCounts.Shape[] PrefixShapes = [ProofCounts.Shape.Restarts, ProofCounts.Shape.Sparse, ProofCounts.Shape.Contiguous];

    // The wide spans of every operation.
    private static readonly ProofParameter[] WideSpans =
    [
        new("[0,1000]", 0f, 1000f, 1001f), new("[-1000,1000]", -1000f, 1000f, 2001f), new("[-3,100000]", -3f, 100_000f, 100_004f), new("[5,2000000000]", 5f, 2_000_000_000f, 2_000_000_000f),
        new("[-2000000000,2000000000]", -2_000_000_000f, 2_000_000_000f, 4_000_000_001f), new("[-7,-2]", -7f, -2f, 6f), new("[3,9]", 3f, 9f, 7f)
    ];

    private static readonly ProofParameter[] SingleRowSpans = [new("[0,0]", 0f, 0f, 1f), new("[2,2]", 2f, 2f, 1f), new("[-1,-1]", -1f, -1f, 1f)];

    // The spans of the overflow mixes.
    private static readonly (int Start, int End)[] MixSpans =
    [
        (0, 0), (1, 1), (0, 2), (1, 4), (-5, 0), (-3, 3), (-1, 1), (0, 11), (-11, 0), (0, 15), (0, 30), (0, 31), (0, 62), (0, 63), (0, 64), (-33, 32), (0, 100), (-95, 0), (0, 255), (-128, 127), (-255, 0),
        (-700, 700), (5, 9), (-9, -5)
    ];

    /// <summary>The operations that the sweeps run.</summary>
    public static TheoryData<string> Operations => [Sum, Maximum, SequenceOps.FirstTrue, PrefixDifference];

    /// <summary>Verifies the class matrix over the safety spans and the wide spans, for all four counts classes.</summary>
    /// <param name="name">The operation.</param>
    [Theory]
    [MemberData(nameof(Operations))]
    public void TheClassMatrixMatchesTheDesign(string name)
    {
        var sweep = SweepOf(name);
        var sets = ProofSets.ForSequences(sweep.MatrixRows, includeSpoof: true, includeAllFalse: true);
        var failures = new List<string>();
        for (var setIndex = 0; setIndex < sets.Length; setIndex++)
        {
            var set = sets[setIndex];
            for (var kind = 0; kind < ProofCounts.SafetyKinds; kind++)
            {
                var counts = ProofCounts.Build(kind, sweep.MatrixRows, 7, 101);
                for (var index = 0; index < sweep.MatrixSpans.Length && failures.Count < MaximumFailures; index++)
                {
                    var span = sweep.MatrixSpans[index];
                    Compare(name, string.Concat(set.Name, "/", ProofCounts.Name(kind, 7, 101), "/", span.Label), SequenceOps.Series(name, set), set.Available, counts, span.First, span.Second, failures);
                }
            }
        }

        ProofBar.Fail("Class matrix", failures);
    }

    /// <summary>Verifies random series of random length with random availability, counts and spans.</summary>
    /// <param name="name">The operation.</param>
    [Theory]
    [MemberData(nameof(Operations))]
    public void RandomSeriesMatchTheDesign(string name)
    {
        var sweep = SweepOf(name).RandomSeries;
        var random = new Random(sweep.Seed);
        var failures = new List<string>();
        for (var round = 0; round < sweep.Rounds && failures.Count < MaximumFailures; round++)
        {
            var length = round % 10 == 0 ? random.Next(200, sweep.LongRows) : random.Next(1, sweep.ShortRows);
            var next = sweep.Values(random, round);
            var invalidShare = random.Next(0, 3) switch { 0 => 0f, 1 => sweep.FewUnavailable, _ => 0.4f };
            var series = new float[length];
            var available = new bool[length];
            for (var row = 0; row < length; row++)
            {
                series[row] = next();
                available[row] = random.NextSingle() >= invalidShare;
            }

            var shape = round % sweep.Counts.Length;
            var counts = ProofCounts.Draw(random, length, sweep.Counts[shape]);
            var spanLength = random.Next(0, 4) switch { 0 => 3, 1 => 12, 2 => 70, _ => 3000 };
            var start = random.Next(-spanLength, spanLength);
            var end = start + random.Next(0, spanLength);
            var fill = sweep.DrawsFill ? random.Next(4) switch { 0 => SequenceOps.Fill, 1 => 0f, 2 => -0f, _ => 5.28e-41f } : SequenceOps.Fill;
            var label = string.Create(CultureInfo.InvariantCulture, $"round {round} n={length} counts class {shape} [{start},{end}] fill {fill:R}");
            Compare(name, label, series, available, counts, start, end, failures, fill);
        }

        ProofBar.Fail("Random series", failures);
    }

    /// <summary>Verifies every small span, also with a negative start, over short series cut into segments of every small length, with unavailable rows.</summary>
    /// <param name="name">The operation.</param>
    [Theory]
    [MemberData(nameof(Operations))]
    public void SmallSpansAcrossSegmentEndsMatchTheDesign(string name)
    {
        var sweep = SweepOf(name).Segments;
        var random = new Random(18112026);
        var failures = new List<string>();
        for (var lengthIndex = 0; lengthIndex < sweep.Lengths.Length && failures.Count < MaximumFailures; lengthIndex++)
        {
            var length = sweep.Lengths[lengthIndex];
            for (var segmentIndex = 0; segmentIndex < SegmentLengths.Length; segmentIndex++)
            {
                var segment = SegmentLengths[segmentIndex];
                var first = segmentIndex % 2 == 1 ? sweep.OddFirstCount : 0;
                var counts = ProofCounts.Build(2, length, 1, segment);
                for (var row = 0; row < Math.Min(segment, length); row++)
                    counts[row] += first;
                for (var shape = 0; shape < sweep.Shapes; shape++)
                {
                    var series = new float[length];
                    var available = new bool[length];
                    for (var row = 0; row < length; row++)
                    {
                        available[row] = shape < sweep.FullShapes || random.NextSingle() >= sweep.UnavailableShare;
                        series[row] = sweep.Value(random, shape, row, length);
                    }

                    for (var start = -sweep.StartReach; start <= sweep.StartReach && failures.Count < MaximumFailures; start++)
                    {
                        for (var end = start; end <= start + sweep.EndReach && failures.Count < MaximumFailures; end += sweep.EndStep)
                            Compare(name, string.Create(CultureInfo.InvariantCulture, $"n={length} segments {segment} first {first} shape {shape} [{start},{end}]"), series, available, counts, start, end, failures);
                    }
                }
            }
        }

        ProofBar.Fail("Small spans across segment ends", failures);
    }

    /// <summary>
    /// Verifies the scaled domain: runs of subnormals whose sums cross into the normal range and back (exactly cancelling pairs, positive and negative zeros, the smallest subnormal),
    /// values just below and just above the limit of the scaled domain, and one large value among subnormals.
    /// </summary>
    [Fact]
    public void SubnormalSumsAndTheEdgeOfTheScaledDomainMatchTheDesign()
    {
        var random = new Random(7);
        var failures = new List<string>();
        var limit = MathBlockSimdLimit();
        float[] specials = [0f, -0f, float.Epsilon, -float.Epsilon, 1.1754943e-38f, -1.1754943e-38f, 1.1754943e-38f, -1.1754943e-38f, limit, -limit, BitConverter.Int32BitsToSingle(BitConverter.SingleToInt32Bits(limit) - 1), -BitConverter.Int32BitsToSingle(BitConverter.SingleToInt32Bits(limit) - 1)];
        ProofParameter[] spans = [.. SequenceOps.SpanTiming, new("[-1,0]", -1f, 0f, 2f), new("[1,1]", 1f, 1f, 1f), new("[0,7]", 0f, 7f, 8f), new("[-8,-1]", -8f, -1f, 8f)];
        for (var round = 0; round < 400 && failures.Count < MaximumFailures; round++)
        {
            var length = round < 300 ? random.Next(1, 90) : 1000;
            var series = new float[length];
            var available = new bool[length];
            for (var row = 0; row < length; row++)
            {
                series[row] = random.Next(0, 4) switch
                {
                    0 => specials[random.Next(specials.Length)],
                    1 => (random.Next(2) == 0 ? 1f : -1f) * BitConverter.Int32BitsToSingle(1 + random.Next((1 << 23) - 1)),
                    2 => (random.Next(2) == 0 ? 1f : -1f) * BitConverter.Int32BitsToSingle((1 << 23) + random.Next(1 << 23)),
                    _ => row > 0 && random.Next(2) == 0 ? -series[row - 1] : BitConverter.Int32BitsToSingle(random.Next(1 << 24))
                };
                available[row] = round % 4 == 0 || random.NextSingle() >= 0.15f;
            }

            if (round % 5 == 0)
                series[random.Next(length)] = 3.16e37f;
            var counts = ProofCounts.Draw(random, length, PrefixShapes[round % 3]);
            for (var index = 0; index < spans.Length && failures.Count < MaximumFailures; index++)
                Compare(PrefixDifference, string.Create(CultureInfo.InvariantCulture, $"scaled round {round} n={length} {spans[index].Label}"), series, available, counts, spans[index].First, spans[index].Second, failures);
        }

        ProofBar.Fail("Scaled domain", failures);
    }

    /// <summary>
    /// Verifies mixed subnormal and normal values within the same series and same four-lane SIMD block (including gradual-underflow
    /// crossings around 2^-126 and 2^-100) against the design, and verifies 0-byte allocation on both span forms.
    /// </summary>
    [Fact]
    public void MixedSubnormalAndNormalLanesMatchTheDesignAndAllocateZeroBytes()
    {
        const int Length = 4096;
        var failures = new List<string>();
        var available = new bool[Length];
        Array.Fill(available, true);
        var minNormal = BitConverter.Int32BitsToSingle(1 << 23);
        var tinyLimit = MathBlockSimdLimit();
        var subAfterOneNormal = ProofData.Series(ProofClass.Subnormal, Length, 304, 0, nonFinite: false);
        subAfterOneNormal[0] = 1.0f;
        var seg64 = new float[Length];
        for (var i = 0; i < Length; i++)
            seg64[i] = i % 64;

        var mixedWarp = new float[Length];
        var seg4 = new float[Length];
        float[] edgeCycle =
        [
            minNormal, -minNormal + float.Epsilon, 1.0f, 2.5f,
            tinyLimit, -float.Epsilon, tinyLimit - float.Epsilon, -tinyLimit,
            1.5e-38f, -1.1e-38f, 1e-6f, -1e-6f,
            -0.0f, +0.0f, float.Epsilon, -1.0f
        ];
        for (var i = 0; i < Length; i++)
        {
            seg4[i] = i % 4;
            mixedWarp[i] = edgeCycle[i % edgeCycle.Length];
        }

        int[] widths = [1, 2, 3, 4, 16, 64, 65];
        foreach (var width in widths)
        {
            Compare(PrefixDifference, $"subAfterOneNormal/w{width}", subAfterOneNormal, available, seg64, 0f, width - 1f, failures);
            Compare(PrefixDifference, $"mixedWarp/w{width}", mixedWarp, available, seg4, 0f, width - 1f, failures);
            Compare(PrefixDifference, $"mixedWarpBack/w{width}", mixedWarp, available, seg64, -(width - 1f), 0f, failures);
        }

        ProofBar.Fail("Mixed subnormal and normal lanes", failures);

        var form = MathBlockCudaDeviceModule.GetOperation(Form);
        var valid = MathBlockCudaDeviceModule.GetOperation(Valid);
        MathBlockValue[] formArgs =
        [
            MathBlockValue.Vector(mixedWarp),
            MathBlockValue.BooleanVector(available),
            MathBlockValue.Vector(seg4),
            MathBlockValue.Scalar(0f),
            MathBlockValue.Scalar(1f),
            MathBlockValue.Scalar(-1f)
        ];
        MathBlockValue[] validArgs = formArgs[..5];
        var outBuf = new float[Length];
        _ = form.EvaluateCoreCLR(formArgs, outBuf, MathBlockDomainOptions.Default);
        _ = valid.EvaluateCoreCLR(validArgs, outBuf, MathBlockDomainOptions.Default);
        var before = GC.GetAllocatedBytesForCurrentThread();
        _ = form.EvaluateCoreCLR(formArgs, outBuf, MathBlockDomainOptions.Default);
        _ = valid.EvaluateCoreCLR(validArgs, outBuf, MathBlockDomainOptions.Default);
        Assert.Equal(0L, GC.GetAllocatedBytesForCurrentThread() - before);
    }

    /// <summary>Verifies the calls that are invalid as a whole (a fractional or infinite offset, start above end, a count that is negative or not an integer) and that inputs of unequal lengths are refused by the type rules, as for the other offset operations.</summary>
    [Fact]
    public void CallsInvalidAsAWholeStayInvalid()
    {
        var series = MathBlockValue.Vector([1f, 2f, 3f]);
        var flags = MathBlockValue.BooleanVector([true, true, true]);
        var counts = MathBlockValue.Vector([0f, 1f, 2f]);
        var form = MathBlockCudaDeviceModule.GetOperation(Form);
        var valid = MathBlockCudaDeviceModule.GetOperation(Valid);
        Assert.True(form.EvaluateCoreCLR([series, flags, counts, MathBlockValue.Scalar(0f), MathBlockValue.Scalar(1f), MathBlockValue.Scalar(-1f)]).IsValid);
        MathBlockValue[][] unequal =
        [
            [series, MathBlockValue.BooleanVector([true, true]), counts, MathBlockValue.Scalar(0f), MathBlockValue.Scalar(1f)],
            [series, flags, MathBlockValue.Vector([0f, 1f]), MathBlockValue.Scalar(0f), MathBlockValue.Scalar(1f)]
        ];
        for (var index = 0; index < unequal.Length; index++)
        {
            var inputs = unequal[index];
            Assert.Throws<InvalidOperationException>(() => valid.EvaluateCoreCLR(inputs));
            Assert.Throws<InvalidOperationException>(() => form.EvaluateCoreCLR([.. inputs, MathBlockValue.Scalar(-1f)]));
        }

        MathBlockValue[][] broken =
        [
            [series, flags, counts, MathBlockValue.Scalar(0.5f), MathBlockValue.Scalar(1f)],
            [series, flags, counts, MathBlockValue.Scalar(0f), MathBlockValue.Scalar(float.PositiveInfinity)],
            [series, flags, counts, MathBlockValue.Scalar(2f), MathBlockValue.Scalar(1f)],
            [series, flags, MathBlockValue.Vector([0f, -1f, 2f]), MathBlockValue.Scalar(0f), MathBlockValue.Scalar(1f)],
            [series, flags, MathBlockValue.Vector([0f, 1.5f, 2f]), MathBlockValue.Scalar(0f), MathBlockValue.Scalar(1f)]
        ];
        for (var index = 0; index < broken.Length; index++)
        {
            Assert.False(valid.EvaluateCoreCLR(broken[index]).IsValid, string.Create(CultureInfo.InvariantCulture, $"validity case {index}"));
            MathBlockValue[] formInputs = [.. broken[index], MathBlockValue.Scalar(-1f)];
            Assert.False(form.EvaluateCoreCLR(formInputs).IsValid, string.Create(CultureInfo.InvariantCulture, $"form case {index}"));
        }
    }

    /// <summary>
    /// Verifies a count that is negative or not an integer makes the whole call invalid wherever it stands in the series (inside a block of four or in the tail), and that counts
    /// which are integers by value (negative zero, 1e7, 2^24) do not.
    /// </summary>
    [Fact]
    public void ABadCountInvalidatesTheCallAtEveryPosition()
    {
        var failures = new List<string>();
        float[] bad = [0.5f, -1f, -0.25f, 3.0000002f];
        float[] fine = [-0f, 1e7f, 16_777_216f];
        for (var length = 1; length <= 21; length++)
        {
            var predicate = new float[length];
            Array.Fill(predicate, 1f);
            var available = new bool[length];
            Array.Fill(available, true);
            for (var position = 0; position < length; position++)
            {
                for (var kind = 0; kind < bad.Length + fine.Length; kind++)
                {
                    var counts = new float[length];
                    counts[position] = kind < bad.Length ? bad[kind] : fine[kind - bad.Length];
                    var expectValid = kind >= bad.Length;
                    for (var sibling = 0; sibling < 2; sibling++)
                    {
                        var result = SequenceOps.Operation(SequenceOps.FirstTrue, sibling == 1).Evaluate(
                            SequenceOps.Inputs(SequenceOps.FirstTrue, sibling == 1, MathBlockValue.Vector(predicate), MathBlockValue.BooleanVector(available), MathBlockValue.Vector(counts), 0f, 1f));
                        if (result.IsValid != expectValid)
                            failures.Add(string.Create(CultureInfo.InvariantCulture, $"n={length} position {position} count {counts[position]:R}: IsValid {result.IsValid}, expected {expectValid}."));
                    }
                }
            }
        }

        ProofBar.Fail("Counts validation", failures);
    }

    /// <summary>
    /// Verifies the overflow decision of the sum: alternating plus and minus 3.38e38, a single huge value at every position of a series of 300, and sums a few units in the last place
    /// below, at and above the point where a single rounds to infinity, some with the huge values cancelled again right after.
    /// </summary>
    [Fact]
    public void RunningSumsAtTheLargestDoubleMatchTheDesign()
    {
        var failures = new List<string>();
        ProofParameter[] spans = [.. SequenceOps.SpanSafety, new("[0,255]", 0f, 255f, 256f), new("[-7,3]", -7f, 3f, 11f), new("[0,63]", 0f, 63f, 64f), new("[-63,0]", -63f, 0f, 64f), new("[1,2]", 1f, 2f, 2f)];
        var decidedBefore = ReadCounter("OverflowDecidedRows");
        var alternating = new float[600];
        for (var row = 0; row < alternating.Length; row++)
            alternating[row] = row % 2 == 0 ? 3.38e38f : -3.38e38f;
        CompareSpans("alternating", alternating, Contiguous(alternating.Length, 0), spans, failures);

        var random = new Random(7);
        foreach (var huge in new[] { 3.4028235e38f, -3.4028235e38f, 3.16e38f, 3.12e38f })
        {
            for (var position = 0; position < 300 && failures.Count < MaximumFailures; position++)
            {
                var series = new float[300];
                for (var row = 0; row < series.Length; row++)
                    series[row] = (random.NextSingle() - 0.5f) * 1e3f;
                series[position] = huge;
                CompareSpans(string.Create(CultureInfo.InvariantCulture, $"single {huge:R} at {position}"), series, Contiguous(series.Length, 0), spans, failures);
            }
        }

        // Half of 2^128, and the value that brings their sum to the midpoint between the largest single and 2^128.
        var half = MathF.ScaleB(1f, 127);
        var tie = half - MathF.ScaleB(1f, 103);
        var tieBits = BitConverter.SingleToInt32Bits(tie);
        for (var step = -6; step <= 6 && failures.Count < MaximumFailures; step++)
        {
            var second = BitConverter.Int32BitsToSingle(tieBits + step);
            for (var shape = 0; shape < 4; shape++)
            {
                var series = new float[64];
                for (var row = 0; row < series.Length; row += 8)
                {
                    var sign = shape % 2 == 0 ? 1f : -1f;
                    series[row] = sign * half;
                    series[row + 1] = sign * second;
                    series[row + 2] = shape < 2 ? -sign * half : 0.25f;
                    series[row + 3] = shape < 2 ? -sign * second : 0f;
                    series[row + 4] = 3f;
                    series[row + 5] = sign * 3.4028235e38f;
                    series[row + 6] = shape == 3 ? sign * MathF.ScaleB(1f, 103) : 0f;
                    series[row + 7] = -0f;
                }

                CompareSpans(string.Create(CultureInfo.InvariantCulture, $"near the limit step {step} shape {shape}"), series, Contiguous(series.Length, shape), spans, failures);
            }
        }

        Assert.True(ReadCounter("OverflowDecidedRows") > decidedBefore, "No row was decided by the prefix sums.");
        ProofBar.Fail("Running sums at the largest double", failures);
    }

    /// <summary>
    /// Verifies that PE1's adversarial sum-over-offsets-valid classes (1e35, near-max valid 1.3e36, and near-max overflowing 1e38)
    /// match SequenceOracle bit for bit across widths 1..256 (including the former 64/65 boundary) with zero rows falling into the band.
    /// </summary>
    [Fact]
    public void AdversarialOverflowClassesDecideWithZeroBandRowsAcrossAllWidths()
    {
        const int Length = 20_000;
        var failures = new List<string>();
        var available = new bool[Length];
        Array.Fill(available, true);
        var counts = Contiguous(Length, 1);
        int[] widths = [1, 16, 64, 65, 89, 256];
        (string Name, float Value)[] classes =
        [
            ("Adversarial1e35", 1e35f),
            ("AdversarialNearMaxValid", 1.3e36f),
            ("AdversarialNearMaxOverflow", 1e38f)
        ];

        foreach (var (name, value) in classes)
        {
            var series = new float[Length];
            Array.Fill(series, value);
            var bandBefore = ReadCounter("OverflowBandRows");
            var decidedBefore = ReadCounter("OverflowDecidedRows");
            foreach (var width in widths)
            {
                Compare(Sum, $"{name}/w{width}", series, available, counts, 0f, width - 1f, failures);
            }

            Assert.Equal(0L, ReadCounter("OverflowBandRows") - bandBefore);
            Assert.True(ReadCounter("OverflowDecidedRows") > decidedBefore);
        }

        ProofBar.Fail("Adversarial overflow classes", failures);
    }

    /// <summary>
    /// Verifies the maximum, in both forms, over series whose values are mostly positive zero, negative zero and a few small numbers (so the sign of a zero maximum decides the bits),
    /// over spans that start before the series, end inside, at and past a segment's end, and spans of 256, with unavailable rows and with counts cut into segments. A vector cannot hold a
    /// NaN, so there is none to place: building one is refused.
    /// </summary>
    [Fact]
    public void MaximumsOfSignedZerosMatchTheDesignAndAVectorRefusesANaN()
    {
        Assert.Throws<ArgumentException>(() => MathBlockValue.Vector(new float[] { 0f, float.NaN }));
        var random = new Random(31);
        var failures = new List<string>();
        ProofParameter[] spans = [.. SequenceOps.SpanSafety, new("[0,255]", 0f, 255f, 256f), new("[-7,3]", -7f, 3f, 11f), new("[-63,0]", -63f, 0f, 64f), new("[-255,255]", -255f, 255f, 511f), new("[1,2]", 1f, 2f, 2f)];
        for (var round = 0; round < 40 && failures.Count < MaximumFailures; round++)
        {
            var length = round < 30 ? random.Next(1, 60) : 700;
            var series = new float[length];
            var available = new bool[length];
            for (var row = 0; row < length; row++)
            {
                series[row] = random.Next(0, 6) switch { 0 => 0f, 1 => -0f, 2 => -0f, 3 => 0f, 4 => -1.5f, _ => 2.5f };
                available[row] = round % 3 == 0 || random.NextSingle() >= (round % 3 == 1 ? 0.02f : 0.2f);
            }

            var counts = Contiguous(length, round % 4);
            for (var index = 0; index < spans.Length && failures.Count < MaximumFailures; index++)
                Compare(Maximum, string.Create(CultureInfo.InvariantCulture, $"zeros round {round} n={length} {spans[index].Label}"), series, available, counts, spans[index].First, spans[index].Second, failures);
        }

        ProofBar.Fail("Maximums of signed zeros", failures);
    }

    /// <summary>Verifies series that mix values near the largest double with small ones, all available and with gaps in availability, against the design.</summary>
    [Fact]
    public void NearOverflowMixesMatchTheDesign()
    {
        var failures = new List<string>();
        var random = new Random(20261120);
        for (var series = 0; series < 12; series++)
        {
            var values = new float[MixRows];
            var flags = new bool[MixRows];
            // Series 0-3: every value large, so sums overflow at once; 4-7: large values of alternating sign, whose sums come back; 8-11: a few large values among small ones.
            for (var row = 0; row < MixRows; row++)
            {
                values[row] = series switch
                {
                    < 4 => (0.4f + 0.6f * random.NextSingle()) * float.MaxValue * (random.Next(4) == 0 ? -1f : 1f),
                    < 8 => (row & 1) == 0 ? float.MaxValue * (0.8f + 0.2f * random.NextSingle()) : -float.MaxValue * (0.8f + 0.2f * random.NextSingle()),
                    _ => random.Next(9) == 0 ? float.MaxValue * (random.NextSingle() - 0.5f) : (random.NextSingle() - 0.5f) * 1e6f
                };
                flags[row] = series % 2 == 0 || random.Next(40) != 0;
            }

            for (var kind = 0; kind < ProofCounts.SafetyKinds; kind++)
            {
                var counts = ProofCounts.Build(kind, MixRows, 13, 211);
                for (var index = 0; index < MixSpans.Length && failures.Count < MaximumFailures; index++)
                    Compare(Sum, string.Create(CultureInfo.InvariantCulture, $"mix {series} counts {kind} [{MixSpans[index].Start},{MixSpans[index].End}]"), values, flags, counts, MixSpans[index].Start, MixSpans[index].End, failures);
            }
        }

        ProofBar.Fail("Near-overflow mixes", failures);
    }

    private static Sweep SweepOf(string name) =>
        name switch
        {
            Sum or Maximum => new Sweep(
                2500,
                [.. SequenceOps.SpanSafety, .. WideSpans, .. SingleRowSpans, new("[-63,0]", -63f, 0f, 64f), new("[0,255]", 0f, 255f, 256f)],
                new RandomSweep(20261118, 2400, 1200, 40, 0.03f, OffsetShapes, static (random, _) =>
                {
                    var scale = random.Next(0, 4) switch { 0 => 1f, 1 => 1e5f, 2 => 3.16e37f, _ => 3.38e38f };
                    return () => (random.NextSingle() * 2f - 1f) * scale;
                }),
                new SegmentSweep([3, 9, 24, 40], 4, 1, 0.1f, 0, 30, 45, 3,
                    static (random, shape, _, _) => shape == 3 ? (random.Next(2) == 0 ? 3.33e38f : -3.38e38f) : (random.NextSingle() - 0.4f) * 100f)),
            SequenceOps.FirstTrue => new Sweep(
                2500,
                [
                    .. SequenceOps.SpanSafety, .. WideSpans, .. SingleRowSpans, new("[2147483647,2147483647]", int.MaxValue, int.MaxValue, 1f),
                    new("[-2147483647,-1]", -int.MaxValue, -1f, int.MaxValue)
                ],
                new RandomSweep(20261118, 3000, 1500, 40, 0.05f, [ProofCounts.Shape.Restarts, ProofCounts.Shape.Drops, ProofCounts.Shape.Small, ProofCounts.Shape.Jump], static (random, _) =>
                {
                    var trueShare = random.Next(0, 4) switch { 0 => 0f, 1 => 0.02f, 2 => 0.3f, _ => 0.9f };
                    return () => random.NextSingle() < trueShare ? (random.Next(3) == 0 ? -2.5f : 1f) : (random.Next(2) == 0 ? 0f : -0f);
                }),
                new SegmentSweep([3, 9, 24, 40], 6, 2, 0.15f, 3, 30, 45, 1, static (random, shape, row, length) =>
                    shape switch
                    {
                        0 => 0f,
                        1 => 1f,
                        2 => row == length - 2 ? 1f : -0f,
                        3 => random.NextSingle() < 0.1f ? 2.5f : 0f,
                        4 => random.NextSingle() < 0.5f ? -1f : 0f,
                        _ => row % 7 == 3 ? 1f : 0f
                    })),
            _ => new Sweep(
                1200,
                [
                    .. SequenceOps.SpanSafety, .. SequenceOps.SpanTiming, .. WideSpans, new("[-63,0]", -63f, 0f, 64f), new("[-1e300,0]", -3.16e37f, 0f, 1f),
                    new("[0,1e300]", 0f, 3.16e37f, 1f), new("[-1199,0]", -1199f, 0f, 1200f), new("[0,1199]", 0f, 1199f, 1200f), new("[-1200,0]", -1200f, 0f, 1201f),
                    new("[0,1200]", 0f, 1200f, 1201f), new("[-600,599]", -600f, 599f, 1200f), new("[-0,-0]", -0f, -0f, 1f)
                ],
                new RandomSweep(20261120, 3000, 1500, 45, 0.03f, PrefixShapes, static (random, round) =>
                {
                    float[] scales = [1f, 1e5f, 3.16e37f, 3.38e38f, 5.28e-41f, 1.4e-45f, 1.4e-45f, 3.8e-34f, 3.81e-34f, 1.03e-37f, 1.1754943e-38f];
                    var scale = scales[random.Next(scales.Length)];
                    return () => Value(random, scale, round);
                }, DrawsFill: true),
                new SegmentSweep([.. Enumerable.Range(1, 70)], 3, 0, 0.1f, 0, 9, 8, 1,
                    static (random, shape, _, _) => (random.NextSingle() - 0.4f) * (shape switch { 0 => 100f, 1 => 1.4e-45f, _ => 3.16e37f })))
        };

    private static float MathBlockSimdLimit() => BitConverter.Int32BitsToSingle((127 - 100) << 23);

    private static long ReadCounter(string name) =>
        (long)VectorMathType.GetField(name, System.Reflection.BindingFlags.NonPublic | System.Reflection.BindingFlags.Static)!.GetValue(null)!;

    // Contiguity counts that restart every 40 rows (kind 0), or never (kind 1), or every 5 rows (kind 2), or every 3 rows (kind 3).
    private static float[] Contiguous(int length, int kind) => ProofCounts.Build(2, length, 1, kind switch { 0 => 40, 1 => int.MaxValue, 2 => 5, _ => 3 });

    private static void CompareSpans(string label, float[] series, float[] counts, ProofParameter[] spans, List<string> failures)
    {
        var available = new bool[series.Length];
        Array.Fill(available, true);
        for (var index = 0; index < spans.Length && failures.Count < MaximumFailures; index++)
        {
            Compare(Sum, string.Concat(label, " ", spans[index].Label), series, available, counts, spans[index].First, spans[index].Second, failures);
            Compare(Maximum, string.Concat(label, " ", spans[index].Label), series, available, counts, spans[index].First, spans[index].Second, failures);
        }
    }

    // A value of the scale: ordinary random, or now and then an exact zero, a negative zero, the previous kind of edge, or a value ten magnitudes up (a large one among small ones).
    private static float Value(Random random, float scale, int round)
    {
        var ordinary = (random.NextSingle() * 2f - 1f) * scale;
        var value = random.Next(0, 12) switch
        {
            0 => 0f,
            1 => -0f,
            2 => scale * 1e6f * (random.NextSingle() - 0.5f),
            3 when round % 7 == 0 => scale * 1e30f * (random.NextSingle() - 0.5f),
            _ => ordinary
        };

        // A vector holds finite values only: at the largest scales the wider kinds overflow, and the ordinary value of the scale stands in.
        return float.IsFinite(value) ? value : ordinary;
    }

    // One call of the operation and of its sibling. The prefix difference is also evaluated into a caller-owned span, and only it takes the fill.
    private static void Compare(string name, string label, float[] series, bool[] available, float[] counts, float first, float second, List<string> failures, float fill = SequenceOps.Fill)
    {
        var expected = SequenceOracle.Run(name, series, available, counts, (long)first, (long)second, fill);
        var seriesValue = MathBlockValue.Vector(series);
        var availability = MathBlockValue.BooleanVector(available);
        var countsValue = MathBlockValue.Vector(counts);
        var prefix = string.Equals(name, PrefixDifference, StringComparison.Ordinal);
        MathBlockValue[] formInputs = prefix
            ? [seriesValue, availability, countsValue, MathBlockValue.Scalar(first), MathBlockValue.Scalar(second), MathBlockValue.Scalar(fill)]
            : SequenceOps.Inputs(name, false, seriesValue, availability, countsValue, first, second);
        var values = prefix ? MathBlockCudaDeviceModule.GetOperation(Form).EvaluateCoreCLR(formInputs) : SequenceOps.Operation(name, false).Evaluate(formInputs);
        var flags = prefix
            ? MathBlockCudaDeviceModule.GetOperation(Valid).EvaluateCoreCLR(formInputs[..5])
            : SequenceOps.Operation(name, true).Evaluate(SequenceOps.Inputs(name, true, seriesValue, availability, countsValue, first, second));
        label = string.Concat(name, " ", label);
        if (!values.IsValid || !flags.IsValid)
        {
            failures.Add(label + ": the call was invalid as a whole.");
            return;
        }

        var actualValues = values.AsVector().ToArray();
        var actualFlags = flags.AsBooleanVector().ToArray();
        var output = actualValues;
        if (prefix)
        {
            output = new float[series.Length + 3];
            var evaluation = MathBlockCudaDeviceModule.GetOperation(Form).EvaluateCoreCLR(formInputs, output, new MathBlockDomainOptions());
            if (!evaluation.IsValid || evaluation.Rows != series.Length)
                failures.Add(label + ": the span evaluation is wrong.");
        }

        if (actualValues.Length != series.Length || actualFlags.Length != series.Length)
        {
            failures.Add(label + ": wrong length.");
            return;
        }

        for (var row = 0; row < series.Length && failures.Count < MaximumFailures; row++)
        {
            var expectedBits = BitConverter.SingleToInt32Bits(expected.Values[row]);
            if (actualFlags[row] != expected.Valid[row] || BitConverter.SingleToInt32Bits(actualValues[row]) != expectedBits || BitConverter.SingleToInt32Bits(output[row]) != expectedBits)
                failures.Add(string.Create(CultureInfo.InvariantCulture, $"{label} row {row}: expected {expected.Values[row]:R}/{expected.Valid[row]}, actual {actualValues[row]:R}/{actualFlags[row]}, span {output[row]:R}"));
        }
    }

    // The sweeps of one operation.
    private sealed record Sweep(int MatrixRows, ProofParameter[] MatrixSpans, RandomSweep RandomSeries, SegmentSweep Segments);

    // Values draws what one round of random series needs and gives the generator of its rows.
    private sealed record RandomSweep(int Seed, int Rounds, int LongRows, int ShortRows, float FewUnavailable, ProofCounts.Shape[] Counts, Func<Random, int, Func<float>> Values, bool DrawsFill = false);

    // Value takes the shape, the row and the length. The first FullShapes shapes have every row available; every second segment length starts at OddFirstCount.
    private sealed record SegmentSweep(
        int[] Lengths, int Shapes, int FullShapes, float UnavailableShare, int OddFirstCount, int StartReach, int EndReach, int EndStep, Func<Random, int, int, int, float> Value);
}
