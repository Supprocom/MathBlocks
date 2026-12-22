using System.Runtime.Intrinsics.X86;
using System.Text.Json;

namespace Supprocom.MathBlocks;

/// <summary>
/// The implementation of each bit-level function on CoreCLR, read once from the checked-in table MathBlockImplementationChoices.json for the CPU this process runs on. A
/// field is a static readonly value, so the JIT folds the comparison in a primitive's body away and a call pays nothing for the choice. A CPU with no rows in the table gets
/// the bit-level reference for every function (it is correct everywhere); the calibration tool of the test project measures the candidates and writes the rows of a CPU.
/// </summary>
internal static class MathBlockImplementationChoices
{
    // UGG override: UGG7001
    // Why: the CPUID leaves of the brand string: the highest extended leaf query and the three leaves that hold the string.
    private const uint HighestExtendedLeaf = 0x8000_0000u, FirstBrandLeaf = 0x8000_0002u, LastBrandLeaf = 0x8000_0004u;

    // UGG override: UGG7001
    // Why: the layout of those leaves: three leaves of four registers of four bytes, in the order eax, ebx, ecx, edx.
    private const int BrandLeaves = 3, RegisterBytes = sizeof(uint), LeafBytes = 4 * RegisterBytes, EcxRegister = 2, EdxRegister = 3;

    private const string ResourceName = "Supprocom.MathBlocks.MathBlockImplementationChoices.json";

    private static readonly string TargetName = DetectTarget();
    private static readonly Dictionary<string, MathBlockImplementation> Rows = LoadRows(TargetName);

    internal static readonly MathBlockImplementation CopySignSingle = Resolve("copysign", "single");
    internal static readonly MathBlockImplementation IsNaNSingle = Resolve("isnan", "single");
    internal static readonly MathBlockImplementation MinSingle = Resolve("min", "single");
    internal static readonly MathBlockImplementation MaxSingle = Resolve("max", "single");
    internal static readonly MathBlockImplementation TruncateSingle = Resolve("trunc", "single");
    internal static readonly MathBlockImplementation FloorSingle = Resolve("floor", "single");
    internal static readonly MathBlockImplementation CeilingSingle = Resolve("ceil", "single");
    internal static readonly MathBlockImplementation RoundSingle = Resolve("round", "single");
    internal static readonly MathBlockImplementation ILogBSingle = Resolve("ilogb", "single");



    /// <summary>Gets the name the table uses for the CPU of this process: the model string, or the processor identifier where the system has no model string.</summary>
    internal static string Target => TargetName;

    /// <summary>Gets the choice of one function and precision for the CPU of this process.</summary>
    internal static MathBlockImplementation Resolve(string function, string precision) =>
        Rows.TryGetValue(function + "/" + precision, out var choice) ? choice : MathBlockImplementation.Bits;

    /// <summary>
    /// Reads the brand string of the CPU from CPUID (leaves 0x80000002 to 0x80000004), with its runs of spaces made one, which is the model name the calibration tool writes into the
    /// table as the target. A processor that has no such leaves, and every non-x86 one, is "unknown" and gets the reference. The library reads no file and no environment variable.
    /// </summary>
    internal static string DetectTarget()
    {
        if (!X86Base.IsSupported || X86Base.CpuId(unchecked((int)HighestExtendedLeaf), 0).Eax < unchecked((int)LastBrandLeaf))
            return "unknown";
        var bytes = new byte[BrandLeaves * LeafBytes];
        for (var leaf = 0; leaf < BrandLeaves; leaf++)
        {
            var (eax, ebx, ecx, edx) = X86Base.CpuId(unchecked((int)FirstBrandLeaf) + leaf, 0);
            BitConverter.TryWriteBytes(bytes.AsSpan(leaf * LeafBytes, RegisterBytes), eax);
            BitConverter.TryWriteBytes(bytes.AsSpan((leaf * LeafBytes) + RegisterBytes, RegisterBytes), ebx);
            BitConverter.TryWriteBytes(bytes.AsSpan((leaf * LeafBytes) + (EcxRegister * RegisterBytes), RegisterBytes), ecx);
            BitConverter.TryWriteBytes(bytes.AsSpan((leaf * LeafBytes) + (EdxRegister * RegisterBytes), RegisterBytes), edx);
        }

        var words = System.Text.Encoding.ASCII.GetString(bytes).Replace('\0', ' ').Split(' ', StringSplitOptions.RemoveEmptyEntries);
        return words.Length == 0 ? "unknown" : string.Join(' ', words);
    }

    /// <summary>Reads the table's text and gives the choices of one CPU, keyed by function and precision, for the CoreCLR route.</summary>
    [UnnecessaryGuardGuard.GuardBoundary]
    internal static Dictionary<string, MathBlockImplementation> ParseRows(string json, string target)
    {
        var rows = new Dictionary<string, MathBlockImplementation>(StringComparer.Ordinal);
        using var document = JsonDocument.Parse(json);
        foreach (var row in document.RootElement.GetProperty("rows").EnumerateArray())
        {
            if (!string.Equals(row.GetProperty("route").GetString(), "coreclr", StringComparison.Ordinal) ||
                !string.Equals(row.GetProperty("target").GetString(), target, StringComparison.Ordinal))
            {
                continue;
            }

            var key = row.GetProperty("function").GetString() + "/" + row.GetProperty("precision").GetString();
            // A row may name an implementation of a function this library does not dispatch (the table also holds double-precision rows, and rows for functions
            // MathBlockPrimitives does not yet call); such a name is not one of the enum's, and the function keeps the reference.
            if (Enum.TryParse<MathBlockImplementation>(row.GetProperty("choice").GetString(), ignoreCase: true, out var choice))
                rows[key] = choice;
        }

        return rows;
    }

    private static Dictionary<string, MathBlockImplementation> LoadRows(string target)
    {
        using var stream = typeof(MathBlockImplementationChoices).Assembly.GetManifestResourceStream(ResourceName)
                           ?? throw new InvalidOperationException("The implementation choice table is not embedded.");
        using var reader = new StreamReader(stream);
        return ParseRows(reader.ReadToEnd(), target);
    }
}
