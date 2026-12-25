using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests.Proof;

/// <summary>
/// <c>complex-matrix.pick@1</c> takes two complex vectors of the same length. When they differ, as when one is empty (the planner treats a length of 0 as unknown, so it accepts the pair),
/// the result is invalid on CoreCLR and on CUDA, and CUDA must not read the shorter vector beyond its own count: the device reads the empty vector's payload pointer, which is null.
/// </summary>
[Collection("CudaCard")]
public sealed class ComplexMatrixPickCountTests
{
    /// <summary>The first vector longer than the empty second one, and the first one empty with a second that is not: both give an invalid result on CUDA, as on CoreCLR, and the launch survives.</summary>
    [Theory]
    [Trait("Category", "CudaDevice")]
    [InlineData(1, 0)]
    [InlineData(3, 0)]
    [InlineData(0, 1)]
    [InlineData(0, 3)]
    public void CUDAGivesAnInvalidResultAndReadsNothingBeyondTheShorterVector(int firstCount, int secondCount)
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var inputs = new Dictionary<string, MathBlockValue>(StringComparer.Ordinal)
        {
            ["first"] = MathBlockValue.ComplexVector(Enumerable.Repeat(new Complex(0f, 0f), firstCount)),
            ["second"] = MathBlockValue.ComplexVector(Enumerable.Repeat(new Complex(0.5f, 0f), secondCount))
        };
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var first = builder.Input("first", inputs["first"].Type);
        var second = builder.Input("second", inputs["second"].Type);
        _ = builder.Output("result", builder.Apply("complex-matrix.pick", 1, first, second));
        var program = builder.Build();

        var expected = MathBlockCudaDeviceModule.GetOperation("complex-matrix.pick@1").EvaluateCoreCLR(inputs["first"], inputs["second"]);
        using var compiled = new MathBlocksCUDAWorker().Compile(program, inputs);
        compiled.UploadInputs(inputs);
        compiled.ExecuteResident();
        var actual = compiled.ReadOutputs()["result"];

        Assert.False(expected.IsValid);
        Assert.False(actual.IsValid);
    }
}
