using Supprocom.MathBlocks.Cuda;
using static Supprocom.MathBlocks.Tests.MathBlockWindowMaskedTestSupport;
using static Supprocom.MathBlocks.Tests.MathBlockWindowTestSupport;

namespace Supprocom.MathBlocks.Tests;

/// <summary>The same series on the device: the bits of CoreCLR.</summary>
[Trait("Category", "CudaDevice")]
[Trait("Category", "WindowOrderCuda")]
[Collection("CudaCard")]
public sealed class MathBlockWindowLevelJumpCudaTests
{
    /// <summary>Checks that the device gives the CoreCLR bits of the forms and the masked forms.</summary>
    /// <param name="width">The window width.</param>
    [Theory]
    [InlineData(89)]
    [InlineData(1_025)]
    public void DeviceRowsHaveTheCoreClrBits(int width)
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var worker = new MathBlocksCUDAWorker();
        var count = width + 20_000;
        var presence = MathBlockWindowLevelJumpData.Presence(count);
        for (var kind = 0; kind < MathBlockWindowLevelJumpData.Kinds; kind++)
        {
            var series = MathBlockWindowLevelJumpData.Series(kind, count);
            foreach (var source in MathBlockWindowLevelJumpData.Sources)
            {
                var parameters = MathBlockWindowLevelJumpData.Parameters(source, series);
                Compare(worker, Form(source),
                    [.. parameters, MathBlockValue.Scalar(width), MathBlockValue.Scalar(MathBlockWindowLevelJumpData.Fill)],
                    $"{source} w={width} series {kind}");
                Compare(worker, MaskedForm(source),
                    MaskedInputs(source, parameters, presence, width, width - 1, MathBlockWindowLevelJumpData.Fill, true),
                    $"masked {source} w={width} series {kind}");
            }
        }
    }

    private static void Compare(MathBlocksCUDAWorker worker, MathBlockOperation operation, MathBlockValue[] inputs, string name)
    {
        var expected = operation.Evaluate(inputs).AsVector().Select(BitConverter.SingleToInt32Bits);
        var named = inputs.Select((input, index) => (Name: $"input-{index}", Value: input))
            .ToDictionary(item => item.Name, item => item.Value, StringComparer.Ordinal);
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var nodes = inputs.Select((input, index) => builder.Input($"input-{index}", input.Type)).ToArray();
        var program = builder.Output("result", builder.Apply(operation.Identifier, operation.Version, nodes)).Build();
        using var compiled = worker.Compile(program, named);
        var actual = compiled.Execute(named)["result"].AsVector().Select(BitConverter.SingleToInt32Bits);
        Assert.True(expected.SequenceEqual(actual), $"{name}: different rows");
    }
}
