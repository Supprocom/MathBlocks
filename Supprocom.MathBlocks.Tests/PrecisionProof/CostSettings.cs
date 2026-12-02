using System.Globalization;

namespace Supprocom.MathBlocks.Tests.PrecisionProof;

/// <summary>
/// What a cost-matrix run times, read from environment variables so the Supervisor sets it per run: MATHBLOCKS_COST_OPS (comma-separated operation identities, default the six row functions),
/// MATHBLOCKS_COST_PRECISIONS (single, double; default both), MATHBLOCKS_COST_ROUTES (coreclr, device, device-soft; default all three), MATHBLOCKS_COST_ROWS (default 1000000),
/// MATHBLOCKS_COST_WARMUPS (default 3), MATHBLOCKS_COST_REPEATS (timed evaluations per cell, default 9), MATHBLOCKS_COST_CANDIDATE (label of the implementation timed, default ref),
/// MATHBLOCKS_DEVICE_NAME (target name of the device rows, default "device"), MATHBLOCKS_COST_REAL=1 (add the Real class from the real-data loader).
/// </summary>
/// <param name="Operations">The operation identities.</param>
/// <param name="Precisions">The precisions.</param>
/// <param name="Routes">The routes.</param>
/// <param name="Rows">The rows per evaluation.</param>
/// <param name="Warmups">The warm-up evaluations of each cell.</param>
/// <param name="Repeats">The timed evaluations of each cell.</param>
/// <param name="Candidate">The candidate label.</param>
/// <param name="DeviceName">The device target name.</param>
/// <param name="Real">The real-data columns, or null.</param>
internal sealed record CostSettings(
    string[] Operations,
    List<MathBlockPrecision> Precisions,
    List<CostRoute> Routes,
    int Rows,
    int Warmups,
    int Repeats,
    string Candidate,
    string DeviceName,
    RealColumns? Real)
{
    private const string DefaultOperations = "scalar.absolute,scalar.add,scalar.subtract,scalar.multiply,scalar.divide,scalar.square-root";

    /// <summary>Reads the settings from the environment.</summary>
    internal static CostSettings FromEnvironment()
    {
        var precisions = new List<MathBlockPrecision>();
        foreach (var name in List("MATHBLOCKS_COST_PRECISIONS", "single,double"))
            precisions.Add(Enum.Parse<MathBlockPrecision>(name, ignoreCase: true));
        var routes = new List<CostRoute>();
        foreach (var name in List("MATHBLOCKS_COST_ROUTES", "coreclr,device,device-soft"))
            routes.Add(CostRoutes.Parse(name));
        return new CostSettings(
            List("MATHBLOCKS_COST_OPS", DefaultOperations),
            precisions,
            routes,
            Integer("MATHBLOCKS_COST_ROWS", 1_000_000),
            Integer("MATHBLOCKS_COST_WARMUPS", 3),
            Integer("MATHBLOCKS_COST_REPEATS", 9),
            Environment.GetEnvironmentVariable("MATHBLOCKS_COST_CANDIDATE") is { Length: > 0 } candidate ? candidate : ChoiceRule.ReferenceName,
            Environment.GetEnvironmentVariable("MATHBLOCKS_DEVICE_NAME") is { Length: > 0 } device ? device : "device",
            string.Equals(Environment.GetEnvironmentVariable("MATHBLOCKS_COST_REAL"), "1", StringComparison.Ordinal) ? RealDataLoader.LoadDefault() : null);
    }

    private static string[] List(string variable, string fallback) =>
        (Environment.GetEnvironmentVariable(variable) is { Length: > 0 } value ? value : fallback).Split(',', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries);

    private static int Integer(string variable, int fallback) =>
        int.TryParse(Environment.GetEnvironmentVariable(variable), NumberStyles.None, CultureInfo.InvariantCulture, out var value) && value > 0 ? value : fallback;
}
