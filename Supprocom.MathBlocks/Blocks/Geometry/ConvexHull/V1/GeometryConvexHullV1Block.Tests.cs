namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies the <c>geometry.convex-hull@1</c> operation contract.</summary>
public sealed class GeometryConvexHullV1BlockTests
{
    /// <summary>Checks the <c>geometry.convex-hull@1</c> operation contract.</summary>
    [Fact]
    [Trait("Category", "BlockContract")]
    public void ContractIsValid() => MathBlockFeatureContractAssertions.Verify("geometry.convex-hull@1");

    /// <summary>Checks the <c>geometry.convex-hull@1</c> warm latency bar.</summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void WarmLatencyIsWithinItsBar() => MathBlockFeatureContractAssertions.VerifyWarmLatency("geometry.convex-hull@1");
}
