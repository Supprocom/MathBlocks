using System.Runtime.InteropServices;
using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Verifies an execution whose result needs more elements than it was planned with throws, and a mathematically invalid result of the same
/// compiled program stays an invalid value. They need a CUDA device.
/// </summary>
public sealed class MathBlockCudaCapacityDeviceTests
{
    private static readonly float[] Series = [1f, 2f, 3f, 4f, 5f, 6f, 7f, 8f];

    /// <summary>Verifies a rolling sum planned with width 2 and executed with width 1.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void CUDARollingSumThatDoesNotFitThrows()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var values = builder.Input("values", MathBlockValue.Vector(Series).Type);
        var width = builder.Input("width", MathBlockType.Scalar());
        var program = builder.Output("result", builder.Apply("sequence.rolling-sum", 1, values, width)).Build();

        AssertThrowsThenInvalid(program, Rolling(Series, 2f), Rolling(Series, 1f), Rolling(Series, 0f), "at least 8 elements and 7 were planned");
    }

    /// <summary>Verifies the same when the rolling sum is an intermediate value: the exception names it.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void CUDAIntermediateRollingSumThatDoesNotFitThrows()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var values = builder.Input("values", MathBlockValue.Vector(Series).Type);
        var width = builder.Input("width", MathBlockType.Scalar());
        var sum = builder.Apply("sequence.rolling-sum", 1, values, width);
        var fill = builder.Constant(MathBlockValue.Scalar(0f));
        var program = builder.Output("result", builder.Apply("elementwise.scalar.natural-logarithm", 1, sum, fill)).Build();

        AssertThrowsThenInvalid(
            program, Rolling(Series, 2f), Rolling(Series, 1f), Rolling(Series, 0f),
            "of operation 'sequence.rolling-sum@1' does not fit its planned capacity: it needs at least 8 elements and 7 were planned");
    }

    /// <summary>
    /// Verifies window forms and row operations planned for 1,000 rows and launched with 2,000 throw, and that a width of 0 or two series of
    /// different lengths at that size stay an invalid value. The window median says what working memory it needs, which grows with the rows up
    /// to one group; the other five need no more than planned and give the message about elements.
    /// </summary>
    [Theory]
    [Trait("Category", "CudaDevice")]
    [InlineData("window.vector.mean")]
    [InlineData("window-valid.vector.mean")]
    [InlineData("window-masked.vector.mean")]
    [InlineData("window.vector.median")]
    [InlineData("elementwise.scalar.divide")]
    [InlineData("elementwise-valid.scalar.divide")]
    public void CUDARowResultThatDoesNotFitThrows(string identifier)
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var prototype = RowInputs(identifier, 1_000, valid: true);
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var nodes = prototype.Select(input => builder.Input(input.Key, OpenShape(input.Value.Type))).ToArray();
        var program = builder.Output("result", builder.Apply(identifier, 1, nodes)).Build();

        AssertThrowsThenInvalid(
            program, prototype, RowInputs(identifier, 2_000, valid: true), RowInputs(identifier, 2_000, valid: false),
            string.Equals(identifier, "window.vector.median", StringComparison.Ordinal) ? "bytes of working memory" : "at least 2000 elements and 1000 were planned");
    }

    /// <summary>
    /// Verifies every operation whose vector result grows with its input throws when it is planned with the sample inputs of its performance
    /// case and launched with every vector and matrix of them twice as long: the message is about the elements or, where the dispatcher finds
    /// too little first, about the working memory. Every window form and elementwise operation is among the operations checked.
    /// </summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void CUDAEveryVectorResultThatDoesNotFitThrows()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var contracts = MathBlockCudaDeviceModule.Operations.ToDictionary(contract => contract.Identity, StringComparer.Ordinal);
        var failures = new List<string>();
        var checkedRowOperations = 0;
        foreach (var operation in MathBlockCatalog.Standard.Operations)
        {
            if (!contracts.TryGetValue(operation.Identity, out var contract))
                continue;
            var sample = operation.PerformanceCase.Inputs.ToArray();
            var samplePlan = contract.PlanCUDA(sample);
            if (samplePlan.OutputType.Kind is not (MathBlockValueKind.Vector or MathBlockValueKind.BooleanVector or MathBlockValueKind.ComplexVector))
                continue;

            var doubled = sample.Select(Doubled).ToArray();
            if (PlanIfAccepted(contract, doubled) is not { } doubledPlan ||
                doubledPlan.OutputCapacity <= samplePlan.OutputCapacity)
            {
                continue;
            }

            var result = operation.Evaluate(doubled);
            if (!result.IsValid ||
                !operation.Evaluate(sample).IsValid ||
                MathBlockCudaValueCodec.GetElementCount(result) <= samplePlan.OutputCapacity)
            {
                continue;
            }

            if (contract.Family is MathBlockCudaOperationFamily.Window or MathBlockCudaOperationFamily.Elementwise)
                checkedRowOperations++;
            var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
            var nodes = sample.Select((input, index) => builder.Input($"input-{index}", input.Type)).ToArray();
            var program = builder.Output("result", builder.Apply(operation.Identifier, operation.Version, nodes)).Build();
            var larger = Named(doubled);
            try
            {
                var output = MathBlockCudaHarness.Run(program, larger, planInputs: Named(sample)).Outputs["result"];
                failures.Add($"{operation.Identity}: no exception, valid {output.IsValid}");
            }
            catch (InvalidOperationException exception) when (
                exception.Message.Contains("does not fit its planned capacity", StringComparison.Ordinal) ||
                exception.Message.Contains("bytes of working memory", StringComparison.Ordinal))
            {
            }
        }

        Assert.Equal(
            MathBlockCudaDeviceModule.Operations.Count(contract =>
                contract.Family is MathBlockCudaOperationFamily.Window or MathBlockCudaOperationFamily.Elementwise),
            checkedRowOperations);
        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures));

        static Dictionary<string, MathBlockValue> Named(MathBlockValue[] inputs) =>
            inputs.Select((input, index) => (Name: $"input-{index}", Input: input))
                .ToDictionary(item => item.Name, item => item.Input, StringComparer.Ordinal);
    }

    /// <summary>
    /// Verifies a node between two others that has too little working memory is the one the exception names, and that the same slots launched
    /// again with inputs that fit give the right result.
    /// </summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void CUDAIntermediateNodeWithTooLittleWorkingMemoryThrows()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var values = builder.Input("values", MathBlockType.Vector());
        var doubled = builder.Apply("vector.add", 1, values, values);
        var sorted = builder.Apply("vector.sort", 1, doubled);
        var program = builder.Output("result", builder.Apply("vector.absolute", 1, sorted)).Build();
        var all = new Dictionary<string, MathBlockValue>(StringComparer.Ordinal) { ["values"] = MathBlockValue.Vector(Series) };
        var half = new Dictionary<string, MathBlockValue>(StringComparer.Ordinal) { ["values"] = MathBlockValue.Vector(Series[..4]) };

        // The sort of 8 values needs 16 units of 8 bytes, and of 4 values half as many.
        var exception = Assert.Throws<InvalidOperationException>(() => MathBlockCudaHarness.Run(program, all, scratchShortBytes: 8));

        Assert.Contains(
            "of operation 'vector.sort@1' does not fit its planned working memory: it needs at least 128 bytes of working memory and 120 were planned",
            exception.Message, StringComparison.Ordinal);
        var relaunched = MathBlockCudaHarness.Run(program, all, scratchShortBytes: 8, relaunchInputs: half).Outputs["result"];
        Assert.True(MathBlockDomainWiringTests.Same(program.Evaluate(half)["result"], relaunched));
    }

    /// <summary>Verifies the result of an operation that follows one with too little working memory throws with the needed amount.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void CUDAResultAfterAnOperationWithTooLittleWorkingMemoryThrows()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var values = builder.Input("values", MathBlockValue.Vector(Series).Type);
        var sorted = builder.Apply("vector.sort", 1, values);
        var program = builder.Output("result", builder.Apply("vector.absolute", 1, sorted)).Build();
        var inputs = new Dictionary<string, MathBlockValue>(StringComparer.Ordinal) { ["values"] = MathBlockValue.Vector(Series) };

        var exception = Assert.Throws<InvalidOperationException>(() => MathBlockCudaHarness.Run(program, inputs, scratchShortBytes: 8));

        var message = Assert.IsType<string>(exception.Data[MathBlockCudaHarness.OutputMessage]);
        Assert.Contains("at least 128 bytes of working memory are needed", message, StringComparison.Ordinal);
        Assert.Contains("An earlier operation may be the one that needs it", message, StringComparison.Ordinal);
    }

    // A vector of twice the length, or a matrix of twice the rows, with the values repeated; every other value as it is.
    private static MathBlockValue Doubled(MathBlockValue value)
    {
        var unit = value.Type.Unit;
        switch (value.Type.Kind)
        {
            case MathBlockValueKind.Vector:
                var numbers = value.AsVector().ToArray();
                return MathBlockValue.Vector([.. numbers, .. numbers], unit);
            case MathBlockValueKind.BooleanVector:
                var flags = value.AsBooleanVector().ToArray();
                return MathBlockValue.BooleanVector([.. flags, .. flags]);
            case MathBlockValueKind.ComplexVector:
                var complex = value.AsComplexVector().ToArray();
                return MathBlockValue.ComplexVector([.. complex, .. complex], unit);
            case MathBlockValueKind.Matrix:
                var matrix = value.AsMatrix();
                var cells = new float[2 * matrix.Rows * matrix.Columns];
                for (var index = 0; index < cells.Length; index++)
                    cells[index] = matrix[index / matrix.Columns % matrix.Rows, index % matrix.Columns];
                return MathBlockValue.Matrix(new MathBlockMatrix(2 * matrix.Rows, matrix.Columns, cells), unit);
            default:
                return value;
        }
    }

    // The inputs of a window form of width 20, or of a row operation on two series; invalid is a width of 0, or series of different lengths.
    private static Dictionary<string, MathBlockValue> RowInputs(string identifier, int rows, bool valid)
    {
        var values = MathBlockValue.Vector(Enumerable.Range(1, rows).Select(row => (float)row).ToArray());
        var fill = MathBlockValue.Scalar(0f);
        var width = MathBlockValue.Scalar(valid ? 20f : 0f);
        var second = MathBlockValue.Vector(Enumerable.Repeat(2f, valid ? rows : rows - 1).ToArray());
        MathBlockValue[] inputs = identifier switch
        {
            "elementwise.scalar.divide" => [values, second, fill],
            "elementwise-valid.scalar.divide" => [values, second],
            "window-valid.vector.mean" => [values, width],
            "window-masked.vector.mean" => [values, MathBlockValue.BooleanVector(Enumerable.Repeat(true, rows).ToArray()), width, fill, fill],
            _ => [values, width, fill]
        };
        return inputs.Select((input, index) => (Name: $"input-{index}", Input: input))
            .ToDictionary(item => item.Name, item => item.Input, StringComparer.Ordinal);
    }

    /// <summary>
    /// Verifies a complex vector with an invalid input is invalid and not reported as too large, when its output slot still holds the count of an
    /// earlier launch whose result did not fit.
    /// </summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void CUDAComplexVectorWithAnInvalidInputIsInvalidAndNotTooLarge()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var real = builder.Input("real", MathBlockType.Vector());
        var imaginary = builder.Input("imaginary", MathBlockType.Vector());
        var program = builder.Output("result", builder.Apply("complex-vector.create", 1, real, imaginary)).Build();
        var planned = new Dictionary<string, MathBlockValue>(StringComparer.Ordinal)
        {
            ["real"] = MathBlockValue.Vector(Series),
            ["imaginary"] = MathBlockValue.Vector(Series)
        };
        var inputs = new Dictionary<string, MathBlockValue>(planned, StringComparer.Ordinal)
        {
            ["imaginary"] = MathBlockValue.Invalid(MathBlockType.Vector(), "No value.")
        };
        var output = program.OutputNodeIndexes["result"];

        var result = MathBlockCudaHarness.Run(
            program,
            inputs,
            planInputs: planned,
            editArena: (host, layout) => Marshal.WriteInt32(
                host,
                (output * MathBlockCudaSlotLayout.Size) + MathBlockCudaSlotLayout.CountOffset,
                layout.Capacities[output] + 1));

        Assert.False(result.Outputs["result"].IsValid);
    }

    /// <summary>Verifies a linspace executed with a larger count than planned.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void CUDALinspaceThatDoesNotFitThrows()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var start = builder.Input("start", MathBlockType.Scalar());
        var end = builder.Input("end", MathBlockType.Scalar());
        var count = builder.Input("count", MathBlockType.Scalar());
        var program = builder.Output("result", builder.Apply("vector.linspace", 1, start, end, count)).Build();

        static Dictionary<string, MathBlockValue> Inputs(float size) => new(StringComparer.Ordinal)
        {
            ["start"] = MathBlockValue.Scalar(0f),
            ["end"] = MathBlockValue.Scalar(1f),
            ["count"] = MathBlockValue.Scalar(size)
        };

        AssertThrowsThenInvalid(program, Inputs(3f), Inputs(5f), Inputs(2.5f), "at least 5 elements and 3 were planned");
    }

    /// <summary>Verifies a repeat executed with a larger count than planned.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void CUDARepeatThatDoesNotFitThrows()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var value = builder.Input("value", MathBlockType.Scalar());
        var count = builder.Input("count", MathBlockType.Scalar());
        var program = builder.Output("result", builder.Apply("vector.repeat", 1, value, count)).Build();

        static Dictionary<string, MathBlockValue> Inputs(float size) => new(StringComparer.Ordinal)
        {
            ["value"] = MathBlockValue.Scalar(2f),
            ["count"] = MathBlockValue.Scalar(size)
        };

        AssertThrowsThenInvalid(program, Inputs(3f), Inputs(5f), Inputs(2.5f), "at least 5 elements and 3 were planned");
    }

    /// <summary>Verifies a slice executed with a larger length than planned.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void CUDASliceThatDoesNotFitThrows()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var values = builder.Input("values", MathBlockValue.Vector(Series).Type);
        var start = builder.Input("start", MathBlockType.Scalar());
        var length = builder.Input("length", MathBlockType.Scalar());
        var program = builder.Output("result", builder.Apply("vector.slice", 1, values, start, length)).Build();

        static Dictionary<string, MathBlockValue> Inputs(float first, float size) => new(StringComparer.Ordinal)
        {
            ["values"] = MathBlockValue.Vector(Series),
            ["start"] = MathBlockValue.Scalar(first),
            ["length"] = MathBlockValue.Scalar(size)
        };

        AssertThrowsThenInvalid(program, Inputs(0f, 3f), Inputs(0f, 5f), Inputs(7f, 3f), "at least 5 elements and 3 were planned");
    }

    /// <summary>Verifies a reshape to a wrong shape with more elements than planned is invalid and does not throw.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void CUDAReshapeToALargerWrongShapeIsInvalid()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var values = builder.Input("values", MathBlockValue.Vector(Series[..6]).Type);
        var rows = builder.Input("rows", MathBlockType.Scalar());
        var columns = builder.Input("columns", MathBlockType.Scalar());
        var program = builder.Output("result", builder.Apply("matrix.reshape", 1, values, rows, columns)).Build();

        static Dictionary<string, MathBlockValue> Inputs(float height, float width) => new(StringComparer.Ordinal)
        {
            ["values"] = MathBlockValue.Vector(Series[..6]),
            ["rows"] = MathBlockValue.Scalar(height),
            ["columns"] = MathBlockValue.Scalar(width)
        };

        AssertInvalidWithoutThrow(program, Inputs(3f, 2f), Inputs(4f, 4f));
    }

    /// <summary>Verifies an identity above the matrix size limit is invalid and does not throw.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void CUDAIdentityAboveTheSizeLimitIsInvalid()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var size = builder.Input("size", MathBlockType.Scalar());
        var program = builder.Output("result", builder.Apply("matrix.identity", 1, size)).Build();

        static Dictionary<string, MathBlockValue> Inputs(float size) => new(StringComparer.Ordinal)
        {
            ["size"] = MathBlockValue.Scalar(size)
        };

        AssertInvalidWithoutThrow(program, Inputs(2f), Inputs(4097f));
    }

    /// <summary>Verifies a product of mismatched matrices whose outer shape is larger than planned is invalid and does not throw.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void CUDAMismatchedLargerProductIsInvalid()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var left = builder.Input("left", MathBlockType.Matrix());
        var right = builder.Input("right", MathBlockType.Matrix());
        var program = builder.Output("result", builder.Apply("matrix.multiply", 1, left, right)).Build();

        static Dictionary<string, MathBlockValue> Inputs(int leftRows, int rightRows) => new(StringComparer.Ordinal)
        {
            ["left"] = MathBlockValue.Matrix(new MathBlockMatrix(leftRows, 6 / leftRows, Series[..6])),
            ["right"] = MathBlockValue.Matrix(new MathBlockMatrix(rightRows, 6 / rightRows, Series[..6]))
        };

        // 6 x 1 times 2 x 3: the columns and rows differ, and 6 x 3 is larger than the planned 2 x 2.
        var prototype = Inputs(2, 3);
        var mismatched = Inputs(6, 2);
        var refusal = Assert.Throws<InvalidOperationException>(() => program.Evaluate(mismatched));
        Assert.Contains("inner matrix dimensions", refusal.Message, StringComparison.Ordinal);

        Assert.False(MathBlockCudaHarness.Run(program, mismatched, planInputs: prototype).Outputs["result"].IsValid);
        Assert.True(MathBlockDomainWiringTests.Same(program.Evaluate(prototype)["result"], MathBlockCudaHarness.Run(program, prototype, planInputs: prototype).Outputs["result"]));
    }

    private static MathBlockType OpenShape(MathBlockType type) => new(type.Kind, type.Unit);

    private static MathBlockCudaOperationPlan? PlanIfAccepted(MathBlockCudaOperationContract contract, MathBlockValue[] inputs)
    {
        try
        {
            return contract.PlanCUDA(inputs);
        }
        catch (InvalidOperationException)
        {
            return null;
        }
    }

    private static void AssertInvalidWithoutThrow(
        MathBlockProgram program,
        Dictionary<string, MathBlockValue> prototype,
        Dictionary<string, MathBlockValue> invalid)
    {
        Assert.False(program.Evaluate(invalid)["result"].IsValid);

        Assert.False(MathBlockCudaHarness.Run(program, invalid, planInputs: prototype).Outputs["result"].IsValid);
        Assert.True(MathBlockDomainWiringTests.Same(program.Evaluate(prototype)["result"], MathBlockCudaHarness.Run(program, prototype, planInputs: prototype).Outputs["result"]));
    }

    private static Dictionary<string, MathBlockValue> Rolling(float[] values, float width) => new(StringComparer.Ordinal)
    {
        ["values"] = MathBlockValue.Vector(values),
        ["width"] = MathBlockValue.Scalar(width)
    };

    // The invalid case runs before and right after the execution that does not fit, on the same planned layout.
    private static void AssertThrowsThenInvalid(
        MathBlockProgram program,
        Dictionary<string, MathBlockValue> prototype,
        Dictionary<string, MathBlockValue> tooLarge,
        Dictionary<string, MathBlockValue> invalid,
        string message)
    {
        Assert.False(program.Evaluate(invalid)["result"].IsValid);
        Assert.False(MathBlockCudaHarness.Run(program, invalid, planInputs: prototype).Outputs["result"].IsValid);

        var exception = Assert.Throws<InvalidOperationException>(() => MathBlockCudaHarness.Run(program, tooLarge, planInputs: prototype));

        Assert.Contains(message, exception.Message, StringComparison.Ordinal);
        Assert.False(MathBlockCudaHarness.Run(program, invalid, planInputs: prototype).Outputs["result"].IsValid);
        Assert.True(MathBlockDomainWiringTests.Same(program.Evaluate(prototype)["result"], MathBlockCudaHarness.Run(program, prototype, planInputs: prototype).Outputs["result"]));
    }
}
