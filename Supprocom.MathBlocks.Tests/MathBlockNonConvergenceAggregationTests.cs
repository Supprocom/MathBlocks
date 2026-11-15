using System.Reflection;
using System.Text;
using System.Text.RegularExpressions;
using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Checks with NVRTC and without a device that the device source adds to the non-convergence counters once per group of lanes that
/// report the same operation, not once per thread.
/// </summary>
public sealed partial class MathBlockNonConvergenceAggregationTests
{
    private static readonly MethodInfo Compile = typeof(MathBlockCatalog).Assembly
        .GetType("Supprocom.MathBlocks.Cuda.MathBlocksCudaNative", throwOnError: true)!
        .GetMethod(
            "CompilePtxWithoutDevice",
            BindingFlags.Static | BindingFlags.NonPublic | BindingFlags.Public,
            [typeof(string), typeof(string), typeof(string), typeof(bool)])!;

    // A consumer that adds to a counter and calls two of the family recorders, so the add function and the recorders that inline it are
    // all in the PTX.
    private const string Consumer =
        "extern \"C\" __global__ void mathblocks_aggregation_probe(const int* slots, int count)\n{\n" +
        "    int row = blockIdx.x * blockDim.x + threadIdx.x;\n" +
        "    if (row < count && slots[row] >= 0)\n        mathblocks_nonconvergence_add(slots[row]);\n}\n" +
        "extern \"C\" __global__ void mathblocks_aggregation_recorders(const int* opcodes, int count)\n{\n" +
        "    int row = blockIdx.x * blockDim.x + threadIdx.x;\n" +
        "    if (row < count)\n    {\n" +
        "        mathblocks_nonconvergence_record_elementwise(opcodes[row]);\n" +
        "        mathblocks_nonconvergence_record_matrix(opcodes[row]);\n    }\n}\n";

    // The add function as it was before the aggregation: one atomic add per calling thread.
    private const string PerThreadAdd =
        "__device__ unsigned long long mathblocks_nonconvergence_counts[4];\n" +
        "extern \"C\" __global__ void mathblocks_bare_probe(const int* slots, int count)\n{\n" +
        "    int row = blockIdx.x * blockDim.x + threadIdx.x;\n" +
        "    if (row < count && slots[row] >= 0)\n        atomicAdd(&mathblocks_nonconvergence_counts[slots[row]], 1ull);\n}\n";

    [GeneratedRegex(@"^\s*(?:\.visible\s+|\.weak\s+)?\.(?:entry|func)\s+(?:\([^)]*\)\s*)?(?<name>[\w$.]+)", RegexOptions.CultureInvariant | RegexOptions.ExplicitCapture, 5000)]
    private static partial Regex EntryOrFunction();

    [GeneratedRegex(@"^\s*(?:@!?%p\d+\s+)?(?:atom|red)(?:\.\w+)*\.add\.u64\b", RegexOptions.CultureInvariant, 5000)]
    private static partial Regex CounterAdd();

    private static string CompileToPtx(string source, string architecture)
    {
        try
        {
            var bytes = (byte[])Compile.Invoke(null, [source, "mathblocks-aggregation.cu", architecture, false])!;
            return Encoding.UTF8.GetString(bytes).TrimEnd('\0');
        }
        catch (TargetInvocationException exception) when (exception.InnerException is not null)
        {
            throw new InvalidOperationException($"{architecture}: {exception.InnerException.Message}", exception.InnerException);
        }
    }

    private static readonly string[] AggregationInstructions = ["activemask.b32", "match.any.sync.b32", "popc.b32", "%laneid"];

    // The problems of each function that adds to a 64-bit counter: the aggregation instructions it must hold (or must not hold), and a PTX
    // without a counter add at all.
    private static List<string> Problems(string ptx, bool aggregated)
    {
        var problems = new List<string>();
        var adds = 0;
        var name = "(outside any function)";
        var body = new List<string>();
        foreach (var line in ptx.Split('\n'))
        {
            var header = EntryOrFunction().Match(line);
            if (!header.Success)
            {
                body.Add(line);
                if (CounterAdd().IsMatch(line))
                    adds++;
                continue;
            }

            problems.AddRange(MissingInstructions(name, body, aggregated));
            name = header.Groups["name"].Value;
            body.Clear();
        }

        problems.AddRange(MissingInstructions(name, body, aggregated));
        if (adds == 0)
            problems.Add("The PTX has no 64-bit counter add.");
        return problems;
    }

    private static List<string> MissingInstructions(string name, List<string> body, bool aggregated)
    {
        var problems = new List<string>();
        if (!body.Exists(line => CounterAdd().IsMatch(line)))
            return problems;
        foreach (var instruction in AggregationInstructions)
        {
            if (body.Exists(line => line.Contains(instruction, StringComparison.Ordinal)) != aggregated)
                problems.Add($"{name}: {(aggregated ? "no" : "unexpected")} {instruction} around the counter add.");
        }

        return problems;
    }

    /// <summary>
    /// Verifies the device source for the defaults and for configured domain options adds to the counter through activemask, match.any.sync,
    /// popc and the lane id in every function that holds a counter add, for sm_86.
    /// </summary>
    [Theory]
    [Trait("Category", "NvrtcInteropContract")]
    [InlineData(false)]
    [InlineData(true)]
    public void TheCounterAddIsWarpAggregatedFromSm70(bool configured)
    {
        var options = configured
            ? new MathBlockDomainOptions { IncompleteBetaMaximumIterations = 1024, JacobiRotationMultiplier = 512, MaximumStateCount = 8192 }
            : MathBlockDomainOptions.Default;

        var ptx = CompileToPtx(MathBlockCudaDeviceModule.ComposeSource(Consumer, options), "compute_86");

        Assert.Empty(Problems(ptx, aggregated: true));
    }

    /// <summary>Verifies below sm_70, which has no match instruction, the counter add is one atomic add per call.</summary>
    [Fact]
    [Trait("Category", "NvrtcInteropContract")]
    public void TheCounterAddIsOneAtomicPerCallBelowSm70()
    {
        var ptx = CompileToPtx(MathBlockCudaDeviceModule.ComposeSource(Consumer, MathBlockDomainOptions.Default), "compute_61");

        Assert.DoesNotContain("match.any", ptx, StringComparison.Ordinal);
        Assert.Empty(Problems(ptx, aggregated: false));
    }

    /// <summary>Verifies the check rejects a per-thread atomic add for sm_86, and accepts none of the aggregation instructions in it.</summary>
    [Fact]
    [Trait("Category", "NvrtcInteropContract")]
    public void ThePatternCheckRejectsAPerThreadAtomicAdd()
    {
        var ptx = CompileToPtx(PerThreadAdd, "compute_86");

        var problems = Problems(ptx, aggregated: true);

        Assert.Contains(problems, problem => problem.Contains("match.any.sync.b32", StringComparison.Ordinal));
        Assert.Contains(problems, problem => problem.Contains("popc.b32", StringComparison.Ordinal));
        Assert.Empty(Problems(ptx, aggregated: false));
    }
}
