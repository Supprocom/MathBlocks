namespace Supprocom.MathBlocks;

/// <summary>Defines the Math Block Formula Builder contract.</summary>
public sealed class MathBlockFormulaBuilder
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
        AddNode(FormulaNode.Input(RequireName(nodeName, nameof(nodeName)), type));
        return this;
    }

    /// <summary>Adds a named constant node.</summary>
    public MathBlockFormulaBuilder Constant(string nodeName, MathBlockValue value)
    {
        if (!value.IsValid)
            throw new ArgumentException("A formula constant must be valid.", nameof(value));
        AddNode(FormulaNode.Constant(RequireName(nodeName, nameof(nodeName)), value));
        return this;
    }

    /// <summary>Adds a named operation node over existing nodes.</summary>
    public MathBlockFormulaBuilder Block(
        string nodeName,
        string identifier,
        // UGG override: UGG7002
        // Why: version 1 is the first published version of an operation.
        int version = 1,
        params string[] inputs)
    {
        ArgumentNullException.ThrowIfNull(inputs);
        AddNode(FormulaNode.CreateOperation(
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

        int Add(FormulaNode node)
        {
            switch (node.Kind)
            {
                case FormulaNodeKind.Input:
                    return builder.Input(node.Name, node.Type);
                case FormulaNodeKind.Constant:
                    return builder.Constant(node.Value);
                case FormulaNodeKind.Operation:
                    var inputIndexes = MathBlockCollectionPrimitives.Map(node.Inputs, input => indexes[input]);
                    // UGG override: UGG4003
                    // Why: only an operation node reaches this line, and its factory takes a non-null operation.
                    return builder.Apply(node.Operation!.Identifier, node.Operation.Version, inputIndexes);
                default:
                    throw new InvalidOperationException("The formula contains an unsupported node kind.");
            }
        }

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

    private enum FormulaNodeKind
    {
        Input,
        Constant,
        Operation
    }

    private sealed class FormulaNode
    {
        private FormulaNode(
            string name,
            FormulaNodeKind kind,
            MathBlockType type = default,
            MathBlockValue value = default,
            MathBlockOperation? operation = null,
            string[]? inputs = null)
        {
            Name = name;
            Kind = kind;
            Type = type;
            Value = value;
            Operation = operation;
            // UGG override: UGG3103
            // Why: input and constant nodes take no inputs, so their factories leave the list unset and it is empty.
            Inputs = inputs ?? [];
        }

        public string Name { get; }
        public FormulaNodeKind Kind { get; }
        public MathBlockType Type { get; }
        public MathBlockValue Value { get; }
        public MathBlockOperation? Operation { get; }
        public string[] Inputs { get; }

        public static FormulaNode Input(string name, MathBlockType type) =>
            new(name, FormulaNodeKind.Input, type);

        public static FormulaNode Constant(string name, MathBlockValue value) =>
            new(name, FormulaNodeKind.Constant, value: value);

        public static FormulaNode CreateOperation(string name, MathBlockOperation operation, string[] inputs) =>
            new(name, FormulaNodeKind.Operation, operation: operation, inputs: inputs);
    }
}
