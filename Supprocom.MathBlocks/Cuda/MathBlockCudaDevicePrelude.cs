using System.Globalization;
using System.Text;

namespace Supprocom.MathBlocks.Cuda;

// The device source text that comes before the generated units: one function per domain limit, which the units call, the
// non-convergence counters and the binomial table. A MathBlockDomainOptions value becomes the return value of its function, so the generated units are the
// same text at every option value and only this prelude differs.
internal static class MathBlockCudaDevicePrelude
{
    // The operations whose evaluations can end without converging, by the family dispatcher that records them.
    private static readonly (string Suffix, MathBlockCudaFamily Family, string[] Identities)[] Recorders =
    [
        ("probability", MathBlockCudaFamily.Probability, ["special.regularized-incomplete-beta@1"]),
        (
            "elementwise",
            MathBlockCudaFamily.Elementwise,
            [
                "elementwise.special.regularized-incomplete-beta@1",
                "elementwise-valid.special.regularized-incomplete-beta@1"
            ]),
        (
            "matrix",
            MathBlockCudaFamily.Matrix,
            [
                "matrix.symmetric-eigenvalues@1",
                "matrix.largest-symmetric-eigenvalue@1",
                "matrix.smallest-symmetric-eigenvalue@1",
                "matrix.spectral-norm@1"
            ]),
        ("graph", MathBlockCudaFamily.Graph, ["graph.algebraic-connectivity@1"])
    ];

    // The per-row functions of the consumer-visible device source: one function per simple scalar operation (mathblocks_row_<op>), the value helpers the
    // dispatch's scalar cases call (mathblocks_row_value_<op>), and mathblocks_row_sum. They do not depend on the domain options, so every source has the same text.
    // The generated source's default block (MathBlocks.CudaSourceGenerator) carries the same text; a test compares the two.
#pragma warning disable MA0136
    internal const string RowFunctions = """
// Per-row arithmetic for a consumer's fused kernel: mathblocks_row_<op> evaluates one row of the scalar operation with the dispatch's bits.
// Each returns whether the row is valid (every argument finite and the value finite), and writes the value, or fill when the row is invalid, to *result.
// No fused multiply-add, no flushing, no slot access and no synchronization.
// The generated units define mathblocks_square_root; it is declared here so the row function can call it.
__device__ float mathblocks_square_root(float value);
static __device__ __forceinline__ bool mathblocks_row_finish(bool valid, float value, float fill, float* result) { *result = valid ? value : fill; return valid; }

// The value of each operation on its arguments, as the dispatch computes it: the dispatch and the row functions both call these.
// a + b, rounded to nearest
static __device__ __forceinline__ float mathblocks_row_value_add(float a, float b) { return __fadd_rn(a, b); }
// a - b, rounded to nearest
static __device__ __forceinline__ float mathblocks_row_value_subtract(float a, float b) { return __fsub_rn(a, b); }
// a * b, rounded to nearest
static __device__ __forceinline__ float mathblocks_row_value_multiply(float a, float b) { return __fmul_rn(a, b); }
// a / b, rounded to nearest
static __device__ __forceinline__ float mathblocks_row_value_divide(float a, float b) { return __fdiv_rn(a, b); }
// |a|
static __device__ __forceinline__ float mathblocks_row_value_absolute(float a) { return fabsf(a); }
// the square root of a, rounded to nearest whatever the compiler's --prec-sqrt
static __device__ __forceinline__ float mathblocks_row_value_square_root(float a) { return __fsqrt_rn(a); }

// The row functions. Valid when the arguments and the value are finite.
// a + b; invalid when the sum overflows
static __device__ __forceinline__ bool mathblocks_row_add(float a, float b, float fill, float* result)
{
    float value = mathblocks_row_value_add(a, b);
    return mathblocks_row_finish(isfinite(a) && isfinite(b) && isfinite(value), value, fill, result);
}
// a - b; invalid when the difference overflows
static __device__ __forceinline__ bool mathblocks_row_subtract(float a, float b, float fill, float* result)
{
    float value = mathblocks_row_value_subtract(a, b);
    return mathblocks_row_finish(isfinite(a) && isfinite(b) && isfinite(value), value, fill, result);
}
// a * b; invalid when the product overflows
static __device__ __forceinline__ bool mathblocks_row_multiply(float a, float b, float fill, float* result)
{
    float value = mathblocks_row_value_multiply(a, b);
    return mathblocks_row_finish(isfinite(a) && isfinite(b) && isfinite(value), value, fill, result);
}
// a / b; invalid when b is 0.0f or the quotient overflows
static __device__ __forceinline__ bool mathblocks_row_divide(float a, float b, float fill, float* result)
{
    float value = mathblocks_row_value_divide(a, b);
    return mathblocks_row_finish(isfinite(a) && isfinite(b) && isfinite(value), value, fill, result);
}
// |a|
static __device__ __forceinline__ bool mathblocks_row_absolute(float a, float fill, float* result)
{
    float value = mathblocks_row_value_absolute(a);
    return mathblocks_row_finish(isfinite(a) && isfinite(value), value, fill, result);
}
// the square root of a; invalid when a is negative
static __device__ __forceinline__ bool mathblocks_row_square_root(float a, float fill, float* result)
{
    float value = mathblocks_square_root(a);
    return mathblocks_row_finish(isfinite(a) && isfinite(value), value, fill, result);
}
// The sum of values[0..count) added left to right from 0.0f with mathblocks_row_add's rule; stops at the first invalid step and gives false with fill. A count of 0 gives 0.0.
static __device__ __forceinline__ bool mathblocks_row_sum(const float* values, int count, float fill, float* result)
{
    float sum = 0.0f;
    for (int index = 0; index < count; index++)
    {
        if (!mathblocks_row_add(sum, values[index], fill, &sum))
            return mathblocks_row_finish(false, 0.0f, fill, result);
    }
    return mathblocks_row_finish(true, sum, fill, result);
}
""";
#pragma warning restore MA0136

    // The identities that have a counter slot; the counters are indexed by position in MathBlockCudaDeviceModule.Operations.
    internal static IEnumerable<string> CountedIdentities
    {
        get
        {
            foreach (var recorder in Recorders)
            {
                foreach (var identity in recorder.Identities)
                    yield return identity;
            }
        }
    }

    internal const string RuntimeLimitsSymbol = "mathblocks_runtime_limits";

    internal static string CreateRuntime(MathBlockDomainOptions domain, IReadOnlyList<string> operations)
    {
        var text = new StringBuilder(4096);
        text.Append("// MathBlocks runtime domain limits and non-convergence counters.\n#define MATHBLOCKS_DOMAIN_PRELUDE 1\n");
        if (domain.Precision == MathBlockPrecision.Double)
        {
            text.Append("// MathBlocks precision: double.\n#define MATHBLOCKS_PRECISION_DOUBLE 1\n");
            if (domain.DoubleRoute == MathBlockDoubleRoute.Emulated)
                text.Append("// MathBlocks double route: emulated from 32-bit integer operations.\n#define MATHBLOCKS_DOUBLE_ROUTE_EMULATED 1\n");
        }

        text.Append(
            "struct MathBlocksRuntimeLimits\n{\n" +
            "    int explicit_subset_size;\n" +
            "    int state_count;\n" +
            "    int generated_vector_length;\n" +
            "    int submodular_set_function_values;\n" +
            "    int shapley_coalition_values;\n" +
            "    int choquet_player_count;\n" +
            "    int maximal_minor_columns;\n" +
            "    int totally_nonnegative_size;\n" +
            "    int matrix_size;\n" +
            "    int iteration_count;\n" +
            "    int incomplete_beta_maximum_iterations;\n" +
            "    float incomplete_beta_tolerance;\n" +
            "    int incomplete_beta_policy;\n" +
            "    int matrix_exponential_taylor_terms;\n" +
            "    int cube_root_newton_steps;\n" +
            "    int jacobi_policy;\n" +
            "    int jacobi_rotation_multiplier;\n};\n");
        text.Append("extern \"C\" __constant__ MathBlocksRuntimeLimits ").Append(RuntimeLimitsSymbol).Append(";\n");
        RuntimeLimit(text, "explicit_subset_size");
        RuntimeLimit(text, "state_count");
        RuntimeLimit(text, "generated_vector_length");
        RuntimeLimit(text, "submodular_set_function_values");
        RuntimeLimit(text, "shapley_coalition_values");
        RuntimeLimit(text, "choquet_player_count");
        RuntimeLimit(text, "maximal_minor_columns");
        RuntimeLimit(text, "totally_nonnegative_size");
        RuntimeLimit(text, "matrix_size");
        RuntimeLimit(text, "iteration_count");
        RuntimeLimit(text, "incomplete_beta_maximum_iterations");
        text.Append("static __device__ __forceinline__ float mathblocks_limit_incomplete_beta_tolerance() { return ")
            .Append(RuntimeLimitsSymbol).Append(".incomplete_beta_tolerance; }\n");
        RuntimeLimit(text, "incomplete_beta_policy");
        RuntimeLimit(text, "matrix_exponential_taylor_terms");
        RuntimeLimit(text, "cube_root_newton_steps");
        RuntimeLimit(text, "jacobi_policy");
        text.Append("static __device__ __forceinline__ long long mathblocks_limit_jacobi_rotation_budget(int size) { return (long long)")
            .Append(RuntimeLimitsSymbol).Append(".jacobi_rotation_multiplier * size * size; }\n");
        Limit(text, "elementwise_source_count", ElementwiseMathBlocks.SourceCount);
        AppendGlobalsAndRows(text, operations);
        return text.ToString();
    }

    internal static string Create(MathBlockDomainOptions domain, IReadOnlyList<string> operations)
    {
        var text = new StringBuilder(4096);
        text.Append(MathBlockCudaFlushToZeroGuard.Text.ReplaceLineEndings("\n"));
        // The macro makes the generated source skip its own default definitions of the same functions (MathBlocks.CudaSourceGenerator), so
        // each function is defined once, with this domain's value.
        text.Append("// MathBlocks domain limits and non-convergence counters.\n#define MATHBLOCKS_DOMAIN_PRELUDE 1\n");
        // Single adds nothing, so its source and fingerprint are the text of earlier versions. Double names its precision and, when emulated, its route,
        // so the fingerprint differs for each; the generated operations do not read these macros yet.
        if (domain.Precision == MathBlockPrecision.Double)
        {
            text.Append("// MathBlocks precision: double.\n#define MATHBLOCKS_PRECISION_DOUBLE 1\n");
            if (domain.DoubleRoute == MathBlockDoubleRoute.Emulated)
                text.Append("// MathBlocks double route: emulated from 32-bit integer operations.\n#define MATHBLOCKS_DOUBLE_ROUTE_EMULATED 1\n");
        }

        Limit(text, "explicit_subset_size", domain.MaximumExplicitSubsetSize);
        Limit(text, "state_count", domain.MaximumStateCount);
        Limit(text, "generated_vector_length", domain.MaximumGeneratedVectorLength);
        Limit(text, "submodular_set_function_values", domain.MaximumSubmodularSetFunctionValues);
        Limit(text, "shapley_coalition_values", domain.MaximumShapleyCoalitionValues);
        Limit(text, "choquet_player_count", domain.MaximumChoquetPlayerCount);
        Limit(text, "maximal_minor_columns", domain.MaximumMaximalMinorColumns);
        Limit(text, "totally_nonnegative_size", domain.MaximumTotallyNonnegativeSize);
        Limit(text, "matrix_size", domain.MaximumMatrixSize);
        Limit(text, "iteration_count", domain.MaximumIterationCount);
        Limit(text, "incomplete_beta_maximum_iterations", domain.IncompleteBetaMaximumIterations);
        text.Append("static __device__ __forceinline__ float mathblocks_limit_incomplete_beta_tolerance() { return ")
            .Append(SingleLiteral(domain.IncompleteBetaTolerance)).Append("; }\n");
        Limit(text, "incomplete_beta_policy", (int)domain.IncompleteBetaNonConvergence);
        Limit(text, "matrix_exponential_taylor_terms", domain.MatrixExponentialTaylorTerms);
        Limit(text, "cube_root_newton_steps", domain.CubeRootNewtonSteps);
        Limit(text, "jacobi_policy", (int)domain.JacobiNonConvergence);
        text.Append("static __device__ __forceinline__ long long mathblocks_limit_jacobi_rotation_budget(int size) { return (long long)")
            .Append(domain.JacobiRotationMultiplier.ToString(CultureInfo.InvariantCulture))
            .Append(" * size * size; }\n");
        Limit(text, "elementwise_source_count", ElementwiseMathBlocks.SourceCount);
        AppendGlobalsAndRows(text, operations);
        return text.ToString();
    }

    private static void AppendGlobalsAndRows(StringBuilder text, IReadOnlyList<string> operations)
    {
        text.Append("extern \"C\" __constant__ int ").Append(MathBlockCudaDeviceModule.AbiVersionSymbol).Append(" = ")
            .Append(MathBlockCudaDeviceModule.AbiVersion.ToString(CultureInfo.InvariantCulture)).Append(";\n");
        text.Append("__device__ unsigned long long ").Append(MathBlockCudaDeviceModule.NonConvergenceCountsSymbol).Append('[')
            .Append(Math.Max(1, operations.Count).ToString(CultureInfo.InvariantCulture)).Append("];\n");
        text.Append("static __device__ __forceinline__ void mathblocks_nonconvergence_add(int slot) { atomicAdd(&")
            .Append(MathBlockCudaDeviceModule.NonConvergenceCountsSymbol).Append("[slot], 1ull); }\n");
        // The binomial table and its accessors: the translation unit reaches the table through these two functions only, so the generator's
        // default prelude can define them as a load that returns 0 and a store that does nothing.
        text.Append("__device__ float ").Append(MathBlockCudaDeviceModule.BinomialTableSymbol).Append('[')
            .Append(MathBlockCudaDeviceModule.BinomialTableEntryCount.ToString(CultureInfo.InvariantCulture)).Append("];\n");
        text.Append("static __device__ __forceinline__ float mathblocks_binomial_table_load(int index) { return ")
            .Append(MathBlockCudaDeviceModule.BinomialTableSymbol).Append("[index]; }\n");
        text.Append("static __device__ __forceinline__ void mathblocks_binomial_table_store(int index, float value) { ")
            .Append(MathBlockCudaDeviceModule.BinomialTableSymbol).Append("[index] = value; }\n");
        foreach (var (suffix, family, identities) in Recorders)
            AppendRecorder(text, suffix, family, identities, operations);
        text.Append(RowFunctions.ReplaceLineEndings("\n")).Append('\n');
    }

    private static void RuntimeLimit(StringBuilder text, string name) =>
        text.Append("static __device__ __forceinline__ int mathblocks_limit_").Append(name).Append("() { return ")
            .Append(RuntimeLimitsSymbol).Append('.').Append(name).Append("; }\n");

    private static void Limit(StringBuilder text, string name, int value) =>
        text.Append("static __device__ __forceinline__ int mathblocks_limit_").Append(name).Append("() { return ")
            .Append(value.ToString(CultureInfo.InvariantCulture)).Append("; }\n");

    private static void AppendRecorder(
        StringBuilder text,
        string suffix,
        MathBlockCudaFamily family,
        string[] identities,
        IReadOnlyList<string> operations)
    {
        text.Append("static __device__ void mathblocks_nonconvergence_record_").Append(suffix).Append("(int opcode)\n{\n    switch (opcode)\n    {\n");
        foreach (var identity in identities)
        {
            var index = IndexOf(operations, identity);
            var feature = MathBlockCudaFeatureIndex.Resolve(identity);
            if (feature.Family != family)
                throw new InvalidOperationException($"CUDA operation '{identity}' is not in the {family} family.");
            text.Append("        case ").Append(feature.Opcode.ToString(CultureInfo.InvariantCulture))
                .Append(": mathblocks_nonconvergence_add(").Append(index.ToString(CultureInfo.InvariantCulture)).Append("); break;\n");
        }

        text.Append("        default: break;\n    }\n}\n");
    }

    private static int IndexOf(IReadOnlyList<string> operations, string identity)
    {
        for (var index = 0; index < operations.Count; index++)
        {
            if (string.Equals(operations[index], identity, StringComparison.Ordinal))
                return index;
        }

        throw new InvalidOperationException($"CUDA operation '{identity}' is not registered.");
    }

    // A C++ single-precision literal that reads back as the same value.
    private static string SingleLiteral(float value)
    {
        var text = value.ToString("R", CultureInfo.InvariantCulture);
        return (text.AsSpan().IndexOfAny('.', 'E') < 0 ? text + ".0" : text) + "f";
    }
}
