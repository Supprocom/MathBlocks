using System.Reflection;
using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies without a device which vector operations run their rows on a grid, and the grid of a launch.</summary>
public sealed class MathBlockVectorSplitPlanTests
{
    private static readonly Type Catalog = typeof(MathBlockCudaDeviceModule).Assembly
        .GetType("Supprocom.MathBlocks.Cuda.VectorCudaBlockCatalog", throwOnError: true)!;

    // The vector operations that combine rows in an order, read other rows or write one value: they stay on one block.
    private static readonly int[] OneBlockOpcodes =
    [
        4, 5, 7, 8, 10, 14, 16, 17, 18, 19, 22, 23, 24, 25, 30, 34, 35, 43, 46, 48, 49, 56
    ];

    private static T Call<T>(string name, params object[] arguments) =>
        (T)Catalog.GetMethod(name, BindingFlags.Static | BindingFlags.NonPublic | BindingFlags.Public)!.Invoke(null, arguments)!;

    /// <summary>Verifies no operation that combines rows in an order is split, and every other numbered vector operation is.</summary>
    [Fact]
    public void OrderDependentVectorOperationsStayOnOneBlock()
    {
        foreach (var opcode in OneBlockOpcodes)
            Assert.False(Call<bool>("IsRowParallel", opcode), $"opcode {opcode}");
        for (var opcode = 0; opcode <= 57; opcode++)
            if (!OneBlockOpcodes.Contains(opcode))
                Assert.True(Call<bool>("IsRowParallel", opcode), $"opcode {opcode}");
        Assert.False(Call<bool>("IsRowParallel", 58));
        Assert.False(Call<bool>("IsRowParallel", -1));
    }

    /// <summary>Verifies only the count of true rows needs a tail node.</summary>
    [Fact]
    public void OnlyTheTrueCountHasATail()
    {
        for (var opcode = 0; opcode <= 57; opcode++)
            Assert.Equal(opcode == 55, Call<bool>("HasTail", opcode));
    }

    /// <summary>Verifies the grid is sized from the rows: 4x the rows gives 4x the blocks, clamped at the maximum.</summary>
    [Fact]
    public void TheGridFollowsTheRowCount()
    {
        Assert.Equal(2048, Call<int>("GridX", 262_144, 128, 65_535));
        Assert.Equal(8192, Call<int>("GridX", 1_048_576, 128, 65_535));
        Assert.Equal(2, Call<int>("GridX", 129, 128, 65_535));
        Assert.Equal(1, Call<int>("GridX", 128, 128, 65_535));
        Assert.Equal(65_535, Call<int>("GridX", 100_000_000, 128, 65_535));
    }

    /// <summary>Verifies a vector of one block or less stays one node.</summary>
    [Fact]
    public void ShortVectorsStayOneNode()
    {
        Assert.False(Call<bool>("IsSplit", 2, 128, 128));
        Assert.True(Call<bool>("IsSplit", 2, 129, 128));
        Assert.False(Call<bool>("IsSplit", 8, 1_000_000, 128));
    }

    /// <summary>Verifies the device source has the split kernel and the one phase function behind the public dispatch.</summary>
    [Fact]
    public void TheDeviceSourceHasTheSplitKernel()
    {
        var source = MathBlockCudaDeviceModule.Source;
        Assert.Contains("__global__ void mathblocks_vector_split(", source, StringComparison.Ordinal);
        Assert.Contains("__device__ void mathblocks_vector_phase(", source, StringComparison.Ordinal);
        Assert.Contains("__device__ void mathblocks_vector_dispatch(", source, StringComparison.Ordinal);
    }
}
