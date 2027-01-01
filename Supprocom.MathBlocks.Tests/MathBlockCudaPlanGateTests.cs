using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Verifies without a CUDA device that the CUDA planner accepts the programs the CUDA tests compile from prototype inputs:
/// it runs the harness planner (<c>PlanCUDA</c> of every node and
/// the layout of the arena), and the plan must not throw. A plan that throws here would fail the CUDA test before any kernel runs.
/// </summary>
public sealed class MathBlockCudaPlanGateTests
{
    /// <summary>Gets the names of the self-compiled CUDA cases.</summary>
    public static TheoryData<string> SelfCompiledNames => MathBlockCudaWorkerTests.SelfCompiledCaseNames;

    /// <summary>Gets the identities of every Standard operation.</summary>
    public static TheoryData<string> Identities => [.. MathBlockCatalog.Standard.Operations.Select(operation => operation.Identity).Order(StringComparer.Ordinal)];

    /// <summary>Verifies the planner accepts every self-compiled case.</summary>
    [Theory]
    [MemberData(nameof(SelfCompiledNames))]
    [Trait("Category", "InvalidState")]
    public void CUDAPlanAcceptsEverySelfCompiledCase(string name)
    {
        ArgumentException.ThrowIfNullOrEmpty(name);
        var (program, inputs) = MathBlockCudaWorkerTests.SelfCompiledCases[name]();
        Plan(program, inputs);
    }

    /// <summary>Verifies the planner accepts a program of each operation compiled from its regression sample.</summary>
    [Theory]
    [MemberData(nameof(Identities))]
    [Trait("Category", "InvalidState")]
    public void CUDAPlanAcceptsEachOperationCompiledFromItsSample(string identity)
    {
        ArgumentException.ThrowIfNullOrEmpty(identity);
        var separator = identity.LastIndexOf('@');
        var operation = MathBlockCatalog.Standard.Get(
            identity[..separator],
            int.Parse(identity[(separator + 1)..], System.Globalization.CultureInfo.InvariantCulture));
        var sample = operation.RegressionCases[0].Inputs.ToArray();
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var nodes = sample.Select((input, index) => builder.Input($"input-{index}", input.Type)).ToArray();
        Plan(builder.Output("result", builder.Apply(operation.Identifier, operation.Version, nodes)).Build(), sample);
    }

    private static void Plan(MathBlockProgram program, MathBlockValue[] inputs)
    {
        var named = inputs.Select((input, index) => (Name: $"input-{index}", Input: input))
            .ToDictionary(item => item.Name, item => item.Input, StringComparer.Ordinal);
        _ = MathBlockCudaHarness.Plan(program, named, MathBlockDomainOptions.Default, MathBlockCudaDeviceModule.DispatcherBlockSize);
    }
}
