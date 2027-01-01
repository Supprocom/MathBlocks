namespace Supprocom.MathBlocks;

// One operation of the library: its identity, its causality label, its kernel on the device and how it is created.
internal sealed record MathBlockFeature(
    string Identity,
    MathBlockCausalityInfo Causality,
    MathBlockCudaFamily Family,
    int Opcode,
    Func<MathBlockOperation> Create)
{
    // The kernel of the operation on the device.
    public Cuda.MathBlockCudaFeature Kernel { get; } = new(Identity, Family, Opcode);
}
