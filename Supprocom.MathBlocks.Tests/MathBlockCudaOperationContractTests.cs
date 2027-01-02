using System.Runtime.InteropServices;
using System.Reflection;
using System.Security.Cryptography;
using System.Text;
using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Contains regression tests for Math Block Cuda Operation Contract Tests.</summary>
[Collection("CudaCard")]
public sealed class MathBlockCudaOperationContractTests
{
    /// <summary>Verifies cudaoperation contract covers the complete catalog and slot abi.</summary>
    [Fact]
    public void CUDAOperationContractCoversTheCompleteCatalogAndSlotABI()
    {
        var expectedIdentities = MathBlockCatalog.Standard.Operations
            .Select(operation => operation.Identity)
            .Order(StringComparer.Ordinal)
            .ToArray();
        var contracts = MathBlockCudaDeviceModule.Operations;

        Assert.Equal(675, contracts.Count);
        Assert.Equal(expectedIdentities, contracts.Select(contract => contract.Identity), StringComparer.Ordinal);
        Assert.Equal(675, contracts.Select(contract => (contract.Family, contract.Opcode)).Distinct().Count());
        Assert.Equal(
            Enum.GetValues<MathBlockCudaOperationFamily>().Order(),
            contracts.Select(contract => contract.Family).Distinct().Order());
        Assert.Equal(MathBlockCudaSlotLayout.Size, Marshal.SizeOf<MathBlockCudaSlotDescriptor>());
        Assert.Equal(
            MathBlockCudaSlotLayout.ScalarValueOffset,
            Marshal.OffsetOf<MathBlockCudaSlotDescriptor>(nameof(MathBlockCudaSlotDescriptor.ScalarValue)).ToInt32());
        Assert.Equal(
            MathBlockCudaSlotLayout.DataPointerOffset,
            Marshal.OffsetOf<MathBlockCudaSlotDescriptor>(nameof(MathBlockCudaSlotDescriptor.DataPointer)).ToInt32());
        Assert.Equal(
            MathBlockCudaSlotLayout.ScratchPointerOffset,
            Marshal.OffsetOf<MathBlockCudaSlotDescriptor>(nameof(MathBlockCudaSlotDescriptor.ScratchPointer)).ToInt32());
        Assert.Equal(
            MathBlockCudaSlotLayout.BooleanValueOffset,
            Marshal.OffsetOf<MathBlockCudaSlotDescriptor>(nameof(MathBlockCudaSlotDescriptor.BooleanValue)).ToInt32());
        Assert.Equal(
            MathBlockCudaSlotLayout.ValidOffset,
            Marshal.OffsetOf<MathBlockCudaSlotDescriptor>(nameof(MathBlockCudaSlotDescriptor.Valid)).ToInt32());
        Assert.Equal(
            MathBlockCudaSlotLayout.RowsOffset,
            Marshal.OffsetOf<MathBlockCudaSlotDescriptor>(nameof(MathBlockCudaSlotDescriptor.Rows)).ToInt32());
        Assert.Equal(
            MathBlockCudaSlotLayout.ColumnsOffset,
            Marshal.OffsetOf<MathBlockCudaSlotDescriptor>(nameof(MathBlockCudaSlotDescriptor.Columns)).ToInt32());
        Assert.Equal(
            MathBlockCudaSlotLayout.CountOffset,
            Marshal.OffsetOf<MathBlockCudaSlotDescriptor>(nameof(MathBlockCudaSlotDescriptor.Count)).ToInt32());
        Assert.Equal(
            MathBlockCudaSlotLayout.CapacityOffset,
            Marshal.OffsetOf<MathBlockCudaSlotDescriptor>(nameof(MathBlockCudaSlotDescriptor.Capacity)).ToInt32());
        Assert.Equal(MathBlockCudaGraphEdgeLayout.Size, Marshal.SizeOf<MathBlockCudaGraphEdgeDescriptor>());
        Assert.Equal(
            MathBlockCudaGraphEdgeLayout.FromOffset,
            Marshal.OffsetOf<MathBlockCudaGraphEdgeDescriptor>(nameof(MathBlockCudaGraphEdgeDescriptor.From)).ToInt32());
        Assert.Equal(
            MathBlockCudaGraphEdgeLayout.ToOffset,
            Marshal.OffsetOf<MathBlockCudaGraphEdgeDescriptor>(nameof(MathBlockCudaGraphEdgeDescriptor.To)).ToInt32());
        Assert.Equal(
            MathBlockCudaGraphEdgeLayout.WeightOffset,
            Marshal.OffsetOf<MathBlockCudaGraphEdgeDescriptor>(nameof(MathBlockCudaGraphEdgeDescriptor.Weight)).ToInt32());
        Assert.Equal(MathBlockCudaRunLayout.Size, Marshal.SizeOf<MathBlockCudaRunDescriptor>());
        Assert.Equal(
            MathBlockCudaRunLayout.StartOffset,
            Marshal.OffsetOf<MathBlockCudaRunDescriptor>(nameof(MathBlockCudaRunDescriptor.Start)).ToInt32());
        Assert.Equal(
            MathBlockCudaRunLayout.LengthOffset,
            Marshal.OffsetOf<MathBlockCudaRunDescriptor>(nameof(MathBlockCudaRunDescriptor.Length)).ToInt32());
        Assert.Equal(
            MathBlockCudaRunLayout.ValueOffset,
            Marshal.OffsetOf<MathBlockCudaRunDescriptor>(nameof(MathBlockCudaRunDescriptor.Value)).ToInt32());

        foreach (var contract in contracts)
        {
            Assert.Equal(MathBlockCudaDeviceModule.DispatcherBlockSize, contract.RequiredBlockSize);
            Assert.True(contract.NativeBlockSize is 1u or 128u);
            Assert.Equal(64, contract.Fingerprint.Length);
            Assert.Equal(64, contract.PerformanceEvidenceFingerprint.Length);
            Assert.NotEmpty(ReadContractRule(contract, "OperandTypeRule"));
            Assert.NotEmpty(ReadContractRule(contract, "OutputTypeRule"));
            Assert.NotEmpty(ReadContractRule(contract, "UnitRule"));
            Assert.NotEmpty(ReadContractRule(contract, "ShapeRule"));
            Assert.NotEmpty(ReadContractRule(contract, "CapacityRule"));
            Assert.NotEmpty(ReadContractRule(contract, "ScratchRule"));
            Assert.NotEmpty(ReadContractRule(contract, "ValidityRule"));
            Assert.NotEmpty(ReadContractRule(contract, "ExecutionRule"));

            var contractCases = contract.GetContractCases();
            Assert.Equal(contract.RegressionCases.Count, contractCases.Count);
            for (var caseIndex = 0; caseIndex < contractCases.Count; caseIndex++)
            {
                var regression = contract.RegressionCases[caseIndex];
                var contractCase = contractCases[caseIndex];
                Assert.Equal(regression.Name, contractCase.Name);
                Assert.Equal(64, contractCase.EvidenceFingerprint.Length);
                Assert.Equal(regression.Inputs.Select(input => input.Type), contractCase.OperandTypes);
                Assert.True(
                    contractCase.Plan.OutputType.Accepts(regression.Expected.Type),
                    $"{contract.Identity}/{regression.Name}: planned {contractCase.Plan.OutputType}, expected {regression.Expected.Type}.");
                Assert.True(
                    contractCase.Plan.OutputCapacity >= PayloadCount(regression.Expected),
                    $"{contract.Identity}/{regression.Name}: planned capacity {contractCase.Plan.OutputCapacity}.");
                var actual = contract.EvaluateCoreCLR(regression.Inputs);
                Assert.True(
                    actual.ApproximatelyEquals(regression.Expected, regression.Tolerance),
                    $"{contract.Identity}/{regression.Name}: CPU contract result differs.");
            }
        }
    }

    /// <summary>Verifies cudadevice module compiles aconsumer owned nested kernel.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void CUDADeviceModuleCompilesAConsumerOwnedNestedKernel()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var add = MathBlockCudaDeviceModule.GetOperation("scalar.add@1");
        var multiply = MathBlockCudaDeviceModule.GetOperation("scalar.multiply@1");
        var source = $$"""
            extern "C" __global__ void external_nested_formula(MathBlockSlot* slots)
            {
                if (blockIdx.x != 0)
                    return;
                const MathBlockSlot* add_inputs[2] = { &slots[0], &slots[1] };
                mathblocks_operation_dispatch(
                    {{(int)add.Family}}, {{add.Opcode}}, add_inputs, 2, &slots[2]);
                const MathBlockSlot* multiply_inputs[2] = { &slots[2], &slots[3] };
                mathblocks_operation_dispatch(
                    {{(int)multiply.Family}}, {{multiply.Opcode}}, multiply_inputs, 2, &slots[4]);
            }
            """;

        var ptx = MathBlockCudaTestPtx.Compile(source, "external-nested-formula.cu", MathBlockDomainOptions.Default);

        Assert.True(ptx.Length > 1_000);
        Assert.Contains(
            ".entry external_nested_formula",
            Encoding.UTF8.GetString(ptx),
            StringComparison.Ordinal);
    }

    /// <summary>Verifies cudaoperation fingerprint changes for each performance field group.</summary>
    [Fact]
    public void CUDAOperationFingerprintChangesForEachPerformanceFieldGroup()
    {
        var operation = MathBlockCatalog.Standard.Get("scalar.add", 1);
        var contract = MathBlockCudaDeviceModule.GetOperation(operation.Identity);
        var performance = operation.PerformanceCase;
        var baseline = CreateContract(operation, contract, performance);

        Assert.Equal(contract.PerformanceEvidenceFingerprint, baseline.PerformanceEvidenceFingerprint);
        Assert.Equal(contract.Fingerprint, baseline.Fingerprint);

        var changedInputs = performance.Inputs.ToArray();
        var first = changedInputs[0];
        changedInputs[0] = MathBlockValue.Scalar(first.AsScalar() + 0.125f, first.Type.Unit);
        var inputChange = CreateContract(
            operation,
            contract,
            new MathBlockPerformanceCase(
                changedInputs,
                performance.Iterations,
                performance.MaximumWarmLatencyMicroseconds));
        var iterationChange = CreateContract(
            operation,
            contract,
            new MathBlockPerformanceCase(
                performance.Inputs,
                checked(performance.Iterations + 1),
                performance.MaximumWarmLatencyMicroseconds));
        var changedLatency = performance.MaximumWarmLatencyMicroseconds == 1_000f
            ? 999f
            : performance.MaximumWarmLatencyMicroseconds + 0.125f;
        var latencyChange = CreateContract(
            operation,
            contract,
            new MathBlockPerformanceCase(
                performance.Inputs,
                performance.Iterations,
                changedLatency));
        var invalidInputsA = performance.Inputs.ToArray();
        invalidInputsA[0] = MathBlockValue.Invalid(first.Type, "Invalid performance input A.");
        var invalidInputsB = performance.Inputs.ToArray();
        invalidInputsB[0] = MathBlockValue.Invalid(first.Type, "Invalid performance input B.");
        var invalidReasonA = CreateContract(
            operation,
            contract,
            new MathBlockPerformanceCase(
                invalidInputsA,
                performance.Iterations,
                performance.MaximumWarmLatencyMicroseconds));
        var invalidReasonB = CreateContract(
            operation,
            contract,
            new MathBlockPerformanceCase(
                invalidInputsB,
                performance.Iterations,
                performance.MaximumWarmLatencyMicroseconds));

        Assert.NotEqual(baseline.PerformanceEvidenceFingerprint, inputChange.PerformanceEvidenceFingerprint, StringComparer.Ordinal);
        Assert.NotEqual(baseline.PerformanceEvidenceFingerprint, iterationChange.PerformanceEvidenceFingerprint, StringComparer.Ordinal);
        Assert.NotEqual(baseline.PerformanceEvidenceFingerprint, latencyChange.PerformanceEvidenceFingerprint, StringComparer.Ordinal);
        Assert.NotEqual(invalidReasonA.PerformanceEvidenceFingerprint, invalidReasonB.PerformanceEvidenceFingerprint, StringComparer.Ordinal);
        Assert.NotEqual(baseline.Fingerprint, inputChange.Fingerprint, StringComparer.Ordinal);
        Assert.NotEqual(baseline.Fingerprint, iterationChange.Fingerprint, StringComparer.Ordinal);
        Assert.NotEqual(baseline.Fingerprint, latencyChange.Fingerprint, StringComparer.Ordinal);
        Assert.NotEqual(invalidReasonA.Fingerprint, invalidReasonB.Fingerprint, StringComparer.Ordinal);
    }

    /// <summary>Verifies cudadevice abifingerprint changes for each public field group.</summary>
    [Fact]
    public void CUDADeviceABIFingerprintChangesForEachPublicFieldGroup()
    {
        var abi = MathBlockCudaDeviceModule.Abi;

        Assert.Equal(MathBlockCudaDeviceModule.AbiFingerprint, abi.Fingerprint);
        Assert.Equal(MathBlockCudaDeviceModule.DispatchSignature, abi.DispatchSignature);
        Assert.Equal(MathBlockCudaDeviceModule.ElementwiseRowSignature, abi.ElementwiseRowSignature);
        Assert.Equal(MathBlockCudaDeviceModule.OperationRowSignature, abi.OperationRowSignature);
        Assert.Equal(MathBlockCudaDeviceModule.WindowRunSignature, abi.WindowRunSignature);
        Assert.Equal(56, MathBlockCudaSlotLayout.Size);
        Assert.Equal(44, MathBlockCudaSlotLayout.CapacityOffset);
        Assert.Equal(48, MathBlockCudaSlotLayout.ScratchBytesOffset);
        Assert.Equal(12, MathBlockCudaGraphEdgeLayout.Size);
        Assert.Equal(8, MathBlockCudaGraphEdgeLayout.WeightOffset);
        Assert.Equal(12, MathBlockCudaRunLayout.Size);
        Assert.Equal(8, MathBlockCudaRunLayout.ValueOffset);
        Assert.Equal(MathBlockCudaValueCodec.Schema, abi.ValueCodecSchema);
        Assert.Equal(
            MathBlockCudaValueCodec.ImplementationFingerprint,
            abi.ValueCodecImplementationFingerprint);
        Assert.Equal(64, abi.SourceFingerprint.Length);
        Assert.Equal(64, abi.OperationTableFingerprint.Length);

        AssertChanged(abi with { DispatchSignature = abi.DispatchSignature + " " });
        AssertChanged(abi with { ElementwiseRowSignature = abi.ElementwiseRowSignature + " " });
        AssertChanged(abi with { OperationRowSignature = abi.OperationRowSignature + " " });
        AssertChanged(abi with { WindowRunSignature = abi.WindowRunSignature + " " });
        AssertChanged(abi with
        {
            ValueCodecSchema = abi.ValueCodecSchema with
            {
                Version = checked(abi.ValueCodecSchema.Version + 1)
            }
        });
        AssertChanged(abi with
        {
            ValueCodecSchema = abi.ValueCodecSchema with
            {
                Definition = abi.ValueCodecSchema.Definition + "\nchanged=1"
            }
        });
        AssertChanged(abi with
        {
            ValueCodecImplementationFingerprint = abi.ValueCodecImplementationFingerprint + "0"
        });

        void AssertChanged(MathBlockCudaDeviceAbi changed) =>
            Assert.NotEqual(abi.Fingerprint, changed.Fingerprint, StringComparer.Ordinal);
    }

    /// <summary>Verifies cudavalue codec round trips every public value kind.</summary>
    [Fact]
    public void CUDAValueCodecRoundTripsEveryPublicValueKind()
    {
        var values = MathBlockCatalog.Standard.Operations
            .SelectMany(operation => operation.RegressionCases)
            .SelectMany(item => item.Inputs.Append(item.Expected))
            .Where(value => value.IsValid)
            .GroupBy(value => value.Type.Kind)
            .ToDictionary(group => group.Key, group => group.First());

        Assert.Equal(
            Enum.GetValues<MathBlockValueKind>().Order(),
            values.Keys.Order());
        var expectedSchemaFingerprint = Convert.ToHexString(
            SHA256.HashData(Encoding.UTF8.GetBytes(
                "mathblocks-cuda-value-codec-schema\n" +
                MathBlockCudaValueCodec.SchemaVersion.ToString(System.Globalization.CultureInfo.InvariantCulture) + "\n" +
                MathBlockCudaValueCodec.SchemaDefinition + "\n")));
        Assert.Equal(expectedSchemaFingerprint, MathBlockCudaValueCodec.SchemaFingerprint);
        Assert.DoesNotContain("\r", MathBlockCudaValueCodec.SchemaDefinition, StringComparison.Ordinal);
        Assert.Equal(64, MathBlockCudaValueCodec.SchemaFingerprint.Length);
        Assert.Equal(64, MathBlockCudaValueCodec.ImplementationFingerprint.Length);

        foreach (var value in values.Values)
        {
            var capacity = MathBlockCudaValueCodec.GetElementCount(value);
            var payloadBytes = MathBlockCudaValueCodec.GetPayloadByteCount(value.Type.Kind, capacity);
            var byteCount = checked(MathBlockCudaSlotLayout.Size + payloadBytes);
            var arena = Marshal.AllocHGlobal(byteCount);
            try
            {
                MathBlockCudaValueCodec.WriteValue(
                    arena,
                    0,
                    payloadBytes == 0 ? -1 : MathBlockCudaSlotLayout.Size,
                    0ul,
                    0ul,
                    capacity,
                    value);
                var decoded = MathBlockCudaValueCodec.ReadValue(
                    arena,
                    0,
                    payloadBytes == 0 ? -1 : MathBlockCudaSlotLayout.Size,
                    value.Type);
                Assert.True(
                    value.ApproximatelyEquals(decoded, 0f),
                    $"The CUDA value codec changed '{value.Type.Kind}'.");
            }
            finally
            {
                Marshal.FreeHGlobal(arena);
            }
        }
    }

    /// <summary>Verifies cudadevice abifingerprint binds the exact source and dispatch table.</summary>
    [Fact]
    public void CUDADeviceABIFingerprintBindsTheExactSourceAndDispatchTable()
    {
        var expectedSourceFingerprint = Convert.ToHexString(
            SHA256.HashData(Encoding.UTF8.GetBytes(MathBlockCudaDeviceModule.Source)));

        Assert.Equal(expectedSourceFingerprint, MathBlockCudaDeviceModule.SourceFingerprint);
        Assert.Equal(64, MathBlockCudaDeviceModule.AbiFingerprint.Length);
        Assert.Equal(
            MathBlockCudaDeviceModule.Operations.Count,
            MathBlockCudaDeviceModule.Operations.Select(contract => contract.Fingerprint).Distinct(StringComparer.Ordinal).Count());
        Assert.Contains(
            $"__device__ void {MathBlockCudaDeviceModule.DispatchFunctionName}",
            MathBlockCudaDeviceModule.Source,
            StringComparison.Ordinal);
    }

    private static MathBlockCudaOperationContract CreateContract(
        MathBlockOperation operation,
        MathBlockCudaOperationContract template,
        MathBlockPerformanceCase performanceCase)
    {
        var clone = new MathBlockOperation(
            operation.Identifier,
            operation.Version,
            operation.Arity,
            inputTypes => operation.ResolveOutputType(inputTypes),
            inputs => operation.Evaluate(inputs),
            operation.RegressionCases,
            performanceCase);
        var constructor = Assert.Single(
            typeof(MathBlockCudaOperationContract).GetConstructors(
                BindingFlags.Instance | BindingFlags.NonPublic));
        return Assert.IsType<MathBlockCudaOperationContract>(constructor.Invoke(
            [
                clone,
                template.Family,
                template.Opcode,
                template.NativeBlockSize,
                MathBlockCudaDeviceModule.SourceFingerprint
            ]));
    }

    private static string ReadContractRule(MathBlockCudaOperationContract contract, string propertyName)
    {
        var property = typeof(MathBlockCudaOperationContract).GetProperty(
            propertyName,
            BindingFlags.Instance | BindingFlags.Public | BindingFlags.NonPublic)!;
        return (string)property.GetValue(contract)!;
    }

    private static int PayloadCount(MathBlockValue value)
    {
        if (!value.IsValid)
            return 0;
        return MathBlockCudaValueCodec.GetElementCount(value);
    }
}
