namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies the <c>scalar.cube-root@1</c> operation contract.</summary>
public sealed class ScalarCubeRootV1BlockTests
{
    /// <summary>Checks the <c>scalar.cube-root@1</c> operation contract.</summary>
    [Fact]
    [Trait("Category", "BlockContract")]
    public void ContractIsValid() => MathBlockFeatureContractAssertions.Verify("scalar.cube-root@1");

    /// <summary>Checks the <c>scalar.cube-root@1</c> warm latency bar.</summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void WarmLatencyIsWithinItsBar() => MathBlockFeatureContractAssertions.VerifyWarmLatency("scalar.cube-root@1");
}
