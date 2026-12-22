namespace Supprocom.MathBlocks.ExternalConsumer;

internal sealed record Prepared(
    IReadOnlyList<MathBlockCudaOperationContract> Contracts,
    GateCase[] Cases,
    Chunk[] Chunks,
    string Fingerprint);
