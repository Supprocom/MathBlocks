using System.Collections.Concurrent;
using System.Reflection;
using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Contains the tests of the fused expression under domain options: CoreCLR without a device, and the CUDA kernel against it on the device.</summary>
[Collection("CudaCard")]
public sealed class MathBlockFusedDomainTests
{
    private const string Form = "elementwise.special.regularized-incomplete-beta@1";
    private const string Sibling = "elementwise-valid.special.regularized-incomplete-beta@1";
    private const int Rows = 5;
    private const BindingFlags Statics = BindingFlags.Static | BindingFlags.Public | BindingFlags.NonPublic;

    private static readonly Assembly Product = typeof(MathBlocksCUDAWorker).Assembly;
    private static readonly Type Native = Product.GetType("Supprocom.MathBlocks.Cuda.MathBlocksCudaNative", throwOnError: true)!;
    private static readonly Type Runner = Product.GetType("Supprocom.MathBlocks.Cuda.MathBlockFusedCudaRunner", throwOnError: true)!;
    private static readonly Type ElementLayout = Product.GetType("Supprocom.MathBlocks.MathBlockElementLayout", throwOnError: true)!;
    private static readonly object DefaultLayout = ElementLayout.GetMethod("For", Statics)!.Invoke(null, [InternalPrecisionReflection.SinglePrecision])!;
    private static readonly Lazy<Dictionary<string, byte[]>> CompiledOptionBinaries = new(CompileAllOptionBinaries, LazyThreadSafetyMode.ExecutionAndPublication);

    internal static (MathBlockFusedExpression Expression, Dictionary<string, MathBlockValue> Inputs) BetaExpression()
    {
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var x = builder.Input("x", MathBlockType.Vector(length: Rows));
        var left = builder.Input("left", MathBlockType.Scalar());
        var right = builder.Input("right", MathBlockType.Scalar());
        var fill = builder.Input("fill", MathBlockType.Scalar());
        var program = builder
            .Output("values", builder.Apply("elementwise.special.regularized-incomplete-beta", 1, x, left, right, fill))
            .Output("valid", builder.Apply("elementwise-valid.special.regularized-incomplete-beta", 1, x, left, right))
            .Build();
        var inputs = new Dictionary<string, MathBlockValue>(StringComparer.Ordinal)
        {
            ["x"] = MathBlockValue.Vector(Enumerable.Repeat(0.5f, Rows)),
            ["left"] = MathBlockValue.Scalar(1e6f),
            ["right"] = MathBlockValue.Scalar(1e6f),
            ["fill"] = MathBlockValue.Scalar(-1f)
        };
        return (MathBlockFusedExpression.Create(program), inputs);
    }

    /// <summary>Gets the option sets: the defaults, a policy, and an iteration count that converges.</summary>
    public static TheoryData<string> OptionSets => ["defaults", "invalid", "converging", "tolerance"];

    internal static MathBlockDomainOptions Options(string name) => name switch
    {
        "invalid" => new() { IncompleteBetaNonConvergence = MathBlockNonConvergencePolicy.Invalid },
        "converging" => new() { IncompleteBetaMaximumIterations = 513 },
        "tolerance" => new() { IncompleteBetaTolerance = 1f },
        _ => MathBlockDomainOptions.Default
    };

    /// <summary>Verifies the CoreCLR fused evaluation applies the domain options to its elementwise rows and counts the non-converged rows by identity.</summary>
    [Fact]
    public void TheFusedCoreCLREvaluationAppliesTheDomainOptions()
    {
        var (expression, inputs) = BetaExpression();

        var defaults = expression.EvaluateCoreCLR(inputs);
        var invalid = expression.EvaluateCoreCLR(inputs, null, Options("invalid"), MathBlocksCudaOptions.Default);
        var converging = expression.EvaluateCoreCLR(inputs, null, Options("converging"), MathBlocksCudaOptions.Default);

        Assert.Equal((long)Rows, defaults.NonConvergedEvaluations[Form]);
        Assert.Equal((long)Rows, defaults.NonConvergedEvaluations[Sibling]);
        Assert.All(defaults.Outputs["valid"].AsBooleanVector().ToArray(), flag => Assert.True(flag));
        Assert.Equal((long)Rows, invalid.NonConvergedEvaluations[Form]);
        Assert.All(invalid.Outputs["valid"].AsBooleanVector().ToArray(), flag => Assert.False(flag));
        Assert.Equal(Enumerable.Repeat(-1f, Rows), invalid.Outputs["values"].AsVector().ToArray());
        Assert.Empty(converging.NonConvergedEvaluations);
        Assert.All(converging.Outputs["valid"].AsBooleanVector().ToArray(), flag => Assert.True(flag));
        Assert.Throws<ArgumentOutOfRangeException>(() => expression.EvaluateCoreCLR(inputs, null, new MathBlockDomainOptions { IncompleteBetaMaximumIterations = 0 }, MathBlocksCudaOptions.Default));
    }

    /// <summary>Verifies the fused CUDA kernel, built with the domain options, gives the CoreCLR outputs and counts under each option set.</summary>
    [Theory]
    [Trait("Category", "CudaDevice")]
    [Trait("Category", "LaunchOptions")]
    [MemberData(nameof(OptionSets))]
    public void CUDAFusedKernelEqualsCoreCLRUnderTheDomainOptions(string optionSet)
    {
        ArgumentException.ThrowIfNullOrEmpty(optionSet);
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var (expression, inputs) = BetaExpression();
        var domain = Options(optionSet);

        var reference = expression.EvaluateCoreCLR(inputs, null, domain, MathBlocksCudaOptions.Default);
        var result = RunCompiledDomainCase(optionSet, expression, inputs);

        Assert.Equal(reference.InvalidMask, result.InvalidMask);
        Assert.Equal(reference.NonConvergedEvaluations, result.NonConvergedEvaluations);
        foreach (var (name, value) in reference.Outputs)
            Assert.True(MathBlockDomainWiringTests.Same(value, result.Outputs[name]), $"{name} under {optionSet}");
    }

    private static Dictionary<string, byte[]> CompileAllOptionBinaries()
    {
        var (expression, _) = BetaExpression();
        string[] names = ["defaults", "invalid", "converging", "tolerance"];
        var compiled = new ConcurrentDictionary<string, byte[]>(StringComparer.Ordinal);
        MathBlockCudaTestPtx.PrepareTarget();
        _ = Parallel.ForEach(
            names,
            new ParallelOptions { MaxDegreeOfParallelism = Math.Max(1, Environment.ProcessorCount) },
            name => compiled[name] = MathBlockCudaTestPtx.Compile(expression.CudaSource, $"mathblocks-fused-domain-{name}.cu", Options(name), pruneToElementwiseFused: true));
        return new Dictionary<string, byte[]>(compiled, StringComparer.Ordinal);
    }

    private static MathBlockFusedResult RunCompiledDomainCase(
        string optionSet,
        MathBlockFusedExpression expression,
        Dictionary<string, MathBlockValue> inputs)
    {
        var binary = CompiledOptionBinaries.Value[optionSet];
        _ = Invoke(Native.GetMethod("EnsureContext", Statics)!, [0]);
        object?[] loadArgs = [IntPtr.Zero, binary];
        Assert.Equal(0, (int)Invoke(Native.GetMethod("cuModuleLoadData", Statics)!, loadArgs)!);
        var module = (IntPtr)loadArgs[0]!;
        try
        {
            object?[] globalArgs = [0UL, UIntPtr.Zero, module, MathBlockCudaDeviceModule.NonConvergenceCountsSymbol];
            Assert.Equal(0, (int)Invoke(Native.GetMethod("cuModuleGetGlobal", Statics)!, globalArgs)!);
            var counters = ((ulong)globalArgs[0]!, checked((int)(UIntPtr)globalArgs[1]!));
            object?[] runArgs = [module, expression, inputs, null, MathBlocksCudaOptions.Default, DefaultLayout, counters, 0f];
            return (MathBlockFusedResult)Invoke(Runner.GetMethod("RunCase", Statics)!, runArgs)!;
        }
        finally
        {
            _ = Invoke(Native.GetMethod("cuModuleUnload", Statics)!, [module]);
        }
    }

    private static object? Invoke(MethodInfo method, object?[] arguments)
    {
        try
        {
            return method.Invoke(null, arguments);
        }
        catch (TargetInvocationException exception) when (exception.InnerException is not null)
        {
            throw exception.InnerException;
        }
    }
}
