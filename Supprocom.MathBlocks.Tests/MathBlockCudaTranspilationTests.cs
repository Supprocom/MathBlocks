using System.Globalization;
using System.Security.Cryptography;
using System.Text;
using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Contains regression tests for Math Block Cuda Transpilation Tests.</summary>
public sealed class MathBlockCudaTranspilationTests
{
    private static readonly string[] RequiredDeviceEntryPoints =
    [
        "__device__ void mathblocks_scalar_dispatch(",
        "__device__ void mathblocks_vector_dispatch(",
        "__device__ void mathblocks_complex_dispatch(",
        "__device__ void mathblocks_matrix_dispatch(",
        "__device__ void mathblocks_probability_dispatch(",
        "__device__ void mathblocks_sequence_path_dispatch(",
        "__device__ void mathblocks_statistics_dispatch(",
        "__device__ void mathblocks_geometry_dispatch(",
        "__device__ void mathblocks_graph_dispatch(",
        "__device__ void mathblocks_advanced_dispatch(",
        "__device__ void mathblocks_transport_dispatch(",
        "__device__ void mathblocks_window_dispatch(",
        "__device__ void mathblocks_window_rolling_dispatch(",
        "__device__ void mathblocks_window_run(",
        "__device__ void mathblocks_elementwise_dispatch(",
        "__device__ bool mathblocks_elementwise_row(",
        "__device__ bool mathblocks_operation_row(",
        "__device__ void mathblocks_operation_dispatch("
    ];

    /// <summary>
    /// Verifies the device source computes in single precision only. The transpiler's own conversion helpers take a double-precision
    /// parameter and its sign test converts its operand; those signatures and that conversion are the only places the type is named, and no
    /// double-precision rounding intrinsic is called.
    /// </summary>
    [Fact]
    public void CUDASourceNamesDoublePrecisionOnlyInTheTranspilerHelpers()
    {
        var source = MathBlockCudaDeviceModule.Source;
        foreach (var intrinsic in new[] { "__dadd_rn", "__dsub_rn", "__dmul_rn", "__ddiv_rn", "__dsqrt_rn" })
            Assert.DoesNotContain(intrinsic, source, StringComparison.Ordinal);
        string[] helperParameterLines = ["double value)", "double value,", "double minimum,", "double maximum)"];
        foreach (var line in source.Split('\n'))
        {
            if (!NamesDoubleType(line))
                continue;
            var text = line.Trim();
            var allowed = text.Contains("csharp2cuda_f64_", StringComparison.Ordinal) ||
                          text.Contains("signbit(((double)(", StringComparison.Ordinal) ||
                          Array.IndexOf(helperParameterLines, text) >= 0;
            Assert.True(allowed, "The device source names double precision in: " + text);
        }
    }

    /// <summary>Verifies the generated CUDA device source includes every operation family dispatcher and public device entry point.</summary>
    [Fact]
    public void CUDADeviceSourceContainsEveryOperationFamilyAndDispatchEntryPoint()
    {
        var source = MathBlockCudaDeviceModule.Source;
        var generated = ReadGeneratedConstant("Supprocom.MathBlocks.Cuda.MathBlockCudaGeneratedSource");

        Assert.NotEmpty(generated);
        Assert.DoesNotContain("\r", source, StringComparison.Ordinal);
        Assert.DoesNotContain("\r", generated, StringComparison.Ordinal);
        Assert.Equal(MathBlockCudaDeviceModule.GetSource(MathBlockDomainOptions.Default), source, StringComparer.Ordinal);
        Assert.EndsWith(generated, source, StringComparison.Ordinal);
        foreach (var entryPoint in RequiredDeviceEntryPoints)
            Assert.Contains(entryPoint, generated, StringComparison.Ordinal);
    }

    /// <summary>Verifies the device module source, operation table, and ABI fingerprints match live recomputation.</summary>
    [Fact]
    public void CUDADeviceModuleFingerprintsAreSelfConsistent()
    {
        var expectedSourceFingerprint = Sha256Hex(MathBlockCudaDeviceModule.Source);
        AssertUppercaseSha256Hex(expectedSourceFingerprint);
        Assert.Equal(expectedSourceFingerprint, MathBlockCudaDeviceModule.SourceFingerprint, StringComparer.Ordinal);
        Assert.Equal(
            expectedSourceFingerprint,
            MathBlockCudaDeviceModule.GetSourceFingerprint(MathBlockDomainOptions.Default),
            StringComparer.Ordinal);
        Assert.Equal(expectedSourceFingerprint, MathBlockCudaDeviceModule.Abi.SourceFingerprint, StringComparer.Ordinal);

        var operationTable = new StringBuilder("mathblocks-cuda-operation-table-v1\n");
        foreach (var operation in MathBlockCudaDeviceModule.Operations)
        {
            operationTable.Append(operation.Identity).Append('\n')
                .Append(operation.Family).Append('\n')
                .Append(((int)operation.Family).ToString(CultureInfo.InvariantCulture)).Append('\n')
                .Append(operation.Opcode.ToString(CultureInfo.InvariantCulture)).Append('\n')
                .Append(operation.Fingerprint).Append('\n');
        }

        var expectedOperationTableFingerprint = Sha256Hex(operationTable.ToString());
        AssertUppercaseSha256Hex(expectedOperationTableFingerprint);
        Assert.Equal(
            expectedOperationTableFingerprint,
            MathBlockCudaDeviceModule.Abi.OperationTableFingerprint,
            StringComparer.Ordinal);
        AssertUppercaseSha256Hex(MathBlockCudaDeviceModule.AbiFingerprint);
        Assert.Equal(MathBlockCudaDeviceModule.AbiFingerprint, MathBlockCudaDeviceModule.Abi.Fingerprint, StringComparer.Ordinal);
    }

    /// <summary>Verifies the generated CUDA type-rule module defines the resolver entry point and matches its source fingerprint.</summary>
    [Fact]
    public void CUDATypeRuleModuleSourceAndFingerprintAreSelfConsistent()
    {
        var source = MathBlockCudaTypeRuleModule.Source;
        var generated = ReadGeneratedConstant("Supprocom.MathBlocks.Cuda.MathBlockCudaTypeRuleGeneratedSource");

        Assert.NotEmpty(generated);
        Assert.DoesNotContain("\r", source, StringComparison.Ordinal);
        Assert.DoesNotContain("\r", generated, StringComparison.Ordinal);
        Assert.StartsWith(generated, source, StringComparison.Ordinal);
        Assert.Contains("__device__ void mathblocks_type_resolve(", generated, StringComparison.Ordinal);
        AssertUppercaseSha256Hex(MathBlockCudaTypeRuleModule.SourceFingerprint);
        Assert.Equal(Sha256Hex(source), MathBlockCudaTypeRuleModule.SourceFingerprint, StringComparer.Ordinal);
    }

    // True when the line holds the word double as a type name, not as part of a longer identifier.
    private static bool NamesDoubleType(string line)
    {
        const string word = "double";
        for (var index = line.IndexOf(word, StringComparison.Ordinal);
             index >= 0;
             index = line.IndexOf(word, index + 1, StringComparison.Ordinal))
        {
            var end = index + word.Length;
            var startsWord = index == 0 || !(char.IsLetterOrDigit(line[index - 1]) || line[index - 1] == '_');
            var endsWord = end == line.Length || !(char.IsLetterOrDigit(line[end]) || line[end] == '_');
            if (startsWord && endsWord)
                return true;
        }

        return false;
    }

    private static string ReadGeneratedConstant(string fullTypeName)
    {
        var type = typeof(MathBlockCudaDeviceModule).Assembly.GetType(fullTypeName, throwOnError: true);
        Assert.NotNull(type);
        var field = type.GetField("Source");
        Assert.NotNull(field);
        return Assert.IsType<string>(field.GetRawConstantValue());
    }

    private static string Sha256Hex(string text) =>
        Convert.ToHexString(SHA256.HashData(Encoding.UTF8.GetBytes(text)));

    private static void AssertUppercaseSha256Hex(string fingerprint)
    {
        Assert.Equal(64, fingerprint.Length);
        foreach (var character in fingerprint)
            Assert.True(char.IsAsciiHexDigitUpper(character), "Fingerprint is not uppercase hexadecimal: " + fingerprint);
    }
}
