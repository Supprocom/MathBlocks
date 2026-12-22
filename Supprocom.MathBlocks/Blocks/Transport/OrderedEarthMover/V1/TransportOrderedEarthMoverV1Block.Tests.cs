namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies the <c>transport.ordered-earth-mover@1</c> operation contract.</summary>
public sealed class TransportOrderedEarthMoverV1BlockTests
{
    /// <summary>Checks the <c>transport.ordered-earth-mover@1</c> operation contract.</summary>
    [Fact]
    [Trait("Category", "BlockContract")]
    public void ContractIsValid() => MathBlockFeatureContractAssertions.Verify("transport.ordered-earth-mover@1");

    /// <summary>Checks the <c>transport.ordered-earth-mover@1</c> warm latency bar.</summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void WarmLatencyIsWithinItsBar() => MathBlockFeatureContractAssertions.VerifyWarmLatency("transport.ordered-earth-mover@1");
}
