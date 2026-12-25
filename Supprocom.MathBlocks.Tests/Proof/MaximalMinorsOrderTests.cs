using System.Globalization;
using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests.Proof;

/// <summary>
/// <c>matrix.maximal-minors@1</c> lists the minors in the order of the column sets: CoreCLR enumerates them lexicographically (columns 0 1, 0 2, 0 3, 1 2, ...), and CUDA must give the same
/// list element for element. From four columns with two or more rows the orders of an increasing column mask and of a lexicographic enumeration differ.
/// </summary>
[Collection("CudaCard")]
public sealed class MaximalMinorsOrderTests
{
    private const int MaximumColumns = 10;

    /// <summary>Every shape with at most ten columns (rows from 1 up to the columns) gives the same minors in the same order on CUDA as on CoreCLR, bit for bit.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void CUDAListsTheMaximalMinorsInTheOrderOfCoreCLR()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var inputs = new Dictionary<string, MathBlockValue>(StringComparer.Ordinal);
        for (var rows = 1; rows <= MaximumColumns; rows++)
        {
            for (var columns = rows; columns <= MaximumColumns; columns++)
            {
                var name = string.Create(CultureInfo.InvariantCulture, $"m{rows}x{columns}");
                var value = MathBlockValue.Matrix(CreateMatrix(rows, columns));
                inputs.Add(name, value);
                var input = builder.Input(name, value.Type);
                _ = builder.Output(name + "-minors", builder.Apply("matrix.maximal-minors", 1, input));
            }
        }

        var program = builder.Build();
        using var compiled = new MathBlocksCUDAWorker().Compile(program, inputs);
        compiled.UploadInputs(inputs);
        compiled.ExecuteResident();
        var outputs = compiled.ReadOutputs();

        var contract = MathBlockCudaDeviceModule.GetOperation("matrix.maximal-minors@1");
        var failures = new List<string>();
        foreach (var item in inputs)
        {
            var expected = contract.EvaluateCoreCLR(item.Value);
            var actual = outputs[item.Key + "-minors"];
            if (!Same(expected, actual))
                failures.Add($"{item.Key}: CoreCLR {Describe(expected)}; CUDA {Describe(actual)}");
        }

        Assert.True(failures.Count == 0, $"{failures.Count} of {inputs.Count} shapes differ:{Environment.NewLine}{string.Join(Environment.NewLine, failures.Take(8))}");
    }

    // Small integers from a fixed formula, so that the minors differ from each other and the order shows.
    private static MathBlockMatrix CreateMatrix(int rows, int columns)
    {
        var values = new float[rows * columns];
        for (var row = 0; row < rows; row++)
        {
            for (var column = 0; column < columns; column++)
                values[(row * columns) + column] = ((((row * 5) + (column * 3) + (row * column * 2)) % 7) - 3) + (row == column ? 4 : 0);
        }

        return new MathBlockMatrix(rows, columns, values);
    }

    private static bool Same(MathBlockValue expected, MathBlockValue actual)
    {
        if (expected.IsValid != actual.IsValid)
            return false;
        if (!expected.IsValid)
            return true;
        var left = expected.AsVector().ToArray();
        var right = actual.AsVector().ToArray();
        return left.Length == right.Length &&
               left.Select(BitConverter.SingleToInt32Bits).SequenceEqual(right.Select(BitConverter.SingleToInt32Bits));
    }

    private static string Describe(MathBlockValue value) =>
        value.IsValid
            ? "[" + string.Join(',', value.AsVector().ToArray().Select(item => item.ToString("R", CultureInfo.InvariantCulture))) + "]"
            : "invalid";
}
