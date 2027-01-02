using System.Collections;
using System.Runtime.InteropServices;
using Supprocom.MathBlocks.Cuda;
using Driver = Supprocom.MathBlocks.Tests.MathBlockCudaWorkerTestsBaseOpcodeDispatch.CudaDriver;
using FusedExpressionHandle = Supprocom.MathBlocks.Tests.MathBlockRowProgramTests.FusedExpressionHandle;
using FusedResultHandle = Supprocom.MathBlocks.Tests.MathBlockRowProgramTests.FusedResultHandle;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Compares every row kernel behind a failed step with the card, in fused expressions.</summary>
[Collection("CudaCard")]
public sealed class MathBlockRowProgramCudaTests
{
    private const int DefaultBlockSize = 256;
    private const int DefaultMaximumBlocks = 4_096;
    private const int InvalidMaskWords = 1;
    private const int KernelParameterCount = 7;

    // The factors of a column behind an overflow: square(p) * q is q where p is 1, and +infinity, -infinity or NaN
    // where p is 1e30 and q is 1, -1 or 0.
    private static readonly (float P, float Q)[] Patterns =
        [(1f, 2f), (1e30f, 1f), (1f, 0.5f), (1e30f, -1f), (1f, 3f), (1e30f, 0f), (1f, -1f), (1f, 0f)];

    private static readonly MathBlockDomainOptions Options = new() { IncompleteBetaMaximumIterations = 1 };

    /// <summary>
    /// Every operation of the fused table that computes rows, with infinities and NaN in its number columns, over 3, 4 and 5 rows: CoreCLR
    /// and the card give the same values, invalid state and reason, invalid mask, row validity and non-convergence counts. So do the two
    /// cases worked out by hand.
    /// </summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    [Trait("Category", "CudaExecution")]
    public void EveryRowKernelBehindAFailedStepMatchesTheCard()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var cases = new List<(string Name, FusedExpressionHandle Expression, Dictionary<string, MathBlockValue> Inputs)>();
        foreach (var (identity, arguments, elementwise) in TableOperations())
        {
            var expression = Behind(identity, arguments, elementwise);
            for (var rows = 3; rows <= 5; rows++)
                for (var shift = 0; shift < Patterns.Length; shift++)
                    cases.Add(($"{identity}, {rows} rows, shift {shift}", expression, Inputs(rows, shift)));
        }

        var (form, formInputs) = MathBlockRowProgramTests.FormBehindAnOverflow();
        cases.Add(("form behind an overflow", form, formInputs));
        foreach (var rows in new[] { 1, 3, 4, 5, 1025 })
        {
            var (expression, inputs) = MathBlockRowProgramTests.PositivePartBehindAnOverflow(rows);
            cases.Add(($"positive part, {rows} rows", expression, inputs));
        }

        var source = string.Join('\n', cases.Select(item => item.Expression).Distinct().Select(expression => expression.CudaSource));
        var results = RunFusedCuda(
            source,
            [.. cases.Select(item => item.Expression)],
            [.. cases.Select(item => item.Inputs)],
            Options);

        for (var index = 0; index < cases.Count; index++)
        {
            var (name, expression, inputs) = cases[index];
            var expected = expression.EvaluateCoreCLR(inputs, null, Options);
            var (actual, actualNonConverged) = results[index];
            Assert.True(expected.InvalidMask == actual.InvalidMask, $"{name}: mask {actual.InvalidMask}, expected {expected.InvalidMask}.");
            Assert.Equal(
                expected.NonConvergedEvaluations.OrderBy(pair => pair.Key, StringComparer.Ordinal),
                actualNonConverged.OrderBy(pair => pair.Key, StringComparer.Ordinal));
            foreach (var (output, value) in expected.Outputs)
            {
                AssertSameValue(value, actual.Outputs[output], $"{name} output {output}");
                AssertSameValue(expected.Validity[output], actual.Validity[output], $"{name} validity {output}");
            }
        }
    }

    // The operations of the fused table that compute rows: the argument kinds of a pointwise operation, and for an
    // elementwise form or sibling its numbers, with the fill of a form last.
    private static IEnumerable<(string Identity, string[] Arguments, bool Elementwise)> TableOperations()
    {
        var table = typeof(MathBlockOperation).Assembly.GetType("Supprocom.MathBlocks.MathBlockFusedOperations", throwOnError: true)!;
        foreach (var entry in ((IEnumerable)table.GetProperty("All")!.GetValue(null)!).Cast<object>())
        {
            object? Read(string property) => entry.GetType().GetProperty(property)!.GetValue(entry);
            var identity = (string)Read("Identity")!;
            var elementwise = (bool)Read("IsElementwise")!;
            if (!elementwise)
            {
                string[] kinds = [.. ((IEnumerable)Read("Arguments")!).Cast<object>().Select(kind => kind.ToString()!)];
                // Creating a complex value and taking a part of it compute no row of their own, but the card marks
                // them too, so they are compared like the rest.
                yield return (identity, kinds, false);
                continue;
            }

            var source = identity[(identity.IndexOf('.', StringComparison.Ordinal) + 1)..identity.IndexOf('@', StringComparison.Ordinal)];
            var arity = MathBlockCatalog.Standard.Get(source).Arity;
            var arguments = Enumerable.Repeat("Number", arity).ToList();
            if (!identity.StartsWith("elementwise-valid.", StringComparison.Ordinal))
                arguments.Add("Scalar");
            yield return (identity, [.. arguments], true);
        }
    }

    // A program of one operation whose number columns come from steps that overflow.
    private static FusedExpressionHandle Behind(string identity, string[] arguments, bool elementwise)
    {
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var columns = new int[3];
        for (var index = 0; index < columns.Length; index++)
        {
            var p = builder.Input($"p{index}", MathBlockType.Vector());
            var q = builder.Input($"q{index}", MathBlockType.Vector());
            columns[index] = builder.Apply("vector.multiply", 1, builder.Apply("vector.square", 1, p), q);
        }

        var scalar = builder.Input("s", MathBlockType.Scalar());
        var numbers = 0;
        var flags = 0;
        var inputs = new int[arguments.Length];
        for (var index = 0; index < inputs.Length; index++)
        {
            inputs[index] = arguments[index] switch
            {
                "Number" => columns[numbers++],
                "Scalar" => scalar,
                "Flag" => builder.Apply("vector.less-than", 1, columns[flags], columns[++flags]),
                "Complex" => builder.Apply("complex-vector.create", 1, columns[0], columns[1]),
                _ => throw new InvalidOperationException($"No argument of kind {arguments[index]}.")
            };
            // A selection takes its numbers from other columns than its condition compares.
            if (!elementwise && string.Equals(arguments[index], "Flag", StringComparison.Ordinal) && arguments.Contains("Number"))
                numbers = 1;
        }

        var at = identity.IndexOf('@', StringComparison.Ordinal);
        var node = builder.Apply(identity[..at], 1, inputs);
        if (identity.StartsWith("complex-vector.create", StringComparison.Ordinal))
        {
            builder.Output("real", builder.Apply("complex-vector.real", 1, node));
            builder.Output("imaginary", builder.Apply("complex-vector.imaginary", 1, node));
        }
        else
        {
            builder.Output("y", node);
        }

        return FusedExpressionHandle.Create(builder.Build());
    }

    private static Dictionary<string, MathBlockValue> Inputs(int rows, int shift)
    {
        var inputs = new Dictionary<string, MathBlockValue>(StringComparer.Ordinal) { ["s"] = MathBlockValue.Scalar(2f) };
        for (var index = 0; index < 3; index++)
        {
            var pattern = Enumerable.Range(0, rows).Select(row => Patterns[(row + shift + (index * 3)) % Patterns.Length]).ToArray();
            inputs[$"p{index}"] = MathBlockValue.Vector(pattern.Select(pair => pair.P));
            inputs[$"q{index}"] = MathBlockValue.Vector(pattern.Select(pair => pair.Q));
        }

        return inputs;
    }

    private static (FusedResultHandle Result, Dictionary<string, long> NonConverged)[] RunFusedCuda(
        string consumerSource,
        FusedExpressionHandle[] expressions,
        Dictionary<string, MathBlockValue>[] inputs,
        MathBlockDomainOptions domain)
    {
        Driver.Initialize();
        var ptx = MathBlockCudaTestPtx.CompileSource(
            MathBlockCudaDeviceModule.ComposeSource(consumerSource, domain),
            "mathblocks-fused.cu",
            MathBlockCudaTestPtx.Architecture,
            fusedMultiplyAdd: false);
        Driver.Require(Driver.cuModuleLoadData(out var module, ptx), "cuModuleLoadData");
        try
        {
            Driver.Require(
                Driver.cuModuleGetGlobal(out var counts, out var countBytes, module, MathBlockCudaDeviceModule.NonConvergenceCountsSymbol),
                "cuModuleGetGlobal");
            var results = new (FusedResultHandle, Dictionary<string, long>)[expressions.Length];
            for (var index = 0; index < results.Length; index++)
                results[index] = RunSingleCase(module, expressions[index], inputs[index], (counts, checked((int)countBytes)));
            return results;
        }
        finally
        {
            _ = Driver.cuModuleUnload(module);
        }
    }

    private static (FusedResultHandle Result, Dictionary<string, long> NonConverged) RunSingleCase(
        IntPtr module,
        FusedExpressionHandle expression,
        Dictionary<string, MathBlockValue> inputs,
        (ulong Pointer, int Bytes) counters)
    {
        Driver.Require(Driver.cuModuleGetFunction(out var function, module, expression.CudaKernelName), "cuModuleGetFunction");
        var program = expression.Program;
        var rows = ResolveRows(expression, inputs);
        using var allocations = new Allocations();
        var (inputTable, validityTable, scalarTable) = UploadInputs(allocations, expression, program, inputs, rows);
        var outputCount = expression.OutputNames.Count;
        var outputPointers = new ulong[outputCount];
        var outputValidityPointers = new ulong[outputCount];
        for (var index = 0; index < outputCount; index++)
        {
            outputPointers[index] = allocations.Allocate(checked(rows * sizeof(float)));
            outputValidityPointers[index] = allocations.Allocate(checked(rows * sizeof(int)));
        }

        var outputTable = allocations.Upload(outputPointers);
        var outputValidityTable = allocations.Upload(outputValidityPointers);
        var mask = allocations.Upload(new ulong[InvalidMaskWords]);
        var blocks = Math.Min(DefaultMaximumBlocks, rows > 0 ? ((long)rows + DefaultBlockSize - 1L) / DefaultBlockSize : 0L);
        Driver.Require(Driver.cuMemsetD8(counters.Pointer, 0, new UIntPtr((uint)counters.Bytes)), "cuMemsetD8");
        if (rows > 0)
            Launch(function, (uint)blocks, inputTable, scalarTable, validityTable, rows, outputTable, outputValidityTable, mask);

        var outputs = new Array[outputCount];
        var validityOutputs = new int[outputCount][];
        for (var index = 0; index < outputCount; index++)
        {
            outputs[index] = program.Outputs[expression.OutputNames[index]].Kind == MathBlockValueKind.Vector
                ? Download<float>(outputPointers[index], rows)
                : Download<int>(outputPointers[index], rows);
            validityOutputs[index] = Download<int>(outputValidityPointers[index], rows);
        }

        var result = expression.CreateCudaResult(inputs, null, outputs, validityOutputs, Download<ulong>(mask, InvalidMaskWords)[0]);
        return (result, ReadCounters(counters));
    }

    private static int ResolveRows(FusedExpressionHandle expression, Dictionary<string, MathBlockValue> inputs)
    {
        var rows = 0;
        foreach (var name in expression.VectorInputNames)
        {
            if (inputs[name] is { IsValid: true } value)
                rows = value.Type.Kind == MathBlockValueKind.Vector ? value.AsVector().Count : value.AsBooleanVector().Count;
        }

        return rows;
    }

    private static (ulong InputTable, ulong ValidityTable, ulong ScalarTable) UploadInputs(
        Allocations allocations,
        FusedExpressionHandle expression,
        MathBlockProgram program,
        Dictionary<string, MathBlockValue> inputs,
        int rows)
    {
        var inputPointers = new ulong[Math.Max(1, expression.VectorInputNames.Count)];
        var validityPointers = new ulong[inputPointers.Length];
        for (var ordinal = 0; ordinal < expression.VectorInputNames.Count; ordinal++)
        {
            var name = expression.VectorInputNames[ordinal];
            var value = inputs[name];
            inputPointers[ordinal] = program.Inputs[name].Kind == MathBlockValueKind.Vector
                ? allocations.Upload(value.IsValid ? value.AsVector().ToArray() : new float[rows])
                : allocations.Upload(ToFlags(value, rows));
        }

        var scalars = new float[Math.Max(1, expression.ScalarInputNames.Count)];
        for (var ordinal = 0; ordinal < expression.ScalarInputNames.Count; ordinal++)
        {
            if (inputs[expression.ScalarInputNames[ordinal]] is { IsValid: true } scalar)
                scalars[ordinal] = scalar.AsScalar();
        }

        return (allocations.Upload(inputPointers), allocations.Upload(validityPointers), allocations.Upload(scalars));
    }

    private static Dictionary<string, long> ReadCounters((ulong Pointer, int Bytes) counters)
    {
        var counts = Download<long>(counters.Pointer, counters.Bytes / sizeof(long));
        var operations = MathBlockCudaDeviceModule.Operations;
        var result = new Dictionary<string, long>(StringComparer.Ordinal);
        for (var index = 0; index < counts.Length && index < operations.Count; index++)
        {
            if (counts[index] != 0)
                result[operations[index].Identity] = counts[index];
        }

        return result;
    }

    private static unsafe void Launch(
        IntPtr function,
        uint blocks,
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
            Driver.cuLaunchKernel(function, blocks, 1, 1, DefaultBlockSize, 1, 1, 0, IntPtr.Zero, (IntPtr)parameters, IntPtr.Zero),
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

    private static void AssertSameValue(MathBlockValue expected, MathBlockValue actual, string context)
    {
        Assert.True(expected.Type == actual.Type, $"{context}: type {actual.Type}, expected {expected.Type}.");
        Assert.True(
            expected.IsValid == actual.IsValid,
            $"{context}: valid {actual.IsValid} ({actual.InvalidReason}), expected {expected.IsValid} ({expected.InvalidReason}).");
        Assert.True(
            string.Equals(expected.InvalidReason, actual.InvalidReason, StringComparison.Ordinal),
            $"{context}: reason '{actual.InvalidReason}', expected '{expected.InvalidReason}'.");
        if (!expected.IsValid)
            return;
        if (expected.Type.Kind == MathBlockValueKind.Vector)
        {
            var left = expected.AsVector();
            var right = actual.AsVector();
            Assert.True(left.Count == right.Count, $"{context}: {right.Count} rows, expected {left.Count}.");
            for (var row = 0; row < left.Count; row++)
                if (BitConverter.SingleToUInt32Bits(left[row]) != BitConverter.SingleToUInt32Bits(right[row]))
                    Assert.Fail($"{context} row {row}: {right[row]:R} (0x{BitConverter.SingleToUInt32Bits(right[row]):x8}), expected {left[row]:R} (0x{BitConverter.SingleToUInt32Bits(left[row]):x8}).");
        }
        else
        {
            var left = expected.AsBooleanVector();
            var right = actual.AsBooleanVector();
            Assert.True(left.Count == right.Count, $"{context}: {right.Count} rows, expected {left.Count}.");
            for (var row = 0; row < left.Count; row++)
                if (left[row] != right[row])
                    Assert.Fail($"{context} row {row}: {right[row]}, expected {left[row]}.");
        }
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
