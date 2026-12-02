namespace Supprocom.MathBlocks.Tests.PrecisionProof;

/// <summary>Contains tests of the owner's choice rule on synthetic timings: a candidate wins only if it is bit-identical and faster in both passes by more than the pass-to-pass spread.</summary>
public sealed class ChoiceRuleTests
{
    private static readonly ChoiceKey Key = new("scalar.floor", "Single", "coreclr", "cpu");

    /// <summary>A bit-identical candidate that is faster in both passes by more than the spread is chosen.</summary>
    [Fact]
    public void FasterInBothPassesBeyondTheSpreadIsChosen()
    {
        var entry = ChoiceRule.Decide(Key, 10d, 10.2d, [new ChoiceCandidate("hw", 5d, 5.1d, ChoiceParity.Equal)]);
        Assert.Equal("hw", entry.Chosen);
        Assert.Equal(5d, entry.MarginA!.Value, 9);
        Assert.Equal(5.1d, entry.MarginB!.Value, 9);
        Assert.True(entry.Spread < entry.MarginA);
    }

    /// <summary>Equal bits and a positive margin in both passes, but the margin is inside the spread: the reference stays.</summary>
    [Fact]
    public void MarginInsideTheSpreadKeepsTheReference()
    {
        // The reference moved from 10 to 14 between the passes, so a margin of 2 in each pass is inside the spread of 4.
        var entry = ChoiceRule.Decide(Key, 10d, 14d, [new ChoiceCandidate("hw", 8d, 12d, ChoiceParity.Equal)]);
        Assert.Equal(ChoiceRule.ReferenceName, entry.Chosen);
        Assert.Contains("spread", entry.Reason, StringComparison.Ordinal);
    }

    /// <summary>A margin equal to the spread is not larger than it: the reference stays.</summary>
    [Fact]
    public void MarginEqualToTheSpreadKeepsTheReference()
    {
        var entry = ChoiceRule.Decide(Key, 10d, 12d, [new ChoiceCandidate("hw", 8d, 10d, ChoiceParity.Equal)]);
        Assert.Equal(ChoiceRule.ReferenceName, entry.Chosen);
    }

    /// <summary>A candidate that is faster in one pass only is not chosen, whatever the other pass says.</summary>
    [Fact]
    public void PositiveInOnePassOnlyKeepsTheReference()
    {
        var entry = ChoiceRule.Decide(Key, 10d, 10d, [new ChoiceCandidate("hw", 2d, 10.5d, ChoiceParity.Equal)]);
        Assert.Equal(ChoiceRule.ReferenceName, entry.Chosen);
        Assert.Contains("not faster in both passes", entry.Reason, StringComparison.Ordinal);
    }

    /// <summary>A candidate that differs from the reference in any bit is not chosen, however fast it is.</summary>
    [Fact]
    public void BitMismatchKeepsTheReferenceWhateverTheSpeed()
    {
        var entry = ChoiceRule.Decide(Key, 100d, 100d, [new ChoiceCandidate("hw", 1d, 1d, ChoiceParity.Different)]);
        Assert.Equal(ChoiceRule.ReferenceName, entry.Chosen);
        Assert.Contains("bit mismatch", entry.Reason, StringComparison.Ordinal);
    }

    /// <summary>A candidate with no parity result is not proven and is not chosen.</summary>
    [Fact]
    public void MissingParityKeepsTheReference()
    {
        var entry = ChoiceRule.Decide(Key, 100d, 100d, [new ChoiceCandidate("hw", 1d, 1d, ChoiceParity.Missing)]);
        Assert.Equal(ChoiceRule.ReferenceName, entry.Chosen);
    }

    /// <summary>A candidate timed in one pass only is not chosen.</summary>
    [Fact]
    public void CandidateMissingFromAPassKeepsTheReference()
    {
        var entry = ChoiceRule.Decide(Key, 100d, 100d, [new ChoiceCandidate("hw", 1d, null, ChoiceParity.Equal)]);
        Assert.Equal(ChoiceRule.ReferenceName, entry.Chosen);
    }

    /// <summary>A NaN time (a skipped or failed cell) never wins.</summary>
    [Fact]
    public void NotANumberKeepsTheReference()
    {
        var entry = ChoiceRule.Decide(Key, 100d, 100d, [new ChoiceCandidate("hw", double.NaN, 1d, ChoiceParity.Equal)]);
        Assert.Equal(ChoiceRule.ReferenceName, entry.Chosen);
    }

    /// <summary>Of several candidates that pass, the one with the larger smaller margin is chosen.</summary>
    [Fact]
    public void BestOfSeveralPassingCandidatesIsChosen()
    {
        var entry = ChoiceRule.Decide(
            Key,
            10d,
            10d,
            [
                new ChoiceCandidate("slow", 6d, 6d, ChoiceParity.Equal),
                new ChoiceCandidate("fast", 3d, 3d, ChoiceParity.Equal),
                new ChoiceCandidate("wrong", 1d, 1d, ChoiceParity.Different)
            ]);
        Assert.Equal("fast", entry.Chosen);
    }

    /// <summary>With no candidate the reference is chosen and the reason says so.</summary>
    [Fact]
    public void NoCandidatesChoosesTheReference()
    {
        var entry = ChoiceRule.Decide(Key, 10d, 10d, []);
        Assert.Equal(ChoiceRule.ReferenceName, entry.Chosen);
        Assert.Equal("no candidates", entry.Reason);
    }
}
