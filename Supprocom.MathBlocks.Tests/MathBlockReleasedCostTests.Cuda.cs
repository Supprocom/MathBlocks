using System.Collections;
using System.Globalization;
using System.Reflection;
using Supprocom.MathBlocks.Cuda;
using Supprocom.MathBlocks.Tests.Proof;

namespace Supprocom.MathBlocks.Tests;

// The card half: the kernel time of every window operation against the released version of it, from the device's events.
// The released version runs with its own runner, and the version built here through MathBlockCudaHarness, over as many blocks.
public sealed partial class MathBlockReleasedCostTests
{
    // The kernel time of the samples of one case: a slow kernel gets fewer rounds than asked, and at least
    // LeastCardRounds. The longer pass gets it in the ratio of its rounds. With it a case takes about 0.2 s, the two
    // programs included, and the about 2,100 cases stay under 10 minutes.
    private const double CardCaseMilliseconds = 100;

    private const double CardSampleMilliseconds = 2;

    private const int LeastCardRounds = 2;

    // Window operation identifier to why its kernels are slower than the released ones, and the release it is due in.
    private static readonly Dictionary<string, (string Reason, string Release)> SlowerOnPurposeOnTheCard =
        new(StringComparer.Ordinal);

    // Each width with the rows it is measured on.
    private static readonly (int Width, int Rows)[] CardShapes = [(12, 65_536), (89, 65_536), (2_016, 16_384)];

    private static readonly string[] CardClasses = ["noise", "two-levels", "time-growth"];

    /// <summary>Measures the kernel time of every window operation against the released version of it.</summary>
    [Fact]
    [Trait("Category", "Performance")]
    [Trait("Category", "CudaDevice")]
    public void NoWindowKernelIsSlowerThanInTheReleasedVersion()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        VectorBlockDriver.Initialize();
        var version = Metadata("ReleasedMathBlocksVersion");
        var released = Released.Value;
        var filter = Environment.GetEnvironmentVariable(FilterVariable);
        var newest = Newest().Where(operation => IsWindow(operation.Identifier)).ToArray();
        var operations = MathBlockWindowCostBarTests.Restrict(
            [.. newest.Where(operation => released.Has(operation.Identifier))
                .OrderBy(operation => operation.Identifier, StringComparer.Ordinal)],
            operation => operation.Identifier, filter);
        Assert.NotEmpty(operations);
        var name = string.IsNullOrEmpty(filter) ? "all" : filter.Replace('/', '-').Replace(',', '-');
        var table = Path.Combine(AppContext.BaseDirectory, $"released-cost-card-{name}.tsv");
        File.WriteAllText(table, "operation\tcase\told_ns_per_row\tnew_ns_per_row\tratio" + Environment.NewLine);
        WriteSkipped(table, newest, released.Identifiers.Where(IsWindow), version);

        var slower = new List<(CardCase Case, double Ratio, string Text)>();
        var failed = new List<string>();
        using (var card = new CardRun(released, table, slower, failed))
        {
            // Written operation by operation, so that a run that is stopped keeps what it measured.
            foreach (var operation in operations)
                card.Measure(CardCases(operation), Rounds, "first");
            var suspects = slower.Select(entry => entry.Case).ToArray();
            slower.Clear();
            card.Measure(suspects, LongerRounds, "second");
        }

        var took = $"released cost on the card, part {name}: {operations.Length} operations against {version}; table {table}";
        var slowerKernels = slower.Select(entry => (entry.Case.Operation.Identifier, entry.Ratio, entry.Text)).ToArray();
        Report(SlowerOnPurposeOnTheCard, slowerKernels, [.. operations.Select(operation => operation.Identifier)], failed,
            version, took);
    }

    private static bool IsWindow(string identifier) => identifier.StartsWith("window", StringComparison.Ordinal);

    private static CardCase[] CardCases(MathBlockOperation operation) =>
        [
            .. CardShapes.SelectMany(shape => CardClasses.Select(label => new CardCase(operation, shape.Width, shape.Rows, label))),
            .. Jumps(operation.Identifier) ? [new CardCase(operation, JumpWidth, CardShapes[^1].Rows, JumpClass)] : Array.Empty<CardCase>()
        ];

    private sealed record CardCase(MathBlockOperation Operation, int Width, int Rows, string Label);

    // Disposing gives back the timer's events and the released library's module.
    private sealed class CardRun(
        Library released,
        string table,
        List<(CardCase Case, double Ratio, string Text)> slower,
        List<string> failed) : IDisposable
    {
        private readonly MathBlockWindowCostBarTests.DeviceTimer timer = new();

        internal void Measure(CardCase[] cases, int rounds, string pass)
        {
            var lines = new List<string>();
            foreach (var item in cases)
            {
                Guarded($"{item.Operation.Identifier} w={item.Width} {item.Label}", failed,
                    () => lines.Add(Compare(item, rounds, pass)));
            }

            File.AppendAllLines(table, lines);
        }

        // Both programs, and with them their memory on the device, are freed when the case ends.
        private string Compare(CardCase item, int rounds, string pass)
        {
            var identifier = item.Operation.Identifier;
            var inputs = MathBlockWindowCostBarTests.Inputs(item.Operation, item.Width, item.Rows + item.Width - 1, item.Label);
            using var old = released.Resident(identifier, inputs);
            var named = MathBlockWindowCostBarTests.DeviceTimer.Named(item.Operation, item.Width, item.Label, item.Rows);
            var program = MathBlockWindowCostBarTests.DeviceTimer.Build(item.Operation, named);
            var line = string.Empty;
            // One block is the kernel that calls the dispatcher. Several are the two window kernels, over no more blocks than the
            // scratch size of a slot can say.
            var scratch = MathBlockCudaDeviceModule.GetOperation(item.Operation.Identity)
                .PlanCUDA(
                    [.. Enumerable.Range(0, named.Count).Select(index => named[$"input-{index}"])],
                    MathBlockDomainOptions.Default,
                    MathBlockCudaDeviceModule.DispatcherBlockSize)
                .ScratchBytes;
            var blocks = scratch == 0 ? old.Blocks : Math.Min(old.Blocks, int.MaxValue / 2 / scratch);
            var window = blocks > 1 ? MathBlockCudaWindowBlocks.Of(blocks) : null;
            _ = MathBlockCudaHarness.Run(program, named, window: window, whileLoaded: (built, launch) => line = Alternate(
                item,
                rounds,
                pass,
                timer.Launcher(released.Assembly, old.Identity, old.Program),
                timer.Timed(launch),
                old.IsValid && built.Outputs.Values.All(value => value.IsValid)));
            return line;
        }

        private string Alternate(CardCase item, int rounds, string pass, Func<double> oldLaunch, Func<double> builtLaunch, bool valid)
        {
            var identifier = item.Operation.Identifier;
            _ = oldLaunch();
            _ = builtLaunch();
            var longest = Math.Max(oldLaunch(), builtLaunch());
            var launches = (int)Math.Clamp(Math.Ceiling(CardSampleMilliseconds / longest), 1.0, 1_000.0);
            // A side takes two samples a round.
            var budget = CardCaseMilliseconds * rounds / Rounds;
            var taken = (int)Math.Clamp(budget / (4 * launches * longest), LeastCardRounds, rounds);
            var (oldTime, builtTime, spread) = Turns(taken, () => Sample(oldLaunch, launches), () => Sample(builtLaunch, launches));
            var oldRow = oldTime * 1e6 / item.Rows;
            var builtRow = builtTime * 1e6 / item.Rows;
            var ratio = builtTime / oldTime;
            var shown = string.Create(CultureInfo.InvariantCulture, $"w={item.Width} {item.Label} rows={item.Rows}");
            // An invalid result may be found early, so its time says little: the table marks it.
            var mark = valid ? string.Empty : "\tinvalid result";
            if (builtTime > oldTime * (1.0 + spread))
            {
                slower.Add((item, ratio, string.Create(CultureInfo.InvariantCulture,
                    $"{identifier} {shown}: {oldRow:F3} to {builtRow:F3} ns a row, {ratio:F2} times, spread {spread:P0}")));
            }

            return string.Create(CultureInfo.InvariantCulture,
                $"{identifier}\t{shown} ({pass})\t{oldRow:F3}\t{builtRow:F3}\t{ratio:F3}{mark}");
        }

        private static double Sample(Func<double> launch, int launches)
        {
            var total = 0.0;
            for (var index = 0; index < launches; index++)
                total += launch();
            return total / launches;
        }

        public void Dispose()
        {
            timer.Dispose();
            released.UnloadModules();
        }
    }

    // A program that a released version compiled and that has run once; Identity names the operation and the version that it runs,
    // and Blocks is the number of blocks that version launches its rows over.
    private sealed record ResidentProgram(string Identity, IDisposable Program, bool IsValid, int Blocks) : IDisposable
    {
        public void Dispose() => Program.Dispose();
    }

    private sealed partial class Library
    {
        internal Assembly Assembly => assembly;

        // A program of this released version's newest operation, compiled and run once, so that its inputs are on the device. Running it loads
        // this version's kernel module, which compiles the device source the first time.
        internal ResidentProgram Resident(string identifier, MathBlockValue[] inputs)
        {
            var version = (int)Property(operations[identifier], "Version");
            var (builder, named, nodes) = Begin(inputs);
            _ = Call(builder, "Output", "result", Call(builder, "Apply", identifier, version, nodes));
            var compiled = (IDisposable)Call(
                Create("Cuda.MathBlocksCUDAWorker"), "Compile", Call(builder, "Build"), named);
            try
            {
                var results = (IEnumerable)Call(compiled, "Execute", named);
                var valid = results.Cast<object>().All(pair => (bool)Property(Property(pair, "Value"), "IsValid"));
                return new ResidentProgram(
                    string.Create(CultureInfo.InvariantCulture, $"{identifier}@{version}"), compiled, valid,
                    ((IEnumerable)Property(compiled, "Launches")).Cast<object>().Max(launch => (int)Property(launch, "Blocks")));
            }
            catch
            {
                compiled.Dispose();
                throw;
            }
        }

        // The kernel modules stay loaded in a static cache of the library. This unloads them and empties the cache, so
        // that a later use loads them again. The device's primary context stays: the library retains it once and has no
        // call that gives it back.
        internal void UnloadModules()
        {
            var states = (IDictionary)Find("Cuda.MathBlocksCudaKernelModule")
                .GetField("states", BindingFlags.Static | BindingFlags.NonPublic)!.GetValue(null)!;
            foreach (var state in states.Values.Cast<object>().Where(state => (bool)Property(state, "IsValueCreated")))
            {
                VectorBlockDriver.Require(
                    VectorBlockDriver.cuModuleUnload((IntPtr)Property(Property(state, "Value"), "Module")), "cuModuleUnload");
            }

            states.Clear();
        }

        private static object Call(object target, string method, params object[] arguments) =>
            target.GetType().GetMethod(method)!.Invoke(target, arguments)!;
    }
}
