using System.Reflection;
using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Owns what the fused-expression device tests share: the cases, and one loaded module per contraction setting that holds the fused source
/// of all of them. Each case runs through the case runner of MathBlockFusedCudaRunner, and the modules are unloaded when the class ends.
/// </summary>
public sealed class MathBlockFusedCudaModuleFixture : IDisposable
{
    private const BindingFlags Statics = BindingFlags.Static | BindingFlags.Public | BindingFlags.NonPublic;

    private static readonly Assembly Product = typeof(MathBlocksCUDAWorker).Assembly;

    private static readonly Type Native = Product.GetType("Supprocom.MathBlocks.Cuda.MathBlocksCudaNative", throwOnError: true)!;

    private static readonly Type Validator = Product.GetType("Supprocom.MathBlocks.Cuda.MathBlocksCudaOptionsValidator", throwOnError: true)!;

    private static readonly Type Runner = Product.GetType("Supprocom.MathBlocks.Cuda.MathBlockFusedCudaRunner", throwOnError: true)!;

    private static readonly Type ElementLayout = Product.GetType("Supprocom.MathBlocks.Cuda.MathBlockElementLayout", throwOnError: true)!;

    private static readonly object DefaultLayout = Call(ElementLayout, "For", [MathBlockPrecision.Single])!;

    private readonly Lazy<(string Name, MathBlockFusedExpression Expression, Dictionary<string, MathBlockValue> Inputs,
        Dictionary<string, MathBlockValue>? Validity)[]> cases = new(MathBlockFusedExpressionCudaTests.CreateCases);

    private readonly Lazy<((string Name, MathBlockFusedExpression Expression, Dictionary<string, MathBlockValue> Inputs,
        Dictionary<string, MathBlockValue>? Validity)[] Cases, int Expected)> elementwise = new(static () =>
        {
            var created = MathBlockFusedExpressionCudaTests.CreateElementwiseCases(out var expected);
            return (created, expected);
        });

    private readonly Dictionary<bool, (IntPtr Module, (ulong Pointer, int Bytes) Counters, bool Owned)> modules = [];

    internal (string Name, MathBlockFusedExpression Expression, Dictionary<string, MathBlockValue> Inputs,
        Dictionary<string, MathBlockValue>? Validity)[] Cases => cases.Value;

    internal ((string Name, MathBlockFusedExpression Expression, Dictionary<string, MathBlockValue> Inputs,
        Dictionary<string, MathBlockValue>? Validity)[] Cases, int Expected) Elementwise => elementwise.Value;

    // What MathBlockFusedCudaRunner.RunWithOptions does, with the module of the contraction setting compiled and loaded once.
    internal MathBlockFusedResult[] Run(
        bool fusedMultiplyAdd,
        MathBlockFusedExpression[] expressions,
        IReadOnlyDictionary<string, MathBlockValue>[] inputs,
        IReadOnlyDictionary<string, MathBlockValue>?[] validity,
        MathBlocksCudaOptions options)
    {
        _ = Call(Validator, "ValidateRanges", [options]);
        var limits = Call(Native, "GetDeviceLimits", [options.DeviceOrdinal]);
        _ = Call(Validator, "ValidateDevice", [options, limits]);
        _ = Call(Native, "EnsureContext", [options.DeviceOrdinal]);
        var (module, counters, _) = Load(fusedMultiplyAdd);
        var run = Runner.GetMethod("RunCase", Statics)!;
        var results = new MathBlockFusedResult[expressions.Length];
        for (var index = 0; index < results.Length; index++)
        {
            object?[] arguments = [module, expressions[index], inputs[index], validity[index], options, DefaultLayout, counters, 0f];
            results[index] = (MathBlockFusedResult)Invoke(run, arguments)!;
        }

        return results;
    }

    /// <inheritdoc />
    public void Dispose()
    {
        if (modules.Count == 0)
            return;
        _ = Call(Native, "EnsureContext", [0]);
        foreach (var (module, _, owned) in modules.Values)
            if (owned)
                _ = Call(Native, "cuModuleUnload", [module]);
        modules.Clear();
    }

    private (IntPtr Module, (ulong Pointer, int Bytes) Counters, bool Owned) Load(bool fusedMultiplyAdd)
    {
        if (modules.TryGetValue(fusedMultiplyAdd, out var loaded))
            return loaded;
        IntPtr module;
        bool owned;
        if (!fusedMultiplyAdd)
        {
            module = MathBlockCudaSharedTestModule.DefaultModule;
            owned = false;
        }
        else
        {
            var source = string.Concat(Cases.Concat(Elementwise.Cases)
                .Select(item => item.Expression)
                .DistinctBy(expression => expression.Fingerprint, StringComparer.Ordinal)
                .Select(expression => expression.CudaSource + "\n"));
            var compile = Native.GetMethod("CompilePtx", Statics, [typeof(string), typeof(string), typeof(bool), typeof(int)])!;
            var ptx = (byte[])Invoke(compile, [MathBlockCudaDeviceModule.ComposeSource(source, MathBlockDomainOptions.Default), "mathblocks-fused.cu", fusedMultiplyAdd, 0])!;
            object?[] load = [IntPtr.Zero, ptx];
            Check(Call(Native, "cuModuleLoadData", load), "cuModuleLoadData");
            module = (IntPtr)load[0]!;
            owned = true;
        }

        object?[] global = [0UL, UIntPtr.Zero, module, MathBlockCudaDeviceModule.NonConvergenceCountsSymbol];
        Check(Call(Native, "cuModuleGetGlobal", global), "cuModuleGetGlobal(mathblocks_nonconvergence_counts)");
        loaded = (module, ((ulong)global[0]!, checked((int)(UIntPtr)global[1]!)), owned);
        modules.Add(fusedMultiplyAdd, loaded);
        return loaded;
    }

    private static void Check(object? result, string operation) =>
        Assert.True((int)result! == 0, $"{operation} failed with CUDA result {result}.");

    private static object? Call(Type type, string name, object?[] arguments) => Invoke(type.GetMethod(name, Statics)!, arguments);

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
