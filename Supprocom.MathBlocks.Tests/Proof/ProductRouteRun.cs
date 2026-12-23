using System.Globalization;
namespace Supprocom.MathBlocks.Tests.Proof;

/// <summary>
/// One block run through the harness (the public contract): a program with one input per operand and one output, whose operands are all program inputs, so
/// that an invalid operand takes the device path. With <c>chained</c> the first float vector operand is the quotient of a program input
/// and a divisor input (prototype and default: all ones), so that the block receives a vector that the device itself produced, which may hold a row that is not finite.
/// </summary>
internal sealed class ProductRouteRun
{
    private const string Result = "result";
    private const string Divisor = "divisor";

    private readonly int divisorOperand;
    private readonly bool chained;
    private readonly MathBlockProgram program;

    /// <summary>Builds the program of the block for the prototype operands.</summary>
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
        }

        program = builder.Output(Result, builder.Apply(operation.Identifier, operation.Version, nodes)).Build();
    }

    /// <summary>Evaluates the program on CoreCLR. The divisor is used by a chained run only; null is all ones.</summary>
    internal MathBlockValue EvaluateCoreCLR(MathBlockValue[] inputs, MathBlockValue? divisor) => program.Evaluate(Named(inputs, divisor))[Result];

    /// <summary>Runs the program on the device; returns the output. The divisor is used by a chained run only; null is all ones.</summary>
    internal MathBlockValue Execute(MathBlockValue[] inputs, MathBlockValue? divisor) => MathBlockCudaHarness.Execute(program, Named(inputs, divisor))[Result];

    private static string Name(int index) => string.Concat("input-", index.ToString(CultureInfo.InvariantCulture));

    private Dictionary<string, MathBlockValue> Named(MathBlockValue[] inputs, MathBlockValue? divisor)
    {
        var named = new Dictionary<string, MathBlockValue>(StringComparer.Ordinal);
        for (var index = 0; index < inputs.Length; index++)
            named.Add(Name(index), inputs[index]);
        if (chained)
            named.Add(Divisor, divisor ?? Ones(inputs[divisorOperand].Type.Rows));
        return named;
    }

    private static MathBlockValue Ones(int rows)
    {
        var ones = new float[rows];
        Array.Fill(ones, 1f);
        return MathBlockValue.Vector(ones, MathBlockUnit.Dimensionless);
    }
}
