using System.Reflection;
using static Supprocom.MathBlocks.Tests.MathBlockWindowKernelTestSupport;
using static Supprocom.MathBlocks.Tests.MathBlockWindowM2TestSupport;
using static Supprocom.MathBlocks.Tests.MathBlockWindowTestSupport;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Verifies the window.vector.standardize kernel (last element only, validity from the largest rounded numerator)
/// against the direct lift bit for bit, and the helper's four conditions: the max over the rounded numerators, NaN
/// propagation through the max, the same float division, and the sign bits of the last element.
/// </summary>
public sealed class MathBlockWindowStandardizeKernelTests
{
    private const float Sentinel = 4_321.75f;
    private const int FullScale = 864_000;

    private delegate float DeviationFunction(ReadOnlySpan<float> values, float mean, out float maxNumerator);

    private delegate bool LastFunction(ReadOnlySpan<float> values, out float last);

    private static readonly DeviationFunction Deviation = (DeviationFunction)Delegate.CreateDelegate(
        typeof(DeviationFunction),
        typeof(MathBlockVectorMath).GetMethod(
            "StandardizeDeviation",
            BindingFlags.NonPublic | BindingFlags.Static,
            null,
            [typeof(ReadOnlySpan<float>), typeof(float), typeof(float).MakeByRefType()],
            null)!);

    private static readonly LastFunction Last = (LastFunction)Delegate.CreateDelegate(
        typeof(LastFunction),
        typeof(MathBlockVectorMath).GetMethod(
            "StandardizeLast", BindingFlags.NonPublic | BindingFlags.Static)!);

    private static readonly Func<float, float, bool> Finite = (Func<float, float, bool>)Delegate.CreateDelegate(
        typeof(Func<float, float, bool>),
        typeof(MathBlockVectorMath).GetMethod(
            "StandardizedFinite", BindingFlags.NonPublic | BindingFlags.Static)!);

    /// <summary>Gets the sources that gained a kernel in 0.7.2.</summary>
    public static TheoryData<string> Sources => [.. NewKernelSources];

    /// <summary>Gets a kind of non-finite value and the window position it sits at.</summary>
    public static TheoryData<string, int> NonFinitePlacements
    {
        get
        {
            var data = new TheoryData<string, int>();
            foreach (var kind in new[] { "NaN", "+inf", "-inf" })
                foreach (var position in new[] { 0, 2, 4 })
                    data.Add(kind, position);
            return data;
        }
    }

    /// <summary>
    /// Verifies every row of every new kernel's form and validity sibling equals the direct lift bit for bit, on the
    /// proof series, the plan's widths with count and count + 1, a sentinel fill and a series value as fill, and
    /// lengths 40, 1,200 and 35,040.
    /// </summary>
    [Theory]
    [MemberData(nameof(Sources))]
    public void NewKernelsEqualTheDirectLiftOnEveryRow(string source)
    {
        var failures = DifferentialMatrix(source, []);

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures.Take(40)));
    }

    /// <summary>Verifies the standardize kernel equals the direct lift at 864,000 rows and widths 2, 21 and 89.</summary>
    [Fact]
    [Trait("Category", "WindowFullScale")]
    public void StandardizeEqualsTheDirectLiftAtFullScale()
    {
        var failures = DifferentialFailures(
            "vector.standardize", CreateSeries(FullScale, 20_261_204), [2, 21, 89], []);

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures.Take(40)));
    }

    /// <summary>
    /// Verifies a series cannot hold a NaN, +inf or -inf at the first, a middle or the last position of a window: the
    /// public vector refuses it, and an invalid series makes the whole form and sibling invalid exactly as the lift's.
    /// </summary>
    [Theory]
    [MemberData(nameof(NonFinitePlacements))]
    public void NonFiniteSeriesElementsGiveTheLiftsInvalidResult(string kind, int position)
    {
        var bad = kind switch { "NaN" => float.NaN, "+inf" => float.PositiveInfinity, _ => float.NegativeInfinity };
        var values = Enumerable.Range(0, 12).Select(row => row * 0.5f).ToArray();
        values[position + 3] = bad;

        Assert.Throws<ArgumentException>(() => MathBlockValue.Vector(values));
        var invalid = MathBlockValue.Invalid(MathBlockType.Vector(length: values.Length), "upstream");
        var formInputs = FormInputs([invalid], 5, MathBlockValue.Scalar(Sentinel));
        var validityInputs = ValidityInputs([invalid], 5);
        var form = Form("vector.standardize").Evaluate(formInputs);
        var validity = Validity("vector.standardize").Evaluate(validityInputs);

        Assert.False(form.IsValid);
        Assert.False(validity.IsValid);
        Assert.Null(Difference(DirectForm("vector.standardize").Evaluate(formInputs), form));
        Assert.Null(Difference(DirectValidity("vector.standardize").Evaluate(validityInputs), validity));
        AssertContractOutcomesEqual(formInputs, values.Length);
    }

    /// <summary>
    /// Verifies a sample of the regular differential cases through the contract's EvaluateCoreCLR overloads (positional,
    /// list, list with options, and span) equals the same overload on the form without its kernel.
    /// </summary>
    [Fact]
    public void ContractOverloadsEqualTheDirectLift()
    {
        foreach (var (_, series) in CreateSeries(300, 20_261_207))
        {
            foreach (var width in new[] { 3, 21 })
            {
                var inputs = FormInputs([MathBlockValue.Vector(series)], width, MathBlockValue.Scalar(Sentinel));
                AssertContractOutcomesEqual(inputs, series.Length);
            }
        }
    }

    private static void AssertContractOutcomesEqual(MathBlockValue[] inputs, int rows)
    {
        var kernel = MathBlockCudaDeviceModule.GetOperation("window.vector.standardize@1");
        var constructor = Assert.Single(
            typeof(MathBlockCudaOperationContract).GetConstructors(BindingFlags.Instance | BindingFlags.NonPublic));
        var direct = (MathBlockCudaOperationContract)constructor.Invoke(
            [
                DirectForm("vector.standardize"),
                kernel.Family,
                kernel.Opcode,
                kernel.NativeBlockSize,
                MathBlockCudaDeviceModule.SourceFingerprint
            ]);

        Assert.Equal(Outcomes(direct, inputs, rows), Outcomes(kernel, inputs, rows));
    }

    private static string[] Outcomes(MathBlockCudaOperationContract contract, MathBlockValue[] inputs, int rows) =>
    [
        Describe(() => Dump(contract.EvaluateCoreCLR(inputs))),
        Describe(() => Dump(contract.EvaluateCoreCLR((IReadOnlyList<MathBlockValue>)inputs.ToList()))),
        Describe(() => Dump(contract.EvaluateCoreCLR(inputs.ToList(), MathBlockDomainOptions.Default))),
        Describe(() =>
        {
            var output = new float[rows];
            var evaluation = contract.EvaluateCoreCLR(inputs.AsSpan(), output, MathBlockDomainOptions.Default);
            return $"{evaluation}|{(evaluation.IsValid ? Bits(output.Take(evaluation.Rows)) : string.Empty)}";
        })
    ];

    private static string Describe(Func<string> evaluate)
    {
        try
        {
            return evaluate();
        }
        catch (ArgumentException exception)
        {
            return $"{exception.GetType().Name}: {exception.Message}";
        }
    }

    private static string Dump(MathBlockValue value) =>
        value.IsValid ? $"{value.Type}|{Bits(value.AsVector().ToArray())}" : $"invalid|{value.InvalidReason}";

    private static string Bits(IEnumerable<float> values) =>
        string.Join(',', values.Select(value => BitConverter.SingleToInt32Bits(value).ToString("x8", System.Globalization.CultureInfo.InvariantCulture)));

    /// <summary>
    /// Verifies the last element and the validity of random windows (overflow-scale, tiny, subnormal, constant, signed
    /// zero and ordinary values) equal the public Standardize's, bit for bit.
    /// </summary>
    [Fact]
    public void LastElementAndValidityEqualThePublicStandardize()
    {
        var random = new Random(20_261_205);
        var failures = new List<string>();
        for (var trial = 0; trial < 20_000; trial++)
        {
            var window = RandomWindow(random);
            var expected = MathBlockVectorMath.Standardize(window);
            var expectedValid = expected.All(float.IsFinite);
            var valid = Last(window, out var last);
            if (valid != expectedValid || (valid && BitConverter.SingleToInt32Bits(last) != BitConverter.SingleToInt32Bits(expected[^1])))
                failures.Add($"[{string.Join(',', window)}] valid {valid} vs {expectedValid}, last {last} vs {expected[^1]}");
        }

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures.Take(20)));
    }

    /// <summary>
    /// Verifies condition 1: the maximum is taken over the rounded numerators fl(v - mean), so an overflowing
    /// numerator is inf in the helper as in the division, and a window of overflow-scale values has the lift's result.
    /// </summary>
    [Fact]
    public void TheMaximumIsTakenOverTheRoundedNumerators()
    {
        float[] values = [3e38f, 1f, -2f];
        var deviation = Deviation(values, -3e38f, out var maximum);

        Assert.True(float.IsPositiveInfinity(maximum));
        Assert.True(float.IsNaN(deviation));
        float[] nearOverflow = [3e38f, -3e38f, 3e38f, -3e38f, 1f];
        var expected = MathBlockVectorMath.Standardize(nearOverflow);
        Assert.Equal(expected.All(float.IsFinite), Last(nearOverflow, out var last));
        Assert.Equal(BitConverter.SingleToInt32Bits(expected[^1]), BitConverter.SingleToInt32Bits(last));
        float[] largest = [1f, -7f, 4f];
        Deviation(largest, 0f, out var rounded);
        Assert.Equal(7f, rounded);
    }

    /// <summary>
    /// Verifies condition 2: the maximum is Math.Max (NaN when either operand is NaN), so a NaN numerator at the
    /// first, a middle or the last position, a NaN mean and inf - inf all give a NaN maximum and a row that is not
    /// finite.
    /// </summary>
    [Theory]
    [InlineData(0)]
    [InlineData(2)]
    [InlineData(4)]
    public void NaNPropagatesThroughTheMaximum(int position)
    {
        float[] values = [1e30f, 2e30f, 3e30f, 4e30f, 5e30f];
        values[position] = float.NaN;
        Deviation(values, 1f, out var maximum);
        Assert.True(float.IsNaN(maximum));
        Assert.False(Finite(maximum, 1f));

        float[] infinite = [float.PositiveInfinity, 1f, 2f];
        Deviation(infinite, float.PositiveInfinity, out var infMinusInf);
        Assert.True(float.IsNaN(infMinusInf));
        Deviation(new float[] { 1f, 2f, 3f }, float.NaN, out var nanMean);
        Assert.True(float.IsNaN(nanMean));
        Deviation(new float[] { float.NegativeInfinity, 5f, 1e30f }, 0f, out var negativeInfinity);
        Assert.True(float.IsPositiveInfinity(negativeInfinity));
        Assert.False(Finite(negativeInfinity, 1f));
    }

    /// <summary>
    /// Verifies condition 3: the quotient decides like the elements' own float division for a deviation of 0, NaN, a
    /// subnormal, +inf and ordinary values, and for finite, huge, inf and NaN numerators.
    /// </summary>
    [Fact]
    public void TheDivisionDecidesLikeTheElements()
    {
        var subnormal = BitConverter.Int32BitsToSingle(1);
        float[] deviations = [0f, float.NaN, subnormal, BitConverter.Int32BitsToSingle(0x0040_0000), 1e-20f, 1f, 3e38f, float.PositiveInfinity];
        float[][] numeratorSets =
        [
            [0f], [1f], [subnormal], [3e38f], [float.PositiveInfinity], [float.NaN], [0f, 1e-20f, 2e-20f],
            [1f, 1e30f, 3e38f], [subnormal, 1e-30f]
        ];
        var failures = new List<string>();
        foreach (var deviation in deviations)
        {
            foreach (var numerators in numeratorSets)
            {
                var maximum = 0f;
                foreach (var numerator in numerators)
                    maximum = float.IsNaN(numerator) || float.IsNaN(maximum) ? float.NaN : Math.Max(maximum, Math.Abs(numerator));
                var elements = numerators.All(numerator => float.IsFinite(numerator / deviation));
                if (Finite(maximum, deviation) != elements)
                    failures.Add($"deviation {deviation} numerators [{string.Join(',', numerators)}]");
            }
        }

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures));
        Assert.False(Finite(1f, 0f));
        Assert.False(Finite(0f, 0f));
        Assert.False(Finite(1f, float.NaN));
        Assert.False(Finite(1f, subnormal * 0.5f));
        Assert.True(Finite(subnormal, subnormal));
        Assert.True(Finite(3e38f, float.PositiveInfinity));
        Assert.False(Finite(float.PositiveInfinity, float.PositiveInfinity));
    }

    /// <summary>
    /// Verifies condition 4: the last element keeps its sign bits, including a -0 numerator and a +0 numerator, and
    /// equals the public Standardize's bits.
    /// </summary>
    [Fact]
    public void TheLastElementKeepsItsSignBits()
    {
        float[][] windows =
        [
            [-1f, 1f, 0f], [-1f, 1f, -0f], [2f, -2f, -0f, 0f], [2f, -2f, 0f, -0f], [-0f, 3f, -3f, -0f]
        ];
        foreach (var window in windows)
        {
            var expected = MathBlockVectorMath.Standardize(window);
            Assert.True(Last(window, out var last));
            Assert.Equal(BitConverter.SingleToInt32Bits(expected[^1]), BitConverter.SingleToInt32Bits(last));
        }
    }

    /// <summary>
    /// Verifies series near overflow, with a tiny deviation beside large numerators, with subnormal variances, constant
    /// windows and signed zeros give the direct lift's rows at the widths of the plan.
    /// </summary>
    [Fact]
    public void TargetedSeriesEqualTheDirectLift()
    {
        var failures = DifferentialFailures("vector.standardize", TargetedSeries(600), [1, 2, 3, 5, 8, 21, 55, 600, 601], []);

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures.Take(40)));
    }

    private static IEnumerable<(string Name, float[] Series)> TargetedSeries(int count)
    {
        var random = new Random(20_261_206);
        var nearOverflow = new float[count];
        var tinyDeviation = new float[count];
        var underflow = new float[count];
        var subnormalVariance = new float[count];
        var signedZeros = new float[count];
        var constant = new float[count];
        for (var row = 0; row < count; row++)
        {
            nearOverflow[row] = row % 3 == 0 ? 3.4e38f : row % 3 == 1 ? -3.4e38f : (random.NextSingle() - 0.5f) * 6e38f;
            tinyDeviation[row] = 1e30f + (row % 5) * 7.5e22f;
            underflow[row] = (row % 4) * 1e-23f;
            subnormalVariance[row] = (row % 4) * 3e-20f;
            signedZeros[row] = row % 3 == 0 ? -0f : row % 3 == 1 ? 0f : (row % 7 == 0 ? 1f : -0f);
            constant[row] = row / 50 % 2 == 0 ? 1e30f : -3e-30f;
        }

        yield return ("near-overflow", nearOverflow);
        yield return ("tiny-deviation-large-numerators", tinyDeviation);
        yield return ("variance-underflow", underflow);
        yield return ("subnormal-variance", subnormalVariance);
        yield return ("signed-zeros", signedZeros);
        yield return ("constant-windows", constant);
    }

    private static float[] RandomWindow(Random random)
    {
        var window = new float[random.Next(1, 10)];
        var kind = random.Next(8);
        for (var index = 0; index < window.Length; index++)
            window[index] = RandomValue(random, random.Next(2) == 0 ? kind : random.Next(8));
        return window;
    }

    private static float RandomValue(Random random, int kind) => kind switch
    {
        0 => (random.NextSingle() * 2f - 1f) * 3.4e38f,
        1 => random.Next(2) == 0 ? -3e38f : 3e38f,
        2 => 1e30f + random.Next(5) * 7.5e22f,
        3 => BitConverter.Int32BitsToSingle(random.Next(1, 0x0080_0000)) * (random.Next(2) == 0 ? -1f : 1f),
        4 => random.Next(2) == 0 ? -0f : 0f,
        5 => 2.5f,
        6 => (random.NextSingle() * 2f - 1f) * 1e-20f,
        _ => random.NextSingle() * 10f - 5f
    };
}
