namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// The CUDA entry point of the soft-double, as C# for CSharp2CUDA: device functions over every operation and candidate, a parity kernel that writes one result per operation and row,
/// and benchmark kernels that time one operation each as a dependent chain, soft against the native fp64 instruction. Only tests compile this text (the transpiler reads it, with
/// MathBlockSoftDouble.cs, as files), so the CSharp2CUDA attributes never reach Supprocom.MathBlocks.
/// </summary>
internal static class SoftDoubleDeviceSource
{
    /// <summary>The operations of the parity kernel, in the order of its output slots (the row stride is <see cref="ParitySlots"/>).</summary>
    internal static readonly string[] ParityOperations =
    [
        "add", "sub", "mul", "mulwords", "div", "divnewton", "sqrt", "sqrtnewton", "fma", "fmawords", "floor", "ceiling", "truncate", "roundeven", "roundaway",
        "neg", "abs", "copysign", "tosingle", "fromint64", "toint64", "scaleb", "ilogb", "frexp", "fromsingle", "toint32"
    ];

    internal const int ParitySlots = 32;

    /// <summary>The benchmark kernels: (kernel name, operation, whether it runs the native fp64 instruction).</summary>
    internal static readonly (string Kernel, string Operation, bool Native)[] Benchmarks =
    [
        ("bench_soft_add", "add", false), ("bench_native_add", "add", true),
        ("bench_soft_mul", "mul", false), ("bench_soft_mulwords", "mulwords", false), ("bench_native_mul", "mul", true),
        ("bench_soft_div", "div", false), ("bench_soft_divnewton", "divnewton", false), ("bench_native_div", "div", true),
        ("bench_soft_sqrt", "sqrt", false), ("bench_soft_sqrtnewton", "sqrtnewton", false), ("bench_native_sqrt", "sqrt", true),
        ("bench_soft_fma", "fma", false), ("bench_soft_fmawords", "fmawords", false), ("bench_native_fma", "fma", true),
        ("bench_soft_floor", "floor", false), ("bench_native_floor", "floor", true),
        ("bench_soft_roundeven", "roundeven", false), ("bench_native_roundeven", "roundeven", true),
        ("bench_soft_scaleb", "scaleb", false), ("bench_soft_tosingle", "tosingle", false), ("bench_native_tosingle", "tosingle", true),
        ("bench_soft_fromint64", "fromint64", false), ("bench_native_fromint64", "fromint64", true)
    ];

#pragma warning disable MA0136
    /// <summary>The C# text of the device entry class.</summary>
    internal static string Entry()
    {
        var text = new System.Text.StringBuilder();
        text.Append("""
            using System;
            using Supprocom.CSharp2CUDA;

            [TranspileToCUDA]
            internal static unsafe class MathBlockSoftDoubleDevice
            {
                private static double D(ulong x) => BitConverter.Int64BitsToDouble((long)x);
                private static ulong U(double x) => (ulong)BitConverter.DoubleToInt64Bits(x);

                [CudaDevice(Name = "soft_double_parity_row")]
                private static void ParityRow(ulong a, ulong b, ulong c, ulong* o, long bi)
                {
                    o[bi + 0] = MathBlockSoftDouble.Add(a, b);
                    o[bi + 1] = MathBlockSoftDouble.Sub(a, b);
                    o[bi + 2] = MathBlockSoftDouble.Mul(a, b);
                    o[bi + 3] = MathBlockSoftDouble.MulWords(a, b);
                    o[bi + 4] = MathBlockSoftDouble.Div(a, b);
                    o[bi + 5] = MathBlockSoftDouble.DivNewton(a, b);
                    o[bi + 6] = MathBlockSoftDouble.Sqrt(a);
                    o[bi + 7] = MathBlockSoftDouble.SqrtNewton(a);
                    o[bi + 8] = MathBlockSoftDouble.Fma(a, b, c);
                    o[bi + 9] = MathBlockSoftDouble.FmaWords(a, b, c);
                    o[bi + 10] = MathBlockSoftDouble.Floor(a);
                    o[bi + 11] = MathBlockSoftDouble.Ceiling(a);
                    o[bi + 12] = MathBlockSoftDouble.Truncate(a);
                    o[bi + 13] = MathBlockSoftDouble.RoundHalfEven(a);
                    o[bi + 14] = MathBlockSoftDouble.RoundHalfAway(a);
                    o[bi + 15] = MathBlockSoftDouble.Neg(a);
                    o[bi + 16] = MathBlockSoftDouble.Abs(a);
                    o[bi + 17] = MathBlockSoftDouble.CopySign(a, b);
                    o[bi + 18] = (ulong)MathBlockSoftDouble.ToSingle(a);
                    o[bi + 19] = MathBlockSoftDouble.FromInt64((long)a);
                    o[bi + 20] = (ulong)MathBlockSoftDouble.ToInt64(a);
                    o[bi + 21] = MathBlockSoftDouble.ScaleB(a, (int)(b >> 53) - 512);
                    o[bi + 22] = (ulong)(long)MathBlockSoftDouble.ILogB(a);
                    int e;
                    o[bi + 23] = MathBlockSoftDouble.FrExp(a, out e);
                    o[bi + 24] = MathBlockSoftDouble.FromSingle((uint)a);
                    o[bi + 25] = (ulong)(long)MathBlockSoftDouble.ToInt32(a);
                    o[bi + 26] = (ulong)(long)e;
                    o[bi + 27] = (MathBlockSoftDouble.Equal(a, b) ? 1UL : 0UL) | (MathBlockSoftDouble.Less(a, b) ? 2UL : 0UL) | (MathBlockSoftDouble.LessEqual(a, b) ? 4UL : 0UL)
                        | (MathBlockSoftDouble.Unordered(a, b) ? 8UL : 0UL) | (MathBlockSoftDouble.IsFinite(a) ? 16UL : 0UL) | (MathBlockSoftDouble.IsNaN(a) ? 32UL : 0UL)
                        | (MathBlockSoftDouble.IsInfinity(a) ? 64UL : 0UL) | (MathBlockSoftDouble.IsSubnormal(a) ? 128UL : 0UL) | (MathBlockSoftDouble.IsZero(a) ? 256UL : 0UL);
                    o[bi + 28] = (ulong)MathBlockSoftDouble.TotalOrderKey(a);
                    o[bi + 29] = 0UL;
                    o[bi + 30] = 0UL;
                    o[bi + 31] = 0UL;
                }

                [CudaGlobal(Name = "soft_double_parity")]
                public static void Parity(ulong* a, ulong* b, ulong* c, ulong* o, int n)
                {
                    int i = Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X;
                    if (i < n)
                        ParityRow(a[i], b[i], c[i], o, (long)i * 32);
                }

                // The native fp64 route: the correctly rounded instructions (__d*_rn), --fmad=false.
                [CudaGlobal(Name = "native_double_parity")]
                public static void NativeParity(ulong* a, ulong* b, ulong* c, ulong* o, int n)
                {
                    int i = Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X;
                    if (i < n)
                    {
                        double x = D(a[i]), y = D(b[i]), z = D(c[i]);
                        long bi = (long)i * 32;
                        o[bi + 0] = U(Cuda.DoubleAddRoundNearest(x, y));
                        o[bi + 1] = U(Cuda.DoubleSubtractRoundNearest(x, y));
                        o[bi + 2] = U(Cuda.DoubleMultiplyRoundNearest(x, y));
                        o[bi + 4] = U(Cuda.DoubleDivideRoundNearest(x, y));
                        o[bi + 6] = U(Math.Sqrt(x));
                        o[bi + 8] = U(Math.FusedMultiplyAdd(x, y, z));
                        o[bi + 10] = U(Math.Floor(x));
                        o[bi + 11] = U(Math.Ceiling(x));
                        o[bi + 12] = U(Math.Truncate(x));
                        o[bi + 13] = U(Math.Round(x));
                        o[bi + 18] = (ulong)BitConverter.SingleToInt32Bits((float)x) & 0xFFFFFFFFUL;
                        o[bi + 19] = U((double)(long)a[i]);
                    }
                }

            """);
        foreach (var (kernel, operation, native) in Benchmarks)
        {
            var body = native ? NativeBody(operation) : SoftBody(operation);
            text.Append("    [CudaGlobal(Name = \"").Append(kernel).Append("\")]\n");
            text.Append("    public static void ").Append(KernelMethod(kernel)).Append("(ulong* a, ulong* b, ulong* c, ulong* o, int n, int reps)\n");
            text.Append("    {\n");
            text.Append("        int i = Cuda.BlockIdx.X * Cuda.BlockDim.X + Cuda.ThreadIdx.X;\n");
            text.Append("        if (i < n)\n");
            text.Append("        {\n");
            text.Append("            ulong x = a[i], y = b[i], z = c[i], a0 = a[i];\n");
            text.Append("            for (int k = 0; k < reps; k++)\n");
            text.Append("            {\n");
            text.Append("                ").Append(body).Append('\n');
            text.Append("            }\n");
            text.Append("            o[i] = x;\n");
            text.Append("        }\n");
            text.Append("    }\n\n");
        }

        text.Append("}\n");
        return text.ToString();
    }

    private static string KernelMethod(string kernel) =>
        string.Concat("B", kernel.Replace("bench_", string.Empty, StringComparison.Ordinal).Replace("_", string.Empty, StringComparison.Ordinal));

    // One link of the dependent chain: the result feeds the next operation, as in the spike's benchmark.
    private static string SoftBody(string operation) => operation switch
    {
        "add" => "x = MathBlockSoftDouble.Add(x, y);",
        "mul" => "x = MathBlockSoftDouble.Mul(x, y);",
        "mulwords" => "x = MathBlockSoftDouble.MulWords(x, y);",
        "div" => "x = MathBlockSoftDouble.Div(x, y);",
        "divnewton" => "x = MathBlockSoftDouble.DivNewton(x, y);",
        "sqrt" => "x = MathBlockSoftDouble.Sqrt(a0 ^ (x & 0xFFFFFFFUL));",
        "sqrtnewton" => "x = MathBlockSoftDouble.SqrtNewton(a0 ^ (x & 0xFFFFFFFUL));",
        "fma" => "x = MathBlockSoftDouble.Fma(x, y, z);",
        "fmawords" => "x = MathBlockSoftDouble.FmaWords(x, y, z);",
        "floor" => "x = MathBlockSoftDouble.Floor(x) ^ (y & 1UL);",
        "roundeven" => "x = MathBlockSoftDouble.RoundHalfEven(x) ^ (y & 1UL);",
        "scaleb" => "x = MathBlockSoftDouble.ScaleB(x, (int)(y & 3UL) - 1);",
        "tosingle" => "x = MathBlockSoftDouble.FromSingle(MathBlockSoftDouble.ToSingle(x)) ^ (y & 1UL);",
        _ => "x = MathBlockSoftDouble.FromInt64((long)x) ^ (y & 1UL);"
    };

    private static string NativeBody(string operation) => operation switch
    {
        "add" => "x = U(Cuda.DoubleAddRoundNearest(D(x), D(y)));",
        "mul" => "x = U(Cuda.DoubleMultiplyRoundNearest(D(x), D(y)));",
        "div" => "x = U(Cuda.DoubleDivideRoundNearest(D(x), D(y)));",
        "sqrt" => "x = U(Math.Sqrt(D(a0 ^ (x & 0xFFFFFFFUL))));",
        "fma" => "x = U(Math.FusedMultiplyAdd(D(x), D(y), D(z)));",
        "floor" => "x = U(Math.Floor(D(x))) ^ (y & 1UL);",
        "roundeven" => "x = U(Math.Round(D(x))) ^ (y & 1UL);",
        "tosingle" => "x = U((double)(float)D(x)) ^ (y & 1UL);",
        _ => "x = U((double)(long)x) ^ (y & 1UL);"
    };
#pragma warning restore MA0136
}
