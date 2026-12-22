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

    private static Dictionary<string, MathBlockValue> Rolling(float[] values, float width) => new(StringComparer.Ordinal)
    {
        ["values"] = MathBlockValue.Vector(values),
        ["width"] = MathBlockValue.Scalar(width)
    };

    // The invalid case runs before and right after the execution that does not fit, on the same compiled program.
    private static void AssertThrowsThenInvalid(
        MathBlockProgram program,
        Dictionary<string, MathBlockValue> prototype,
        Dictionary<string, MathBlockValue> tooLarge,
        Dictionary<string, MathBlockValue> invalid,
        string message)
    {
        Assert.False(program.Evaluate(invalid)["result"].IsValid);
        using var compiled = new MathBlocksCUDAWorker().Compile(program, prototype);
        Assert.False(compiled.Execute(invalid)["result"].IsValid);

        var exception = Assert.Throws<InvalidOperationException>(() => compiled.Execute(tooLarge));

        Assert.Contains(message, exception.Message, StringComparison.Ordinal);
        Assert.False(compiled.Execute(invalid)["result"].IsValid);
        Assert.True(MathBlockDomainWiringTests.Same(program.Evaluate(prototype)["result"], compiled.Execute(prototype)["result"]));
    }
}
