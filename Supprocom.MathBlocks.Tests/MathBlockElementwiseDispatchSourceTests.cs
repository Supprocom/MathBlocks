using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies without a device that the generated elementwise dispatcher derives the argument kinds from the input slots.</summary>
public sealed class MathBlockElementwiseDispatchSourceTests
{
    /// <summary>Verifies the device source takes the argument kinds from the input slots' columns, and no longer from the count or from mask bits of the opcode.</summary>
    [Fact]
    public void ElementwiseDispatcherTakesTheArgumentKindsFromTheColumnsOfTheInputSlots()
    {
        var source = MathBlockCudaDeviceModule.Source;
        var start = source.IndexOf("mathblocks_elementwise_run(", StringComparison.Ordinal);
        Assert.True(start >= 0, "The elementwise run function is missing.");
        var body = source[start..];
        var end = body.IndexOf("mathblocks_elementwise_publish(output, valid", StringComparison.Ordinal);
        Assert.True(end > 0, "The publish call is missing.");
        body = body[..end];

        Assert.Contains("mathblocks_elementwise_decode(opcode,", body, StringComparison.Ordinal);
        Assert.Contains("columns", body, StringComparison.Ordinal);
        Assert.DoesNotContain("passed_mask", body, StringComparison.Ordinal);
        Assert.DoesNotContain("derived_mask", body, StringComparison.Ordinal);
    }

    /// <summary>Verifies the public elementwise opcodes carry no mask bits, so a consumer dispatches them with the base opcode.</summary>
    [Fact]
    public void PublicElementwiseOpcodesAreBaseOpcodes()
    {
        var elementwise = MathBlockCudaDeviceModule.Operations.Where(contract => contract.Family == MathBlockCudaOperationFamily.Elementwise).ToArray();
        Assert.Equal(106, elementwise.Length);
        Assert.All(elementwise, contract => Assert.InRange(contract.Opcode, 0, 127));
    }
}
