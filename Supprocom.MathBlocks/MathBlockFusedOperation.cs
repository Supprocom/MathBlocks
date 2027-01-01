namespace Supprocom.MathBlocks;

internal sealed class MathBlockFusedOperation
{
    public MathBlockFusedOperation(
        string identity,
        string? scalarIdentity,
        MathBlockFusedOpcode opcode,
        MathBlockFusedKind result,
        params MathBlockFusedKind[] arguments)
    {
        Identity = identity;
        this.scalarIdentity = scalarIdentity;
        Opcode = opcode;
        Result = result;
        Arguments = arguments;
        ElementwiseSource = -1;
    }

    // An elementwise form or sibling. Each source argument is a Number or a broadcast Scalar, at least one a Number,
    // and a form's last argument is its Scalar fill, so the argument kinds are checked per node.
    public MathBlockFusedOperation(string identity, int elementwiseSource, bool sibling)
    {
        Identity = identity;
        scalarIdentity = identity[(identity.IndexOf('.', StringComparison.Ordinal) + 1)..];
        Opcode = sibling ? MathBlockFusedOpcode.ElementwiseValidity : MathBlockFusedOpcode.ElementwiseForm;
        Result = sibling ? MathBlockFusedKind.Flag : MathBlockFusedKind.Number;
        Arguments = [];
        ElementwiseSource = elementwiseSource;
    }

    // The identity under which the row kernel is looked up; null for an operation that computes no row.
    private readonly string? scalarIdentity;
    private MathBlockRowKernel? kernel;
    private MathBlockRowWork work;

    public string Identity { get; }

    // Looked up when first asked for: the catalog is not complete while the operation table is built.
    public MathBlockRowKernel? Kernel => scalarIdentity is null ? null : kernel ??= MathBlockRowKernels.For(scalarIdentity);

    // Looked up when first asked for, like the kernel. An operation that computes no row counts as a block.
    public MathBlockRowWork Work => work != MathBlockRowWork.NotAsked
        ? work
        : work = scalarIdentity is null ? MathBlockRowWork.Block : MathBlockRowKernels.WorkOf(scalarIdentity);

    public MathBlockFusedOpcode Opcode { get; }
    public MathBlockFusedKind Result { get; }
    public MathBlockFusedKind[] Arguments { get; }

    // The index in the elementwise source list (the CUDA source of mathblocks_elementwise_source_opcode), or -1.
    public int ElementwiseSource { get; }

    public bool IsElementwise => ElementwiseSource >= 0;

    // The reason of a result whose vector arguments have different row counts.
    // UGG override: UGG7001
    // Why: the unequal row counts are those of a flag vector and at least one more argument.
    public string UnequalRows =>
        IsElementwise ? MathBlockTypeRules.UnequalElementwiseLengths
        : Result == MathBlockFusedKind.Flag && Arguments.Length > 1 && Arguments[0] == MathBlockFusedKind.Flag
            ? MathBlockTypeRules.UnequalRowCounts
            : MathBlockTypeRules.UnequalLengths;
}
