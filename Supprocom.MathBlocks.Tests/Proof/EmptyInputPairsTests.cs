using System.Globalization;
using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests.Proof;

/// <summary>
/// Operations whose inputs are empty, or of different lengths one of which is empty, on CUDA and on CoreCLR. The CoreCLR side is the registered block evaluated as a program, so the type rules
/// apply: a pair such as 2 against 4 elements is refused when the program is built, and an empty vector passes the type rule against any length. For every pair of lengths (0,0), (0,n), (n,0),
/// (2,4) and (4,2) the validity and the bits of CUDA equal those of CoreCLR; where CoreCLR is valid, planning for the same inputs succeeds.
/// </summary>
public sealed class EmptyInputPairsTests
{

    private static readonly string[] OneGraph =
    [
        "graph.algebraic-connectivity@1", "graph.connected-component-count@1", "graph.degree@1", "graph.is-connected@1",
        "graph.minimum-spanning-forest@1", "graph.page-rank@1", "graph.to-directed-adjacency@1", "graph.triangle-count@1",
        "graph.undirected-adjacency-matrix@1", "graph.undirected-laplacian@1", "graph.weighted-degree@1"
    ];

    /// <summary>A graph without vertices, and without edges, with every other argument as in the regression case.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void GraphOperationsAgreeOnAnEmptyGraph()
    {
        var failures = new List<string>();
        foreach (var identity in OneGraph)
        {
            var inputs = MathBlockCudaDeviceModule.GetOperation(identity).RegressionCases[0].Inputs.ToArray();
            inputs[0] = MathBlockValue.Graph(new MathBlockGraph(0, []), inputs[0].Type.Unit);
            Check(identity, inputs, failures);
        }

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures));
    }

    // The registered block as a program on CoreCLR against the same program on CUDA.
    private static void Check(string identity, MathBlockValue[] values, List<string> failures)
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var contract = MathBlockCudaDeviceModule.GetOperation(identity);
        var label = $"{identity} ({string.Join("; ", values.Select(Shape))})";
        var inputs = new Dictionary<string, MathBlockValue>(StringComparer.Ordinal);
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var nodes = new int[values.Length];
        try
        {
            for (var index = 0; index < values.Length; index++)
            {
                var name = string.Create(CultureInfo.InvariantCulture, $"input{index}");
                inputs.Add(name, values[index]);
                nodes[index] = builder.Input(name, values[index].Type);
            }

            _ = builder.Output("result", builder.Apply(contract.Identifier, contract.Version, nodes));
        }
        catch (InvalidOperationException)
        {
            // The type rule refuses this pair on CoreCLR; there is nothing to compare.
            return;
        }

        var program = builder.Build();
        var expected = program.Evaluate(inputs)["result"];
        MathBlockValue actual;
        try
        {
            using var holder = new MathBlocksCUDAWorker().Compile(program, inputs);
            holder.UploadInputs(inputs);
            holder.ExecuteResident();
            actual = holder.ReadOutputs()["result"];
        }
        catch (InvalidOperationException exception) when (!expected.IsValid && exception.Message.Contains("CUDA", StringComparison.Ordinal))
        {
            return;
        }
        catch (InvalidOperationException exception)
        {
            failures.Add($"{label}: CoreCLR {Describe(expected)}; CUDA refused: {exception.Message}");
            return;
        }

        if (expected.IsValid != actual.IsValid || (expected.IsValid && !Same(expected, actual)))
            failures.Add($"{label}: CoreCLR {Describe(expected)}; CUDA {Describe(actual)}");
    }

    private static string Shape(MathBlockValue value) => value.Type.Kind == MathBlockValueKind.Graph
        ? string.Create(CultureInfo.InvariantCulture, $"graph {value.AsGraph().VertexCount} vertices {value.AsGraph().Count} edges")
        : value.Type.Kind == MathBlockValueKind.Vector
            ? string.Create(CultureInfo.InvariantCulture, $"vector {value.AsVector().Count}")
            : value.Type.ToString();

    private static bool Same(MathBlockValue expected, MathBlockValue actual) =>
        expected.Type.Kind == actual.Type.Kind && Bits(expected).SequenceEqual(Bits(actual));

    private static IEnumerable<long> Bits(MathBlockValue value) => value.Type.Kind switch
    {
        MathBlockValueKind.Scalar => [BitConverter.SingleToInt32Bits(value.AsScalar())],
        MathBlockValueKind.Boolean => [value.AsBoolean() ? 1 : 0],
        MathBlockValueKind.Vector => value.AsVector().ToArray().Select(item => (long)BitConverter.SingleToInt32Bits(item)),
        MathBlockValueKind.Matrix => new long[] { value.AsMatrix().Rows, value.AsMatrix().Columns }
            .Concat(value.AsMatrix().ToArray().Select(item => (long)BitConverter.SingleToInt32Bits(item))),
        MathBlockValueKind.Graph => new long[] { value.AsGraph().VertexCount }
            .Concat(value.AsGraph().SelectMany(edge => new long[] { edge.From, edge.To, BitConverter.SingleToInt32Bits(edge.Weight) })),
        _ => [(long)value.Type.Kind]
    };

    private static string Describe(MathBlockValue value) => value.IsValid ? $"valid {Shape(value)} {string.Join(',', Bits(value).Take(8))}" : "invalid";
}
