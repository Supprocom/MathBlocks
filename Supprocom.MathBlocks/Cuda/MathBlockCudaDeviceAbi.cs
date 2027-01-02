using System.Globalization;
using System.Text;

namespace Supprocom.MathBlocks.Cuda;

/// <summary>Defines the Math Block Cuda Device Abi contract.</summary>
/// <param name="Version">The version value.</param>
/// <param name="DispatcherBlockSize">The dispatcher block size value.</param>
/// <param name="DispatchFunctionName">The dispatch function name value.</param>
/// <param name="DispatchSignature">The dispatch signature value.</param>
/// <param name="Slot">The slot value.</param>
/// <param name="GraphEdge">The graph edge value.</param>
/// <param name="Run">The run value.</param>
/// <param name="ValueCodecSchema">The value codec schema value.</param>
/// <param name="ValueCodecImplementationFingerprint">The value codec implementation fingerprint value.</param>
/// <param name="SourceFingerprint">The source fingerprint value.</param>
/// <param name="OperationTableFingerprint">The operation table fingerprint value.</param>
public readonly record struct MathBlockCudaDeviceAbi(
    int Version,
    int DispatcherBlockSize,
    string DispatchFunctionName,
    string DispatchSignature,
    MathBlockCudaSlotAbi Slot,
    MathBlockCudaGraphEdgeAbi GraphEdge,
    MathBlockCudaRunAbi Run,
    MathBlockCudaValueCodecSchema ValueCodecSchema,
    string ValueCodecImplementationFingerprint,
    string SourceFingerprint,
    string OperationTableFingerprint)
{
    /// <summary>Gets the signature of the single-row elementwise function; it is part of <see cref="Fingerprint"/>.</summary>
    public string ElementwiseRowSignature { get; init; } = MathBlockCudaDeviceModule.ElementwiseRowSignature;

    /// <summary>Gets the signature of the function that evaluates one row of an operation; it is part of <see cref="Fingerprint"/>.</summary>
    public string OperationRowSignature { get; init; } = MathBlockCudaDeviceModule.OperationRowSignature;

    /// <summary>Gets the signatures of the per-row functions; they are part of <see cref="Fingerprint"/>.</summary>
    public string RowFunctionSignatures { get; init; } = MathBlockCudaDeviceModule.RowFunctionSignatures;

    /// <summary>Gets the signature of the window function; it is part of <see cref="Fingerprint"/>.</summary>
    public string WindowRunSignature { get; init; } = MathBlockCudaDeviceModule.WindowRunSignature;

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
