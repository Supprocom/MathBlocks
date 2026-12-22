using System.Diagnostics;
using System.Globalization;
using System.Runtime.InteropServices;

// The package-only consumer probes system and trusted application CUDA paths.
[assembly: DefaultDllImportSearchPaths(DllImportSearchPath.SafeDirectories)]

namespace Supprocom.MathBlocks.ExternalConsumer;

// The package gate: a consumer-owned CUDA kernel runs every operation of the package on many inputs and the results are compared
// with CoreCLR's, bit for bit. See GateOptions.Usage for the arguments; --formula-smoke checks the formula interchange profile.
internal static class Program
{
    private static int Main(string[] args)
    {
        CultureInfo.DefaultThreadCurrentCulture = CultureInfo.InvariantCulture;
        CultureInfo.CurrentCulture = CultureInfo.InvariantCulture;
        if (args.Length == 1 && string.Equals(args[0], "--formula-smoke", StringComparison.Ordinal))
            return RunFormulaSmoke();
        var options = GateOptions.Parse(args);
        if (options is null)
        {
            Console.Error.WriteLine(GateOptions.Usage);
            return 2;
        }
        try
        {
            return RunGate(options);
        }
        // This executable reports any package/device failure through its exit code.
#pragma warning disable CA1031
        catch (Exception exception)
        {
            Console.Error.WriteLine(exception);
            return 1;
        }
#pragma warning restore CA1031
    }

    private static int RunGate(GateOptions options)
    {
        var total = Stopwatch.StartNew();
        GatePhases.Say($"gate: phase {options.Phase}, seed {options.Seed}, work directory {options.WorkDirectory}");
        if (string.Equals(options.Phase, "run-chunk", StringComparison.Ordinal))
        {
            GatePhases.RunOneChunk(options);
            return 0;
        }
        if (string.Equals(options.Phase, "run", StringComparison.Ordinal))
        {
            GatePhases.RunDevice(options);
            return 0;
        }
        var prepared = GatePhases.Prepare(options);
        if (string.Equals(options.Phase, "prepare", StringComparison.Ordinal))
        {
            GatePhases.WriteWork(options, prepared, ArchitectureOrFail(options));
            return 0;
        }
        if (string.Equals(options.Phase, "all", StringComparison.Ordinal))
        {
            var architecture = options.Architecture.Length > 0 ? options.Architecture : GateDriver.Initialize();
            GatePhases.WriteWork(options, prepared, architecture);
            GatePhases.RunDevice(options);
        }
        var timer = Stopwatch.StartNew();
        var results = GatePhases.ReadResults(options, prepared);
        var dropped = options.Inject?.StartsWith("drop-operation=", StringComparison.Ordinal) == true ? options.Inject["drop-operation=".Length..] : null;
        var outcomes = prepared.Cases.Where(item => !string.Equals(item.Identity, dropped, StringComparison.Ordinal)).Select(item => GateReport.Judge(item, results.TryGetValue(item, out var outcome) ? outcome : null)).ToArray();
        GatePhases.Say($"compare: {outcomes.Length} cases judged in {timer.Elapsed.TotalSeconds:F1} s");
        var failures = GateReport.Print(options, outcomes, IdentityProblems(GatePhases.Contracts(options)));
        failures += GateCrossCheck.Run(prepared.Cases);
        GatePhases.Say(failures == 0 ? "status=passed (0 reasons)" : $"status=FAILED ({failures} reasons)");
        GatePhases.Say($"phase {options.Phase} took {total.Elapsed.TotalSeconds:F1} s");
        return failures == 0 ? 0 : 1;
    }

    private static string ArchitectureOrFail(GateOptions options) =>
        options.Architecture.Length > 0
            ? options.Architecture
            : throw new InvalidOperationException("The prepare phase needs --arch (for example compute_86); it runs without a device.");

    // The operations of the catalog, of the CUDA contract list and of formula profile 2 must be the same set; each one missing from a side is named.
    private static string[] IdentityProblems(IReadOnlyList<MathBlockCudaOperationContract> contracts)
    {
        var catalog = MathBlockCatalog.Standard.Operations.Select(operation => operation.Identity).ToHashSet(StringComparer.Ordinal);
        var cuda = contracts.Select(contract => contract.Identity).ToHashSet(StringComparer.Ordinal);
        var profile = MathBlockFormulaInterchange.Profile2.Operations.Select(mapping => mapping.Identity).ToHashSet(StringComparer.Ordinal);
        var problems = new List<string>();
        Compare("catalog", catalog, "CUDA contracts", cuda, problems);
        Compare("catalog", catalog, "formula profile 2", profile, problems);
        GatePhases.Say($"operations: catalog {catalog.Count}, CUDA contracts {cuda.Count}, formula profile 2 {profile.Count}");
        return [.. problems];
    }

    private static void Compare(string leftName, HashSet<string> left, string rightName, HashSet<string> right, List<string> problems)
    {
        problems.AddRange(left.Except(right, StringComparer.Ordinal).Order(StringComparer.Ordinal)
            .Select(identity => $"'{identity}' is in the {leftName} and missing from the {rightName}"));
        problems.AddRange(right.Except(left, StringComparer.Ordinal).Order(StringComparer.Ordinal)
            .Select(identity => $"'{identity}' is in the {rightName} and missing from the {leftName}"));
    }

    private static int RunFormulaSmoke()
    {
        try
        {
            var profile = MathBlockFormulaInterchange.Profile;
            var formats = new[] { MathBlockFormulaFormat.OpenMath, MathBlockFormulaFormat.ContentMathMl };
            var catalog = MathBlockCatalog.Standard.Operations.Select(operation => operation.Identity).ToHashSet(StringComparer.Ordinal);
            var mapped = profile.Operations.Select(mapping => mapping.Identity).ToList();
            var outside = mapped.Where(identity => !catalog.Contains(identity)).ToList();
            Require(outside.Count == 0, $"The formula profile maps operations that are not in the catalog: {string.Join(", ", outside)}.");
            Require(mapped.Count == mapped.ToHashSet(StringComparer.Ordinal).Count, "The formula profile maps an operation twice.");
            Require(mapped.Count > 0, "The formula profile maps no operation.");
            Require(profile.Artifacts.Count > 0, "The formula profile exposes no artifact.");
            Require(
                profile.Operations.All(mapping =>
                    mapping.Classification == MathBlockFormulaMappingClassification.DirectMapping),
                "Every formula operation must have a direct mapping.");

            var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
            var left = builder.Constant(MathBlockValue.Scalar(1f));
            var right = builder.Constant(MathBlockValue.Scalar(2f));
            var sum = builder.Apply("scalar.add", inputs: [left, right]);
            var program = builder.Output("result", sum).Build();
            var emptyInputs = new Dictionary<string, MathBlockValue>(StringComparer.Ordinal);
            var emptyBindings = new Dictionary<string, MathBlockType>(StringComparer.Ordinal);
            foreach (var format in formats)
            {
                var source = MathBlockFormulaInterchange.Export(program, "result", format);
                var exact = MathBlockFormulaInterchange.Import(source, format);
                var visible = MathBlockFormulaInterchange.Import(
                    source,
                    format,
                    emptyBindings,
                    "result");
                Require(
                    string.Equals(exact.Program.Fingerprint, program.Fingerprint, StringComparison.Ordinal),
                    "The exact formula package round trip changed the program.");
                Require(
                    visible.Program.Evaluate(emptyInputs)["result"].AsScalar() == 3f,
                    "The visible formula package round trip changed the result.");
            }

            // These fixed tokens are CI evidence, not localized user-facing text.
#pragma warning disable CA1303
            Console.WriteLine($"formula-operations={mapped.Count}");
            Console.WriteLine($"formula-artifacts={profile.Artifacts.Count}");
            Console.WriteLine($"formula-formats={formats.Length}");
            Console.WriteLine("status=passed");
#pragma warning restore CA1303
            return 0;
        }
        // This executable reports any formula-import failure through its exit code.
#pragma warning disable CA1031
        catch (Exception exception)
        {
            Console.Error.WriteLine(exception);
            return 1;
        }
#pragma warning restore CA1031
    }

    private static void Require(bool condition, string message)
    {
        if (!condition)
            throw new InvalidOperationException(message);
    }
}
