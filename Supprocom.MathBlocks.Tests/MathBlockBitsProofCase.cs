namespace Supprocom.MathBlocks.Tests;

/// <summary>One implementation of one bit-level function in one precision, with its proof against the bit-level reference and its timing.</summary>
internal sealed record MathBlockBitsProofCase(
    string Function,
    int Bits,
    string Candidate,
    MathBlockBitsKind Kind,
    MathBlockBitsResult Result,
    bool Available,
    Func<MathBlockBitsMode, MathBlockBitsProof> Prove,
    Func<MathBlockBitsDataset, double> Time,
    Func<long, long, ulong> Checksum)
{
    /// <summary>Gets the name a test case shows.</summary>
    public string Name => $"{Function}/{Bits}/{Candidate}";
}
