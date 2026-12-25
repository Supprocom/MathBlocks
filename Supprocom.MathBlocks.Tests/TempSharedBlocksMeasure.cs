using System.Collections;
using System.Globalization;
using System.Reflection;
using Supprocom.MathBlocks.Cuda;
using Supprocom.MathBlocks.Tests.Proof;
using static Supprocom.MathBlocks.Tests.MathBlockWindowTestSupport;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Measurement only, not committed: group size (through the fill) against block count.</summary>
[Trait("Category", "CudaDevice")]
[Trait("Category", "TempSharedBlocks")]
public sealed class TempSharedBlocksMeasure
{
    /// <summary>Writes the table to MB_SB_TABLE.</summary>
    [Fact]
    public void Measure()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        using var worker = new WorkerHolder();
        var table = Environment.GetEnvironmentVariable("MB_SB_TABLE")!;
        File.WriteAllText(table, "source\trows\twidth\tgroup\tblocks\tns_row\tmin\tmean\n");
        VectorBlockDriver.Require(VectorBlockDriver.cuEventCreate(out var started, 0), "cuEventCreate");
        VectorBlockDriver.Require(VectorBlockDriver.cuEventCreate(out var finished, 0), "cuEventCreate");
        foreach (var count in new[] { 65_536, 302_893, 1_000_000 })
        foreach (var width in new[] { 12, 89, 256 })
        {
            var random = new Random(20_261_223);
            var values = new float[count];
            for (var row = 0; row < count; row++)
                values[row] = 0.5f + (random.NextSingle() * 1.5f);
            var x = MathBlockValue.Vector(values);
            double mean;
            Environment.SetEnvironmentVariable("MB_OS_BLOCKS", null);
            using (var program = Compile(worker.Worker, "vector.mean", FormInputs([x], width, MathBlockValue.Scalar(0f))))
                mean = Launch(program, 0, count).Median;
            foreach (var source in new[] { "vector.median", "statistics.interquartile-range", "statistics.median-absolute-deviation" })
            foreach (var group in new[] { 1024, 2048, 4096, 8192 })
            {
                var all = (count - width + 1 + group - 1) / group;
                Environment.SetEnvironmentVariable("MB_OS_BLOCKS", Math.Max(all, 152).ToString(CultureInfo.InvariantCulture));
                using var program = Compile(worker.Worker, source, FormInputs([x], width, MathBlockValue.Scalar(group)));
                var planned = program.Launches[0].Blocks;
                foreach (var blocks in new[] { 19, 38, 76, 152, all }.Distinct().Where(blocks => blocks <= planned))
                {
                    var (median, lowest) = Launch(program, blocks, count);
                    File.AppendAllText(table, string.Create(CultureInfo.InvariantCulture,
                        $"{source}\t{count}\t{width}\t{group}\t{blocks}\t{median:F3}\t{lowest:F3}\t{mean:F3}\n"));
                }
            }
        }

        (double Median, double Lowest) Launch(MathBlocksCUDAProgram compiled, int blocks, int rows)
        {
            var named = names[compiled];
            _ = compiled.Execute(named);
            var library = typeof(MathBlockCatalog).Assembly;
            var module = library.GetType("Supprocom.MathBlocks.Cuda.MathBlocksCudaKernelModule", throwOnError: true)!;
            var resolve = module.GetMethod("Resolve", BindingFlags.Static | BindingFlags.Public, [typeof(string)])!;
            var binding = resolve.Invoke(null, [compiled.Launches[0].Operation])!;
            var rowFunction = (IntPtr)binding.GetType().GetProperty("Function")!.GetValue(binding)!;
            var headFunction = (IntPtr)binding.GetType().GetProperty("HeadFunction")!.GetValue(binding)!;
            var arguments = ((IEnumerable)typeof(MathBlocksCUDAProgram)
                .GetField("kernelArguments", BindingFlags.Instance | BindingFlags.NonPublic)!.GetValue(compiled)!).Cast<object>()
                .Select(storage => (IntPtr)storage.GetType().GetProperty("PointerArray")!.GetValue(storage)!)
                .ToArray();
            var launch = compiled.Launches[0];
            var grid = blocks == 0 ? launch.Blocks : blocks;
            _ = Once();
            var times = new double[5];
            for (var run = 0; run < times.Length; run++)
                times[run] = Once();
            Array.Sort(times);
            return (times[2] * 1e6 / rows, times[0] * 1e6 / rows);

            double Once()
            {
                VectorBlockDriver.Require(VectorBlockDriver.cuEventRecord(started, IntPtr.Zero), "cuEventRecord");
                VectorBlockDriver.Require(
                    VectorBlockDriver.cuLaunchKernel(headFunction, 1, 1, 1, (uint)launch.ThreadsPerBlock, 1, 1, 0, IntPtr.Zero, arguments[0], IntPtr.Zero),
                    "cuLaunchKernel");
                VectorBlockDriver.Require(
                    VectorBlockDriver.cuLaunchKernel(rowFunction, (uint)grid, 1, 1, (uint)launch.ThreadsPerBlock, 1, 1, 0, IntPtr.Zero, arguments[1], IntPtr.Zero),
                    "cuLaunchKernel");
                VectorBlockDriver.Require(VectorBlockDriver.cuEventRecord(finished, IntPtr.Zero), "cuEventRecord");
                VectorBlockDriver.Require(VectorBlockDriver.cuEventSynchronize(finished), "cuEventSynchronize");
                VectorBlockDriver.Require(VectorBlockDriver.cuEventElapsedTime(out var milliseconds, started, finished), "cuEventElapsedTime");
                return milliseconds;
            }
        }
    }

    private static readonly Dictionary<MathBlocksCUDAProgram, Dictionary<string, MathBlockValue>> names = [];

    private static MathBlocksCUDAProgram Compile(MathBlocksCUDAWorker worker, string name, MathBlockValue[] inputs)
    {
        var operation = Form(name);
        var named = inputs.Select((input, index) => (Name: $"input-{index}", Value: input))
            .ToDictionary(item => item.Name, item => item.Value, StringComparer.Ordinal);
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var nodes = inputs.Select((input, index) => builder.Input($"input-{index}", input.Type)).ToArray();
        var program = builder.Output("result", builder.Apply(operation.Identifier, operation.Version, nodes)).Build();
        var compiled = worker.Compile(program, named);
        names[compiled] = named;
        return compiled;
    }

    private sealed class WorkerHolder : IDisposable
    {
        internal MathBlocksCUDAWorker Worker { get; } = new();

        public void Dispose()
        {
        }
    }
}
