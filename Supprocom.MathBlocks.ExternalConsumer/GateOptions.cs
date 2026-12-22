using System.Globalization;

namespace Supprocom.MathBlocks.ExternalConsumer;

// The command line of the gate. Without arguments the gate prepares, runs and compares in one process.
internal sealed class GateOptions
{
    public const int DefaultSeed = 20261221;

    public string Phase { get; private set; } = "all";
    public int Seed { get; private set; } = DefaultSeed;
    public string WorkDirectory { get; private set; } = string.Empty;
    public string Architecture { get; private set; } = string.Empty;
    public string? Inject { get; private set; }
    public string? Only { get; private set; }
    public long ChunkBytes { get; private set; } = 32L * 1024 * 1024;
    public int ChunkCases { get; private set; } = 1500;
    public string? PtxFile { get; private set; }
    public int? OnlyChunk { get; private set; }
    public int Level { get; private set; }
    public int LaunchSeconds { get; private set; } = 60;
    public int FirstCase { get; private set; }
    public int LastCase { get; private set; } = int.MaxValue;

    public const string Usage =
        "Use --formula-smoke, or no arguments, or: [prepare|run|compare|all] [--seed N] [--work DIR] [--arch compute_XY] " +
        "[--only TEXT] [--chunk-mb N] [--chunk-cases N] [--ptx FILE] [--only-chunk N] [--cases FIRST-LAST] [--inject flip-bit|drop-operation=IDENTITY]";

    public static GateOptions? Parse(string[] args)
    {
        var options = new GateOptions();
        for (var index = 0; index < args.Length; index++)
        {
            var argument = args[index];
            string? Next() => index + 1 < args.Length ? args[++index] : null;
            switch (argument)
            {
                case "prepare" or "run" or "compare" or "all" or "run-chunk":
                    options.Phase = argument;
                    break;
                case "--seed" when int.TryParse(Next(), NumberStyles.Integer, CultureInfo.InvariantCulture, out var seed):
                    options.Seed = seed;
                    break;
                case "--work" when Next() is { } directory:
                    options.WorkDirectory = directory;
                    break;
                case "--arch" when Next() is { } architecture:
                    options.Architecture = architecture;
                    break;
                case "--only" when Next() is { } text:
                    options.Only = text;
                    break;
                case "--ptx" when Next() is { } ptx:
                    options.PtxFile = ptx;
                    break;
                case "--launch-seconds" when int.TryParse(Next(), NumberStyles.Integer, CultureInfo.InvariantCulture, out var seconds) && seconds > 0:
                    options.LaunchSeconds = seconds;
                    break;
                case "--level" when int.TryParse(Next(), NumberStyles.Integer, CultureInfo.InvariantCulture, out var level):
                    options.Level = level;
                    break;
                case "--only-chunk" when int.TryParse(Next(), NumberStyles.Integer, CultureInfo.InvariantCulture, out var chunkId):
                    options.OnlyChunk = chunkId;
                    break;
                case "--cases" when Next() is { } range && range.Split('-') is [var from, var to]
                    && int.TryParse(from, NumberStyles.Integer, CultureInfo.InvariantCulture, out var first)
                    && int.TryParse(to, NumberStyles.Integer, CultureInfo.InvariantCulture, out var last):
                    options.FirstCase = first;
                    options.LastCase = last;
                    break;
                case "--inject" when Next() is { } injection:
                    options.Inject = injection;
                    break;
                case "--chunk-mb" when int.TryParse(Next(), NumberStyles.Integer, CultureInfo.InvariantCulture, out var megabytes) && megabytes > 0:
                    options.ChunkBytes = megabytes * 1024L * 1024L;
                    break;
                case "--chunk-cases" when int.TryParse(Next(), NumberStyles.Integer, CultureInfo.InvariantCulture, out var count) && count > 0:
                    options.ChunkCases = count;
                    break;
                default:
                    return null;
            }
        }
        if (options.WorkDirectory.Length == 0)
            options.WorkDirectory = Path.Combine(Path.GetTempPath(), $"mathblocks-gate-{options.Seed}");
        return options;
    }
}
