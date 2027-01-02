using Supprocom.MathBlocks.Cuda;
using static Supprocom.MathBlocks.Tests.MathBlockFusedTestSupport;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Checks the generated CUDA source of a fused expression without a CUDA device.</summary>
public sealed class MathBlockFusedExpressionSourceTests
{
    /// <summary>The source of a program that uses every fused operation equals its golden text.</summary>
    [Fact]
    [Trait("Category", "CudaSourceContract")]
    public void CUDASourceOfEveryOperationEqualsItsGoldenText()
    {
        var fused = ReflectedFusedExpression.Create(CreateGoldenProgram());
        var actual = Normalize(fused);
        var path = Path.Combine(AppContext.BaseDirectory, "Golden", "MathBlockFusedExpression.cu");
        var expected = File.ReadAllText(path).Replace("\r\n", "\n", StringComparison.Ordinal);
        if (!string.Equals(expected, actual, StringComparison.Ordinal))
        {
            File.WriteAllText(Path.Combine(AppContext.BaseDirectory, "MathBlockFusedExpression.actual.cu"), actual);
            Assert.Fail("The fused CUDA source differs from Golden/MathBlockFusedExpression.cu; the actual text is " +
                        "next to the test assembly as MathBlockFusedExpression.actual.cu.");
        }
    }

    /// <summary>The source of a program that uses every fused operation holds no double-precision type or intrinsic.</summary>
    [Fact]
    [Trait("Category", "CudaSourceContract")]
    public void CUDASourceHoldsNoDoublePrecisionTypeOrIntrinsic()
    {
        var source = ReflectedFusedExpression.Create(CreateGoldenProgram()).CudaSource;
        foreach (var token in new[] { "double", "__dadd_rn", "__dsub_rn", "__dmul_rn", "__ddiv_rn", "__dsqrt_rn" })
            Assert.DoesNotContain(token, source, StringComparison.Ordinal);
    }

    /// <summary>Inline arithmetic uses rounding intrinsics and each operation calls its dispatcher's device function.</summary>
    [Fact]
    [Trait("Category", "CudaSourceContract")]
    public void CUDASourceUsesRoundingIntrinsicsAndTheDispatcherDeviceFunctions()
    {
        var fused = ReflectedFusedExpression.Create(CreateGoldenProgram());
        var source = fused.CudaSource;
        foreach (var intrinsic in new[]
                 {
                     "__fadd_rn(", "__fsub_rn(", "__fmul_rn(", "__fdiv_rn(", "mathblocks_exponential(",
                     "mathblocks_natural_logarithm(", "mathblocks_square_root(", "mathblocks_power(",
                     "mathblocks_maximum(", "mathblocks_complex_make(", "mathblocks_complex_magnitude(", "fabsf(",
                     "atomicOr(invalid_mask, invalid_bits)", "__shfl_xor_sync(0xffffffffu, invalid_bits, offset)"
                 })
            Assert.Contains(intrinsic, source, StringComparison.Ordinal);
        var body = source[source.IndexOf("__device__ void", StringComparison.Ordinal)..];
        foreach (var line in body.Split('\n'))
        {
            if (line.TrimStart().StartsWith("//", StringComparison.Ordinal) || !line.Contains(" = ", StringComparison.Ordinal))
                continue;
            var expression = line[(line.IndexOf(" = ", StringComparison.Ordinal) + 3)..];
            foreach (var plain in new[] { " + ", " - ", " * ", " / " })
                Assert.False(
                    expression.Contains(plain, StringComparison.Ordinal) && !line.Contains("blockIdx", StringComparison.Ordinal),
                    $"Plain floating-point arithmetic in: {line}");
        }
        foreach (var row in new[]
                 {
                     "const int k34 = isfinite(n32) && isfinite(n3) && mathblocks_elementwise_row_value(" +
                     "mathblocks_elementwise_source_opcode(8), n32, n3, 0.0f, &v34, &g34);",
                     "bool g34 = true;",
                     "if (!g34) mathblocks_nonconvergence_record_elementwise(16);",
                     "const float n34 = k34 ? v34 : n33;",
                     "const int r34 = r32 & k34;",
                     "mathblocks_elementwise_source_opcode(3), n34, 0.0f, 0.0f, &v35, &g35);",
                     "mathblocks_elementwise_source_opcode(12), n35, n4, n1, &v36, &g36);",
                     "const int r36 = r35 & r1 & k36;",
                     "const int b37 = k37;",
                     "const int r37 = r0 & r1;"
                 })
            Assert.Contains(row, source, StringComparison.Ordinal);
        var elementwise = body[body.IndexOf("// node 34", StringComparison.Ordinal)..body.IndexOf("// node 38", StringComparison.Ordinal)];
        // The only mask bit of the elementwise nodes is for the scalar input they take, the exponent of node 34.
        Assert.Contains("if (!isfinite(n3)) invalid |= 0x10000000ULL;", elementwise, StringComparison.Ordinal);
        Assert.Equal(2, elementwise.Split("invalid |= 0x").Length);
        Assert.Contains($"__device__ void {fused.CudaFunctionName}(", source, StringComparison.Ordinal);
        Assert.Contains($"extern \"C\" __global__ void {fused.CudaKernelName}(", source, StringComparison.Ordinal);
        Assert.Equal(source, ReflectedFusedExpression.Create(CreateGoldenProgram()).CudaSource);
    }

    // Replaces the fingerprints with placeholders, so the golden text survives changes to the MathBlocks CUDA source.
    internal static string Normalize(ReflectedFusedExpression fused) => fused.CudaSource
        .Replace(fused.Fingerprint, "<fused-fingerprint>", StringComparison.Ordinal)
        .Replace(fused.Program.Fingerprint, "<program-fingerprint>", StringComparison.Ordinal)
        .Replace(MathBlockCudaDeviceModule.SourceFingerprint, "<source-fingerprint>", StringComparison.Ordinal);

    internal static MathBlockProgram CreateGoldenProgram()
    {
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var x = builder.Input("x", MathBlockType.Vector());
        var y = builder.Input("y", MathBlockType.Vector());
        var mask = builder.Input("mask", MathBlockType.BooleanVector());
        var exponent = builder.Input("exponent", MathBlockType.Scalar());
        var half = builder.Constant(MathBlockValue.Scalar(-0.5f));
        var sum = builder.Apply("vector.add", 1, x, y);
        var difference = builder.Apply("vector.subtract", 1, x, y);
        var product = builder.Apply("vector.multiply", 1, sum, difference);
        var quotient = builder.Apply("vector.divide", 1, product, y);
        var shifted = builder.Apply("vector.add-scalar", 1, quotient, half);
        var scaled = builder.Apply("vector.scale", 1, shifted, half);
        var absolute = builder.Apply("vector.absolute", 1, scaled);
        var sign = builder.Apply("vector.sign", 1, difference);
        var positive = builder.Apply("vector.positive-part", 1, difference);
        var square = builder.Apply("vector.square", 1, positive);
        var root = builder.Apply("vector.square-root", 1, absolute);
        var exponential = builder.Apply("vector.exponential", 1, sign);
        var logarithm = builder.Apply("vector.natural-logarithm", 1, exponential);
        var power = builder.Apply("vector.power", 1, root, exponent);
        var equal = builder.Apply("vector.equal", 1, x, y);
        var less = builder.Apply("vector.less-than", 1, square, power);
        var greater = builder.Apply("vector.greater-than", 1, logarithm, x);
        var both = builder.Apply("boolean-vector.and", 1, less, mask);
        var either = builder.Apply("boolean-vector.or", 1, equal, greater);
        var one = builder.Apply("boolean-vector.xor", 1, both, either);
        var not = builder.Apply("boolean-vector.not", 1, one);
        var selected = builder.Apply("vector.select", 1, not, power, square);
        var complex = builder.Apply("complex-vector.create", 1, selected, x);
        var real = builder.Apply("complex-vector.real", 1, complex);
        var imaginary = builder.Apply("complex-vector.imaginary", 1, complex);
        var magnitude = builder.Apply("complex-vector.magnitude", 1, complex);
        var total = builder.Apply("vector.add", 1, builder.Apply("vector.add", 1, real, imaginary), magnitude);

        // Elementwise forms of both CUDA per-row functions (Scalar and Probability), with broadcast scalars in
        // the second and third masks, a form of a form, and a sibling.
        var fill = builder.Constant(MathBlockValue.Scalar(-1f));
        var angle = builder.Apply("elementwise.scalar.arc-tangent-2", 1, total, exponent, fill);
        var cdf = builder.Apply("elementwise.probability.normal-cdf", 1, angle, fill);
        var clamped = builder.Apply("elementwise.scalar.clamp", 1, cdf, half, y, fill);
        var computed = builder.Apply("elementwise-valid.special.beta", 1, x, y);
        var final = builder.Apply("vector.add", 1, total, clamped);
        var flag = builder.Apply("boolean-vector.and", 1, not, computed);
        return builder.Output("total", final).Output("flag", flag).Output("y", y).Output("power", power).Build();
    }
}
