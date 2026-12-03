using System.Diagnostics;
using Supprocom.MathBlocks.Cuda;
using Supprocom.MathBlocks.Tests.Proof;

namespace Supprocom.MathBlocks.Tests.PrecisionProof;

/// <summary>
/// The cost-matrix harness: times each operation over the class matrix, per precision and route. Every cell is a warm-up of a few evaluations and then the best and the median of N timed ones.
/// CoreCLR times the whole program evaluation with a stopwatch. The device routes compile the program once per operation, precision and route, upload each class's inputs, launch the resident program
/// in a batch and read the device time from CUDA events on its stream (a stopwatch around the batch when the stream cannot be read, which the timer column says). The operation runs as its elementwise
/// form over vectors, as the row-function proof does. A combination that the library does not support yet (for example Double before the double route exists) is skipped with a message in
/// <see cref="Skips"/>; it never fails the run.
/// </summary>
internal sealed class CostHarness(CostSettings settings)
{
    private const int Batch = 8;

    private readonly List<CostRow> rows = [];
    private readonly List<string> skips = [];

    /// <summary>Gets the messages of the combinations that were skipped, with the reason.</summary>
    internal List<string> Skips => skips;

    /// <summary>Times every operation, precision, route and class of the settings and returns the rows.</summary>
    internal List<CostRow> Run()
    {
        for (var op = 0; op < settings.Operations.Length; op++)
        {
            for (var p = 0; p < settings.Precisions.Count; p++)
            {
                var precision = settings.Precisions[p];
                var classes = CostInputs.Classes(precision, settings.Rows, settings.Real);
                for (var r = 0; r < settings.Routes.Count; r++)
                {
                    if (CostRoutes.Applies(settings.Routes[r], precision))
                        RunCombination(settings.Operations[op], precision, settings.Routes[r], classes);
                }
            }
        }

        return rows;
    }

    private void RunCombination(string operation, MathBlockPrecision precision, CostRoute route, List<CostInputSet> classes)
    {
        var label = operation + "/" + precision + "/" + CostRoutes.Name(route);
        if (route != CostRoute.CoreClr && !MathBlocksCUDAWorker.IsAvailable)
        {
            skips.Add(label + ": no CUDA device");
            return;
        }

        var arity = MathBlockCatalog.Standard.Get(operation).Arity;
        MathBlocksCUDAProgram? compiled = null;
        try
        {
            for (var index = 0; index < classes.Count; index++)
            {
                if (!TryInputs(label, arity, precision, classes[index], out var inputs))
                    continue;
                var program = ProofPrograms.Build(MathBlockElementwiseTestSupport.Form(operation), inputs);
                var named = ProofPrograms.Named(inputs);
                (double Best, double Median, string Timer) times;
                if (route == CostRoute.CoreClr)
                {
                    times = TimeCoreClr(program, named, route, precision);
                }
                else
                {
                    compiled ??= new MathBlocksCUDAWorker().CompileWithOptions(program, MathBlocksCudaOptions.Default, named, CostRoutes.Options(route, precision));
                    times = TimeDevice(compiled, named);
                }

                var target = route == CostRoute.CoreClr ? MathBlockImplementationChoices.DetectTarget() : settings.DeviceName;
                rows.Add(new CostRow(operation, precision.ToString(), CostRoutes.Name(route), classes[index].Name, settings.Rows, times.Best, times.Median, target, settings.Candidate, times.Timer));
            }
        }
        catch (Exception exception) when (exception is NotSupportedException or NotImplementedException)
        {
            // The library has no such combination yet; support does not depend on the data, so the whole combination is left out.
            skips.Add(label + ": " + exception.Message);
        }
        finally
        {
            compiled?.Dispose();
        }
    }

    // A value class the vector type refuses (for example a non-finite value in a double vector) is reported and left out; the other classes go on.
    private bool TryInputs(string label, int arity, MathBlockPrecision precision, CostInputSet set, out MathBlockValue[] inputs)
    {
        try
        {
            inputs = CostInputs.FormInputs(arity, precision, set);
            return true;
        }
        catch (ArgumentException exception)
        {
            skips.Add(label + "/" + set.Name + ": inputs rejected: " + exception.Message);
            inputs = [];
            return false;
        }
    }

    private (double Best, double Median, string Timer) TimeCoreClr(MathBlockProgram program, Dictionary<string, MathBlockValue> named, CostRoute route, MathBlockPrecision precision)
    {
        var worker = MathBlocksCoreCLRWorker.Create(CostRoutes.Options(route, precision));
        var samples = new double[settings.Repeats];
        for (var warm = 0; warm < settings.Warmups; warm++)
            _ = worker.Execute(program, named);
        for (var index = 0; index < samples.Length; index++)
        {
            var started = Stopwatch.GetTimestamp();
            _ = worker.Execute(program, named);
            samples[index] = Stopwatch.GetElapsedTime(started).TotalMilliseconds;
        }

        return (Best(samples), Median(samples), "wall");
    }

    private (double Best, double Median, string Timer) TimeDevice(MathBlocksCUDAProgram compiled, Dictionary<string, MathBlockValue> named)
    {
        compiled.UploadInputs(named);
        using var events = CostEventTimer.TryCreate(compiled);
        for (var warm = 0; warm < settings.Warmups; warm++)
            Launch(compiled);
        var samples = new double[settings.Repeats];
        for (var index = 0; index < samples.Length; index++)
        {
            var started = Stopwatch.GetTimestamp();
            events?.Begin();
            Launch(compiled);
            samples[index] = (events?.End() ?? Stopwatch.GetElapsedTime(started).TotalMilliseconds) / Batch;
        }

        return (Best(samples), Median(samples), events is null ? "wall" : "events");
    }

    // A batch of launches, then the wait: the time of one evaluation is the batch time over the batch size.
    private static void Launch(MathBlocksCUDAProgram compiled)
    {
        for (var repeat = 0; repeat < Batch; repeat++)
            compiled.ExecuteResident();
        compiled.Synchronize();
    }

    private static double Best(double[] samples)
    {
        var best = double.PositiveInfinity;
        for (var index = 0; index < samples.Length; index++)
            best = Math.Min(best, samples[index]);
        return best;
    }

    private static double Median(double[] samples)
    {
        var sorted = (double[])samples.Clone();
        Array.Sort(sorted);
        return (sorted[(sorted.Length - 1) / 2] + sorted[sorted.Length / 2]) / 2d;
    }
}
