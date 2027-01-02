using System.Globalization;
using System.Text;

namespace Supprocom.MathBlocks.Cuda;

/// <summary>Defines the Math Block Cuda Device Abi contract.</summary>
public readonly record struct MathBlockCudaDeviceAbi
{
    internal MathBlockCudaDeviceAbi(
        int version,
        int dispatcherBlockSize,
        string dispatchFunctionName,
        string dispatchSignature,
        MathBlockCudaSlotAbi slot,
        MathBlockCudaGraphEdgeAbi graphEdge,
        MathBlockCudaRunAbi run,
        MathBlockCudaValueCodecSchema valueCodecSchema,
        string valueCodecImplementationFingerprint,
        string sourceFingerprint,
        string operationTableFingerprint)
    {
        Version = version;
        DispatcherBlockSize = dispatcherBlockSize;
        DispatchFunctionName = dispatchFunctionName;
        DispatchSignature = dispatchSignature;
        Slot = slot;
        GraphEdge = graphEdge;
        Run = run;
        ValueCodecSchema = valueCodecSchema;
        ValueCodecImplementationFingerprint = valueCodecImplementationFingerprint;
        SourceFingerprint = sourceFingerprint;
        OperationTableFingerprint = operationTableFingerprint;
        ElementwiseRowSignature = MathBlockCudaDeviceModule.ElementwiseRowSignature;
        OperationRowSignature = MathBlockCudaDeviceModule.OperationRowSignature;
        RowFunctionSignatures = MathBlockCudaDeviceModule.RowFunctionSignatures;
        WindowRunSignature = MathBlockCudaDeviceModule.WindowRunSignature;
    }

    /// <summary>Gets the version value.</summary>
    public int Version { get; init; }

    /// <summary>Gets the dispatcher block size value.</summary>
    public int DispatcherBlockSize { get; init; }

    /// <summary>Gets the dispatch function name value.</summary>
    public string DispatchFunctionName { get; init; }

    /// <summary>Gets the dispatch signature value.</summary>
    public string DispatchSignature { get; init; }

    internal MathBlockCudaSlotAbi Slot { get; init; }

    internal MathBlockCudaGraphEdgeAbi GraphEdge { get; init; }

    internal MathBlockCudaRunAbi Run { get; init; }

    /// <summary>Gets the value codec schema value.</summary>
    public MathBlockCudaValueCodecSchema ValueCodecSchema { get; init; }

    /// <summary>Gets the value codec implementation fingerprint value.</summary>
    public string ValueCodecImplementationFingerprint { get; init; }

    /// <summary>Gets the source fingerprint value.</summary>
    public string SourceFingerprint { get; init; }

    /// <summary>Gets the operation table fingerprint value.</summary>
    public string OperationTableFingerprint { get; init; }

    /// <summary>Gets the signature of the single-row elementwise function; it is part of <see cref="Fingerprint"/>.</summary>
    public string ElementwiseRowSignature { get; init; }

    /// <summary>Gets the signature of the function that evaluates one row of an operation; it is part of <see cref="Fingerprint"/>.</summary>
    public string OperationRowSignature { get; init; }

    /// <summary>Gets the signatures of the per-row functions; they are part of <see cref="Fingerprint"/>.</summary>
    public string RowFunctionSignatures { get; init; }

    /// <summary>Gets the signature of the window function; it is part of <see cref="Fingerprint"/>.</summary>
    public string WindowRunSignature { get; init; }

    /// <summary>Gets the fingerprint of the CUDA device ABI contract.</summary>
    public string Fingerprint => MathBlockCudaContractHash.Create(CreateFingerprintMaterial());

    private string CreateFingerprintMaterial()
    {
        var builder = new StringBuilder("mathblocks-cuda-device-abi-v2\n");
        Append(builder, Version);
        Append(builder, DispatcherBlockSize);
        Append(builder, DispatchFunctionName);
        Append(builder, DispatchSignature);
        Append(builder, Slot.Size);
        Append(builder, Slot.ScalarValueOffset);
        Append(builder, Slot.DataPointerOffset);
        Append(builder, Slot.ScratchPointerOffset);
        Append(builder, Slot.BooleanValueOffset);
        Append(builder, Slot.ValidOffset);
        Append(builder, Slot.RowsOffset);
        Append(builder, Slot.ColumnsOffset);
        Append(builder, Slot.CountOffset);
        Append(builder, Slot.CapacityOffset);
        Append(builder, Slot.ScratchBytesOffset);
        Append(builder, GraphEdge.Size);
        Append(builder, GraphEdge.FromOffset);
        Append(builder, GraphEdge.ToOffset);
        Append(builder, GraphEdge.WeightOffset);
        Append(builder, Run.Size);
        Append(builder, Run.StartOffset);
        Append(builder, Run.LengthOffset);
        Append(builder, Run.ValueOffset);
        Append(builder, ValueCodecSchema.Version);
        Append(builder, ValueCodecSchema.Fingerprint);
        Append(builder, ValueCodecImplementationFingerprint);
        Append(builder, SourceFingerprint);
        Append(builder, OperationTableFingerprint);
        Append(builder, ElementwiseRowSignature);
        Append(builder, OperationRowSignature);
        Append(builder, RowFunctionSignatures);
        Append(builder, WindowRunSignature);
        return builder.ToString();
    }

    private static void Append(StringBuilder builder, int value) =>
        builder.Append(value.ToString(CultureInfo.InvariantCulture)).Append('\n');

    private static void Append(StringBuilder builder, string value) =>
        builder.Append(value).Append('\n');
}
