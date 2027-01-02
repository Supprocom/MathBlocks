namespace Supprocom.MathBlocks;

/// <summary>Defines the Math Block Formula Builder contract.</summary>
[System.Diagnostics.CodeAnalysis.SuppressMessage(
    "Performance",
    "CA1812:Avoid uninstantiated internal classes",
    Justification = "Retained as an internal named-node builder helper.")]
internal sealed class MathBlockFormulaBuilder
{
    private readonly MathBlockRegistry registry;
    private readonly Dictionary<string, FormulaNode> nodes = new(StringComparer.Ordinal);
    private readonly Dictionary<string, string> outputs = new(StringComparer.Ordinal);

    /// <summary>Creates a named-node formula builder using the supplied registry.</summary>
    public MathBlockFormulaBuilder(MathBlockRegistry registry) =>
        this.registry = registry ?? throw new ArgumentNullException(nameof(registry));

    /// <summary>Adds a typed named input node.</summary>
    public MathBlockFormulaBuilder Input(string nodeName, MathBlockType type)
    {
        AddNode(new InputNode(RequireName(nodeName, nameof(nodeName)), type));
        return this;
    }

    /// <summary>Adds a named constant node.</summary>
    public MathBlockFormulaBuilder Constant(string nodeName, MathBlockValue value)
    {
        if (!value.IsValid)
            throw new ArgumentException("A formula constant must be valid.", nameof(value));
        AddNode(new ConstantNode(RequireName(nodeName, nameof(nodeName)), value));
        return this;
    }

    /// <summary>Adds a named version-1 operation node over existing nodes.</summary>
    public MathBlockFormulaBuilder Block(
        string nodeName,
        string identifier,
        params string[] inputs) =>
        Block(nodeName, identifier, 1, inputs);

    /// <summary>Adds a named operation node over existing nodes.</summary>
    public MathBlockFormulaBuilder Block(
        string nodeName,
        string identifier,
        int version,
        params string[] inputs)
    {
        ArgumentNullException.ThrowIfNull(inputs);
        AddNode(new OperationNode(
            RequireName(nodeName, nameof(nodeName)),
            registry.Get(identifier, version),
            MathBlockCollectionPrimitives.Map(inputs, input => RequireName(input, nameof(inputs)))));
        return this;
    }

    /// <summary>Exposes an existing node as a named output.</summary>
    public MathBlockFormulaBuilder Output(string outputName, string nodeName)
    {
        outputName = RequireName(outputName, nameof(outputName));
        nodeName = RequireName(nodeName, nameof(nodeName));
        if (!outputs.TryAdd(outputName, nodeName))
            throw new ArgumentException($"Output '{outputName}' already exists.", nameof(outputName));
        return this;
    }

    /// <summary>Validates and freezes the named-node formula.</summary>
    public MathBlockProgram Build()
    {
        if (outputs.Count == 0)
            throw new InvalidOperationException("A formula requires an output.");

        var builder = new MathBlockProgramBuilder(registry);
        var indexes = new Dictionary<string, int>(StringComparer.Ordinal);
        var active = new HashSet<string>(StringComparer.Ordinal);

        // The nodes are walked with a stack of their own.
        var pending = new Stack<(FormulaNode Node, int Next)>();

        FormulaNode Enter(string name)
        {
            if (!nodes.TryGetValue(name, out var node))
                throw new KeyNotFoundException($"Formula node '{name}' is missing.");
            if (!active.Add(name))
                throw new InvalidOperationException($"Formula node '{name}' is part of a cycle.");
            return node;
        }

        int Add(FormulaNode node) => node switch
        {
            InputNode input => builder.Input(input.Name, input.Type),
            ConstantNode constant => builder.Constant(constant.Value),
            OperationNode operation => builder.Apply(
                operation.Operation.Identifier,
                operation.Operation.Version,
                MathBlockCollectionPrimitives.Map(operation.Inputs, input => indexes[input])),
            _ => throw new InvalidOperationException("The formula contains an unsupported node kind.")
        };

        int Resolve(string name)
        {
            if (indexes.TryGetValue(name, out var existing))
                return existing;

            pending.Push((Enter(name), 0));
            while (pending.Count != 0)
            {
                var (node, next) = pending.Pop();
                while (next < node.Inputs.Length && indexes.ContainsKey(node.Inputs[next]))
                    next++;
                if (next < node.Inputs.Length)
                {
                    pending.Push((node, next));
                    pending.Push((Enter(node.Inputs[next]), 0));
                    continue;
                }

                var result = Add(node);
                active.Remove(node.Name);
                indexes.Add(node.Name, result);
            }

            return indexes[name];
        }

        foreach (var output in outputs)
            builder.Output(output.Key, Resolve(output.Value));
        return builder.Build();
    }

    private void AddNode(FormulaNode node)
    {
        if (!nodes.TryAdd(node.Name, node))
            throw new ArgumentException($"Formula node '{node.Name}' already exists.", nameof(node));
    }

    private static string RequireName(string value, string parameterName) =>
        string.IsNullOrWhiteSpace(value)
            ? throw new ArgumentException("A nonempty name is required.", parameterName)
            : value.Trim();

    private abstract class FormulaNode
    {
        protected FormulaNode(string name, string[] inputs)
        {
            Name = name;
            Inputs = inputs;
        }

        public string Name { get; }
        public string[] Inputs { get; }
    }

    private sealed class InputNode : FormulaNode
    {
        public InputNode(string name, MathBlockType type)
            : base(name, []) =>
            Type = type;

        public MathBlockType Type { get; }
    }

    private sealed class ConstantNode : FormulaNode
    {
        public ConstantNode(string name, MathBlockValue value)
            : base(name, []) =>
            Value = value;

        public MathBlockValue Value { get; }
    }

    private sealed class OperationNode : FormulaNode
    {
        public OperationNode(string name, MathBlockOperation operation, string[] inputs)
            : base(name, inputs) =>
            Operation = operation;

        public MathBlockOperation Operation { get; }
    }
}
