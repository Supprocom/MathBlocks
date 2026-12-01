using System.Text.Json;

namespace Supprocom.MathBlocks;

/// <summary>
/// The implementation of each bit-level function on CoreCLR, read once from the checked-in table MathBlockImplementationChoices.json for the CPU this process runs on. A
/// field is a static readonly value, so the JIT folds the comparison in a primitive's body away and a call pays nothing for the choice. A CPU with no rows in the table gets
/// the bit-level reference for every function (it is correct everywhere); the calibration tool of the test project measures the candidates and writes the rows of a CPU.
/// </summary>
internal static class MathBlockImplementationChoices
{
    private const string ResourceName = "Supprocom.MathBlocks.MathBlockImplementationChoices.json";

    private static readonly string TargetName = DetectTarget();
    private static readonly Dictionary<string, MathBlockImplementation> Rows = LoadRows(TargetName);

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

    /// <summary>Reads the model string of the CPU (the same text the calibration tool writes into the table as the target).</summary>
    internal static string DetectTarget()
    {
        try
        {
            if (File.Exists("/proc/cpuinfo"))
            {
                foreach (var line in File.ReadLines("/proc/cpuinfo"))
                {
                    if (!line.StartsWith("model name", StringComparison.Ordinal))
                        continue;
                    var colon = line.IndexOf(':', StringComparison.Ordinal);
                    if (colon >= 0)
                        return line[(colon + 1)..].Trim();
                }
            }
        }
        catch (IOException)
        {
        }
        catch (UnauthorizedAccessException)
        {
        }

        return Environment.GetEnvironmentVariable("PROCESSOR_IDENTIFIER") ?? "unknown";
    }

    /// <summary>Reads the table's text and gives the choices of one CPU, keyed by function and precision, for the CoreCLR route.</summary>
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
            rows[key] = Enum.Parse<MathBlockImplementation>(row.GetProperty("choice").GetString()!, ignoreCase: true);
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
