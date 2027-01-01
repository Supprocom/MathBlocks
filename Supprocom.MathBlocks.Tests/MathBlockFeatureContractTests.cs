namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies the shared contract of every operation that has its own folder.</summary>
public sealed class MathBlockFeatureContractTests
{
    /// <summary>
    /// Gets the identity of every Standard operation that isn't one of the generated window and elementwise forms.
    /// </summary>
    public static TheoryData<string> Identities
    {
        get
        {
            var generated = MathBlockWindowTestSupport.Windowed.Operations
                .Concat(MathBlockWindowMaskedTestSupport.Masked.Operations)
                .Concat(MathBlockElementwiseTestSupport.Elementwise.Operations)
                .Select(operation => operation.Identity)
                .ToHashSet(StringComparer.Ordinal);
            var identities = new TheoryData<string>();
            foreach (var operation in MathBlockCatalog.Standard.Operations)
                if (!generated.Contains(operation.Identity))
                    identities.Add(operation.Identity);
            return identities;
        }
    }

    /// <summary>Checks the operation contract.</summary>
    /// <param name="identity">The identity of the operation.</param>
    [Theory]
    [MemberData(nameof(Identities))]
    [Trait("Category", "BlockContract")]
    public void ContractIsValid(string identity) => MathBlockFeatureContractAssertions.Verify(identity);

    /// <summary>Checks the warm latency bar of the operation.</summary>
    /// <param name="identity">The identity of the operation.</param>
    [Theory]
    [MemberData(nameof(Identities))]
    [Trait("Category", "Performance")]
    public void WarmLatencyIsWithinItsBar(string identity) => MathBlockFeatureContractAssertions.VerifyWarmLatency(identity);
}
