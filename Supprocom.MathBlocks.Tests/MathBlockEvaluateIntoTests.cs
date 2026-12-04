using System.Globalization;
using Supprocom.MathBlocks.Cuda;
using static Supprocom.MathBlocks.Tests.MathBlockWindowM2TestSupport;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Verifies the span overloads of <see cref="MathBlockCudaOperationContract.EvaluateCoreCLR(ReadOnlySpan{MathBlockValue}, Span{float}, MathBlockDomainOptions)"/>
/// on every route the pattern consumer evaluates into a caller-owned buffer: the rows and the validity equal the
/// allocating evaluation bit for bit, a buffer that is too short throws a clear exception, and no result array is
/// allocated per call.
/// </summary>
public sealed class MathBlockEvaluateIntoTests
{
    private const float Fill = -98_765.25f;
    private const int Seed = 20_261_204;
    private const int ShortRows = 2_048;
    private const int LongRows = 8_192;
    private const int Width = 8;

    // Allocation that does not grow with the rows: the inputs array, the type check and the kernel's width-sized scratch.
    private const int ConstantSlackBytes = 256;

    private static readonly int[] RowCounts = [0, 1, 7, 8, 9, 1_000, 4_097];
    private static readonly int[] NonEmptyRowCounts = [1, 7, 8, 9, 1_000, 4_097];
    private static readonly int[] WindowWidths = [1, 3, 8, 89];
    private static readonly float[] Probabilities = [0f, 0.3f, 0.5f, 1f, 1.5f];
    private static readonly float[] ScalarParameters = [1.5f, 3e38f, -0f];
    private static readonly float[] Exponents = [2f, 0.5f];

    private static readonly HashSet<string> BinaryVectorRoutes = new(StringComparer.Ordinal)
    {
        "vector.add@1", "vector.subtract@1", "vector.multiply@1", "vector.divide@1", "vector.greater-than@1",
        "vector.less-than@1", "vector.equal@1"
    };

    private static readonly HashSet<string> UnaryVectorRoutes = new(StringComparer.Ordinal)
    {
        "vector.absolute@1", "vector.sign@1", "vector.positive-part@1", "vector.square@1", "vector.square-root@1",
        "vector.exponential@1", "vector.natural-logarithm@1", "vector.standardize@1"
    };

    private static readonly HashSet<string> ScalarVectorRoutes = new(StringComparer.Ordinal)
    {
        "vector.scale@1", "vector.add-scalar@1", "vector.power@1"
    };

    private static readonly HashSet<string> BooleanRoutes = new(StringComparer.Ordinal)
    {
        "boolean-vector.and@1", "boolean-vector.or@1", "boolean-vector.xor@1", "boolean-vector.not@1", "vector.select@1"
    };

    private static readonly HashSet<string> BinaryElementwiseRoutes = new(StringComparer.Ordinal)
    {
        "elementwise.scalar.minimum@1", "elementwise.scalar.maximum@1", "elementwise.scalar.modulo@1"
    };

    /// <summary>Gets the vector routes: the target sites and the span operations that were already there.</summary>
    public static TheoryData<string> VectorRouteIdentities =>
    [
        .. BinaryVectorRoutes, .. UnaryVectorRoutes, .. ScalarVectorRoutes, .. BooleanRoutes, "vector.repeat@1"
    ];

    /// <summary>Gets the window forms: every kernel source, path.total-variation and the six window-accurate forms.</summary>
    public static TheoryData<string> WindowSources =>
    [
        .. MathBlockWindowKernelTestSupport.AllKernelSources, "path.total-variation",
        .. AccurateNames.Select(name => "accurate:" + name)
    ];

    /// <summary>Gets one route of each kind for the buffer-size and allocation facts.</summary>
    public static TheoryData<string> AllocationRoutes =>
    [
        "vector.add@1", "vector.subtract@1", "vector.divide@1", "vector.scale@1", "vector.absolute@1",
        "vector.standardize@1", "vector.repeat@1", "elementwise.scalar.negate@1", "elementwise.scalar.minimum@1",
        "window.vector.median@1", "window.vector.maximum@1", "window.vector.standardize@1",
        "window.statistics.root-mean-square@1", "window.path.total-variation@1", "window-accurate.sum@1",
        "window-accurate.sample-standard-deviation@1", "window-valid.vector.median@1", "window-accurate-valid.mean@1"
    ];

    /// <summary>Gets the routes that have the form and validity overload.</summary>
    public static TheoryData<string> FormRoutes =>
    [
        "elementwise.scalar.negate@1", "elementwise.scalar.minimum@1"
    ];

    /// <summary>Verifies the vector routes into a span equal the allocating evaluation on every row count and value class.</summary>
    /// <param name="identity">The operation identity.</param>
    [Theory]
    [MemberData(nameof(VectorRouteIdentities))]
    public void VectorRoutesEqualTheAllocatingEvaluation(string identity)
    {
        ArgumentNullException.ThrowIfNull(identity);
        var contract = MathBlockCudaDeviceModule.GetOperation(identity);
        var failures = new List<string>();
        foreach (var rows in RowCounts)
        {
            var firsts = Classes(rows, Seed + rows);
            var seconds = Classes(rows, Seed + rows + 1);
            for (var index = 0; index < firsts.Count; index++)
            {
                foreach (var parameter in ParametersOf(identity))
                {
                    var inputs = VectorInputs(identity, firsts[index].Values, seconds[index].Values, parameter, rows);
                    var difference = Differ(contract, inputs, MathBlockDomainOptions.Default);
                    if (difference is not null)
                        failures.Add(string.Create(CultureInfo.InvariantCulture, $"{identity} {firsts[index].Name} rows {rows} parameter {parameter}: {difference}"));
                }
            }
        }

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures.Take(20)));
    }

    /// <summary>Verifies an invalid input gives the invalid result of the allocating evaluation on the vector routes.</summary>
    [Fact]
    public void InvalidInputsGiveTheAllocatingEvaluationsInvalidResult()
    {
        var invalidVector = MathBlockValue.Invalid(MathBlockType.Vector(), "An input is invalid.");
        var invalidScalar = MathBlockValue.Invalid(MathBlockType.Scalar(), "An input is invalid.");
        var valid = MathBlockValue.Vector([1f, 2f, 3f, 4f]);
        var cases = new Dictionary<string, MathBlockValue[][]>(StringComparer.Ordinal)
        {
            ["vector.add@1"] = [[invalidVector, valid], [valid, invalidVector]],
            ["vector.absolute@1"] = [[invalidVector]],
            ["vector.standardize@1"] = [[invalidVector]],
            ["vector.repeat@1"] = [[invalidScalar, MathBlockValue.Scalar(4f)], [MathBlockValue.Scalar(2f), invalidScalar]],
            ["vector.scale@1"] = [[invalidVector, MathBlockValue.Scalar(2f)], [valid, invalidScalar]]
        };
        var failures = new List<string>();
        foreach (var (identity, identityCases) in cases)
        {
            var contract = MathBlockCudaDeviceModule.GetOperation(identity);
            foreach (var inputs in identityCases)
            {
                var difference = Differ(contract, inputs, MathBlockDomainOptions.Default);
                if (difference is not null)
                    failures.Add($"{identity}: {difference}");
            }
        }

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures));
    }

    /// <summary>Verifies vector.repeat reads the generated-length limit of the options it is evaluated under.</summary>
    [Fact]
    public void RepeatFollowsTheGeneratedLengthLimitOfTheOptions()
    {
        var contract = MathBlockCudaDeviceModule.GetOperation("vector.repeat@1");
        var options = new MathBlockDomainOptions { MaximumGeneratedVectorLength = 5 };
        var failures = new List<string>();
        foreach (var count in new[] { 4f, 5f, 6f, 2.5f, -1f })
        {
            var difference = Differ(contract, [MathBlockValue.Scalar(1.5f), MathBlockValue.Scalar(count)], options);
            if (difference is not null)
                failures.Add(string.Create(CultureInfo.InvariantCulture, $"count {count}: {difference}"));
        }

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures));
        Assert.False(contract.EvaluateCoreCLR([MathBlockValue.Scalar(1.5f), MathBlockValue.Scalar(6f)], new float[8], options).IsValid);
        Assert.True(contract.EvaluateCoreCLR([MathBlockValue.Scalar(1.5f), MathBlockValue.Scalar(5f)], new float[8], options).IsValid);
    }

    /// <summary>Verifies the elementwise forms into a span equal the allocating evaluation, with the form's rows and the sibling's flags.</summary>
    /// <param name="identity">The elementwise form identity.</param>
    [Theory]
    [InlineData("elementwise.scalar.negate@1")]
    [InlineData("elementwise.scalar.floor@1")]
    [InlineData("elementwise.scalar.round@1")]
    [InlineData("elementwise.scalar.minimum@1")]
    [InlineData("elementwise.scalar.maximum@1")]
    [InlineData("elementwise.scalar.modulo@1")]
    [InlineData("elementwise.scalar.cube-root@1")]
    public void ElementwiseFormsEqualTheAllocatingEvaluation(string identity)
    {
        ArgumentNullException.ThrowIfNull(identity);
        var contract = MathBlockCudaDeviceModule.GetOperation(identity);
        var validity = MathBlockCudaDeviceModule.GetOperation("elementwise-valid." + identity["elementwise.".Length..]);
        var failures = new List<string>();
        foreach (var rows in NonEmptyRowCounts)
        {
            var firsts = Classes(rows, Seed + rows);
            var seconds = Classes(rows, Seed + rows + 1);
            for (var index = 0; index < firsts.Count; index++)
            {
                var inputs = ElementwiseInputs(identity, firsts[index].Values, seconds[index].Values);
                var difference = Differ(contract, inputs, MathBlockDomainOptions.Default) ??
                    Differ(validity, inputs[..^1], MathBlockDomainOptions.Default) ??
                    DifferRows(contract, validity, inputs, MathBlockDomainOptions.Default);
                if (difference is not null)
                    failures.Add(string.Create(CultureInfo.InvariantCulture, $"{identity} {firsts[index].Name} rows {rows}: {difference}"));
            }
        }

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures.Take(20)));
    }

    /// <summary>
    /// Verifies a source that reads the domain options is not evaluated by the default-options kernel under other
    /// options: the cube root with one Newton step equals the allocating evaluation under the same options.
    /// </summary>
    [Fact]
    public void ElementwiseSourceThatReadsTheOptionsFollowsThem()
    {
        var contract = MathBlockCudaDeviceModule.GetOperation("elementwise.scalar.cube-root@1");
        var options = new MathBlockDomainOptions { CubeRootNewtonSteps = 1 };
        var series = Classes(257, Seed)[0].Values;
        var inputs = new[] { MathBlockValue.Vector(series), MathBlockValue.Scalar(Fill) };

        Assert.Null(Differ(contract, inputs, options));
    }

    /// <summary>Verifies the window forms into a span, the sibling into a span and the form with its flags equal the allocating evaluation.</summary>
    /// <param name="source">The source identifier, or accurate: and the name of a window-accurate form.</param>
    [Theory]
    [MemberData(nameof(WindowSources))]
    public void WindowFormsEqualTheAllocatingEvaluation(string source)
    {
        ArgumentNullException.ThrowIfNull(source);
        const string accuratePrefix = "accurate:";
        var accurate = source.StartsWith(accuratePrefix, StringComparison.Ordinal);
        var formIdentity = accurate ? $"window-accurate.{source[accuratePrefix.Length..]}@1" : $"window.{source}@1";
        var validityIdentity = accurate ? $"window-accurate-valid.{source[accuratePrefix.Length..]}@1" : $"window-valid.{source}@1";
        var form = MathBlockCudaDeviceModule.GetOperation(formIdentity);
        var validity = MathBlockCudaDeviceModule.GetOperation(validityIdentity);
        var hasParameter = string.Equals(source, "vector.quantile", StringComparison.Ordinal);
        var failures = new List<string>();
        foreach (var rows in NonEmptyRowCounts)
        {
            foreach (var (name, series) in MathBlockWindowKernelTestSupport.CreateSeries(rows, Seed + rows))
            {
                // The widths of the plan plus the series length; fills: the sentinel and a value of the series.
                foreach (var width in WindowWidths.Append(rows).Distinct())
                {
                    foreach (var fill in new[] { Fill, series[rows / 2] })
                    {
                        foreach (var probability in hasParameter ? Probabilities : [0.3f])
                        {
                            MathBlockValue[] inputs = hasParameter
                                ? [MathBlockValue.Vector(series), MathBlockValue.Scalar(probability), MathBlockValue.Scalar(width), MathBlockValue.Scalar(fill)]
                                : [MathBlockValue.Vector(series), MathBlockValue.Scalar(width), MathBlockValue.Scalar(fill)];
                            var difference = Differ(form, inputs, MathBlockDomainOptions.Default) ??
                                Differ(validity, inputs[..^1], MathBlockDomainOptions.Default);
                            if (difference is not null)
                            {
                                failures.Add(string.Create(
                                    CultureInfo.InvariantCulture,
                                    $"{formIdentity} {name} rows {rows} width {width} fill {fill} p {probability}: {difference}"));
                            }
                        }
                    }
                }
            }
        }

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures.Take(20)));
    }

    /// <summary>Verifies a window form with a width outside the series, an unequal pair of series and an invalid input take the allocating evaluation's outcome.</summary>
    [Fact]
    public void WindowFormsOutsideTheCommonCaseTakeTheAllocatingOutcome()
    {
        var form = MathBlockCudaDeviceModule.GetOperation("window.vector.median@1");
        var validity = MathBlockCudaDeviceModule.GetOperation("window-valid.vector.median@1");
        var series = MathBlockValue.Vector([1f, 5f, 2f, 4f, 3f, 9f, 8f, 7f]);
        MathBlockValue[][] cases =
        [
            [series, MathBlockValue.Scalar(9f), MathBlockValue.Scalar(Fill)],
            [series, MathBlockValue.Scalar(0f), MathBlockValue.Scalar(Fill)],
            [series, MathBlockValue.Scalar(2.5f), MathBlockValue.Scalar(Fill)],
            [MathBlockValue.Invalid(MathBlockType.Vector(), "The series is invalid."), MathBlockValue.Scalar(3f), MathBlockValue.Scalar(Fill)],
            [series, MathBlockValue.Invalid(MathBlockType.Scalar(), "The width is invalid."), MathBlockValue.Scalar(Fill)],
            [series, MathBlockValue.Scalar(3f), MathBlockValue.Invalid(MathBlockType.Scalar(), "The fill is invalid.")]
        ];
        var failures = new List<string>();
        for (var index = 0; index < cases.Length; index++)
        {
            var difference = Differ(form, cases[index], MathBlockDomainOptions.Default) ??
                Differ(validity, cases[index][..^1], MathBlockDomainOptions.Default);
            if (difference is not null)
                failures.Add($"case {index}: {difference}");
        }

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures));
    }

    /// <summary>Verifies the form-and-validity overload is unchanged: it takes elementwise forms only, with the 0.7.1 message.</summary>
    [Fact]
    public void FormAndValidityOverloadStillRejectsOtherOperations()
    {
        var inputs = new[] { MathBlockValue.Vector([1f, 2f]), MathBlockValue.Vector([3f, 4f]) };

        foreach (var identity in new[] { "vector.add@1", "window.vector.median@1", "window-valid.vector.median@1" })
        {
            var contract = MathBlockCudaDeviceModule.GetOperation(identity);
            var exception = Assert.Throws<InvalidOperationException>(
                () => contract.EvaluateCoreCLR(inputs, new float[2], new bool[2], MathBlockDomainOptions.Default));
            Assert.Equal($"'{identity}' is not an elementwise form.", exception.Message);
        }
    }

    /// <summary>Verifies vector.repeat at counts 0, NaN and 2^31 gives the allocating evaluation's outcome through both routes.</summary>
    [Fact]
    public void RepeatAtTheEdgeCountsTakesTheAllocatingOutcome()
    {
        var contract = MathBlockCudaDeviceModule.GetOperation("vector.repeat@1");
        var failures = new List<string>();
        foreach (var count in new[] { 0f, float.NaN, 2_147_483_648f, 4_294_967_296f, 1_000_001f })
        {
            var inputs = new[] { MathBlockValue.Scalar(1.5f), MathBlockValue.Scalar(count) };
            var difference = Differ(contract, inputs, MathBlockDomainOptions.Default);
            if (difference is not null)
                failures.Add(string.Create(CultureInfo.InvariantCulture, $"count {count}: {difference}"));
        }

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures));
        Assert.False(contract.EvaluateCoreCLR(
            [MathBlockValue.Scalar(1.5f), MathBlockValue.Scalar(2_147_483_648f)], new float[4], MathBlockDomainOptions.Default).IsValid);
    }

    /// <summary>
    /// Verifies the non-converged count of the kernel route equals the one of the allocating route: a default-valued
    /// options instance is not the default instance, so the cube root takes the allocating evaluation under it.
    /// </summary>
    [Fact]
    public void NonConvergedCountEqualsTheAllocatingRoutes()
    {
        var failures = new List<string>();
        foreach (var identity in new[] { "elementwise.scalar.cube-root@1", "elementwise.scalar.negate@1", "vector.add@1" })
        {
            var contract = MathBlockCudaDeviceModule.GetOperation(identity);
            foreach (var (name, values) in Classes(1_000, Seed))
            {
                MathBlockValue[] inputs = identity.StartsWith("vector.", StringComparison.Ordinal)
                    ? [MathBlockValue.Vector(values), MathBlockValue.Vector(values)]
                    : [MathBlockValue.Vector(values), MathBlockValue.Scalar(Fill)];
                var kernel = contract.EvaluateCoreCLR(inputs, new float[1_000], MathBlockDomainOptions.Default);
                var allocating = contract.EvaluateCoreCLR(inputs, new float[1_000], new MathBlockDomainOptions());
                if (kernel.NonConvergedCount != allocating.NonConvergedCount || kernel.IsValid != allocating.IsValid || kernel.Rows != allocating.Rows)
                    failures.Add($"{identity} {name}: {kernel} against {allocating}");
            }
        }

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures));
    }

    /// <summary>Verifies a span shorter than the rows throws an exception that names the needed and the supplied length.</summary>
    /// <param name="identity">The operation identity.</param>
    [Theory]
    [MemberData(nameof(AllocationRoutes))]
    public void AShortOutputThrowsAndNamesTheLengths(string identity)
    {
        ArgumentNullException.ThrowIfNull(identity);
        var contract = MathBlockCudaDeviceModule.GetOperation(identity);
        var inputs = RouteInputs(identity, 64);

        var exception = Assert.Throws<ArgumentException>(() => contract.EvaluateCoreCLR(inputs, new float[63], MathBlockDomainOptions.Default));

        Assert.Contains("needs 64 elements; it has 63", exception.Message, StringComparison.Ordinal);
        Assert.Equal("output", exception.ParamName);
        Assert.Throws<ArgumentException>(() => contract.EvaluateCoreCLR(inputs, Array.Empty<float>(), MathBlockDomainOptions.Default));
    }

    /// <summary>Verifies a short row validity span throws an exception that names the needed and the supplied length.</summary>
    /// <param name="identity">The form identity.</param>
    [Theory]
    [MemberData(nameof(FormRoutes))]
    public void AShortRowValiditySpanThrowsAndNamesTheLengths(string identity)
    {
        ArgumentNullException.ThrowIfNull(identity);
        var contract = MathBlockCudaDeviceModule.GetOperation(identity);
        var inputs = RouteInputs(identity, 64);

        var shortOutput = Assert.Throws<ArgumentException>(
            () => contract.EvaluateCoreCLR(inputs, new float[63], new bool[64], MathBlockDomainOptions.Default));
        var shortFlags = Assert.Throws<ArgumentException>(
            () => contract.EvaluateCoreCLR(inputs, new float[64], new bool[63], MathBlockDomainOptions.Default));

        Assert.Contains("output span needs 64 elements; it has 63", shortOutput.Message, StringComparison.Ordinal);
        Assert.Equal("output", shortOutput.ParamName);
        Assert.Contains("row validity span needs 64 elements; it has 63", shortFlags.Message, StringComparison.Ordinal);
        Assert.Equal("rowValid", shortFlags.ParamName);
    }

    /// <summary>
    /// Documents the shipped behaviour for a span longer than the rows: it is accepted, the rows are written first,
    /// the returned row count says how many, and the elements after them are not touched. This is not an error.
    /// </summary>
    /// <param name="identity">The operation identity.</param>
    [Theory]
    [MemberData(nameof(AllocationRoutes))]
    public void ALongOutputIsAcceptedAndItsTailIsUntouched(string identity)
    {
        ArgumentNullException.ThrowIfNull(identity);
        var contract = MathBlockCudaDeviceModule.GetOperation(identity);
        var inputs = RouteInputs(identity, 64);
        var output = new float[70];
        Array.Fill(output, 7.25f);

        var evaluation = contract.EvaluateCoreCLR(inputs, output, MathBlockDomainOptions.Default);

        Assert.True(evaluation.IsValid);
        Assert.Equal(64, evaluation.Rows);
        for (var row = 64; row < output.Length; row++)
            Assert.Equal(7.25f, output[row]);
    }

    /// <summary>Verifies a call into a span allocates no result array: the bytes allocated do not grow with the rows.</summary>
    /// <param name="identity">The operation identity.</param>
    [Theory]
    [MemberData(nameof(AllocationRoutes))]
    public void AllocationDoesNotGrowWithTheRows(string identity)
    {
        ArgumentNullException.ThrowIfNull(identity);
        var contract = MathBlockCudaDeviceModule.GetOperation(identity);
        var shortInputs = RouteInputs(identity, ShortRows);
        var longInputs = RouteInputs(identity, LongRows);
        var shortOutput = new float[ShortRows];
        var longOutput = new float[LongRows];
        _ = contract.EvaluateCoreCLR(longInputs, longOutput, MathBlockDomainOptions.Default);
        _ = contract.EvaluateCoreCLR(shortInputs, shortOutput, MathBlockDomainOptions.Default);

        var shortBytes = long.MaxValue;
        var longBytes = long.MaxValue;
        for (var round = 0; round < 3; round++)
        {
            var before = GC.GetAllocatedBytesForCurrentThread();
            _ = contract.EvaluateCoreCLR(shortInputs, shortOutput, MathBlockDomainOptions.Default);
            shortBytes = Math.Min(shortBytes, GC.GetAllocatedBytesForCurrentThread() - before);
            before = GC.GetAllocatedBytesForCurrentThread();
            _ = contract.EvaluateCoreCLR(longInputs, longOutput, MathBlockDomainOptions.Default);
            longBytes = Math.Min(longBytes, GC.GetAllocatedBytesForCurrentThread() - before);
        }

        // A result array of the extra rows alone would be 4 bytes a row, 24,576 bytes more.
        Assert.True(
            longBytes - shortBytes <= ConstantSlackBytes,
            string.Create(CultureInfo.InvariantCulture, $"{identity}: {shortBytes} bytes for {ShortRows} rows, {longBytes} bytes for {LongRows} rows."));
        if (identity.StartsWith("vector.", StringComparison.Ordinal) || identity.StartsWith("elementwise.", StringComparison.Ordinal))
            Assert.Equal(0L, longBytes);
    }

    /// <summary>Verifies a call into a span and a validity span allocates no result array: the bytes allocated do not grow with the rows.</summary>
    /// <param name="identity">The form identity.</param>
    [Theory]
    [MemberData(nameof(FormRoutes))]
    public void AllocationWithValidityDoesNotGrowWithTheRows(string identity)
    {
        ArgumentNullException.ThrowIfNull(identity);
        var contract = MathBlockCudaDeviceModule.GetOperation(identity);
        var shortInputs = RouteInputs(identity, ShortRows);
        var longInputs = RouteInputs(identity, LongRows);
        var shortOutput = new float[ShortRows];
        var longOutput = new float[LongRows];
        var shortFlags = new bool[ShortRows];
        var longFlags = new bool[LongRows];
        _ = contract.EvaluateCoreCLR(longInputs, longOutput, longFlags, MathBlockDomainOptions.Default);
        _ = contract.EvaluateCoreCLR(shortInputs, shortOutput, shortFlags, MathBlockDomainOptions.Default);

        var shortBytes = long.MaxValue;
        var longBytes = long.MaxValue;
        for (var round = 0; round < 3; round++)
        {
            var before = GC.GetAllocatedBytesForCurrentThread();
            _ = contract.EvaluateCoreCLR(shortInputs, shortOutput, shortFlags, MathBlockDomainOptions.Default);
            shortBytes = Math.Min(shortBytes, GC.GetAllocatedBytesForCurrentThread() - before);
            before = GC.GetAllocatedBytesForCurrentThread();
            _ = contract.EvaluateCoreCLR(longInputs, longOutput, longFlags, MathBlockDomainOptions.Default);
            longBytes = Math.Min(longBytes, GC.GetAllocatedBytesForCurrentThread() - before);
        }

        Assert.True(
            longBytes - shortBytes <= ConstantSlackBytes,
            string.Create(CultureInfo.InvariantCulture, $"{identity}: {shortBytes} bytes for {ShortRows} rows, {longBytes} bytes for {LongRows} rows."));
    }

    // Four value classes of one length: typical values, signed zeros, subnormals and the overflow scale (3e38, -3e38).
    private static List<(string Name, float[] Values)> Classes(int count, int seed)
    {
        var random = new Random(seed);
        var typical = new float[count];
        var zeros = new float[count];
        var subnormal = new float[count];
        var overflow = new float[count];
        for (var row = 0; row < count; row++)
        {
            typical[row] = random.NextSingle() * 20f - 10f;
            zeros[row] = row % 2 == 0 ? -0f : 0f;
            subnormal[row] = BitConverter.Int32BitsToSingle(random.Next(1, 0x0080_0000)) * (row % 2 == 0 ? -1f : 1f);
            overflow[row] = row % 2 == 0 ? 3e38f : -3e38f;
        }

        return [("typical", typical), ("signed-zeros", zeros), ("subnormal", subnormal), ("overflow-scale", overflow)];
    }

    private static float[] ParametersOf(string identity)
    {
        if (string.Equals(identity, "vector.power@1", StringComparison.Ordinal))
            return Exponents;
        return string.Equals(identity, "vector.repeat@1", StringComparison.Ordinal) || ScalarVectorRoutes.Contains(identity)
            ? ScalarParameters
            : [0f];
    }

    private static MathBlockValue[] VectorInputs(string identity, float[] first, float[] second, float parameter, int rows)
    {
        if (string.Equals(identity, "vector.repeat@1", StringComparison.Ordinal))
            return [MathBlockValue.Scalar(parameter), MathBlockValue.Scalar(rows)];
        if (BooleanRoutes.Contains(identity))
        {
            var flags = MathBlockValue.BooleanVector(first.Select(value => value > 0f));
            var others = MathBlockValue.BooleanVector(second.Select(value => value > 0f));
            if (string.Equals(identity, "boolean-vector.not@1", StringComparison.Ordinal))
                return [flags];
            return string.Equals(identity, "vector.select@1", StringComparison.Ordinal)
                ? [flags, MathBlockValue.Vector(first), MathBlockValue.Vector(second)]
                : [flags, others];
        }

        if (BinaryVectorRoutes.Contains(identity))
            return [MathBlockValue.Vector(first), MathBlockValue.Vector(second)];
        if (ScalarVectorRoutes.Contains(identity))
            return [MathBlockValue.Vector(first), MathBlockValue.Scalar(parameter)];
        return [MathBlockValue.Vector(first)];
    }

    private static MathBlockValue[] ElementwiseInputs(string identity, float[] first, float[] second) =>
        BinaryElementwiseRoutes.Contains(identity)
            ? [MathBlockValue.Vector(first), MathBlockValue.Vector(second), MathBlockValue.Scalar(Fill)]
            : [MathBlockValue.Vector(first), MathBlockValue.Scalar(Fill)];

    // The inputs of a route with the given number of rows of the typical class: for a window form the width is 8.
    private static MathBlockValue[] RouteInputs(string identity, int rows)
    {
        var series = Classes(rows, Seed + rows)[0].Values;
        var other = Classes(rows, Seed + rows + 1)[0].Values;
        if (string.Equals(identity, "vector.repeat@1", StringComparison.Ordinal))
            return [MathBlockValue.Scalar(1.5f), MathBlockValue.Scalar(rows)];
        if (identity.StartsWith("elementwise.", StringComparison.Ordinal))
            return ElementwiseInputs(identity, series, other);
        if (identity.StartsWith("window-valid.", StringComparison.Ordinal) || identity.StartsWith("window-accurate-valid.", StringComparison.Ordinal))
            return [MathBlockValue.Vector(series), MathBlockValue.Scalar(Width)];
        if (identity.StartsWith("window.", StringComparison.Ordinal) || identity.StartsWith("window-accurate.", StringComparison.Ordinal))
            return [MathBlockValue.Vector(series), MathBlockValue.Scalar(Width), MathBlockValue.Scalar(Fill)];
        return VectorInputs(identity, series, other, 1.5f, rows);
    }

    // The first difference between the span evaluation and the allocating evaluation of the same inputs under the same
    // options, or null: validity, row count and the bits of every row (a Boolean vector as 1 and 0).
    private static string? Differ(MathBlockCudaOperationContract contract, MathBlockValue[] inputs, MathBlockDomainOptions options)
    {
        var expected = contract.EvaluateCoreCLR(inputs, options);
        if (!expected.IsValid)
        {
            var evaluation = contract.EvaluateCoreCLR(inputs, new float[5_000], options);
            return evaluation.IsValid ? "valid, the allocating evaluation is invalid" : null;
        }

        var values = ExpectedRows(expected);
        var output = new float[values.Length];
        FillWithGarbage(output);
        var actual = contract.EvaluateCoreCLR(inputs, output, options);
        if (!actual.IsValid)
            return "invalid, the allocating evaluation is valid";
        if (actual.Rows != values.Length)
            return $"{actual.Rows} rows, expected {values.Length}";
        return FirstBitDifference(values, output);
    }

    // The same for the form with its flags: the value equals the form's rows and the flags equal the sibling's.
    private static string? DifferRows(
        MathBlockCudaOperationContract form,
        MathBlockCudaOperationContract validity,
        MathBlockValue[] inputs,
        MathBlockDomainOptions options)
    {
        var expected = form.EvaluateCoreCLR(inputs, options);
        if (!expected.IsValid)
        {
            var evaluation = form.EvaluateCoreCLR(inputs, new float[5_000], new bool[5_000], options);
            return evaluation.IsValid ? "rows overload: valid, the allocating evaluation is invalid" : null;
        }

        var values = ExpectedRows(expected);
        var flags = validity.EvaluateCoreCLR(inputs[..^1], options).AsBooleanVector().ToArray();
        var output = new float[values.Length];
        var rowValid = new bool[flags.Length];
        FillWithGarbage(output);
        for (var row = 0; row < flags.Length; row++)
            rowValid[row] = !flags[row];
        var actual = form.EvaluateCoreCLR(inputs, output, rowValid, options);
        if (!actual.IsValid)
            return "rows overload: invalid, the allocating evaluation is valid";
        if (actual.Rows != values.Length)
            return $"rows overload: {actual.Rows} rows, expected {values.Length}";
        for (var row = 0; row < flags.Length; row++)
        {
            if (rowValid[row] != flags[row])
                return $"rows overload: flag {row} is {rowValid[row]}, expected {flags[row]}";
        }

        return FirstBitDifference(values, output) is { } difference ? "rows overload: " + difference : null;
    }

    // Every byte 0xFF in even rows and a NaN payload in odd rows: a row that is not written keeps a pattern no result equals,
    // and for the validity sibling no flag byte is 0 or 1 unless the kernel wrote it.
    private static void FillWithGarbage(float[] output)
    {
        for (var row = 0; row < output.Length; row++)
            output[row] = BitConverter.Int32BitsToSingle(row % 2 == 0 ? unchecked((int)0xFFFFFFFF) : 0x7FC1_2345);
    }

    private static float[] ExpectedRows(MathBlockValue value)
    {
        if (value.Type.Kind == MathBlockValueKind.BooleanVector)
            return [.. value.AsBooleanVector().ToArray().Select(flag => flag ? 1f : 0f)];
        return value.AsVector().ToArray();
    }

    private static string? FirstBitDifference(float[] expected, float[] actual)
    {
        for (var row = 0; row < expected.Length; row++)
        {
            if (BitConverter.SingleToInt32Bits(expected[row]) != BitConverter.SingleToInt32Bits(actual[row]))
            {
                return string.Create(
                    CultureInfo.InvariantCulture,
                    $"row {row}: {actual[row]:R} (bits {BitConverter.SingleToInt32Bits(actual[row]):X8}), expected {expected[row]:R} (bits {BitConverter.SingleToInt32Bits(expected[row]):X8})");
            }
        }

        return null;
    }
}
