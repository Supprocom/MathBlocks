using System.Reflection;
using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies the CUDA plan where a size is zero, without a CUDA device: CoreCLR gives a valid result, so planning succeeds.</summary>
public sealed class MathBlockCudaEmptySizePlanTests
{
    private static readonly MethodInfo PlanArena = typeof(MathBlockCudaDeviceModule).Assembly
        .GetType("Supprocom.MathBlocks.Cuda.MathBlocksCUDAProgram", throwOnError: true)!
        .GetMethod("PlanArena", BindingFlags.Static | BindingFlags.NonPublic)!;

    /// <summary>Verifies a slice and a concatenation of empty vectors, and an operation that takes an empty slice, are planned.</summary>
    [Fact]
    public void CUDAPlanAcceptsEmptyVectorsThroughSliceAndConcatenate()
    {
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var values = builder.Input("values", MathBlockType.Vector());
        var zero = builder.Input("zero", MathBlockType.Scalar());
        var slice = builder.Apply("vector.slice", 1, values, zero, zero);
        var joined = builder.Apply("vector.concatenate", 1, slice, values);
        var program = builder
            .Output("slice", slice)
            .Output("joined", joined)
            .Output("sorted", builder.Apply("vector.sort", 1, slice))
            .Build();
        var inputs = new Dictionary<string, MathBlockValue>(StringComparer.Ordinal)
        {
            ["values"] = MathBlockValue.Vector([]),
            ["zero"] = MathBlockValue.Scalar(0f)
        };

        Assert.All(program.Evaluate(inputs).Values, value => Assert.True(value.IsValid));
        PlanArena.Invoke(null, [program, inputs]);
    }

    /// <summary>Verifies an operation that needs working memory by rows is planned for an empty matrix.</summary>
    [Fact]
    public void CUDAPlanAcceptsAnEmptyMatrix()
    {
        var empty = MathBlockValue.Matrix(MathBlockLinearAlgebra.OuterProduct([], []));
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var matrix = builder.Input("matrix", empty.Type);
        var program = builder
            .Output("eigenvalues", builder.Apply("matrix.symmetric-eigenvalues", 1, matrix))
            .Build();
        var inputs = new Dictionary<string, MathBlockValue>(StringComparer.Ordinal) { ["matrix"] = empty };

        Assert.All(program.Evaluate(inputs).Values, value => Assert.True(value.IsValid));
        PlanArena.Invoke(null, [program, inputs]);
    }
}
