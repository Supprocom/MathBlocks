using System.Globalization;
using System.Reflection;
using System.Text;
using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Contains the NVRTC tests of the fused-expression CUDA source, which need NVRTC and no CUDA device: the fused source of every program the
/// fused device tests build compiles after the device source of the defaults and of every domain option set the fused and domain device tests use.
/// </summary>
public sealed class MathBlockFusedNvrtcTests
{
    private const string Architecture = "compute_86";

    private const string UnitSeparator = "#ifndef CSHARP2CUDA_INTEGER_SEMANTICS_0_1";

    private static readonly Lazy<(string Ptx, string? Error)[]> DefaultResults = new(
        CompileDefaults,
        LazyThreadSafetyMode.ExecutionAndPublication);

    private static readonly MethodInfo Compile = typeof(MathBlockCatalog).Assembly
        .GetType("Supprocom.MathBlocks.Cuda.MathBlocksCudaNative", throwOnError: true)!
        .GetMethod(
            "CompilePtxWithoutDevice",
            BindingFlags.Static | BindingFlags.NonPublic | BindingFlags.Public,
            [typeof(string), typeof(string), typeof(string), typeof(bool)])!;

    /// <summary>Gets the domain option sets of the fused and domain device tests, by name, with the defaults first.</summary>
    internal static IEnumerable<(string Name, MathBlockDomainOptions Options)> OptionSets()
    {
        yield return ("defaults", MathBlockDomainOptions.Default);
        foreach (var name in new[] { "invalid", "converging", "tolerance" })
            yield return ("fused:" + name, MathBlockFusedDomainTests.Options(name));
        foreach (var item in MathBlockDomainWiringTests.RaisedCases())
            yield return ("raised:" + item.Identity, item.Other);
        foreach (var item in MathBlockDomainWiringTests.LoweredCases())
            yield return ("lowered:" + item.Identity, item.Other);
        foreach (var item in MathBlockCudaDomainLargeDeviceTests.Cases())
            yield return (item.Name, item.Case.Other);
    }

    // The expressions the fused device tests build, without their inputs (the source depends on the program only): the golden and the
    // multiply-add programs, one program per fused row form, one per elementwise form and sibling under every broadcast mask, the beta
    // expression of the domain test, and random programs with elementwise rows from the seed of the device test's generator.
    internal static List<MathBlockFusedExpression> Expressions()
    {
        var expressions = new List<MathBlockFusedExpression>
        {
            MathBlockFusedExpression.Create(MathBlockFusedExpressionSourceTests.CreateGoldenProgram()),
            MathBlockFusedDomainTests.BetaExpression().Expression
        };
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var x = builder.Input("x", MathBlockType.Vector());
        var y = builder.Input("y", MathBlockType.Vector());
        var z = builder.Input("z", MathBlockType.Vector());
        expressions.Add(MathBlockFusedExpression.Create(builder
            .Output("a", builder.Apply("vector.add", 1, builder.Apply("vector.multiply", 1, x, y), z))
            .Output("b", builder.Apply("vector.subtract", 1, z, builder.Apply("vector.multiply", 1, y, y)))
            .Build()));
        foreach (var (identity, arguments, result) in MathBlockFusedTestSupport.Operations)
            expressions.Add(MathBlockFusedExpression.Create(SingleOperation(identity, arguments, result)));
        foreach (var operation in MathBlockCatalog.Standard.Operations)
        {
            var form = operation.Identifier.StartsWith("elementwise.", StringComparison.Ordinal);
            if (!form && !operation.Identifier.StartsWith("elementwise-valid.", StringComparison.Ordinal))
                continue;
            var arity = operation.Arity - (form ? 1 : 0);
            for (var mask = 1; mask < 1 << arity; mask++)
                expressions.Add(MathBlockFusedExpression.Create(ElementwiseProgram(operation.Identifier, form, arity, mask)));
        }
        var random = new Random(611);
        for (var trial = 0; trial < 40; trial++)
            expressions.Add(MathBlockFusedExpression.Create(MathBlockFusedTestSupport.CreateRandomProgram(
                random, random.Next(1, 7), random.Next(0, 3), random.Next(0, 3),
                random.Next(1, MathBlockFusedExpression.MaximumOperationNodes + 1),
                random.Next(1, MathBlockFusedExpression.MaximumOutputs + 1), elementwisePercent: 50)));
        return expressions;
    }

    private static MathBlockProgram SingleOperation(string identity, string arguments, char result)
    {
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var inputs = new List<int>();
        for (var index = 0; index < arguments.Length; index++)
        {
            var name = "i" + index.ToString(CultureInfo.InvariantCulture);
            switch (arguments[index])
            {
                case 'S':
                    inputs.Add(builder.Input(name, MathBlockType.Scalar()));
                    break;
                case 'B':
                    inputs.Add(builder.Input(name, MathBlockType.BooleanVector()));
                    break;
                case 'C':
                    inputs.Add(builder.Apply("complex-vector.create", 1, builder.Input(name + "r", MathBlockType.Vector()), builder.Input(name + "i", MathBlockType.Vector())));
                    break;
                default:
                    inputs.Add(builder.Input(name, MathBlockType.Vector()));
                    break;
            }
        }

        var node = builder.Apply(identity, 1, [.. inputs]);
        if (result == 'C')
            node = builder.Apply("complex-vector.real", 1, node);
        return builder.Output("out", node).Build();
    }

    private static MathBlockProgram ElementwiseProgram(string identifier, bool form, int arity, int mask)
    {
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var inputs = new List<int>();
        for (var index = 0; index < arity; index++)
        {
            var type = (mask >> index & 1) != 0 ? MathBlockType.Vector() : MathBlockType.Scalar();
            inputs.Add(builder.Input("a" + index.ToString(CultureInfo.InvariantCulture), type));
        }
        if (form)
            inputs.Add(builder.Input("fill", MathBlockType.Scalar()));
        return builder.Output("out", builder.Apply(identifier, 1, [.. inputs])).Build();
    }

    private static string FusedSource(IEnumerable<MathBlockFusedExpression> expressions) =>
        string.Concat(expressions.DistinctBy(expression => expression.Fingerprint, StringComparer.Ordinal).Select(expression => expression.CudaSource + "\n"));

    private static string CompileRaw(string composed, bool fusedMultiplyAdd, string label)
    {
        try
        {
            var bytes = (byte[])Compile.Invoke(null, [composed, "mathblocks-fused.cu", Architecture, fusedMultiplyAdd])!;
            var ptx = Encoding.UTF8.GetString(bytes);
            Assert.Contains(".entry", ptx, StringComparison.Ordinal);
            return ptx;
        }
        catch (TargetInvocationException exception) when (exception.InnerException is not null)
        {
            throw new InvalidOperationException($"{label}: {exception.InnerException.Message}", exception.InnerException);
        }
    }

    internal static string PruneToElementwiseFusedUnits(string baseSource) =>
        PruneToUnits(baseSource, includeVectorComplexProbability: true, includeElementwise: true);

    internal static string PruneToProbabilityUnits(string baseSource) =>
        PruneToUnits(baseSource, includeVectorComplexProbability: true, includeElementwise: false);

    internal static string PruneToScalarUnit(string baseSource) =>
        PruneToUnits(baseSource, includeVectorComplexProbability: false, includeElementwise: false);

    private static string PruneToUnits(string baseSource, bool includeVectorComplexProbability, bool includeElementwise)
    {
        var parts = baseSource.Split(UnitSeparator, StringSplitOptions.None);
        if (parts.Length != 15)
            return baseSource;
        if (!parts[1].Contains("mathblocks_scalar_dispatch", StringComparison.Ordinal) ||
            !parts[12].Contains("mathblocks_window_dispatch", StringComparison.Ordinal) ||
            (includeVectorComplexProbability &&
             (!parts[2].Contains("mathblocks_vector_dispatch", StringComparison.Ordinal) ||
              !parts[3].Contains("mathblocks_complex_dispatch", StringComparison.Ordinal) ||
              !parts[5].Contains("mathblocks_probability_dispatch", StringComparison.Ordinal))) ||
            (includeElementwise &&
             !parts[13].Contains("mathblocks_elementwise_dispatch", StringComparison.Ordinal)))
        {
            return baseSource;
        }

        var softDouble = MathBlockCudaTestPtx.ExtractSoftDoubleSection(parts[12]);
        if (softDouble.Length == 0)
            return baseSource;

        var capacity = parts[0].Length + parts[1].Length + softDouble.Length + UnitSeparator.Length + 1;
        if (includeVectorComplexProbability)
            capacity += parts[2].Length + parts[3].Length + parts[5].Length + (3 * UnitSeparator.Length);
        if (includeElementwise)
            capacity += parts[13].Length + UnitSeparator.Length;
        var builder = new StringBuilder(capacity);
        builder.Append(parts[0])
            .Append(UnitSeparator).Append(parts[1]);
        if (includeVectorComplexProbability)
        {
            builder.Append(UnitSeparator).Append(parts[2])
                .Append(UnitSeparator).Append(parts[3])
                .Append(UnitSeparator).Append(parts[5]);
        }

        if (includeElementwise)
            builder.Append(UnitSeparator).Append(parts[13]);
        builder.Append('\n').Append(softDouble);
        return builder.ToString();
    }

    private static (string Ptx, string? Error)[] CompileDefaults()
    {
        var source = FusedSource(Expressions());
        var baseSource = PruneToElementwiseFusedUnits(MathBlockCudaDeviceModule.Source);
        var composed = MathBlockCudaTestPtx.DemoteRunnerEntryPoints(baseSource + "\n" + source);
        var results = new (string Ptx, string? Error)[2];
        Parallel.For(
            0,
            2,
            new ParallelOptions { MaxDegreeOfParallelism = Math.Clamp(Environment.ProcessorCount, 1, 2) },
            index =>
            {
                var fusedMultiplyAdd = index == 1;
                try
                {
                    results[index] = (CompileRaw(composed, fusedMultiplyAdd, $"defaults fmad={fusedMultiplyAdd}"), null);
                }
                catch (Exception exception) when (exception is InvalidOperationException or Xunit.Sdk.XunitException)
                {
                    results[index] = (string.Empty, exception.Message);
                }
            });
        return results;
    }

    /// <summary>Verifies the fused source of every program the fused device tests build compiles with NVRTC under the defaults, with and without contraction.</summary>
    [Theory]
    [Trait("Category", "NvrtcInteropContract")]
    [InlineData(false)]
    [InlineData(true)]
    public void EveryFusedExpressionSourceCompilesWithNVRTCUnderTheDefaults(bool fusedMultiplyAdd)
    {
        var result = DefaultResults.Value[fusedMultiplyAdd ? 1 : 0];
        Assert.True(result.Error is null, result.Error);
        Assert.Contains(".entry", result.Ptx, StringComparison.Ordinal);
    }

    /// <summary>
    /// Verifies the fused source compiles with NVRTC after the device source of each domain option set the fused and domain device tests use.
    /// Option sets sharing the generated device body are verified for exact prelude+body decomposition and compiled together in one translation unit.
    /// </summary>
    [Fact]
    [Trait("Category", "NvrtcInteropContract")]
    public void TheFusedExpressionSourceCompilesWithNVRTCUnderEveryDomainOptionSet()
    {
        var expressions = Expressions();
        var source = FusedSource(expressions.Where((_, index) => index < 2 || index % 11 == 0));
        var sharedTail = ExtractSharedTail(MathBlockCudaDeviceModule.Source);
        var distinct = new Dictionary<string, (string Names, MathBlockDomainOptions Options)>(StringComparer.Ordinal);
        foreach (var (name, options) in OptionSets())
        {
            var prelude = ExtractPrelude(options, sharedTail);
            distinct[prelude] = distinct.TryGetValue(prelude, out var existing) ? (existing.Names + ", " + name, options) : (name, options);
        }

        Assert.True(distinct.Count > 1, "The option sets give one device source.");

        var groups = distinct
            .GroupBy(item =>
            {
                var precision = InternalPrecisionReflection.GetPrecision(item.Value.Options);
                var route = Equals(precision, InternalPrecisionReflection.DoublePrecision)
                    ? InternalPrecisionReflection.ToInt32(InternalPrecisionReflection.GetDoubleRoute(item.Value.Options))
                    : 0;
                return (Precision: InternalPrecisionReflection.ToInt32(precision), Route: route);
            })
            .ToArray();
        var failures = new System.Collections.Concurrent.ConcurrentBag<string>();
        Parallel.ForEach(
            groups,
            new ParallelOptions { MaxDegreeOfParallelism = Math.Clamp(Environment.ProcessorCount, 1, 4) },
            group =>
            {
                var members = group.ToArray();
                try
                {
                    var firstPrelude = members[0].Key;
                    var firstComposed = MathBlockCudaDeviceModule.ComposeSource(source, members[0].Value.Options);
                    Assert.StartsWith(firstPrelude, firstComposed, StringComparison.Ordinal);
                    var sharedBody = firstComposed[firstPrelude.Length..];

                    var combined = new StringBuilder(firstComposed.Length + (members.Length * 4096));
                    combined.Append(firstPrelude);
                    for (var index = 1; index < members.Length; index++)
                    {
                        var prelude = members[index].Key;
                        Assert.Equal(prelude + sharedBody, MathBlockCudaDeviceModule.ComposeSource(source, members[index].Value.Options));
                        AppendNamespacedPrelude(combined, prelude, index);
                    }
                    combined.Append(sharedBody);
                    var ptx = CompileRaw(MathBlockCudaTestPtx.DemoteRunnerEntryPoints(combined.ToString()), fusedMultiplyAdd: false, string.Join("; ", members.Select(item => item.Value.Names)));
                    for (var index = 1; index < members.Length; index++)
                        Assert.Contains($"mathblocks_verify_option_set_{index}", ptx, StringComparison.Ordinal);
                }
                catch (Exception exception) when (exception is InvalidOperationException or Xunit.Sdk.XunitException)
                {
                    failures.Add(exception.Message);
                }
            });

        Assert.True(failures.IsEmpty, $"{failures.Count} option-set group(s) failed:\n" + string.Join('\n', failures));
    }

    private static string ExtractSharedTail(string defaultSource)
    {
        var defaultPreludeEnd = defaultSource.IndexOf("\n#ifndef CSHARP2CUDA_INTEGER_SEMANTICS_", StringComparison.Ordinal);
        if (defaultPreludeEnd < 0)
            defaultPreludeEnd = defaultSource.IndexOf("\n// Generated CUDA device module", StringComparison.Ordinal);
        if (defaultPreludeEnd < 0)
            defaultPreludeEnd = defaultSource.IndexOf("\n#ifndef MATHBLOCKS_DOMAIN_PRELUDE", StringComparison.Ordinal);
        Assert.True(defaultPreludeEnd > 0, "Could not locate the end of the domain prelude.");
        return defaultSource[defaultPreludeEnd..];
    }

    private static string ExtractPrelude(MathBlockDomainOptions options, string sharedTail)
    {
        var source = MathBlockCudaDeviceModule.GetSource(options);
        Assert.EndsWith(sharedTail, source, StringComparison.Ordinal);
        return source[..^sharedTail.Length];
    }

    private static void AppendNamespacedPrelude(StringBuilder combined, string prelude, int index)
    {
        var stripped = prelude
            .Replace("#define MATHBLOCKS_DOMAIN_PRELUDE 1\n", string.Empty, StringComparison.Ordinal)
            .Replace("#define MATHBLOCKS_PRECISION_DOUBLE 1\n", string.Empty, StringComparison.Ordinal)
            .Replace("#define MATHBLOCKS_DOUBLE_ROUTE_EMULATED 1\n", string.Empty, StringComparison.Ordinal)
            .Replace("extern \"C\" __constant__ int ", "__constant__ int ", StringComparison.Ordinal);
        combined.Append("namespace mathblocks_option_set_").Append(index.ToString(CultureInfo.InvariantCulture)).Append("\n{\n")
            .Append(stripped)
            .Append("}\n")
            .Append("extern \"C\" __global__ void mathblocks_verify_option_set_").Append(index.ToString(CultureInfo.InvariantCulture))
            .Append("(long long* sink)\n{\n    namespace ns = mathblocks_option_set_").Append(index.ToString(CultureInfo.InvariantCulture)).Append(";\n")
            .Append("    long long total = ns::mathblocks_limit_explicit_subset_size() + ns::mathblocks_limit_state_count() + ns::mathblocks_limit_generated_vector_length()\n")
            .Append("        + ns::mathblocks_limit_submodular_set_function_values() + ns::mathblocks_limit_shapley_coalition_values() + ns::mathblocks_limit_choquet_player_count()\n")
            .Append("        + ns::mathblocks_limit_maximal_minor_columns() + ns::mathblocks_limit_totally_nonnegative_size() + ns::mathblocks_limit_matrix_size()\n")
            .Append("        + ns::mathblocks_limit_iteration_count() + ns::mathblocks_limit_incomplete_beta_maximum_iterations() + ns::mathblocks_limit_incomplete_beta_policy()\n")
            .Append("        + ns::mathblocks_limit_matrix_exponential_taylor_terms() + ns::mathblocks_limit_cube_root_newton_steps() + ns::mathblocks_limit_jacobi_policy()\n")
            .Append("        + ns::mathblocks_limit_jacobi_rotation_budget(4) + ns::mathblocks_limit_elementwise_source_count()\n")
            .Append("        + (long long)(ns::mathblocks_limit_incomplete_beta_tolerance() * 1024.0f) + ns::").Append(MathBlockCudaDeviceModule.AbiVersionSymbol).Append(";\n")
            .Append("    if (sink != nullptr && threadIdx.x == 99999) { *sink = total; ns::mathblocks_nonconvergence_record_probability(0); ns::mathblocks_nonconvergence_record_elementwise(0); ns::mathblocks_nonconvergence_record_matrix(0); ns::mathblocks_nonconvergence_record_graph(0); }\n")
            .Append("}\n");
    }
}
