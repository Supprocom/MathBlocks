using System.Reflection;
using System.Runtime.InteropServices;
using Supprocom.MathBlocks.Cuda;
using Driver = Supprocom.MathBlocks.Tests.MathBlockCudaWorkerTestsBaseOpcodeDispatch.CudaDriver;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// No CUDA source a consumer can compile compiles with flush-to-zero on (--ftz=true, or --use_fast_math, which turns it on) unless the consumer says so with
/// MATHBLOCKS_ALLOW_FLUSH_TO_ZERO. Three customers: the dispatcher (<see cref="MathBlockCudaDeviceModule.ComposeSource(string)"/>), the row functions alone
/// (<c>MathBlockCudaDeviceModule.ConsumerRowFunctionSource</c>), and a fused formula (<c>MathBlockFusedExpression.CudaSource</c>).
/// </summary>
public sealed class MathBlockFlushToZeroGuardTests
{
    private const string Message = "MathBlocks: --ftz=true is on (--use_fast_math turns it on too).";
    private const string Cure = "Compile with --ftz=false, or define MATHBLOCKS_ALLOW_FLUSH_TO_ZERO to accept that.";
    private const string Architecture = "--gpu-architecture=compute_86";
    private const string Define = "#define MATHBLOCKS_ALLOW_FLUSH_TO_ZERO\n";

    // The product of these two is below the smallest normal float: CoreCLR gives 0x006CCEAB, and a flushing device gives 0.
    private const float TinyA = 9.993319E-20f;
    private const float TinyB = 9.999053E-20f;
    private const int TinyProductBits = 0x006CCEAB;

#pragma warning disable MA0136
    private const string DispatcherKernel = """
        extern "C" __global__ void tiny_product(const float* x, float* output, int* valid)
        {
            MathBlockSlot a;
            MathBlockSlot b;
            MathBlockSlot r;
            a.scalar_value = x[0]; a.valid = 1; a.data_pointer = 0ull; a.scratch_pointer = 0ull; a.boolean_value = 0; a.reserved = 0; a.rows = 0; a.columns = 0; a.count = 0; a.capacity = 0;
            b = a;
            b.scalar_value = x[1];
            r = a;
            r.scalar_value = 0.0f;
            r.valid = 0;
            const MathBlockSlot* inputs[2] = { &a, &b };
            mathblocks_operation_dispatch(DISPATCH_FAMILY, DISPATCH_OPCODE, inputs, 2, &r);
            output[0] = r.scalar_value;
            valid[0] = r.valid;
        }
        """;

    private const string RowsKernel = """
        extern "C" __global__ void tiny_product(const float* x, float* output, int* valid)
        {
            float r;
            valid[0] = mathblocks_row_multiply(x[0], x[1], 0.0f, &r) ? 1 : 0;
            output[0] = r;
        }
        """;
#pragma warning restore MA0136

    /// <summary>Gets the three customers by name.</summary>
    public static TheoryData<string> Customers => new() { "dispatcher", "rows", "fused" };

    /// <summary>Verifies every source text a consumer can compile opens with the guard, and the guard has one definition: the text of each is built from it.</summary>
    [Fact]
    public void EveryConsumerSourceOpensWithTheGuard()
    {
        const string opening = "// MathBlocks: this source does not compile with flush-to-zero on";
        Assert.StartsWith(opening, MathBlockCudaDeviceModule.Source, StringComparison.Ordinal);
        Assert.StartsWith(opening, MathBlockCudaDeviceModule.GetSource(MathBlockDomainOptions.Default), StringComparison.Ordinal);
        Assert.StartsWith(opening, MathBlockCudaDeviceModule.ComposeSource("// kernel"), StringComparison.Ordinal);
        Assert.StartsWith(opening, MathBlockCudaDeviceModule.ComposeSource("// kernel", MathBlockDomainOptions.Default), StringComparison.Ordinal);
        Assert.StartsWith(opening, ConsumerRowFunctionSource, StringComparison.Ordinal);
        Assert.StartsWith(opening, FusedExpressionCudaSource(), StringComparison.Ordinal);
        foreach (var text in new[] { MathBlockCudaDeviceModule.Source, ConsumerRowFunctionSource, FusedExpressionCudaSource() })
        {
            Assert.Contains(Message, text, StringComparison.Ordinal);
            Assert.Contains(Cure, text, StringComparison.Ordinal);
            Assert.Equal(1, Count(text, "#error"));
            Assert.Equal(1, Count(text, "template __global__ void mathblocks_flush_check_t<0>();"));
        }
    }

    /// <summary>Verifies --ftz=true and --use_fast_math are refused with the guard's message, for each customer.</summary>
    [Theory]
    [MemberData(nameof(Customers))]
    [Trait("Category", "NvrtcInteropContract")]
    public void FlushingOnIsRefusedWithTheMessage(string customer)
    {
        foreach (var option in new[] { "--ftz=true", "--use_fast_math" })
        {
            var result = MathBlockNvrtcWithOptions.Compile(Source(customer), Architecture, option);
            Assert.NotEqual(0, result.Code);
            Assert.Contains(Message, result.Log, StringComparison.Ordinal);
            Assert.Contains(Cure, result.Log, StringComparison.Ordinal);
        }
    }

    /// <summary>Verifies the define accepts flushing, given as a compiler option and as a #define line, for each customer.</summary>
    [Theory]
    [MemberData(nameof(Customers))]
    [Trait("Category", "NvrtcInteropContract")]
    public void TheDefineAcceptsFlushing(string customer)
    {
        var asOption = MathBlockNvrtcWithOptions.Compile(Source(customer), Architecture, "--ftz=true", "--define-macro=MATHBLOCKS_ALLOW_FLUSH_TO_ZERO");
        Assert.True(asOption.Code == 0, asOption.Log);
        var asLine = MathBlockNvrtcWithOptions.Compile(Define + Source(customer), Architecture, "--use_fast_math");
        Assert.True(asLine.Code == 0, asLine.Log);
    }

    /// <summary>Verifies a define after our text is too late: the text first and the define after it is still refused.</summary>
    [Theory]
    [InlineData("rows")]
    [InlineData("fused")]
    [Trait("Category", "NvrtcInteropContract")]
    public void ADefineAfterOurTextIsRefused(string customer)
    {
        var result = MathBlockNvrtcWithOptions.Compile(Source(customer) + "\n" + Define, Architecture, "--ftz=true");
        Assert.NotEqual(0, result.Code);
        Assert.Contains(Message, result.Log, StringComparison.Ordinal);
    }

    /// <summary>Verifies the defaults compile, and --use_fast_math followed by --ftz=false compiles without the define, for each customer.</summary>
    [Theory]
    [MemberData(nameof(Customers))]
    [Trait("Category", "NvrtcInteropContract")]
    public void DefaultsAndFastMathWithFlushingOffCompile(string customer)
    {
        var defaults = MathBlockNvrtcWithOptions.Compile(Source(customer), Architecture, "--fmad=false", "--prec-div=true", "--prec-sqrt=true");
        Assert.True(defaults.Code == 0, defaults.Log);
        var fastWithoutFlushing = MathBlockNvrtcWithOptions.Compile(Source(customer), Architecture, "--use_fast_math", "--ftz=false");
        Assert.True(fastWithoutFlushing.Code == 0, fastWithoutFlushing.Log);
    }

    /// <summary>Verifies two of our texts in one file compile: the row functions with a fused formula (each carries the guard) and the device source with the row functions.</summary>
    [Fact]
    [Trait("Category", "NvrtcInteropContract")]
    public void TwoOfOurTextsInOneFileStillCompile()
    {
        var rowsAndFused = ConsumerRowFunctionSource + "\n" + FusedExpressionCudaSource();
        var first = MathBlockNvrtcWithOptions.Compile(rowsAndFused, Architecture, "--fmad=false", "--prec-div=true", "--prec-sqrt=true");
        Assert.True(first.Code == 0, first.Log);
        var refused = MathBlockNvrtcWithOptions.Compile(rowsAndFused, Architecture, "--ftz=true");
        Assert.NotEqual(0, refused.Code);
        Assert.Equal(1, Count(refused.Log, "error: #error"));
    }

    /// <summary>Verifies under the defaults the tiny product has CoreCLR's bits, and under flushing with the define accepted it is a valid 0: what the guard refuses.</summary>
    [Theory]
    [InlineData("dispatcher")]
    [InlineData("rows")]
    [Trait("Category", "CudaDevice")]
    public void TheTinyProductKeepsItsBitsUnderTheDefaultsAndFlushesToZeroOnlyWhenAccepted(string customer)
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var expected = MathBlockCatalog.Standard.Get("scalar.multiply", 1).Evaluate([MathBlockValue.Scalar(TinyA), MathBlockValue.Scalar(TinyB)]);
        Assert.Equal(TinyProductBits, BitConverter.SingleToInt32Bits(expected.AsScalar()));

        var defaults = MathBlockNvrtcWithOptions.Compile(Source(customer), Architecture, "--fmad=false", "--prec-div=true", "--prec-sqrt=true");
        Assert.True(defaults.Code == 0, defaults.Log);
        var (value, valid) = Run(defaults.Ptx);
        Assert.Equal(1, valid);
        Assert.Equal(TinyProductBits, BitConverter.SingleToInt32Bits(value));

        foreach (var option in new[] { "--ftz=true", "--use_fast_math" })
        {
            var flushing = MathBlockNvrtcWithOptions.Compile(Define + Source(customer), Architecture, option);
            Assert.True(flushing.Code == 0, flushing.Log);
            var (flushed, flushedValid) = Run(flushing.Ptx);
            Assert.Equal(1, flushedValid);
            Assert.Equal(0, BitConverter.SingleToInt32Bits(flushed));
        }
    }

    private static string Source(string customer) => customer switch
    {
        "dispatcher" => MathBlockCudaDeviceModule.ComposeSource(DispatcherKernel
            .Replace("DISPATCH_FAMILY", ((int)MathBlockCudaDeviceModule.GetOperation("scalar.multiply@1").Family).ToString(System.Globalization.CultureInfo.InvariantCulture), StringComparison.Ordinal)
            .Replace("DISPATCH_OPCODE", MathBlockCudaDeviceModule.GetOperation("scalar.multiply@1").Opcode.ToString(System.Globalization.CultureInfo.InvariantCulture), StringComparison.Ordinal)),
        "rows" => ConsumerRowFunctionSource + "\n" + RowsKernel,
        _ => ConsumerRowFunctionSource + "\n" + FusedExpressionCudaSource()
    };

    private static string ConsumerRowFunctionSource { get; } =
        (string)typeof(MathBlockCudaDeviceModule)
            .GetProperty("ConsumerRowFunctionSource", BindingFlags.Static | BindingFlags.Public | BindingFlags.NonPublic)!
            .GetValue(null)!;

    // The fused formula x * y + x over two vector inputs, with the text a customer compiles.
    private static string FusedExpressionCudaSource()
    {
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var x = builder.Input("x", MathBlockType.Vector());
        var y = builder.Input("y", MathBlockType.Vector());
        var program = builder.Output("a", builder.Apply("vector.add", 1, builder.Apply("vector.multiply", 1, x, y), x)).Build();
        var fusedType = typeof(MathBlockCatalog).Assembly.GetType("Supprocom.MathBlocks.MathBlockFusedExpression", throwOnError: true)!;
        var create = fusedType.GetMethod("Create", BindingFlags.Static | BindingFlags.Public | BindingFlags.NonPublic, [typeof(MathBlockProgram)])!;
        var expression = create.Invoke(null, [program])!;
        return (string)fusedType.GetProperty("CudaSource", BindingFlags.Instance | BindingFlags.Public | BindingFlags.NonPublic)!.GetValue(expression)!;
    }

    private static (float Value, int Valid) Run(byte[] ptx)
    {
        var module = IntPtr.Zero;
        var buffers = new List<ulong>();
        var host = Marshal.AllocHGlobal(16);
        try
        {
            Driver.Initialize();
            Driver.Require(Driver.cuModuleLoadData(out module, ptx), "cuModuleLoadData");
            Driver.Require(Driver.cuModuleGetFunction(out var function, module, "tiny_product"), "cuModuleGetFunction");
            Driver.Require(Driver.cuMemAlloc(out var input, new UIntPtr(8)), "cuMemAlloc");
            buffers.Add(input);
            Driver.Require(Driver.cuMemAlloc(out var output, new UIntPtr(4)), "cuMemAlloc");
            buffers.Add(output);
            Driver.Require(Driver.cuMemAlloc(out var valid, new UIntPtr(4)), "cuMemAlloc");
            buffers.Add(valid);
            Marshal.WriteInt32(host, 0, BitConverter.SingleToInt32Bits(TinyA));
            Marshal.WriteInt32(host, 4, BitConverter.SingleToInt32Bits(TinyB));
            Driver.Require(Driver.cuMemcpyHtoD(input, host, new UIntPtr(8)), "cuMemcpyHtoD");
            var arguments = new[] { Box(input), Box(output), Box(valid) };
            var parameterArray = Marshal.AllocHGlobal(arguments.Length * IntPtr.Size);
            for (var index = 0; index < arguments.Length; index++)
                Marshal.WriteIntPtr(parameterArray, index * IntPtr.Size, arguments[index]);
            Driver.Require(Driver.cuLaunchKernel(function, 1, 1, 1, 1, 1, 1, 0, IntPtr.Zero, parameterArray, IntPtr.Zero), "cuLaunchKernel");
            Driver.Require(Driver.cuStreamSynchronize(IntPtr.Zero), "cuStreamSynchronize");
            Driver.Require(Driver.cuMemcpyDtoH(host, output, new UIntPtr(4)), "cuMemcpyDtoH");
            var bits = Marshal.ReadInt32(host);
            Driver.Require(Driver.cuMemcpyDtoH(host, valid, new UIntPtr(4)), "cuMemcpyDtoH");
            var flag = Marshal.ReadInt32(host);
            for (var index = 0; index < arguments.Length; index++)
                Marshal.FreeHGlobal(arguments[index]);
            Marshal.FreeHGlobal(parameterArray);
            return (BitConverter.Int32BitsToSingle(bits), flag);
        }
        finally
        {
            Marshal.FreeHGlobal(host);
            for (var index = 0; index < buffers.Count; index++)
                _ = Driver.cuMemFree(buffers[index]);
            if (module != IntPtr.Zero)
                _ = Driver.cuModuleUnload(module);
        }
    }

    private static IntPtr Box(ulong value)
    {
        var pointer = Marshal.AllocHGlobal(sizeof(ulong));
        Marshal.WriteInt64(pointer, (long)value);
        return pointer;
    }

    private static int Count(string text, string value)
    {
        var count = 0;
        var index = text.IndexOf(value, StringComparison.Ordinal);
        while (index >= 0)
        {
            count++;
            index = text.IndexOf(value, index + value.Length, StringComparison.Ordinal);
        }

        return count;
    }
}
