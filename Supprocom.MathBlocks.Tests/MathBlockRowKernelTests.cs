using System.Reflection;
using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies that every row operation gives, row by row, the bits of its own scalar function.</summary>
public sealed class MathBlockRowKernelTests
{
    private const float Fill = -77f;
    private const int RandomRows = 1_000_000;

    private static readonly int[] RowCounts = [1, 2, 3, 4, 5, 6, 7, 8, 9, 1023, 1024, 1025, 4099];

    private static readonly float[] Moderate =
        [0f, -0f, float.Epsilon, -float.Epsilon, 1.1754942e-38f, -1.1754942e-38f, 1.17549435e-38f, -1.17549435e-38f, 1f, -1f, 0.5f, 2f, 3f];

    private static readonly float[] Finite = [.. Moderate, float.MaxValue, -float.MaxValue];

    private static readonly float[] Nonfinite =
    [
        float.PositiveInfinity, float.NegativeInfinity, float.NaN, BitConverter.Int32BitsToSingle(0x7fc0_0001),
        BitConverter.Int32BitsToSingle(0x7f80_0001),
    ];

    private static readonly Dictionary<string, Func<float, float, float>> VectorNumbers = new(StringComparer.Ordinal)
    {
        ["vector.absolute"] = UnaryScalar("scalar.absolute"),
        ["vector.sign"] = UnaryScalar("scalar.sign"),
        ["vector.positive-part"] = UnaryScalar("scalar.positive-part"),
        ["vector.square"] = UnaryScalar("scalar.square"),
        ["vector.square-root"] = UnaryScalar("scalar.square-root"),
        ["vector.exponential"] = UnaryScalar("scalar.exponential"),
        ["vector.natural-logarithm"] = UnaryScalar("scalar.natural-logarithm"),
        ["vector.add"] = BinaryScalar("scalar.add"),
        ["vector.subtract"] = BinaryScalar("scalar.subtract"),
        ["vector.multiply"] = BinaryScalar("scalar.multiply"),
        ["vector.divide"] = BinaryScalar("scalar.divide"),
        ["vector.scale"] = BinaryScalar("scalar.multiply"),
        ["vector.add-scalar"] = BinaryScalar("scalar.add"),
        ["vector.power"] = BinaryScalar("scalar.power"),
    };

    private static Func<float, float, float> UnaryScalar(string identifier)
    {
        var kernel = (Func<float, float>)typeof(MathBlockOperation)
            .GetProperty("UnaryKernel", BindingFlags.Instance | BindingFlags.NonPublic)!
            .GetValue(MathBlockCatalog.Standard.Get(identifier))!;
        return (x, _) => kernel(x);
    }

    private static Func<float, float, float> BinaryScalar(string identifier) =>
        (Func<float, float, float>)typeof(MathBlockOperation)
            .GetProperty("BinaryKernel", BindingFlags.Instance | BindingFlags.NonPublic)!
            .GetValue(MathBlockCatalog.Standard.Get(identifier))!;

    private static readonly Dictionary<string, Func<float, float, bool>> Comparisons = new(StringComparer.Ordinal)
    {
        ["vector.equal"] = (x, y) => x == y,
        ["vector.less-than"] = (x, y) => x < y,
        ["vector.greater-than"] = (x, y) => x > y,
    };

    /// <summary>Lists the scalar operations that have an elementwise form.</summary>
    public static TheoryData<string> Sources
    {
        get
        {
            var data = new TheoryData<string>();
            foreach (var operation in MathBlockCatalog.Standard.Operations)
                if (operation.Identifier.StartsWith("elementwise.", StringComparison.Ordinal))
                    data.Add(operation.Identifier["elementwise.".Length..]);
            return data;
        }
    }

    /// <summary>Lists the vector operations with a number or a flag for each row.</summary>
    public static TheoryData<string> Vectors
    {
        get
        {
            var data = new TheoryData<string>();
            foreach (var name in VectorNumbers.Keys.Concat(Comparisons.Keys))
                data.Add(name);
            return data;
        }
    }

    /// <summary>Verifies the values, flags and validity of an elementwise form and its sibling, for columns and numbers.</summary>
    [Theory]
    [MemberData(nameof(Sources))]
    public void ElementwiseRowsMatchTheScalarOperation(string name)
    {
        ArgumentNullException.ThrowIfNull(name);
        var source = MathBlockCatalog.Standard.Get(name);
        var function = Function(source, out var cheap);
        var bounded = !cheap && (name.Contains("combinatorics", StringComparison.Ordinal)
            || name.Contains("probability", StringComparison.Ordinal)
            || name.Contains("special", StringComparison.Ordinal));
        var pool = bounded ? Moderate : Finite;
        var columns = new float[3][];
        var length = RowCounts[^1];
        for (var argument = 0; argument < columns.Length; argument++)
        {
            var period = argument == 0 ? 1 : argument == 1 ? pool.Length : pool.Length * pool.Length;
            columns[argument] = [.. Enumerable.Range(0, length).Select(row => pool[row / period % pool.Length])];
        }

        foreach (var count in RowCounts)
        {
            var values = columns.Take(source.Arity).Select(column => column[..count]).ToArray();
            Check(name, source.Arity, function, [.. values.Select(column => MathBlockValue.Vector(column))]);
        }

        // One argument as a number for all rows, the special values and the values that are no valid scalar included.
        for (var number = 0; source.Arity > 1 && number < source.Arity; number++)
        {
            foreach (var scalar in pool.Concat(Nonfinite))
            {
                var inputs = columns.Take(source.Arity).Select(column => MathBlockValue.Vector(column[..257])).ToArray();
                inputs[number] = MathBlockValue.Scalar(scalar);
                Check(name, source.Arity, function, inputs);
            }
        }

        if (!cheap)
            return;
        var random = new Random(19);
        var million = Enumerable.Range(0, source.Arity).Select(_ => RandomColumn(random)).ToArray();
        Check(name, source.Arity, function, [.. million.Select(column => MathBlockValue.Vector(column))]);
    }

    /// <summary>Verifies the rows and the validity of a vector operation.</summary>
    [Theory]
    [MemberData(nameof(Vectors))]
    public void VectorRowsMatchTheScalarFunction(string name)
    {
        var operation = MathBlockCatalog.Standard.Get(name);
        var takesNumber = TakesNumber.Contains(name);
        var random = new Random(23);
        var left = Finite.SelectMany(x => Finite.Select(_ => x)).Concat(RandomColumn(random)).ToArray();
        var right = Finite.SelectMany(_ => Finite).Concat(RandomColumn(random)).ToArray();
        if (takesNumber)
        {
            foreach (var number in Finite)
                CheckVector(operation, left[..4099], null, number);
            CheckVector(operation, left, null, 1.5f);
            return;
        }

        CheckVector(operation, left, operation.Arity == 1 ? null : right, 0f);
        foreach (var count in RowCounts)
            CheckVector(operation, left[^count..], operation.Arity == 1 ? null : right[^count..], 0f);
    }

    /// <summary>Verifies the selection and the logic operations.</summary>
    [Fact]
    public void SelectionAndLogicMatchTheRowOperators()
    {
        var random = new Random(29);
        foreach (var count in RowCounts.Append(RandomRows))
        {
            var first = Enumerable.Range(0, count).Select(_ => random.Next(2) == 0).ToArray();
            var second = Enumerable.Range(0, count).Select(_ => random.Next(2) == 0).ToArray();
            var whenTrue = RandomColumn(random)[..count];
            var whenFalse = RandomColumn(random)[..count];
            var a = MathBlockValue.BooleanVector(first);
            var b = MathBlockValue.BooleanVector(second);
            AssertFlags("boolean-vector.and", [a, b], row => first[row] && second[row], count);
            AssertFlags("boolean-vector.or", [a, b], row => first[row] || second[row], count);
            AssertFlags("boolean-vector.xor", [a, b], row => first[row] != second[row], count);
            AssertFlags("boolean-vector.not", [a], row => !first[row], count);
            AssertNumbers(
                "vector.select",
                [a, MathBlockValue.Vector(whenTrue), MathBlockValue.Vector(whenFalse)],
                [.. Enumerable.Range(0, count).Select(row => first[row] ? whenTrue[row] : whenFalse[row])]);
        }
    }

    private static float[] RandomColumn(Random random)
    {
        var column = new float[RandomRows];
        for (var row = 0; row < column.Length; row++)
        {
            do
                column[row] = BitConverter.Int32BitsToSingle(random.Next(int.MinValue, int.MaxValue));
            while (!float.IsFinite(column[row]));
        }

        return column;
    }

    private static readonly HashSet<string> Cheap = new(StringComparer.Ordinal)
    {
        "scalar.absolute", "scalar.negate", "scalar.positive-part", "scalar.reciprocal", "scalar.square", "scalar.square-root",
        "scalar.add", "scalar.subtract", "scalar.multiply", "scalar.divide", "scalar.minimum", "scalar.maximum", "scalar.power",
        "scalar.exponential", "scalar.natural-logarithm", "scalar.hyperbolic-tangent", "scalar.hyperbolic-sine",
        "scalar.inverse-hyperbolic-sine", "scalar.inverse-hyperbolic-cosine", "scalar.inverse-hyperbolic-tangent",
        "scalar.log-one-plus", "scalar.logit", "scalar.logistic", "scalar.softplus"
    };

    private static readonly HashSet<string> TakesNumber = new(StringComparer.Ordinal) { "vector.scale", "vector.add-scalar", "vector.power" };

    // The scalar operation on one row. A cheap one is called as its function; the others through the operation.
    private static Func<float[], (bool Computed, float Value)> Function(MathBlockOperation source, out bool cheap)
    {
        var flags = BindingFlags.Instance | BindingFlags.NonPublic;
        var unary = (Func<float, float>?)typeof(MathBlockOperation).GetProperty("UnaryKernel", flags)!.GetValue(source);
        var binary = (Func<float, float, float>?)typeof(MathBlockOperation).GetProperty("BinaryKernel", flags)!.GetValue(source);
        cheap = Cheap.Contains(source.Identifier);
        if (cheap)
        {
            return row =>
            {
                var value = row.Length == 1 ? unary!(row[0]) : binary!(row[0], row[1]);
                return (float.IsFinite(value), value);
            };
        }

        return row =>
        {
            var result = source.Evaluate([.. row.Select(argument => MathBlockValue.Scalar(argument))]);
            return (result.IsValid, result.IsValid ? result.AsScalar() : 0f);
        };
    }

    private static void Check(string name, int arity, Func<float[], (bool Computed, float Value)> function, MathBlockValue[] inputs)
    {
        var count = inputs.First(input => input.Type.Kind == MathBlockValueKind.Vector && input.IsValid).AsVector().Count;
        var form = MathBlockCatalog.Standard.Get("elementwise." + name);
        var sibling = MathBlockCatalog.Standard.Get("elementwise-valid." + name);
        MathBlockValue[] filled = [.. inputs, MathBlockValue.Scalar(Fill)];

        // A number that is no valid scalar makes the whole result invalid before any row is computed.
        if (!inputs.All(input => input.IsValid))
        {
            Assert.False(form.Evaluate(filled).IsValid);
            Assert.False(sibling.Evaluate(inputs).IsValid);
            return;
        }

        var expected = new float[count];
        var computed = new bool[count];
        var row = new float[arity];
        for (var index = 0; index < count; index++)
        {
            for (var argument = 0; argument < arity; argument++)
            {
                var input = inputs[argument];
                row[argument] = input.Type.Kind == MathBlockValueKind.Vector ? input.AsVector()[index] : input.AsScalar();
            }

            var result = function(row);
            computed[index] = result.Computed;
            expected[index] = result.Computed ? result.Value : Fill;
        }

        AssertBits(expected, [.. form.Evaluate(filled).AsVector()]);
        Assert.Equal(computed, sibling.Evaluate(inputs).AsBooleanVector().ToArray());

        var output = new float[count];
        var rowValid = new bool[count];
        var contract = MathBlockCudaDeviceModule.GetOperation(form.Identity);
        Assert.True(contract.EvaluateCoreCLR(filled, output, MathBlockDomainOptions.Default).IsValid);
        AssertBits(expected, output);
        Array.Clear(output);
        Assert.True(contract.EvaluateCoreCLR(filled, output, rowValid, MathBlockDomainOptions.Default).IsValid);
        AssertBits(expected, output);
        Assert.Equal(computed, rowValid);
        var validity = MathBlockCudaDeviceModule.GetOperation(sibling.Identity);
        Assert.True(validity.EvaluateCoreCLR(inputs, output, MathBlockDomainOptions.Default).IsValid);
        AssertBits([.. computed.Select(flag => flag ? 1f : 0f)], output);
    }

    // A vector operation is invalid as a whole when one row is not finite; the rows that are finite are compared on their own.
    private static void CheckVector(MathBlockOperation operation, float[] left, float[]? right, float number)
    {
        var takesNumber = right is null && operation.Arity == 2;
        MathBlockValue[] Inputs(float[] x, float[]? y) =>
            y is not null ? [MathBlockValue.Vector(x), MathBlockValue.Vector(y)]
            : takesNumber ? [MathBlockValue.Vector(x), MathBlockValue.Scalar(number)]
            : [MathBlockValue.Vector(x)];
        float Second(int row) => right is null ? number : right[row];

        if (Comparisons.TryGetValue(operation.Identifier, out var comparison))
        {
            AssertFlags(operation.Identifier, Inputs(left, right), row => comparison(left[row], right![row]), left.Length);
            return;
        }

        var function = VectorNumbers[operation.Identifier];
        var expected = left.Select((value, row) => function(value, Second(row))).ToArray();
        var finite = Enumerable.Range(0, left.Length).Where(row => float.IsFinite(expected[row])).ToArray();
        Assert.Equal(finite.Length == left.Length, operation.Evaluate(Inputs(left, right)).IsValid);
        AssertNumbers(
            operation.Identifier,
            Inputs([.. finite.Select(row => left[row])], right is null ? null : [.. finite.Select(row => right[row])]),
            [.. finite.Select(row => expected[row])]);
    }

    private static void AssertNumbers(string name, MathBlockValue[] inputs, float[] expected)
    {
        var operation = MathBlockCatalog.Standard.Get(name);
        var value = operation.Evaluate(inputs);
        Assert.True(value.IsValid);
        AssertBits(expected, [.. value.AsVector()]);
        var output = new float[expected.Length];
        var contract = MathBlockCudaDeviceModule.GetOperation(operation.Identity);
        Assert.True(contract.EvaluateCoreCLR(inputs, output, MathBlockDomainOptions.Default).IsValid);
        AssertBits(expected, output);
    }

    private static void AssertFlags(string name, MathBlockValue[] inputs, Func<int, bool> function, int count)
    {
        var expected = Enumerable.Range(0, count).Select(function).ToArray();
        var operation = MathBlockCatalog.Standard.Get(name);
        Assert.Equal(expected, operation.Evaluate(inputs).AsBooleanVector().ToArray());
        var output = new float[count];
        var contract = MathBlockCudaDeviceModule.GetOperation(operation.Identity);
        Assert.True(contract.EvaluateCoreCLR(inputs, output, MathBlockDomainOptions.Default).IsValid);
        AssertBits([.. expected.Select(flag => flag ? 1f : 0f)], output);
    }

    private static void AssertBits(float[] expected, float[] actual)
    {
        Assert.Equal(expected.Length, actual.Length);
        for (var row = 0; row < expected.Length; row++)
        {
            if (BitConverter.SingleToInt32Bits(expected[row]) != BitConverter.SingleToInt32Bits(actual[row]))
                Assert.Fail($"Row {row}: expected {expected[row]:R}, actual {actual[row]:R}.");
        }
    }
}
