using System.Collections.ObjectModel;
using System.Runtime.InteropServices;
using Supprocom.MathBlocks.Cuda;
using static Supprocom.MathBlocks.Tests.MathBlockFusedTestSupport;
using Driver = Supprocom.MathBlocks.Tests.MathBlockCudaWorkerTestsBaseOpcodeDispatch.CudaDriver;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Runs fused-expression kernels as a customer does: <c>MathBlockFusedExpression.CudaSource</c> compiled after the device module, one launch of the
/// expression's kernel over all rows, and <c>MathBlockFusedExpression.CreateCudaResult</c>. Invalid inputs and invalid validity inputs are passed
/// as zero-filled buffers.
/// </summary>
internal static class MathBlockCudaFusedHarness
{
    internal const int DefaultBlockSize = 256;

    internal const int DefaultMaximumBlocks = 4_096;

    // The invalid mask is one 64-bit word, and the fused kernel takes seven parameters.
    private const int InvalidMaskWords = 1, KernelParameterCount = 7;

    /// <summary>Runs each case. Needs a device.</summary>
    /// <remarks>A <paramref name="blockSize"/> of 0 launches each kernel with the largest block it takes on this device.</remarks>
    internal static ReflectedFusedResult[] Run(
        string consumerSource,
        bool fusedMultiplyAdd,
        ReflectedFusedExpression[] expressions,
        IReadOnlyDictionary<string, MathBlockValue>[] inputs,
        IReadOnlyDictionary<string, MathBlockValue>?[] validity,
        MathBlockDomainOptions? domainOptions = null,
        int blockSize = DefaultBlockSize,
        int maximumBlocks = DefaultMaximumBlocks)
    {
        var domain = domainOptions ?? MathBlockDomainOptions.Default;
        Driver.Initialize();
        var ptx = MathBlockCudaTestPtx.CompileSource(
            MathBlockCudaDeviceModule.ComposeSource(consumerSource, domain),
            "mathblocks-fused.cu",
            MathBlockCudaTestPtx.Architecture,
            fusedMultiplyAdd);
        Driver.Require(Driver.cuModuleLoadData(out var module, ptx), "cuModuleLoadData");
        try
        {
            Driver.Require(
                Driver.cuModuleGetGlobal(out var counts, out var countBytes, module, MathBlockCudaDeviceModule.NonConvergenceCountsSymbol),
                "cuModuleGetGlobal");
            var results = new ReflectedFusedResult[expressions.Length];
            for (var index = 0; index < results.Length; index++)
            {
                results[index] = RunCase(
                    module, expressions[index], inputs[index], validity[index], domain, (counts, checked((int)countBytes)), blockSize, maximumBlocks);
            }
            return results;
        }
        finally
        {
            _ = Driver.cuModuleUnload(module);
        }
    }

    private static ReflectedFusedResult RunCase(
        IntPtr module,
        ReflectedFusedExpression expression,
        IReadOnlyDictionary<string, MathBlockValue> inputs,
        IReadOnlyDictionary<string, MathBlockValue>? validity,
        MathBlockDomainOptions domain,
        (ulong Pointer, int Bytes) counters,
        int blockSize,
        int maximumBlocks)
    {
        var precision = InternalPrecisionReflection.GetPrecision(domain);
        var elementBytes = InternalPrecisionReflection.GetElementwiseValueElementBytes(precision);
        var validityBytes = InternalPrecisionReflection.GetElementwiseValidityElementBytes(precision);
        Driver.Require(Driver.cuModuleGetFunction(out var function, module, expression.CudaKernelName), "cuModuleGetFunction");
        // CU_FUNC_ATTRIBUTE_MAX_THREADS_PER_BLOCK is 0.
        if (blockSize == 0)
            Driver.Require(Driver.cuFuncGetAttribute(out blockSize, 0, function), "cuFuncGetAttribute");
        var program = expression.Program;
        var rows = 0;
        foreach (var name in expression.VectorInputNames)
        {
            if (inputs[name] is { IsValid: true } value)
                rows = value.Type.Kind == MathBlockValueKind.Vector ? value.AsVector().Count : value.AsBooleanVector().Count;
        }

        using var allocations = new Allocations();
        var inputPointers = new ulong[Math.Max(1, expression.VectorInputNames.Count)];
        var validityPointers = new ulong[inputPointers.Length];
        for (var ordinal = 0; ordinal < expression.VectorInputNames.Count; ordinal++)
        {
            var name = expression.VectorInputNames[ordinal];
            var value = inputs[name];
            inputPointers[ordinal] = program.Inputs[name].Kind == MathBlockValueKind.Vector
                ? allocations.Upload(value.IsValid ? value.AsVector().ToArray() : new float[rows])
                : allocations.Upload(ToFlags(value, rows));
            if (validity is not null && validity.TryGetValue(name, out var rowValidity))
                validityPointers[ordinal] = allocations.Upload(ToFlags(rowValidity, rows));
        }

        var scalars = new float[Math.Max(1, expression.ScalarInputNames.Count)];
        for (var ordinal = 0; ordinal < expression.ScalarInputNames.Count; ordinal++)
        {
            if (inputs[expression.ScalarInputNames[ordinal]] is { IsValid: true } scalar)
                scalars[ordinal] = scalar.AsScalar();
        }

        var outputCount = expression.OutputNames.Count;
        var outputPointers = new ulong[outputCount];
        var outputValidityPointers = new ulong[outputCount];
        for (var index = 0; index < outputCount; index++)
        {
            var isNumber = program.Outputs[expression.OutputNames[index]].Kind == MathBlockValueKind.Vector;
            outputPointers[index] = allocations.Allocate(checked(rows * (isNumber ? elementBytes : validityBytes)));
            outputValidityPointers[index] = allocations.Allocate(checked(rows * sizeof(int)));
        }

        var inputTable = allocations.Upload(inputPointers);
        var validityTable = allocations.Upload(validityPointers);
        var scalarTable = allocations.Upload(scalars);
        var outputTable = allocations.Upload(outputPointers);
        var outputValidityTable = allocations.Upload(outputValidityPointers);
        var mask = allocations.Upload(new ulong[InvalidMaskWords]);
        var blocks = Math.Min(maximumBlocks, rows > 0 ? ((long)rows + blockSize - 1L) / blockSize : 0L);
        Driver.Require(Driver.cuMemsetD8(counters.Pointer, 0, new UIntPtr((uint)counters.Bytes)), "cuMemsetD8");
        if (rows > 0)
            Launch(function, (uint)blocks, blockSize, inputTable, scalarTable, validityTable, rows, outputTable, outputValidityTable, mask);

        var outputs = new Array[outputCount];
        var validityOutputs = new int[outputCount][];
        for (var index = 0; index < outputCount; index++)
        {
            outputs[index] = program.Outputs[expression.OutputNames[index]].Kind == MathBlockValueKind.Vector
                ? Download<float>(outputPointers[index], rows)
                : Download<int>(outputPointers[index], rows);
            validityOutputs[index] = Download<int>(outputValidityPointers[index], rows);
        }

        var result = expression.CreateCudaResult(inputs, validity, outputs, validityOutputs, Download<ulong>(mask, InvalidMaskWords)[0]);
        result.NonConvergedEvaluations = ReadCounters(counters);
        InternalPrecisionReflection.SetPrecision(result, precision);
        return result;
    }

    // The counters by operation identity, in the order of MathBlockCudaDeviceModule.Operations.
    private static ReadOnlyDictionary<string, long> ReadCounters((ulong Pointer, int Bytes) counters)
    {
        var counts = Download<long>(counters.Pointer, counters.Bytes / sizeof(long));
        var operations = MathBlockCudaDeviceModule.Operations;
        var result = new Dictionary<string, long>(StringComparer.Ordinal);
        for (var index = 0; index < counts.Length && index < operations.Count; index++)
        {
            if (counts[index] != 0)
                result[operations[index].Identity] = counts[index];
        }

        return new ReadOnlyDictionary<string, long>(result);
    }

    private static unsafe void Launch(
        IntPtr function,
        uint blocks,
        int blockSize,
        ulong inputTable,
        ulong scalarTable,
        ulong validityTable,
        long rowCount,
        ulong outputTable,
        ulong outputValidityTable,
        ulong mask)
    {
        var parameters = stackalloc IntPtr[KernelParameterCount];
        parameters[0] = (IntPtr)(&inputTable);
        parameters[1] = (IntPtr)(&scalarTable);
        parameters[2] = (IntPtr)(&validityTable);
        parameters[3] = (IntPtr)(&rowCount);
        parameters[4] = (IntPtr)(&outputTable);
        parameters[5] = (IntPtr)(&outputValidityTable);
        parameters[6] = (IntPtr)(&mask);
        Driver.Require(
            Driver.cuLaunchKernel(function, blocks, 1, 1, (uint)blockSize, 1, 1, 0, IntPtr.Zero, (IntPtr)parameters, IntPtr.Zero),
            "cuLaunchKernel");
        Driver.Require(Driver.cuStreamSynchronize(IntPtr.Zero), "cuStreamSynchronize");
    }

    private static int[] ToFlags(MathBlockValue value, int rows)
    {
        var flags = new int[rows];
        if (value.IsValid)
        {
            var source = value.AsBooleanVector();
            for (var row = 0; row < rows; row++)
                flags[row] = source[row] ? 1 : 0;
        }

        return flags;
    }

    private static unsafe T[] Download<T>(ulong pointer, int count)
        where T : unmanaged
    {
        var result = new T[count];
        if (count == 0)
            return result;
        fixed (T* destination = result)
            Driver.Require(Driver.cuMemcpyDtoH((IntPtr)destination, pointer, new UIntPtr((uint)(count * sizeof(T)))), "cuMemcpyDtoH");
        return result;
    }

    private sealed class Allocations : IDisposable
    {
        private readonly List<ulong> pointers = [];

        public ulong Allocate(int bytes)
        {
            Driver.Require(Driver.cuMemAlloc(out var pointer, new UIntPtr((uint)Math.Max(bytes, 8))), "cuMemAlloc");
            pointers.Add(pointer);
            return pointer;
        }

        public unsafe ulong Upload<T>(T[] values)
            where T : unmanaged
        {
            var bytes = checked(values.Length * sizeof(T));
            var pointer = Allocate(bytes);
            if (bytes == 0)
                return pointer;
            fixed (T* source = values)
                Driver.Require(Driver.cuMemcpyHtoD(pointer, (IntPtr)source, new UIntPtr((uint)bytes)), "cuMemcpyHtoD");
            return pointer;
        }

        public void Dispose()
        {
            foreach (ref readonly var pointer in CollectionsMarshal.AsSpan(pointers))
                _ = Driver.cuMemFree(pointer);
            pointers.Clear();
        }
    }
}
