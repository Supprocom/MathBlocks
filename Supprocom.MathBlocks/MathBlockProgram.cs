using System.Collections.ObjectModel;
using System.Diagnostics;
using System.Security.Cryptography;
using System.Text;

namespace Supprocom.MathBlocks;

/// <summary>Defines the Math Block Program contract.</summary>
public sealed class MathBlockProgram
{
    // UGG override: UGG7001
    // Why: a hexadecimal digit below ten is a decimal digit, above it a letter.
    private const int DecimalDigits = 10;

    private readonly Node[] nodes;
    private readonly Depth[] depths;
    private readonly MathBlockFusedOperation?[] rowOperations;
    private readonly bool[] keptWhole;
    private readonly Output[] outputs;
    private readonly IReadOnlyList<MathBlockProgramNode> planNodes;
    private readonly ReadOnlyDictionary<string, MathBlockType> inputTypes;
    private readonly ReadOnlyDictionary<string, MathBlockType> outputTypes;
    private readonly ReadOnlyDictionary<string, int> outputNodeIndexes;

    internal MathBlockProgram(
        IReadOnlyList<MathBlockProgramBuilder.NodeDefinition> definitions,
        IReadOnlyList<(string Name, int Node)> outputDefinitions)
    {
        nodes = MathBlockCollectionPrimitives.Map(definitions, definition => definition.ToNode());
        outputs = MathBlockCollectionPrimitives.Map(
            outputDefinitions,
            output => new Output(output.Name, output.Node));
        planNodes = Array.AsReadOnly(MathBlockCollectionPrimitives.MapIndexed(
            nodes,
            (node, index) => new MathBlockProgramNode(index, node)));

        var discoveredInputs = new Dictionary<string, MathBlockType>(StringComparer.Ordinal);
        for (var index = 0; index < nodes.Length; index++)
        {
            var node = nodes[index];
            if (node.Kind == MathBlockProgramBuilder.NodeKind.Input)
                discoveredInputs.Add(node.InputName, node.Type);
        }
        inputTypes = new ReadOnlyDictionary<string, MathBlockType>(discoveredInputs);

        var discoveredOutputTypes = new Dictionary<string, MathBlockType>(StringComparer.Ordinal);
        var discoveredOutputNodes = new Dictionary<string, int>(StringComparer.Ordinal);
        for (var index = 0; index < outputs.Length; index++)
        {
            var output = outputs[index];
            discoveredOutputTypes.Add(output.Name, nodes[output.NodeIndex].Type);
            discoveredOutputNodes.Add(output.Name, output.NodeIndex);
        }
        outputTypes = new ReadOnlyDictionary<string, MathBlockType>(discoveredOutputTypes);
        outputNodeIndexes = new ReadOnlyDictionary<string, int>(discoveredOutputNodes);
        rowOperations = MathBlockCollectionPrimitives.Map(
            nodes,
            node => node.Kind == MathBlockProgramBuilder.NodeKind.Operation
                ? MathBlockFusedOperations.FindRowOperation(node.AppliedOperation)
                : null);
        (depths, keptWhole) = CreateDepths(nodes, rowOperations, outputs);
        Fingerprint = CreateFingerprint(nodes, outputs);
    }

    /// <summary>Gets the fingerprint value.</summary>
    public string Fingerprint { get; }

    /// <summary>Gets the weakest causality kind over the program's operation nodes.</summary>
    /// <remarks>
    /// From weakest to strongest the kinds are Forward, WholeSeries, Expanding, Trailing, Lagged and
    /// Pointwise. NotSeries
    /// operations have no row semantics and do not weaken a program that has series operations; a program whose
    /// operations are all NotSeries, or that has no operation node, is NotSeries.
    /// </remarks>
    /// <exception cref="InvalidOperationException">An operation in the program has no causality label.</exception>
    public MathBlockCausality Causality
    {
        get
        {
            var result = MathBlockCausality.NotSeries;
            for (var index = 0; index < nodes.Length; index++)
            {
                // An input or constant node has no operation and so no causality to add.
                if (nodes[index].Operation is { Causality.Kind: var kind })
                    result = MathBlockCausalityInfo.Combine(result, kind);
            }
            return result;
        }
    }
    /// <summary>Gets the string value.</summary>
    public IReadOnlyDictionary<string, MathBlockType> Inputs => inputTypes;
    /// <summary>Gets the string value.</summary>
    public IReadOnlyDictionary<string, MathBlockType> Outputs => outputTypes;
    /// <summary>Gets the plan nodes value.</summary>
    public IReadOnlyList<MathBlockProgramNode> PlanNodes => planNodes;
    /// <summary>Gets the string value.</summary>
    public IReadOnlyDictionary<string, int> OutputNodeIndexes => outputNodeIndexes;

    /// <summary>Evaluates the typed graph with named input values.</summary>
    public IReadOnlyDictionary<string, MathBlockValue> Evaluate(
        IReadOnlyDictionary<string, MathBlockValue> inputs) =>
        MathBlocksCoreCLRWorker.Shared.Execute(this, inputs).Outputs;

    internal Node[] Nodes => nodes;
    internal IReadOnlyList<Depth> Depths => depths;

    // The entry of a node that runs as a step of a row program, or null.
    internal MathBlockFusedOperation? RowOperation(int node) => rowOperations[node];

    // Whether a row result needs its own array: an output, or read by another operation or a later row program.
    internal bool IsKeptWhole(int node) => keptWhole[node];
    internal int OutputCount => outputs.Length;

    internal string GetOutputName(int index) => outputs[index].Name;

    internal int GetOutputNodeIndex(int index) => outputs[index].NodeIndex;

    internal MathBlockValue[] CreateValueBuffer(IReadOnlyDictionary<string, MathBlockValue> inputs)
    {
        ArgumentNullException.ThrowIfNull(inputs);
        var values = new MathBlockValue[nodes.Length];
        for (var nodeIndex = 0; nodeIndex < nodes.Length; nodeIndex++)
        {
            var node = nodes[nodeIndex];
            switch (node.Kind)
            {
                case MathBlockProgramBuilder.NodeKind.Input:
                    if (!inputs.TryGetValue(node.InputName, out var input))
                        throw new KeyNotFoundException($"Program input '{node.Name}' is missing.");
                    if (!node.Type.Accepts(input.Type))
                        throw new InvalidOperationException(
                            $"Program input '{node.Name}' requires '{node.Type}', but received '{input.Type}'.");
                    values[nodeIndex] = input;
                    break;
                case MathBlockProgramBuilder.NodeKind.Constant:
                    values[nodeIndex] = node.Value;
                    break;
                case MathBlockProgramBuilder.NodeKind.Operation:
                    break;
                default:
                    throw new InvalidOperationException("The program contains an unsupported node kind.");
            }
        }
        return values;
    }

    internal ReadOnlyDictionary<string, MathBlockValue> CreateOutputs(MathBlockValue[] values)
    {
        var result = new Dictionary<string, MathBlockValue>(outputs.Length, StringComparer.Ordinal);
        for (var index = 0; index < outputs.Length; index++)
        {
            var output = outputs[index];
            result.Add(output.Name, PlannedOutput(output.NodeIndex, values[output.NodeIndex]));
        }
        return new ReadOnlyDictionary<string, MathBlockValue>(result);
    }

    // An invalid operation output has the node's planned type, the type the program resolved at build time. That is
    // the type the CUDA read path also gives it, since an intermediate value's run-time shape is not downloaded.
    internal MathBlockValue PlannedOutput(int nodeIndex, MathBlockValue value) =>
        value.IsValid || nodes[nodeIndex].Kind != MathBlockProgramBuilder.NodeKind.Operation || value.Type == nodes[nodeIndex].Type
            ? value
            : MathBlockValue.Invalid(nodes[nodeIndex].Type, value.RequiredReason);

    // The depth of a node is the largest depth of its inputs, plus one if it is no row operation. The row operations of
    // one depth form one row program, which runs after the other operations of that depth.
    private static (Depth[] Depths, bool[] KeptWhole) CreateDepths(
        Node[] source,
        MathBlockFusedOperation?[] rowOperations,
        Output[] outputs)
    {
        var depthOf = new int[source.Length];
        var whole = new bool[source.Length];
        var others = new List<int>?[source.Length + 1];
        var rows = new List<int>?[source.Length + 1];
        var maximumDepth = 0;
        for (var nodeIndex = 0; nodeIndex < source.Length; nodeIndex++)
        {
            var node = source[nodeIndex];
            if (node.Kind != MathBlockProgramBuilder.NodeKind.Operation)
                continue;
            var isRow = rowOperations[nodeIndex] is not null;
            var depth = 0;
            foreach (var input in node.Inputs)
                depth = Math.Max(depth, depthOf[input]);
            if (!isRow)
                depth++;
            depthOf[nodeIndex] = depth;
            maximumDepth = Math.Max(maximumDepth, depth);
            ((isRow ? rows : others)[depth] ??= []).Add(nodeIndex);
            foreach (var input in node.Inputs)
                whole[input] |= !isRow || depth > depthOf[input];
        }

        foreach (var output in outputs)
            whole[output.NodeIndex] = true;
        // UGG override: UGG7001
        // Why: one entry for each depth, from 0 to the largest.
        var result = new Depth[maximumDepth + 1];
        for (var depth = 0; depth <= maximumDepth; depth++)
            result[depth] = new Depth(
                others[depth] is { } other ? MathBlockCollectionPrimitives.Copy(other) : [],
                rows[depth] is { } row ? MathBlockCollectionPrimitives.Copy(row) : []);
        return (result, whole);
    }

    private static string CreateFingerprint(Node[] nodes, IReadOnlyList<Output> outputs)
    {
        var builder = new StringBuilder();
        builder.Append("mathblock-program-v1\n");
        for (var index = 0; index < nodes.Length; index++)
        {
            var node = nodes[index];
            builder.Append(index).Append('|').Append((int)node.Kind).Append('|');
            AppendType(builder, node.Type);
            switch (node.Kind)
            {
                case MathBlockProgramBuilder.NodeKind.Input:
                    builder.Append('|').Append(node.Name);
                    break;
                case MathBlockProgramBuilder.NodeKind.Constant:
                    builder.Append('|');
                    AppendValue(builder, node.Value);
                    break;
                case MathBlockProgramBuilder.NodeKind.Operation:
                    builder.Append('|').Append(node.AppliedOperation.Identity).Append('|');
                    foreach (var input in node.Inputs)
                        builder.Append(input).Append(',');
                    break;
                default:
                    throw new UnreachableException($"There is no case for {node.Kind}.");
            }
            builder.Append('\n');
        }
        foreach (var output in outputs)
            builder.Append("output|").Append(output.Name).Append('|').Append(output.NodeIndex).Append('\n');
        var hash = SHA256.HashData(Encoding.UTF8.GetBytes(builder.ToString()));
        var characters = new char[hash.Length * 2];
        for (var index = 0; index < hash.Length; index++)
        {
            characters[index * 2] = HexDigit(hash[index] >> 4);
            characters[index * 2 + 1] = HexDigit(hash[index] & 0x0f);
        }
        return new string(characters);
    }

    private static void AppendType(StringBuilder builder, MathBlockType type)
    {
        builder.Append((int)type.Kind).Append(':').Append(type.Rows).Append(':').Append(type.Columns).Append(':');
        AppendRational(builder, type.Unit.Dimension0);
        AppendRational(builder, type.Unit.Dimension1);
        AppendRational(builder, type.Unit.Dimension2);
        AppendRational(builder, type.Unit.Dimension3);
    }

    private static void AppendRational(StringBuilder builder, MathRational value) =>
        builder.Append(value.Numerator).Append('/').Append(value.Denominator).Append(',');

    private static void AppendValue(StringBuilder builder, MathBlockValue value)
    {
        builder.Append((int)value.Type.Kind).Append(':');
        switch (value.Type.Kind)
        {
            case MathBlockValueKind.Scalar:
                AppendDouble(builder, value.AsScalar());
                break;
            case MathBlockValueKind.Boolean:
                builder.Append(value.AsBoolean() ? '1' : '0');
                break;
            case MathBlockValueKind.Complex:
                AppendDouble(builder, value.AsComplex().Real);
                AppendDouble(builder, value.AsComplex().Imaginary);
                break;
            case MathBlockValueKind.Vector:
                foreach (var item in value.AsVector())
                    AppendDouble(builder, item);
                break;
            case MathBlockValueKind.Matrix:
                foreach (ref readonly var item in value.AsMatrix().Span)
                    AppendDouble(builder, item);
                break;
            case MathBlockValueKind.ComplexVector:
                foreach (var item in value.AsComplexVector())
                {
                    AppendDouble(builder, item.Real);
                    AppendDouble(builder, item.Imaginary);
                }
                break;
            case MathBlockValueKind.ComplexMatrix:
                foreach (ref readonly var item in value.AsComplexMatrix().Span)
                {
                    AppendDouble(builder, item.Real);
                    AppendDouble(builder, item.Imaginary);
                }
                break;
            case MathBlockValueKind.PointSet:
                foreach (var item in value.AsPointSet())
                {
                    AppendDouble(builder, item.X);
                    AppendDouble(builder, item.Y);
                }
                break;
            case MathBlockValueKind.Graph:
                builder.Append(value.AsGraph().VertexCount).Append(':');
                foreach (var edge in value.AsGraph())
                {
                    builder.Append(edge.From).Append(',').Append(edge.To).Append(',');
                    AppendDouble(builder, edge.Weight);
                }
                break;
            case MathBlockValueKind.RunSet:
                foreach (var run in value.AsRunSet())
                {
                    builder.Append(run.Start).Append(',').Append(run.Length).Append(',');
                    AppendDouble(builder, run.Value);
                }
                break;
            case MathBlockValueKind.BooleanVector:
                foreach (var item in value.AsBooleanVector())
                    builder.Append(item ? '1' : '0');
                break;
            default:
                throw new UnreachableException($"There is no case for {value.Type.Kind}.");
        }
    }

    // UGG override: UGG7001
    // Why: the eight hexadecimal digits of 32 bits: four bits each, the first at bit 28.
    private const int HighNibbleShift = 28, NibbleBits = 4;

    private static void AppendDouble(StringBuilder builder, float value)
    {
        var bits = Math.ToBits(value);
        for (var shift = HighNibbleShift; shift >= 0; shift -= NibbleBits)
            builder.Append(HexDigit((int)((bits >> shift) & 0x0fu)));
        builder.Append(',');
    }

    private static char HexDigit(int value) =>
        value < DecimalDigits ? (char)('0' + value) : (char)('a' + value - DecimalDigits);

    internal class Node
    {
        public Node(MathBlockProgramBuilder.NodeDefinition definition)
        {
            Kind = definition.Kind;
            Type = definition.Type;
            Name = definition.Name;
            Value = definition.Value;
            Operation = definition.Operation;
            Inputs = MathBlockCollectionPrimitives.Copy(definition.Inputs);
        }

        public MathBlockProgramBuilder.NodeKind Kind { get; }
        public MathBlockType Type { get; }
        public string? Name { get; }
        public MathBlockValue Value { get; }
        public MathBlockOperation? Operation { get; }
        public int[] Inputs { get; }

        public virtual MathBlockOperation AppliedOperation => throw new UnreachableException($"A node of kind {Kind} has no operation.");

        public virtual string InputName => throw new UnreachableException($"A node of kind {Kind} has no input name.");
    }

    internal sealed class InputNode(MathBlockProgramBuilder.NodeDefinition definition) : Node(definition)
    {
        public override string InputName { get; } = definition.InputName;
    }

    internal sealed class OperationNode(MathBlockProgramBuilder.NodeDefinition definition) : Node(definition)
    {
        public override MathBlockOperation AppliedOperation { get; } = definition.AppliedOperation;
    }

    // The operation nodes of one depth: those that run on their own, and those of the row program.
    internal sealed record Depth(int[] Operations, int[] RowOperations);

    private sealed record Output(string Name, int NodeIndex);
}
