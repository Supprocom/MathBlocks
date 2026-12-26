using System.Runtime.InteropServices;
using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Contains the tests of the arena plan and the slot headers of the operations whose output is a square matrix of a runtime size, at the sizes the
/// domain options allow: they run <c>PlanCUDA</c> and the header writes without a device.
/// </summary>
public sealed class MathBlockCudaLargeShapePlanTests
{
    private const int MaximumSquareSize = 16_383;

    /// <summary>Gets the operations and sizes: a size that is raised, one above the old header overflow, and the option's maximum.</summary>
    public static TheoryData<string, int> Sizes()
    {
        var data = new TheoryData<string, int>();
        foreach (var identity in new[] { "matrix.identity@1", "state.transition-counts@1" })
            foreach (var size in new[] { 4_097, 8_192, MaximumSquareSize })
                data.Add(identity, size);
        return data;
    }

    /// <summary>
    /// Verifies the plan of an operation whose output is a square matrix of runtime size n x n holds its n * n payload, and its slot header
    /// writes: the header count of a matrix whose shape is only known at run time is its capacity, not the product of two capacities.
    /// </summary>
    [Theory]
    [Trait("Category", "CudaSourceContract")]
    [MemberData(nameof(Sizes))]
    public void ThePlanAndTheSlotHeaderOfASquareMatrixOfRuntimeSizeFitInt(string identity, int size)
    {
        ArgumentException.ThrowIfNullOrEmpty(identity);
        MathBlockValue[] values = identity.StartsWith("matrix.", StringComparison.Ordinal)
            ? [MathBlockValue.Scalar(size)]
            : [MathBlockValue.Vector([0f, 1f, 2f, 1f]), MathBlockValue.Scalar(size)];
        var domain = new MathBlockDomainOptions { MaximumStateCount = size, MaximumMatrixSize = size };

        var plan = MathBlockCudaDeviceModule.GetOperation(identity).PlanCUDA(values, domain, MathBlockCudaDeviceModule.DispatcherBlockSize);

        Assert.Equal((long)size * size, plan.OutputCapacity);
        var payload = MathBlockCudaValueCodec.GetPayloadByteCount(plan.OutputType.Kind, plan.OutputCapacity);
        Assert.True(payload >= checked(size * size * sizeof(float)), $"{identity} {size}: payload {payload}");
        var buffer = Marshal.AllocHGlobal(MathBlockCudaSlotLayout.Size);
        try
        {
            var type = new MathBlockType(plan.OutputType.Kind, plan.OutputType.Unit, plan.OutputRows, plan.OutputColumns);
            MathBlockCudaValueCodec.WriteHeader(buffer, 0, 0ul, 0ul, 0, plan.OutputCapacity, type, valid: false);
        }
        finally
        {
            Marshal.FreeHGlobal(buffer);
        }
    }
}
