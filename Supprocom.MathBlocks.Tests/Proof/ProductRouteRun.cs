using System.Collections.Concurrent;
using System.Diagnostics;
using System.Globalization;
using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests.Proof;

/// <summary>
/// One block compiled through the public MathBlocksCUDAProgram (the route consumers use): a program with one input per operand and one output, compiled from a valid prototype of the
/// same types, so that an invalid operand uploaded later takes the device path and is not folded. With <c>chained</c> the first float vector operand is the quotient of a program input
/// and a divisor input (prototype and default: all ones), so that the block receives a vector that the device itself produced, which may hold a row that is not finite.
/// </summary>
internal sealed class ProductRouteRun : IDisposable
{
    private const string Result = "result";
    private const string Divisor = "divisor";

    private static readonly ConcurrentDictionary<int, MathBlockValue> OnesCache = new();

    private readonly int divisorOperand;
    private readonly bool chained;
    private readonly MathBlockProgram program;
    private readonly MathBlocksCUDAProgram compiled;
    private readonly MathBlockValue? defaultDivisor;

    /// <summary>Builds and compiles the program of the block for the prototype operands.</summary>
    internal ProductRouteRun(string identity, MathBlockValue[] prototype, bool chained)
    {
        this.chained = chained;
        divisorOperand = ProductRouteBlocks.FirstFloatOperand(identity);
        var operation = MathBlockCatalog.Standard.Get(identity[..^2]);
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var nodes = new int[prototype.Length];
        for (var index = 0; index < nodes.Length; index++)
            nodes[index] = builder.Input(Name(index), prototype[index].Type);
        if (chained)
        {
            var divisor = builder.Input(Divisor, prototype[divisorOperand].Type);
            nodes[divisorOperand] = builder.Apply("vector.divide", 1, nodes[divisorOperand], divisor);
            defaultDivisor = Ones(prototype[divisorOperand].Type.Rows);
        }

        program = builder.Output(Result, builder.Apply(operation.Identifier, operation.Version, nodes)).Build();
        compiled = new MathBlocksCUDAWorker().Compile(program, Named(prototype, null));
    }

    /// <summary>Evaluates the program on CoreCLR. The divisor is used by a chained run only; null is all ones.</summary>
    internal MathBlockValue EvaluateCoreCLR(MathBlockValue[] inputs, MathBlockValue? divisor) => program.Evaluate(Named(inputs, divisor))[Result];

    /// <summary>Uploads the operands and runs the resident graph; returns the output. The divisor is used by a chained run only; null is all ones.</summary>
    internal MathBlockValue Execute(MathBlockValue[] inputs, MathBlockValue? divisor)
    {
        compiled.UploadInputs(Named(inputs, divisor));
        compiled.ExecuteResident();
        compiled.Synchronize();
        return compiled.ReadOutputs()[Result];
    }

    /// <summary>Uploads the operands, then times the resident graph (its upload copy, the kernels and the download copy) from the launch to the synchronization, in nanoseconds.</summary>
    internal float TimeLaunch(MathBlockValue[] inputs)
    {
        compiled.UploadInputs(Named(inputs, null));
        var started = Stopwatch.GetTimestamp();
        compiled.ExecuteResident();
        compiled.Synchronize();
        return (float)Stopwatch.GetElapsedTime(started).TotalNanoseconds;
    }

    /// <summary>Releases the compiled program.</summary>
    public void Dispose() => compiled.Dispose();

    private static string Name(int index) => string.Concat("input-", index.ToString(CultureInfo.InvariantCulture));

    private Dictionary<string, MathBlockValue> Named(MathBlockValue[] inputs, MathBlockValue? divisor)
    {
        var named = new Dictionary<string, MathBlockValue>(StringComparer.Ordinal);
        for (var index = 0; index < inputs.Length; index++)
            named.Add(Name(index), inputs[index]);
        if (chained)
            named.Add(Divisor, divisor ?? defaultDivisor!.Value);
        return named;
    }

    private static MathBlockValue Ones(int rows) => OnesCache.GetOrAdd(rows, static count =>
    {
        var ones = new float[count];
        Array.Fill(ones, 1f);
        return MathBlockValue.Vector(ones, MathBlockUnit.Dimensionless);
    });
}
