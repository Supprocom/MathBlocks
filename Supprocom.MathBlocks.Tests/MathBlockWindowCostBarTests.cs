using System.Collections;
using System.Diagnostics;
using System.Globalization;
using System.Reflection;
using System.Runtime.InteropServices;
using System.Text;
using Supprocom.MathBlocks.Cuda;
using Supprocom.MathBlocks.Tests.Proof;
using Xunit.Abstractions;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// The window cost bar: no window operation costs more than 10 times window.vector.mean of the same width, at 12, 89 and
/// 256, on every input class, in processor time on CoreCLR and in kernel time on the device, both measured in one run.
/// The operations are every window form of the catalog, the validity forms included. An operation that is not yet fast
/// enough stands in the list of its route with the release it is due in; the test fails on an operation above the bar
/// that is not listed and on a listed one that is within it, so the lists only get shorter. Each cost is the median of
/// several runs after a warm-up. MATHBLOCKS_BAR_FILTER (comma-separated substrings of identifiers) restricts a run.
/// </summary>
public sealed class MathBlockWindowCostBarTests(ITestOutputHelper output)
{
    private const double Bar = 10.0;

    private const string Mean = "window.vector.mean";

    // Operation identifier to the release it is due in.
    private static readonly Dictionary<string, string> SlowOnCoreCLR = new(StringComparer.Ordinal)
    {
    };

    private static readonly Dictionary<string, string> SlowOnTheDevice = new(StringComparer.Ordinal)
    {
    };

    private static readonly int[] Widths = [12, 89, 256];

    private static readonly string[] Classes = ["noise", "trend", "ties", "constant", "heavy-tailed", "mixed", "subnormal", "extreme"];

    /// <summary>Measures the processor time per row of every window operation against the window mean.</summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void EveryWindowOperationIsWithinTheBarOnCoreCLR() => Report("CoreCLR", SlowOnCoreCLR, CoreCLRCost);

    /// <summary>Measures the kernel time per row of every window operation against the window mean.</summary>
    [Fact]
    [Trait("Category", "Performance")]
    [Trait("Category", "CudaDevice")]
    public void EveryWindowOperationIsWithinTheBarOnTheDevice()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        VectorBlockDriver.Initialize();
        var worker = new MathBlocksCUDAWorker();
        Report("device", SlowOnTheDevice, (operation, width, label) => DeviceCost(worker, operation, width, label));
    }

    private void Report(
        string route,
        Dictionary<string, string> listed,
        Func<MathBlockOperation, int, string, double> cost)
    {
        var filter = Environment.GetEnvironmentVariable("MATHBLOCKS_BAR_FILTER");
        var operations = MathBlockCatalog.Standard.Operations
            .Where(operation => operation.Identifier.StartsWith("window", StringComparison.Ordinal))
            .Where(operation => filter is null ||
                filter.Split(',').Any(part => operation.Identifier.Contains(part, StringComparison.Ordinal)))
            .ToArray();
        Assert.NotEmpty(operations);
        var mean = MathBlockCatalog.Standard.Get(Mean);
        var meanCosts = new Dictionary<(int, string), double>();
        foreach (var width in Widths)
            foreach (var label in Classes)
                meanCosts[(width, label)] = cost(mean, width, label);
        var rows = new List<(double Ratio, string Text)>();
        var everyCase = new List<string> { "operation\twidth\tdata\tratio" };
        var above = new List<string>();
        var fastAgain = new List<string>();
        foreach (var operation in operations)
        {
            var worst = 0.0;
            foreach (var width in Widths)
            {
                var widest = 0.0;
                var widestData = Classes[0];
                foreach (var label in Classes)
                {
                    var ratio = cost(operation, width, label) / meanCosts[(width, label)];
                    everyCase.Add(string.Create(CultureInfo.InvariantCulture, $"{operation.Identifier}\t{width}\t{label}\t{ratio:F2}"));
                    if (ratio > widest)
                    {
                        widest = ratio;
                        widestData = label;
                    }
                }

                rows.Add((widest, string.Create(CultureInfo.InvariantCulture,
                    $"{route} {widest,9:F1}  w={width,-3} {widestData,-12} {operation.Identifier}")));
                worst = Math.Max(worst, widest);
            }

            var due = listed.GetValueOrDefault(operation.Identifier);
            if (worst > Bar && due is null)
                above.Add(string.Create(CultureInfo.InvariantCulture, $"{operation.Identifier}: {worst:F1} times the mean"));
            else if (worst <= Bar && due is not null)
                fastAgain.Add(string.Create(CultureInfo.InvariantCulture, $"{operation.Identifier}: {worst:F1} times the mean, listed for {due}"));
        }

        foreach (var width in Widths)
            output.WriteLine(string.Create(CultureInfo.InvariantCulture,
                $"{route} mean w={width}: {meanCosts[(width, "noise")]:F1} ns per row (noise)"));
        var table = rows.OrderByDescending(row => row.Ratio).Select(row => row.Text).ToArray();
        foreach (var line in table)
            output.WriteLine(line);
        File.WriteAllLines(Path.Combine(AppContext.BaseDirectory, $"window-cost-bar-{route}.tsv"), everyCase);
        Assert.True(above.Count == 0 && fastAgain.Count == 0,
            $"Above {Bar} times the mean and not listed ({above.Count}):{Environment.NewLine}{string.Join(Environment.NewLine, above)}" +
            $"{Environment.NewLine}Listed and now within the bar, to be taken off the list ({fastAgain.Count}):{Environment.NewLine}" +
            string.Join(Environment.NewLine, fastAgain));
    }

    // Nanoseconds of processor time of this thread per row with a full window: the median of several runs after a warm-up.
    private static double CoreCLRCost(MathBlockOperation operation, int width, string label)
    {
        for (var rows = Math.Max(256, 2 * width); ; rows *= 2)
        {
            var inputs = Inputs(operation, width, rows + width - 1, label);
            _ = operation.Evaluate(inputs);
            var first = Time(operation, inputs);
            if (first < 1_000_000L && rows < 1 << 16)
                continue;
            var times = new long[first < 100_000_000L ? 5 : 3];
            times[0] = first;
            for (var run = 1; run < times.Length; run++)
                times[run] = Time(operation, inputs);
            Array.Sort(times);
            return (double)times[times.Length / 2] / rows;
        }

        static long Time(MathBlockOperation operation, MathBlockValue[] inputs)
        {
            var started = ThreadNanoseconds();
            _ = operation.Evaluate(inputs);
            return ThreadNanoseconds() - started;
        }
    }

    [StructLayout(LayoutKind.Sequential)]
    private struct TimeSpecification
    {
        public long Seconds;
        public long Nanoseconds;
    }

    [DllImport("libc", EntryPoint = "clock_gettime")]
    private static extern int ClockGetTime(int clock, out TimeSpecification time);

    // Nanoseconds of processor time of this thread per row that has a full window.
    private static double CoreCLRCost(MathBlockOperation operation, int width, string label)
    {
        for (var rows = Math.Max(256, width); ; rows *= 2)
        {
            var inputs = Inputs(operation, width, rows + width - 1, label);
            _ = operation.Evaluate(inputs);
            var started = ThreadNanoseconds();
            _ = operation.Evaluate(inputs);
            var elapsed = ThreadNanoseconds() - started;
            if (elapsed >= 5_000_000L || rows >= 1 << 16)
                return (double)elapsed / rows;
        }
    }

    [StructLayout(LayoutKind.Sequential)]
    private struct TimeSpecification
    {
        public long Seconds;
        public long Nanoseconds;
    }

    [DllImport("libc", EntryPoint = "clock_gettime")]
    private static extern int ClockGetTime(int clock, out TimeSpecification time);

    private static long ThreadNanoseconds()
    {
        const int threadProcessorClock = 3;
        if (OperatingSystem.IsLinux() && ClockGetTime(threadProcessorClock, out var time) == 0)
            return (time.Seconds * 1_000_000_000L) + time.Nanoseconds;
        return Process.GetCurrentProcess().TotalProcessorTime.Ticks * 100L;
    }

    // Nanoseconds of kernel time per row with a full window: the program is compiled and run once, so its inputs are on the
    // device, and its own head and row kernels are launched again between two events.
    private static double DeviceCost(MathBlocksCUDAWorker worker, MathBlockOperation operation, int width, string label)
    {
        for (var rows = 4_096; ; rows *= 4)
        {
            var milliseconds = KernelMilliseconds(worker, operation, width, rows, label);
            if (milliseconds >= 2.0 || rows >= 1 << 18)
                return milliseconds * 1e6 / rows;
        }
    }

    private static double KernelMilliseconds(
        MathBlocksCUDAWorker worker,
        MathBlockOperation operation,
        int width,
        int rows,
        string label)
    {
        var inputs = Inputs(operation, width, rows + width - 1, label);
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var nodes = inputs.Select((input, index) => builder.Input($"input-{index}", input.Type)).ToArray();
        var program = builder.Output("result", builder.Apply(operation.Identifier, operation.Version, nodes)).Build();
        var named = inputs.Select((input, index) => (Name: $"input-{index}", input))
            .ToDictionary(item => item.Name, item => item.input, StringComparer.Ordinal);
        using var compiled = worker.Compile(program, named);
        _ = compiled.Execute(named);
        var library = typeof(MathBlockCatalog).Assembly;
        var module = library.GetType("Supprocom.MathBlocks.Cuda.MathBlocksCudaKernelModule", throwOnError: true)!;
        var resolve = module.GetMethod("Resolve", BindingFlags.Static | BindingFlags.Public, [typeof(string)])!;
        var binding = resolve.Invoke(null, [$"{operation.Identifier}@{operation.Version}"])!;
        var rowFunction = (IntPtr)binding.GetType().GetProperty("Function")!.GetValue(binding)!;
        var headFunction = (IntPtr)binding.GetType().GetProperty("HeadFunction")!.GetValue(binding)!;
        var arguments = ((IEnumerable)typeof(MathBlocksCUDAProgram)
            .GetField("kernelArguments", BindingFlags.Instance | BindingFlags.NonPublic)!.GetValue(compiled)!).Cast<object>()
            .Select(storage => (IntPtr)storage.GetType().GetProperty("PointerArray")!.GetValue(storage)!)
            .ToArray();
        Assert.Equal(2, arguments.Length);
        var launch = Assert.Single(compiled.Launches);
        VectorBlockDriver.Require(VectorBlockDriver.cuEventCreate(out var started, 0), "cuEventCreate");
        VectorBlockDriver.Require(VectorBlockDriver.cuEventCreate(out var finished, 0), "cuEventCreate");
        try
        {
            var times = new double[5];
            for (var run = -1; run < times.Length; run++)
            {
                VectorBlockDriver.Require(VectorBlockDriver.cuEventRecord(started, IntPtr.Zero), "cuEventRecord");
                VectorBlockDriver.Require(
                    VectorBlockDriver.cuLaunchKernel(headFunction, 1, 1, 1, (uint)launch.BlockX, 1, 1, 0, IntPtr.Zero, arguments[0], IntPtr.Zero),
                    "cuLaunchKernel");
                VectorBlockDriver.Require(
                    VectorBlockDriver.cuLaunchKernel(rowFunction, (uint)launch.GridX, 1, 1, (uint)launch.BlockX, 1, 1, 0, IntPtr.Zero, arguments[1], IntPtr.Zero),
                    "cuLaunchKernel");
                VectorBlockDriver.Require(VectorBlockDriver.cuEventRecord(finished, IntPtr.Zero), "cuEventRecord");
                VectorBlockDriver.Require(VectorBlockDriver.cuEventSynchronize(finished), "cuEventSynchronize");
                VectorBlockDriver.Require(VectorBlockDriver.cuEventElapsedTime(out var milliseconds, started, finished), "cuEventElapsedTime");
                if (run >= 0)
                    times[run] = milliseconds;
            }

            Array.Sort(times);
            return times[times.Length / 2];
        }
        finally
        {
            _ = VectorBlockDriver.cuEventDestroy(started);
            _ = VectorBlockDriver.cuEventDestroy(finished);
        }
    }

    // The inputs of a window operation in the shape of its regression sample: series of the input class, the masked forms'
    // presence with a few rows absent, the sample's scalar parameters, and the given width.
    private static MathBlockValue[] Inputs(MathBlockOperation operation, int width, int count, string label)
    {
        var sample = operation.RegressionCases[0].Inputs;
        var masked = operation.Identifier.StartsWith("window-masked", StringComparison.Ordinal);
        var validity = operation.Identifier[..operation.Identifier.IndexOf('.')].EndsWith("-valid", StringComparison.Ordinal);
        // The trailing inputs are the width, the masked forms' maximum missing count and, except for validity, the fill.
        var widthIndex = sample.Count - (masked ? 2 : 1) - (validity ? 0 : 1);
        var distribution = operation.Identifier.Contains(".information.", StringComparison.Ordinal);
        var random = new Random(20_261_223);
        var result = new MathBlockValue[sample.Count];
        for (var index = 0; index < sample.Count; index++)
        {
            var value = sample[index];
            if (value.Type.Kind == MathBlockValueKind.Vector)
                result[index] = MathBlockValue.Vector(
                    distribution ? Distribution(label, width, count, random) : Series(label, count, random), value.Type.Unit);
            else if (value.Type.Kind == MathBlockValueKind.BooleanVector)
                result[index] = MathBlockValue.BooleanVector(
                    Enumerable.Range(0, count).Select(row => index == 0 ? random.Next(3) != 0 : row % 37 != 5).ToArray());
            else
                result[index] = value;
        }

        result[widthIndex] = MathBlockValue.Scalar(width);
        return result;
    }

    private static float Draw(string label, int row, Random random) => label switch
    {
        "noise" => 0.5f + (random.NextSingle() * 1.5f),
        "trend" => 1f + (row * 0.001f) + (random.NextSingle() * 0.01f),
        "ties" => 0.5f * (1 + random.Next(4)),
        "constant" => 1.25f,
        "heavy-tailed" => MathF.Pow(1f - random.NextSingle(), -1.5f),
        "mixed" => random.Next(8) == 0
            ? 0f
            : (random.Next(2) == 0 ? -1f : 1f) * MathF.Pow(10f, (random.NextSingle() * 12f) - 6f),
        "subnormal" => BitConverter.Int32BitsToSingle(random.Next(1, 0x0080_0000)),
        _ => random.Next(6) switch
        {
            0 => float.MaxValue,
            1 => -float.MaxValue,
            2 => 1e38f,
            3 => 1e-38f,
            4 => float.Epsilon,
            _ => 1f
        }
    };

    private static float[] Series(string label, int count, Random random)
    {
        var values = new float[count];
        for (var row = 0; row < count; row++)
            values[row] = Draw(label, row, random);
        return values;
    }

    // A series with the period of the width whose every window is a distribution.
    private static float[] Distribution(string label, int width, int count, Random random)
    {
        var cell = new float[width];
        var total = 0.0;
        for (var index = 0; index < width; index++)
        {
            cell[index] = label switch
            {
                "noise" => 0.1f + random.NextSingle(),
                "trend" => index + 1f,
                "ties" => 1 + random.Next(4),
                "constant" => 1f,
                "heavy-tailed" => MathF.Pow(1f - random.NextSingle(), -1.5f),
                "mixed" => random.Next(4) == 0 ? 0f : MathF.Pow(10f, (random.NextSingle() * 6f) - 3f),
                "subnormal" => index % 2 == 0 ? 1f : 0f,
                _ => index == 0 ? 1f : 0f
            };
            total += cell[index];
        }

        for (var index = 0; index < width; index++)
            cell[index] = (float)(cell[index] / total);
        if (string.Equals(label, "subnormal", StringComparison.Ordinal))
            for (var index = 1; index < width; index += 2)
                cell[index] = BitConverter.Int32BitsToSingle(random.Next(1, 0x0080_0000));
        var values = new float[count];
        for (var row = 0; row < count; row++)
            values[row] = cell[row % width];
        return values;
    }
}
