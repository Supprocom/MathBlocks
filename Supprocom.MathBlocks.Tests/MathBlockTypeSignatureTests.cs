using System.Collections.Concurrent;
using System.Globalization;
using System.Reflection;
using System.Runtime.InteropServices;
using System.Security.Cryptography;
using System.Text;
using System.Text.Json;
using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies the type signatures against the resolver delegates they replace, and the table and CUDA source that publish them.</summary>
public sealed class MathBlockTypeSignatureTests
{
    // The pins move with the operation order of the standard catalog and with any signature; update them with the catalog.
    private const string StandardTableFingerprint = "1BB6319935002129F1142A7E52D0F8938F43F2E69D7BAC6885F240B12F6C1DC3";
    private const string TypeRuleSourceFingerprint = "862F77C6E1D39863B63F96127DDEAE2773765AABB9E4801F67E50E9FC3112A4F";

    private static readonly MathBlockCausality[] RowCausal = [MathBlockCausality.Pointwise, MathBlockCausality.Trailing, MathBlockCausality.Expanding];

    // The resolver delegate the operation was created with. It is the reference the signature is tested against, and it
    // supplies the exception of a rejected input and the type of an operation without a signature.
    private static readonly FieldInfo LegacyResolverField =
        typeof(MathBlockOperation).GetField("typeResolver", BindingFlags.NonPublic | BindingFlags.Instance)!;

    internal static MathBlockTypeResolver Legacy(MathBlockOperation operation) =>
        (MathBlockTypeResolver)LegacyResolverField.GetValue(operation)!;

    /// <summary>
    /// Verifies the 329 operations of the scope list (every row-causal operation of the catalog the list was taken from, plus the scalar-kind
    /// operations that have no vector input) have a type signature.
    /// </summary>
    [Fact]
    [Trait("Category", "TypeSignature")]
    public void EveryOperationOfTheScopeListHasATypeSignature()
    {
        var scope = ReadScope();
        var unsigned = scope.Where(identity => GetOperation(identity).TypeSignature is null).ToList();

        Assert.Equal(341, scope.Count);
        Assert.Equal(scope.Count, scope.Distinct(StringComparer.Ordinal).Count());
        Assert.True(unsigned.Count == 0, $"{unsigned.Count} of {scope.Count} scope operations have no signature: {string.Join(", ", unsigned)}");
        Assert.All(scope, identity => Assert.Equal(identity, GetOperation(identity).TypeSignature!.Identity));
    }

    private static MathBlockOperation GetOperation(string identity)
    {
        var separator = identity.IndexOf('@', StringComparison.Ordinal);
        return MathBlockCatalog.Standard.Get(
            identity[..separator],
            int.Parse(identity[(separator + 1)..], CultureInfo.InvariantCulture));
    }

    /// <summary>Verifies every row-causal operation of the registry, including any lift added later, has a type signature.</summary>
    [Fact]
    [Trait("Category", "TypeSignature")]
    public void EveryRowCausalOperationOfTheRegistryHasATypeSignature()
    {
        var rowCausal = MathBlockCatalog.Standard.Operations.Where(operation => RowCausal.Contains(operation.Causality.Kind)).ToList();
        var unsigned = rowCausal.Where(operation => operation.TypeSignature is null).Select(operation => operation.Identity).ToList();

        Assert.True(unsigned.Count == 0, $"{unsigned.Count} of {rowCausal.Count} row-causal operations have no signature: {string.Join(", ", unsigned)}");
        Assert.All(rowCausal, operation => Assert.Equal(operation.Identity, operation.TypeSignature!.Identity));
    }

    /// <summary>
    /// Verifies the operations outside the scope list are signed only when their rule fits one of the three rule kinds, which the grid test checks
    /// against the legacy delegate: 148 of the 208 do (105 WholeSeries, 2 Forward, 41 NotSeries), and the other 60 stay unsigned.
    /// </summary>
    [Fact]
    [Trait("Category", "TypeSignature")]
    public void OperationsOutsideTheScopeAreSignedOnlyWhenTheirRuleFits()
    {
        var scope = ReadScope().ToHashSet(StringComparer.Ordinal);
        var outside = MathBlockCatalog.Standard.Operations
            .Where(operation => !scope.Contains(operation.Identity) && !RowCausal.Contains(operation.Causality.Kind))
            .ToList();
        var unsigned = outside.Where(operation => operation.TypeSignature is null).ToList();

        Assert.Equal(208, outside.Count);
        Assert.Equal(60, unsigned.Count);
        Assert.Equal(148, outside.Count - unsigned.Count);
    }

    private static List<string> ReadScope()
    {
        using var stream = typeof(MathBlockTypeSignatureTests).Assembly.GetManifestResourceStream("TypeSignatureScope.txt")!;
        using var reader = new StreamReader(stream);
        var identities = new List<string>();
        while (reader.ReadLine() is { Length: > 0 } line)
            identities.Add(line);
        return identities;
    }

    /// <summary>Verifies the new resolver equals the legacy delegate on every contract case and on the generated grid, for validity, type and exception.</summary>
    [Fact]
    [Trait("Category", "TypeSignature")]
    public void SignatureResolverEqualsTheLegacyDelegateOnTheGrid()
    {
        var signedOperations = MathBlockCatalog.Standard.Operations.Where(operation => operation.TypeSignature is not null).ToArray();
        var failures = new ConcurrentBag<string>();
        var cases = 0L;
        var options = new ParallelOptions { MaxDegreeOfParallelism = Math.Max(1, Environment.ProcessorCount) };
        _ = Parallel.ForEach(signedOperations, options, operation =>
        {
            var mismatch = FindMismatch(operation, operation.TypeSignature!, out var count);
            _ = Interlocked.Add(ref cases, count);
            if (mismatch is not null)
                failures.Add($"{operation.Identity}: {mismatch}");
        });

        Assert.True(failures.IsEmpty, $"{failures.Count} of {signedOperations.Length} signed operations differ. {string.Join(Environment.NewLine, failures.Take(30))}");
        Assert.True(cases >= signedOperations.Length * MathBlockTypeSignatureGrid.GeneratedCases, $"Only {cases} cases ran for {signedOperations.Length} operations.");
    }

    /// <summary>Verifies the comparison fails for a signature whose unit rule is broken, so the grid test discriminates.</summary>
    [Fact]
    [Trait("Category", "TypeSignature")]
    public void GridComparisonDetectsABrokenSignature()
    {
        var operation = MathBlockCatalog.Standard.Get("scalar.square", 1);
        var signature = Assert.IsType<MathBlockTypeSignature>(operation.TypeSignature);
        Assert.Equal(MathBlockTypeRuleKind.Composed, signature.RuleKind);
        Assert.Null(FindMismatch(operation, signature, out _));

        // Composed parameters: outputKind, shapeMode, shapeA, shapeB, unitMode, unitA, unitB, exponentNumerator, exponentDenominator.
        var parameters = signature.Parameters.ToArray();
        parameters[7] = 3;
        var broken = new MathBlockTypeSignature(signature.Identity, signature.RuleKind, parameters, signature.Operands);

        Assert.NotNull(FindMismatch(operation, broken, out _));
    }

    /// <summary>Verifies the row layout, the offsets and the fingerprint of the table.</summary>
    [Fact]
    [Trait("Category", "TypeSignature")]
    public void TableOffsetsRowsAndFingerprintFollowTheCatalogOrder()
    {
        MathBlockTypeSignatures.WriteTable(out var offsets, out var rows);
        var operations = MathBlockCatalog.Standard.Operations;
        var deviceOperations = MathBlockCudaDeviceModule.Operations;

        Assert.Equal(operations.Count, offsets.Length);
        Assert.Equal(deviceOperations.Count, offsets.Length);
        for (var index = 0; index < offsets.Length; index++)
        {
            Assert.Equal(deviceOperations[index].Identity, operations[index].Identity);
            Assert.Equal(index, MathBlockTypeSignatures.IndexOf(operations[index].Identity));
            var signature = operations[index].TypeSignature;
            if (signature is null)
            {
                Assert.Equal(-1, offsets[index]);
                continue;
            }

            var row = signature.ToRow();
            Assert.Equal(row.Count, 3 + signature.Parameters.Count + signature.Operands.Count * 3);
            Assert.Equal((int)signature.RuleKind, rows[offsets[index]]);
            Assert.Equal(signature.Parameters.Count, rows[offsets[index] + 1]);
            Assert.Equal(row, rows.AsSpan(offsets[index], row.Count).ToArray());
            Assert.Equal(signature.Operands.Count, rows[offsets[index] + 2 + signature.Parameters.Count]);
        }

        var bytes = new byte[(offsets.Length + rows.Length) * sizeof(int)];
        var position = 0;
        foreach (var value in offsets.Concat(rows))
        {
            BitConverter.TryWriteBytes(bytes.AsSpan(position), value);
            position += sizeof(int);
        }

        Assert.Equal(Convert.ToHexString(SHA256.HashData(bytes)), MathBlockTypeSignatures.TableFingerprint);
        Assert.Matches("^[0-9A-F]{64}$", MathBlockTypeSignatures.TableFingerprint);
        Assert.True(
            string.Equals(StandardTableFingerprint, MathBlockTypeSignatures.TableFingerprint, StringComparison.Ordinal),
            "The type-signature table fingerprint is " + MathBlockTypeSignatures.TableFingerprint);
    }

    /// <summary>Verifies the JSON form parses, lists every signature and carries the table fingerprint.</summary>
    [Fact]
    [Trait("Category", "TypeSignature")]
    public void JsonListsEverySignatureAndTheFingerprint()
    {
        using var stream = new MemoryStream();
        using (var writer = new Utf8JsonWriter(stream))
            MathBlockTypeSignatures.WriteJson(writer);
        using var document = JsonDocument.Parse(stream.ToArray());
        var root = document.RootElement;

        Assert.Equal(MathBlockTypeSignatures.TableFingerprint, root.GetProperty("tableFingerprint").GetString());
        Assert.Equal(44, root.GetProperty("deviceTypeSize").GetInt32());
        Assert.Equal(MathBlockTypeSignatures.All.Count, root.GetProperty("signatures").GetArrayLength());
        Assert.Equal(Enum.GetValues<MathBlockValueKind>().Length, root.GetProperty("kinds").GetArrayLength());
    }

    /// <summary>Verifies the device type is 44 bytes of eleven int32 fields in the agreed order, and that the CUDA source asserts the same.</summary>
    [Fact]
    [Trait("Category", "TypeSignature")]
    public void DeviceTypeIs44BytesOnTheHostAndInTheCUDASource()
    {
        var type = typeof(MathBlockTypeSignatures).Assembly.GetType("MathBlockTypeRuleModule+MathBlockDeviceType", throwOnError: true)!;
        string[] expected =
        [
            "kind", "rows", "columns",
            "unit_numerator0", "unit_numerator1", "unit_numerator2", "unit_numerator3",
            "unit_denominator0", "unit_denominator1", "unit_denominator2", "unit_denominator3"
        ];
        var fields = type.GetFields(BindingFlags.Public | BindingFlags.Instance);

        Assert.Equal(MathBlockTypeSignatures.DeviceTypeSize, Marshal.SizeOf(type));
        Assert.Equal(44, Marshal.SizeOf(type));
        Assert.Equal(expected, fields.Select(field => field.Name), StringComparer.Ordinal);
        Assert.All(fields, field => Assert.Equal(typeof(int), field.FieldType));
        Assert.Equal(expected.Select((name, index) => index * sizeof(int)), fields.Select(field => (int)Marshal.OffsetOf(type, field.Name)));
        Assert.Contains("static_assert(sizeof(MathBlockDeviceType) == 44", MathBlockCudaTypeRuleModule.Source, StringComparison.Ordinal);
    }

    /// <summary>Verifies the CUDA source and its fingerprint are deterministic, and independent of the device module.</summary>
    [Fact]
    [Trait("Category", "TypeSignature")]
    public void CUDASourceFingerprintIsTheHashOfTheSource()
    {
        var source = MathBlockCudaTypeRuleModule.Source;

        Assert.Equal(Convert.ToHexString(SHA256.HashData(Encoding.UTF8.GetBytes(source))), MathBlockCudaTypeRuleModule.SourceFingerprint);
        Assert.Equal(TypeRuleSourceFingerprint, MathBlockCudaTypeRuleModule.SourceFingerprint);
        Assert.Contains("__device__ void mathblocks_type_resolve(", source, StringComparison.Ordinal);
        Assert.NotEqual(MathBlockCudaDeviceModule.SourceFingerprint, MathBlockCudaTypeRuleModule.SourceFingerprint, StringComparer.Ordinal);
        Assert.DoesNotContain("mathblocks_type_resolve", MathBlockCudaDeviceModule.Source, StringComparison.Ordinal);
    }

    /// <summary>Verifies the type-rule source compiles with NVRTC for compute_86 (no device is used), together with a kernel that calls the resolver.</summary>
    [Fact]
    [Trait("Category", "NvrtcInteropContract")]
    public void CUDATypeRuleSourceCompilesWithNVRTC()
    {
        var kernel = string.Join(
            "\n",
            "",
            "extern \"C\" __global__ void mathblocks_type_resolve_probe(",
            "    const int* rows, const int* offsets, const MathBlockDeviceType* inputs, const int* counts, MathBlockDeviceType* outputs, int operation)",
            "{",
            "    mathblocks_type_resolve(rows + offsets[operation], inputs, counts[operation], outputs);",
            "}",
            "");
        var compile = typeof(MathBlockCatalog).Assembly
            .GetType("Supprocom.MathBlocks.Cuda.MathBlocksCudaNative", throwOnError: true)!
            .GetMethod("CompilePtxWithoutDevice", BindingFlags.Static | BindingFlags.NonPublic | BindingFlags.Public, [typeof(string), typeof(string), typeof(string)])!;

        var bytes = (byte[])compile.Invoke(null, [MathBlockCudaTypeRuleModule.Source + kernel, "mathblocks-type-rule.cu", "compute_86"])!;
        var ptx = Encoding.UTF8.GetString(bytes).TrimEnd('\0');

        Assert.Contains(".entry mathblocks_type_resolve_probe", ptx, StringComparison.Ordinal);
    }

    // Compares the signature's resolution with the legacy delegate on the contract cases and the grid of one operation.
    private static string? FindMismatch(MathBlockOperation operation, MathBlockTypeSignature signature, out int cases)
    {
        cases = 0;
        var legacy = Legacy(operation);
        foreach (var types in MathBlockTypeSignatureGrid.Cases(operation))
        {
            cases++;
            var expectedOk = TryLegacy(legacy, types, out var expectedType, out var expectedFailure);
            var actualOk = MathBlockTypeSignatures.TryResolve(signature, types, out var actualType);
            if (expectedOk != actualOk)
            {
                var described = DescribeTypes(types);
                return expectedOk
                    ? $"legacy accepts, signature {DescribeResolveFailure(signature, types)} for {described}"
                    : $"legacy {expectedFailure}, signature accepts for {described}";
            }

            if (expectedOk && expectedType != actualType)
                return $"legacy {expectedType}, signature {actualType} for {DescribeTypes(types)}";
        }

        return null;
    }

    private static string DescribeTypes(MathBlockType[] types) =>
        string.Join(" ; ", types.Select(type => type.ToString()));

    private static bool TryLegacy(MathBlockTypeResolver legacy, MathBlockType[] types, out MathBlockType result, out string failure)
    {
        try
        {
            result = legacy(types);
            failure = string.Empty;
            return true;
        }
        catch (Exception exception) when (exception is InvalidOperationException or OverflowException or ArgumentException or ArithmeticException)
        {
            result = default;
            failure = exception.GetType().Name;
            return false;
        }
    }

    private static string DescribeResolveFailure(MathBlockTypeSignature signature, MathBlockType[] types)
    {
        try
        {
            _ = MathBlockTypeSignatures.Resolve(signature, types);
            return "accepts";
        }
        catch (Exception exception) when (exception is InvalidOperationException or OverflowException or ArgumentException or ArithmeticException)
        {
            return exception.GetType().Name;
        }
    }

    /// <summary>Verifies ResolveOutputType raises exactly the exception the legacy delegate raises, with the same message, and returns the same type otherwise.</summary>
    [Fact]
    [Trait("Category", "TypeSignature")]
    public void ResolveOutputTypeKeepsTheLegacyExceptionTypeAndMessage()
    {
        var signedOperations = MathBlockCatalog.Standard.Operations.Where(operation => operation.TypeSignature is not null).ToArray();
        var failures = new ConcurrentBag<string>();
        var rejected = 0;
        var options = new ParallelOptions { MaxDegreeOfParallelism = Math.Max(1, Environment.ProcessorCount) };
        _ = Parallel.ForEach(signedOperations, options, operation =>
        {
            var legacy = Legacy(operation);
            var taken = 0;
            var localRejected = 0;
            foreach (var types in MathBlockTypeSignatureGrid.Cases(operation))
            {
                if (taken++ > 600)
                    break;
                var expected = CaptureLegacy(legacy, types);
                var actual = CaptureResolveOutputType(operation, types);
                if (expected.Exception is not null)
                    localRejected++;
                if (expected.Type != actual.Type || expected.Exception?.GetType() != actual.Exception?.GetType() ||
                    !string.Equals(expected.Exception?.Message, actual.Exception?.Message, StringComparison.Ordinal))
                {
                    failures.Add($"{operation.Identity}: legacy {expected.Type}/{expected.Exception?.GetType().Name}, now {actual.Type}/{actual.Exception?.GetType().Name}");
                    break;
                }
            }

            _ = Interlocked.Add(ref rejected, localRejected);
        });

        Assert.True(failures.IsEmpty, string.Join(Environment.NewLine, failures.Take(30)));
        Assert.True(rejected > 1_000, $"Only {rejected} rejected cases ran.");
    }

    private static (MathBlockType? Type, Exception? Exception) CaptureLegacy(MathBlockTypeResolver legacy, MathBlockType[] types)
    {
        try
        {
            return (legacy(types), null);
        }
        catch (Exception exception) when (exception is InvalidOperationException or OverflowException or ArgumentException or ArithmeticException)
        {
            return (null, exception);
        }
    }

    private static (MathBlockType? Type, Exception? Exception) CaptureResolveOutputType(MathBlockOperation operation, MathBlockType[] types)
    {
        try
        {
            return (operation.ResolveOutputType(types), null);
        }
        catch (Exception exception) when (exception is InvalidOperationException or OverflowException or ArgumentException or ArithmeticException)
        {
            return (null, exception);
        }
    }

    internal static string Describe(int value) => value.ToString(CultureInfo.InvariantCulture);
}
