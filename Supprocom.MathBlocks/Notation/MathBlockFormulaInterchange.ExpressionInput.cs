using System.Globalization;
using System.Runtime.CompilerServices;
using System.Text;
using System.Xml;
using static Supprocom.MathBlocks.MathBlockInterchangeShapes;

namespace Supprocom.MathBlocks;

public static partial class MathBlockFormulaInterchange
{
    // The white space characters of XML.
    private static readonly char[] XmlWhitespace = [' ', '\t', '\r', '\n'];

    // UGG override: UGG7001
    // Why: the radices of the two number notations of the format.
    private const int DecimalRadix = 10, HexadecimalRadix = 16;
    private const int SmallestRadix = 2, LargestRadix = DecimalRadix + 'z' - 'a' + 1;

    // UGG override: UGG7001
    // Why: how many leading digits the two rounding bounds are formed from; it decides only the work, because unequal bounds are settled by an exact comparison.
    private const int FirstRoundingDigits = 64;

    private const long ExponentClamp = 4L * int.MaxValue;

    // UGG override: UGG7001
    // Why: base 2 logarithms of values certain to be too large or to round to zero: the largest single is below 2^128 and half of the smallest
    // subnormal is 2^-150; the margins (2 and 10 binades) are chosen, far above the error of the estimate in double.
    private const int CertainOverflowLog2 = MathBlockBits32.Bias + 3, CertainUnderflowLog2 = MathBlockBits32.SmallestSubnormalExponent - 11;

    // UGG override: UGG7001
    // Why: the Euler-Mascheroni constant, for which .NET has no field.
    private const float EulerGamma = 0.57721566490153286f;

    /// <summary>
    /// Imports the visible expression using explicit input types instead of the exact annotation.
    /// </summary>
    public static MathBlockFormulaImportResult Import(
        string source,
        MathBlockFormulaFormat format,
        IReadOnlyDictionary<string, MathBlockType> inputTypes,
        string outputName) =>
        Import(source, format, inputTypes, outputName, MathBlockFormulaInterchangeOptions.Default);

    /// <summary>
    /// Imports the visible expression using explicit input types and the specified size ceilings.
    /// </summary>
    /// <exception cref="ArgumentOutOfRangeException">A ceiling is above the .NET limit it is bounded by.</exception>
    public static MathBlockFormulaImportResult Import(
        string source,
        MathBlockFormulaFormat format,
        IReadOnlyDictionary<string, MathBlockType> inputTypes,
        string outputName,
        MathBlockFormulaInterchangeOptions options)
    {
        ArgumentNullException.ThrowIfNull(source);
        ArgumentNullException.ThrowIfNull(inputTypes);
        RequireOptions(options);
        RequireFormat(format);
        if (source.Length == 0)
            throw new FormatException("The formula source is empty.");
        if (source.Length > options.MaximumDocumentCharacters)
            throw new FormatException("The formula source exceeds the character limit.");
        if (string.IsNullOrWhiteSpace(outputName) || !string.Equals(outputName, outputName.Trim(), StringComparison.Ordinal))
            throw new ArgumentException("A canonical output name is required.", nameof(outputName));

        var bindings = CopyBindings(inputTypes);
        var expression = ReadVisibleExpression(source, format, options);
        RequireFormulaVocabulary(expression, format);
        var state = new VisibleExpressionState(bindings, options.MaximumExpressionDepth);
        int output;
        try
        {
            output = ParseExpression(expression, state, format, 0);
            var program = PruneUnreachable(
                state.Builder.Output(outputName, output).Build(),
                outputName,
                output);
            var exact = MathBlockOpenMath.Import(MathBlockOpenMath.Export(program), options.OpenMathOptions);
            return new MathBlockFormulaImportResult(
                exact,
                ProfileForOpenMath(exact.Profile),
                outputName,
                format);
        }
        catch (FormatException)
        {
            throw;
        }
        catch (Exception exception) when (
            exception is ArgumentException or
            InvalidOperationException or
            KeyNotFoundException or
            InvalidDataException or
            ArithmeticException)
        {
            throw Located($"The visible formula expression is invalid: {exception.Message}", expression, exception);
        }
        catch (InsufficientExecutionStackException exception)
        {
            throw Located("The formula expression nests deeper than the stack allows.", expression, exception);
        }
    }

    /// <summary>
    /// Imports a visible UTF-8 expression using explicit input types instead of the exact annotation.
    /// </summary>
    public static MathBlockFormulaImportResult ImportUtf8(
        ReadOnlySpan<byte> source,
        MathBlockFormulaFormat format,
        IReadOnlyDictionary<string, MathBlockType> inputTypes,
        string outputName) =>
        ImportUtf8(source, format, inputTypes, outputName, MathBlockFormulaInterchangeOptions.Default);

    /// <summary>
    /// Imports a visible UTF-8 expression using explicit input types and the specified size ceilings.
    /// </summary>
    /// <exception cref="ArgumentOutOfRangeException">A ceiling is above the .NET limit it is bounded by.</exception>
    public static MathBlockFormulaImportResult ImportUtf8(
        ReadOnlySpan<byte> source,
        MathBlockFormulaFormat format,
        IReadOnlyDictionary<string, MathBlockType> inputTypes,
        string outputName,
        MathBlockFormulaInterchangeOptions options)
    {
        RequireOptions(options);
        if (source.Length == 0)
            throw new FormatException("The formula source is empty.");
        if (source.Length > options.MaximumDocumentUtf8Bytes)
            throw new FormatException("The formula source exceeds the byte limit.");
        try
        {
            return Import(StrictUtf8.GetString(source), format, inputTypes, outputName, options);
        }
        catch (DecoderFallbackException exception)
        {
            throw new FormatException("The formula UTF-8 source is invalid.", exception);
        }
    }

    private static MathBlockProgram PruneUnreachable(MathBlockProgram program, string outputName, int rootNode)
    {
        var nodes = program.Nodes;
        var reachable = new bool[nodes.Length];
        var pending = new Stack<int>();
        pending.Push(rootNode);
        var reachableCount = 0;
        while (pending.Count != 0)
        {
            var index = pending.Pop();
            if (reachable[index])
                continue;
            reachable[index] = true;
            reachableCount++;
            var inputs = nodes[index].Inputs;
            for (var inputIndex = 0; inputIndex < inputs.Length; inputIndex++)
                pending.Push(inputs[inputIndex]);
        }
        if (reachableCount == nodes.Length)
            return program;

        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var remapped = new int[nodes.Length];
        for (var index = 0; index < nodes.Length; index++)
        {
            if (!reachable[index])
                continue;
            var node = nodes[index];
            remapped[index] = node.Kind switch
            {
                MathBlockProgramBuilder.NodeKind.Input =>
                    builder.Input(node.InputName, node.Type),
                MathBlockProgramBuilder.NodeKind.Constant =>
                    builder.Constant(node.Value),
                MathBlockProgramBuilder.NodeKind.Operation =>
                    ApplyRemapped(builder, node, remapped),
                _ => throw new InvalidOperationException(
                    "The formula contains an unsupported node kind.")
            };
        }
        return builder.Output(outputName, remapped[rootNode]).Build();
    }

    private static int ApplyRemapped(
        MathBlockProgramBuilder builder,
        MathBlockProgram.Node node,
        int[] remapped)
    {
        var inputs = new int[node.Inputs.Length];
        for (var index = 0; index < inputs.Length; index++)
            inputs[index] = remapped[node.Inputs[index]];
        var operation = node.AppliedOperation;
        return builder.Apply(operation.Identifier, operation.Version, inputs);
    }

    private static MathBlockFormulaProfileDescriptor ProfileForOpenMath(
        MathBlockOpenMathProfileDescriptor openMathProfile)
    {
        for (var index = 0; index < PublishedProfiles.Length; index++)
        {
            var profile = PublishedProfiles[index].Value;
            if (ReferenceEquals(profile.OpenMathProfile, openMathProfile))
                return profile;
        }
        throw new InvalidOperationException("The OpenMath profile has no formula profile.");
    }

    private static Dictionary<string, MathBlockType> CopyBindings(
        IReadOnlyDictionary<string, MathBlockType> source)
    {
        var result = new Dictionary<string, MathBlockType>(source.Count, StringComparer.Ordinal);
        foreach (var item in source)
        {
            if (string.IsNullOrWhiteSpace(item.Key) || !string.Equals(item.Key, item.Key.Trim(), StringComparison.Ordinal))
                throw new ArgumentException("An input binding name is invalid.", nameof(source));
            result.Add(item.Key, item.Value);
        }
        return result;
    }

    private static FormulaXmlElement ReadVisibleExpression(
        string source,
        MathBlockFormulaFormat format,
        MathBlockFormulaInterchangeOptions options)
    {
        var settings = new XmlReaderSettings
        {
            DtdProcessing = DtdProcessing.Prohibit,
            XmlResolver = null,
            MaxCharactersInDocument = options.MaximumDocumentCharacters,
            IgnoreComments = false,
            IgnoreProcessingInstructions = false,
            IgnoreWhitespace = false,
            CloseInput = true
        };
        try
        {
            using var input = new StringReader(source);
            using var reader = XmlReader.Create(input, settings);
            FormulaXmlElement? root = null;
            while (reader.Read())
            {
                if (reader.NodeType is XmlNodeType.Comment or
                    XmlNodeType.ProcessingInstruction or
                    XmlNodeType.DocumentType)
                {
                    throw Located("The formula document contains unsupported content.", reader);
                }
                if (reader.NodeType == XmlNodeType.Element)
                {
                    if (root is not null)
                        throw Located("The formula source is not valid XML: a second element follows the formula.", reader);
                    // A formula without the <math> or <OMOBJ> element around it is often written without a namespace too.
                    var implied = reader.NamespaceURI.Length != 0 ? string.Empty
                        : format == MathBlockFormulaFormat.ContentMathMl && IsBareContentElement(reader.LocalName) ? MathMlNamespace
                        : format == MathBlockFormulaFormat.OpenMath && IsBareOpenMathElement(reader.LocalName) ? OpenMathNamespace
                        : string.Empty;
                    root = BufferCurrentElement(reader, options.MaximumExpressionElements, implied);
                    continue;
                }
                if ((reader.NodeType is XmlNodeType.Text or XmlNodeType.CDATA) &&
                    !IsFormulaWhitespace(reader.Value))
                {
                    throw Located("The formula source is not valid XML: text stands outside the formula.", reader);
                }
            }
            return root is null
                ? throw new FormatException("The formula source is not valid XML.")
                : LocateVisibleExpression(root, format);
        }
        catch (XmlException exception)
        {
            throw exception.LineNumber > 0
                ? Located($"The formula source is not valid XML. {exception.Message}", null, exception.LineNumber, exception.LinePosition, exception)
                : new FormatException($"The formula source is not valid XML. {exception.Message}", exception);
        }
    }

    private static FormulaXmlElement LocateVisibleExpression(
        FormulaXmlElement root,
        MathBlockFormulaFormat format)
    {
        var rootName = format == MathBlockFormulaFormat.OpenMath ? "OMOBJ" : "math";
        var rootNamespace = format == MathBlockFormulaFormat.OpenMath
            ? OpenMathNamespace
            : MathMlNamespace;
        if (string.Equals(root.NamespaceName, rootNamespace, StringComparison.Ordinal) &&
            (format == MathBlockFormulaFormat.OpenMath ? IsBareOpenMathElement(root.LocalName) : IsBareContentElement(root.LocalName)))
        {
            return string.Equals(root.LocalName, "semantics", StringComparison.Ordinal) ? RequireMathMlSemanticBody(root) : root;
        }
        if (!IsFormulaElement(root, rootName, rootNamespace))
        {
            var found = root.NamespaceName.Length == 0 ? $"<{root.LocalName}>" : $"<{root.LocalName}> in the namespace {root.NamespaceName}";
            throw Located(format == MathBlockFormulaFormat.OpenMath
                ? $"The formula document root does not match its format: the formula has to be inside an <OMOBJ> element in the OpenMath namespace, <OMOBJ xmlns=\"{OpenMathNamespace}\" version=\"2.0\">...</OMOBJ>; the document starts with {found}."
                : $"The formula document root does not match its format: the formula has to be inside a <math> element in the MathML namespace, <math xmlns=\"{MathMlNamespace}\">...</math>; the document starts with {found}.", root);
        }
        RequireFormulaWhitespace(root);
        if (root.Children.Length != 1)
            throw Located("The formula visible expression is missing.", root);

        var child = root.Children[0];

        if (format == MathBlockFormulaFormat.ContentMathMl &&
            IsFormulaElement(child, "semantics", MathMlNamespace))
            return RequireMathMlSemanticBody(child);

        if (format == MathBlockFormulaFormat.OpenMath &&
            IsFormulaElement(child, "OMATTR", OpenMathNamespace))
        {
            RequireFormulaWhitespace(child);
            if (child.Children.Length != AttributionChildren.Length ||
                !IsFormulaElement(child.Children[0], "OMATP", OpenMathNamespace))
            {
                throw Located("The OpenMath formula attribution is invalid.", child);
            }
            return child.Children[1];
        }

        return child;
    }

    private static void RequireFormulaVocabulary(
        FormulaXmlElement root,
        MathBlockFormulaFormat format)
    {
        var expectedNamespace = format == MathBlockFormulaFormat.OpenMath
            ? OpenMathNamespace
            : MathMlNamespace;
        var pending = new Stack<FormulaXmlElement>();
        pending.Push(root);
        while (pending.Count != 0)
        {
            var element = pending.Pop();
            if (!string.Equals(element.NamespaceName, expectedNamespace, StringComparison.Ordinal))
                throw Located("The formula expression mixes XML vocabularies.", element);
            if (format == MathBlockFormulaFormat.ContentMathMl &&
                IsFormulaElement(element, "semantics", MathMlNamespace))
            {
                pending.Push(RequireMathMlSemanticBody(element));
                continue;
            }
            if (format == MathBlockFormulaFormat.OpenMath &&
                IsFormulaElement(element, "OMATTR", OpenMathNamespace))
            {
                if (element.Children.Length != AttributionChildren.Length ||
                    !IsFormulaElement(element.Children[0], "OMATP", OpenMathNamespace))
                {
                    throw Located("An OpenMath attribution is invalid.", element);
                }
                pending.Push(element.Children[1]);
                continue;
            }
            for (var index = element.Children.Length - 1; index >= 0; index--)
                pending.Push(element.Children[index]);
        }
    }

    private static FormulaXmlElement RequireMathMlSemanticBody(FormulaXmlElement element)
    {
        RequireFormulaWhitespace(element);
        if (element.Children.Length == 0)
            throw Located("A Content MathML semantics element is empty.", element);
        for (var index = 1; index < element.Children.Length; index++)
        {
            var annotation = element.Children[index];
            if (!string.Equals(annotation.NamespaceName, MathMlNamespace, StringComparison.Ordinal) ||
                annotation.LocalName is not ("annotation" or "annotation-xml"))
            {
                throw Located("A Content MathML semantics element is invalid.", annotation);
            }
        }
        return element.Children[0];
    }

    private static FormulaXmlElement BufferCurrentElement(XmlReader reader, int maximumElements, string emptyNamespace)
    {
        using var subtree = reader.ReadSubtree();
        var frames = new Stack<FormulaXmlFrame>();
        FormulaXmlElement? root = null;
        var elementCount = 0;
        while (subtree.Read())
        {
            switch (subtree.NodeType)
            {
                case XmlNodeType.Element:
                    elementCount++;
                    if (elementCount > maximumElements)
                        throw Located("The formula expression exceeds the element limit.", subtree);
                    var frame = new FormulaXmlFrame(
                        subtree,
                        frames.Count == 0 ? null : frames.Peek().ContentDictionaryBase,
                        frames.Count == 0 ? null : frames.Peek().ContentDictionaryGroup,
                        emptyNamespace);
                    if (subtree.IsEmptyElement)
                    {
                        AddCompletedFormulaElement(frames, ref root, frame.Complete());
                    }
                    else
                    {
                        frames.Push(frame);
                    }
                    break;
                case XmlNodeType.EndElement:
                    if (frames.Count == 0)
                        throw Located("The formula source is not valid XML.", subtree);
                    AddCompletedFormulaElement(frames, ref root, frames.Pop().Complete());
                    break;
                case XmlNodeType.Text:
                case XmlNodeType.CDATA:
                case XmlNodeType.Whitespace:
                case XmlNodeType.SignificantWhitespace:
                    if (frames.Count == 0)
                    {
                        if (!IsFormulaWhitespace(subtree.Value))
                            throw Located("The formula expression is invalid.", subtree);
                    }
                    else
                    {
                        frames.Peek().Text.Append(subtree.Value);
                    }
                    break;
                case XmlNodeType.Comment:
                case XmlNodeType.ProcessingInstruction:
                case XmlNodeType.DocumentType:
                case XmlNodeType.EntityReference:
                    throw Located("The formula document contains unsupported content.", subtree);
            }
        }
        if (frames.Count != 0 || root is null)
            throw Located("The formula source is not valid XML.", reader);
        return root;
    }

    private static void AddCompletedFormulaElement(
        Stack<FormulaXmlFrame> frames,
        ref FormulaXmlElement? root,
        FormulaXmlElement element)
    {
        if (frames.Count != 0)
        {
            var parent = frames.Peek();
            parent.Children.Add(element);
            if (string.Equals(element.LocalName, "sep", StringComparison.Ordinal) &&
                string.Equals(element.NamespaceName, MathMlNamespace, StringComparison.Ordinal))
            {
                parent.SeparatorOffsets.Add(parent.Text.Length);
            }
            return;
        }
        if (root is not null)
            throw Located("The formula expression contains multiple roots.", element);
        root = element;
    }

    // The innermost element that is refused gives its place; the elements around it pass the message on.
    private static int ParseExpression(
        FormulaXmlElement element,
        VisibleExpressionState state,
        MathBlockFormulaFormat format,
        int depth)
    {
        try
        {
            return ParseElement(element, state, format, depth);
        }
        catch (FormatException exception) when (!exception.Data.Contains(LocatedDataKey))
        {
            throw Located(exception.Message, element, exception);
        }
    }

    // A refusal with its place. One that has a place is not given a second one by the elements around it.
    private static FormatException Located(string message, string? element, int line, int column, Exception? cause = null)
    {
        var at = element is null ? "At" : $"At <{element}>,";
        var located = new FormatException($"{message} {at} line {line}, column {column}.", cause);
        located.Data[LocatedDataKey] = true;
        return located;
    }

    private static FormatException Located(string message, FormulaXmlElement element, Exception? cause = null) =>
        Located(message, element.LocalName, element.Line, element.Column, cause);

    private static FormatException Located(string message, XmlReader reader)
    {
        var position = (IXmlLineInfo)reader;
        return Located(message, null, position.LineNumber, position.LinePosition);
    }

    private static int ParseElement(
        FormulaXmlElement element,
        VisibleExpressionState state,
        MathBlockFormulaFormat format,
        int depth)
    {
        if (depth > state.MaximumDepth)
            throw new FormatException("The formula expression exceeds the nesting limit.");
        // The parser recurses once per nesting level, so a raised depth ceiling is bounded by the stack too.
        RuntimeHelpers.EnsureSufficientExecutionStack();

        if (IsFormulaElement(element, "OMATTR", OpenMathNamespace))
        {
            RequireFormulaWhitespace(element);
            if (element.Children.Length != AttributionChildren.Length ||
                !IsFormulaElement(element.Children[0], "OMATP", OpenMathNamespace))
            {
                throw new FormatException("An OpenMath attribution is invalid.");
            }
            var result = ParseExpression(element.Children[1], state, format, depth + 1);
            RegisterElementId(element, result, state);
            return result;
        }
        if (IsFormulaElement(element, "semantics", MathMlNamespace))
        {
            var result = ParseExpression(
                RequireMathMlSemanticBody(element),
                state,
                format,
                depth + 1);
            RegisterElementId(element, result, state);
            return result;
        }
        if (IsFormulaElement(element, "OMR", OpenMathNamespace) ||
            IsFormulaElement(element, "share", MathMlNamespace))
        {
            RequireNoFormulaChildrenOrText(element);
            var reference = RequireFormulaAttribute(
                element,
                IsFormulaElement(element, "OMR", OpenMathNamespace) ? "href" : "src");
            if (!reference.StartsWith('#') || reference.Length == ReferencePrefix.Length ||
                !state.Ids.TryGetValue(reference[1..], out var referenced))
            {
                throw new FormatException("A formula share reference is invalid.");
            }
            return referenced;
        }
        if (IsFormulaElement(element, "OMV", OpenMathNamespace) ||
            IsFormulaElement(element, "ci", MathMlNamespace))
        {
            return ParseVariable(element, state);
        }
        if (IsFormulaNumber(element))
        {
            var result = state.Constant(MathBlockValue.Scalar(ParseFormulaDouble(element)));
            RegisterElementId(element, result, state);
            return result;
        }
        if (TryParseFormulaBoolean(element, out var boolean))
        {
            var result = state.Constant(MathBlockValue.Boolean(boolean));
            RegisterElementId(element, result, state);
            return result;
        }
        if (TryParseFormulaNumberConstant(element, out var numberConstant))
        {
            var result = state.Constant(numberConstant);
            RegisterElementId(element, result, state);
            return result;
        }
        if (IsFormulaApplication(element))
            return ParseApplication(element, state, format, depth);

        if (IsFormulaElement(element, "piecewise", MathMlNamespace) || IsFormulaElement(element, "vector", MathMlNamespace) ||
            IsFormulaElement(element, "matrix", MathMlNamespace) || IsFormulaElement(element, "matrixrow", MathMlNamespace))
        {
            var written = new MathBlockFormulaSymbol(
                OfficialContentDictionaryBase,
                string.Equals(element.LocalName, "piecewise", StringComparison.Ordinal) ? "piece1" : "linalg2",
                element.LocalName);
            RequireOwnDefinition(element, written);
            RequireFormulaWhitespace(element);
            if (TryParseArrayApplication(written, CopyChildren(element.Children), true, state, format, depth, out var built))
            {
                RegisterElementId(element, built, state);
                return built;
            }
        }

        throw new FormatException($"A formula expression element is not supported: <{element.LocalName}>. Accepted are <apply>, <ci>, <cn>, <piecewise>, <vector>, <matrix>, the constants, <semantics> and <share> (OpenMath: OMA, OMV, OMI, OMF, OMS, OMATTR, OMR).");
    }

    private const string LocatedDataKey = "MathBlocks.Formula.Located";

    private static int ParseVariable(
        FormulaXmlElement element,
        VisibleExpressionState state)
    {
        if (element.Children.Length != 0)
            throw new FormatException("A formula variable is invalid.");
        string wireName;
        if (IsFormulaElement(element, "OMV", OpenMathNamespace))
        {
            RequireNoFormulaChildrenOrText(element);
            wireName = RequireFormulaAttribute(element, "name");
        }
        else
        {
            wireName = element.Text.Trim();
        }
        if (wireName.Length == 0)
            throw new FormatException("A formula variable name is empty.");

        string name;
        MathBlockType type;
        if (state.Bindings.TryGetValue(wireName, out type))
        {
            name = wireName;
        }
        else
        {
            name = XmlConvert.DecodeName(wireName);
            if (!state.Bindings.TryGetValue(name, out type))
                throw new FormatException($"Formula input '{wireName}' has no type binding. Give its type in the input types, which name: {string.Join(", ", state.Bindings.Keys)}.");
        }

        if (!state.Variables.TryGetValue(name, out var result))
        {
            result = state.Builder.Input(name, type);
            state.Variables.Add(name, result);
        }
        RegisterElementId(element, result, state);
        return result;
    }

    private static int ParseApplication(
        FormulaXmlElement element,
        VisibleExpressionState state,
        MathBlockFormulaFormat format,
        int depth)
    {
        RequireFormulaWhitespace(element);
        if (element.Children.Length == 0)
            throw new FormatException("A formula application is empty.");
        if (TryGetNamedOperation(element.Children[0], out var named))
        {
            var applied = ParseNamedApplication(element, named, state, format, depth);
            RegisterElementId(element, applied, state);
            return applied;
        }
        var symbol = ParseFormulaSymbol(
            element.Children[0],
            element.Children.Length - 1,
            true);
        if (IsFormulaValueSymbol(symbol))
        {
            var value = ParseStructuredFormulaValue(element, symbol.Name);
            var constant = state.Constant(value);
            RegisterElementId(element, constant, state);
            return constant;
        }
        if (TryParseStandardApplication(element, symbol, state, format, depth, out var standardNode))
        {
            RegisterElementId(element, standardNode, state);
            return standardNode;
        }
        if (!TryGetAnyProfileOperation(symbol, out var operation) || operation is null)
        {
            throw new FormatException(
                $"Formula operation symbol '{symbol.Dictionary}:{symbol.Name}' is not supported. Accepted are the standard's operators (such as plus, minus, times, divide, power, mean, scalarproduct, piecewise) and the catalog's operations by name, such as statistics.pearson-correlation.");
        }
        var argumentCount = element.Children.Length - 1;
        if (argumentCount > operation.Arity &&
            IsAssociativeFormulaOperation(symbol, operation))
        {
            var foldedResult = ParseExpression(
                element.Children[1],
                state,
                format,
                depth + 1);
            for (var index = 2; index < element.Children.Length; index++)
            {
                var right = ParseExpression(
                    element.Children[index],
                    state,
                    format,
                    depth + 1);
                foldedResult = ApplyStandardOperation(state, symbol, operation, foldedResult, right);
            }
            RegisterElementId(element, foldedResult, state);
            return foldedResult;
        }
        if (argumentCount != operation.Arity)
            throw new FormatException($"The operator '{symbol.Dictionary}:{symbol.Name}' takes {operation.Arity} argument(s), not {argumentCount}.");
        var inputs = new int[argumentCount];
        for (var index = 0; index < inputs.Length; index++)
        {
            inputs[index] = ParseExpression(
                element.Children[index + 1],
                state,
                format,
                depth + 1);
        }
        var result = ApplyStandardOperation(state, symbol, operation, inputs);
        RegisterElementId(element, result, state);
        return result;
    }

    /// <summary>
    /// Standard symbols whose meaning is one catalog operation only under conditions the document has to meet: the extremum of a set,
    /// the square root, the logarithm with a base of 10, 2 or e, the remainder and the factorial.
    /// </summary>
    private static bool TryParseStandardApplication(
        FormulaXmlElement element,
        MathBlockFormulaSymbol symbol,
        VisibleExpressionState state,
        MathBlockFormulaFormat format,
        int depth,
        out int node)
    {
        node = 0;
        if (!string.Equals(symbol.ContentDictionaryBase, OfficialContentDictionaryBase, StringComparison.Ordinal))
            return false;
        var head = element.Children[0];
        var elementForm = !IsFormulaElement(head, "csymbol", MathMlNamespace) &&
            !IsFormulaElement(head, "OMS", OpenMathNamespace);
        var arguments = WithoutFirst(element.Children);
        if (TryParseArrayApplication(symbol, arguments, elementForm, state, format, depth, out node))
            return true;
        switch (symbol.Dictionary, symbol.Name)
        {
            case ("minmax1", "max"):
                node = ParseExtremum(symbol, arguments, elementForm, "scalar.maximum", state, format, depth);
                return true;
            case ("minmax1", "min"):
                node = ParseExtremum(symbol, arguments, elementForm, "scalar.minimum", state, format, depth);
                return true;
            case ("arith1", "root"):
                node = ParseRoot(symbol, arguments, elementForm, state, format, depth);
                return true;
            case ("transc1", "log"):
                node = ParseLogarithm(symbol, arguments, elementForm, state, format, depth);
                return true;
            case ("integer1", "remainder"):
                node = ParsePlainOperation(symbol, "scalar.modulo", BinaryArity, arguments, state, format, depth);
                return true;
            case ("integer1", "factorial"):
                node = ParsePlainOperation(symbol, "combinatorics.factorial", MathBlockSampleSizes.Single, arguments, state, format, depth);
                return true;
            default:
                return false;
        }
    }

    private static int ParsePlainOperation(
        MathBlockFormulaSymbol symbol,
        string operationIdentifier,
        int arity,
        List<FormulaXmlElement> arguments,
        VisibleExpressionState state,
        MathBlockFormulaFormat format,
        int depth)
    {
        if (arguments.Count != arity)
            throw new FormatException($"The operator '{symbol.Dictionary}:{symbol.Name}' takes {arity} argument(s), not {arguments.Count}.");
        var inputs = new int[arity];
        for (var index = 0; index < arity; index++)
            inputs[index] = ParseExpression(arguments[index], state, format, depth + 1);
        return ApplyElement(state, symbol, operationIdentifier, 1, Guard(state, symbol, operationIdentifier, inputs));
    }

    private static int ParseExtremum(
        MathBlockFormulaSymbol symbol,
        List<FormulaXmlElement> arguments,
        bool elementForm,
        string operationIdentifier,
        VisibleExpressionState state,
        MathBlockFormulaFormat format,
        int depth)
    {
        // MathML 3 section 4.3.4.4: max and min applied to 0 or 2 or more arguments stand for the unary minmax1 symbol applied to the set of
        // the arguments; the symbol itself (Strict Content MathML, OpenMath) is unary and takes a set1:set. One scalar argument is the singleton.
        List<FormulaXmlElement> members;
        if (arguments.Count == MathBlockSampleSizes.Single && TryGetSetMembers(arguments[0], out var setMembers))
        {
            members = setMembers;
        }
        else if (arguments.Count == MathBlockSampleSizes.Single)
        {
            members = arguments;
        }
        else if (arguments.Count >= BinaryArity && elementForm)
        {
            members = arguments;
        }
        else if (arguments.Count >= BinaryArity)
        {
            throw new FormatException(
                $"The symbol '{symbol.Dictionary}:{symbol.Name}' takes one set argument (an application of the symbol set1:set to the values), not {arguments.Count} arguments.");
        }
        else
        {
            throw new FormatException($"The operator '{symbol.Name}' of no values is not defined.");
        }
        if (members.Count == 0)
            throw new FormatException($"The operator '{symbol.Name}' of an empty set is not defined.");
        var result = ParseExpression(members[0], state, format, depth + 1);
        if (members.Count == MathBlockSampleSizes.Single && state.Builder.TypeOf(result).Kind != MathBlockValueKind.Scalar)
        {
            throw new FormatException(
                $"The operator '{symbol.Name}' is imported for two or more values, or one number; its single argument has the type {state.Builder.TypeOf(result).Kind} (the maximum or minimum of the elements of a vector is not imported).");
        }
        for (var index = 1; index < members.Count; index++)
        {
            int[] inputs = [result, ParseExpression(members[index], state, format, depth + 1)];
            result = TryApplyToArrays(state, symbol, operationIdentifier, inputs, out var array)
                ? array
                : ApplyElement(state, symbol, operationIdentifier, 1, Guard(state, symbol, operationIdentifier, inputs));
        }
        return result;
    }

    private static bool TryGetSetMembers(FormulaXmlElement element, out List<FormulaXmlElement> members)
    {
        members = [];
        if (!IsFormulaApplication(element) || element.Children.Length == 0)
            return false;
        if (!TryParseSymbol(element.Children[0], element.Children.Length - 1, out var symbol))
            return false;
        if (!string.Equals(symbol.Dictionary, "set1", StringComparison.Ordinal) ||
            !string.Equals(symbol.Name, "set", StringComparison.Ordinal) ||
            !string.Equals(symbol.ContentDictionaryBase, OfficialContentDictionaryBase, StringComparison.Ordinal))
        {
            return false;
        }
        members = WithoutFirst(element.Children);
        return true;
    }

    private static List<FormulaXmlElement> CopyChildren(FormulaXmlElement[] children)
    {
        var list = new List<FormulaXmlElement>(children.Length);
        for (var index = 0; index < children.Length; index++)
            list.Add(children[index]);
        return list;
    }

    private static List<FormulaXmlElement> WithoutFirst(IReadOnlyList<FormulaXmlElement> elements)
    {
        var rest = new List<FormulaXmlElement>();
        for (var index = 1; index < elements.Count; index++)
            rest.Add(elements[index]);
        return rest;
    }

    // The first variable that stands for this node, or none.
    private static string? VariableName(VisibleExpressionState state, int node)
    {
        foreach (var pair in state.Variables)
            if (pair.Value == node)
                return pair.Key;
        return null;
    }

    private static bool HoldsOnlySeparators(FormulaXmlElement element)
    {
        foreach (var child in element.Children)
            if (!IsFormulaElement(child, "sep", MathMlNamespace) || child.Children.Length != 0)
                return false;
        return true;
    }

    private static int ParseRoot(
        MathBlockFormulaSymbol symbol,
        List<FormulaXmlElement> arguments,
        bool elementForm,
        VisibleExpressionState state,
        MathBlockFormulaFormat format,
        int depth)
    {
        FormulaXmlElement radicand;
        FormulaXmlElement? degree = null;
        if (elementForm)
        {
            var rest = arguments;
            if (arguments.Count > 0 && IsFormulaElement(arguments[0], "degree", MathMlNamespace))
            {
                RequireFormulaWhitespace(arguments[0]);
                if (arguments[0].Children.Length != MathBlockSampleSizes.Single)
                    throw new FormatException("The degree of a root has to hold one number.");
                degree = arguments[0].Children[0];
                rest = WithoutFirst(arguments);
            }
            if (rest.Count != MathBlockSampleSizes.Single)
                throw new FormatException($"The operator 'root' takes one value, not {rest.Count}.");
            radicand = rest[0];
        }
        else
        {
            if (arguments.Count != BinaryArity)
                throw new FormatException($"The symbol 'arith1:root' takes the value and the degree, not {arguments.Count} arguments.");
            radicand = arguments[0];
            degree = arguments[1];
        }
        if (degree is not null)
            RequireSquareRootDegree(degree);
        var input = ParseExpression(radicand, state, format, depth + 1);
        return ApplyFunction(state, symbol, "scalar.square-root", input);
    }

    private static void RequireSquareRootDegree(FormulaXmlElement degree)
    {
        if (!IsFormulaNumber(degree))
            throw new FormatException("The degree of a root has to be a number written in the formula; only the degree 2 (square root) is imported.");
        var value = ParseFormulaDouble(degree);
        if (value == MathBlockSampleSizes.Pair)
            return;
        if (value == MathBlockSampleSizes.Triangle)
        {
            throw new FormatException(
                "The cube root is not imported: for a negative value the standard's root (arith1:root, the principal root exp(ln(x)/n)) is complex, while the cube root operation gives the real root. Only the degree 2 (square root) is imported.");
        }
        throw new FormatException($"The root of degree {value.ToString("R", CultureInfo.InvariantCulture)} is not imported; only the degree 2 (square root) is.");
    }

    private static int ParseLogarithm(
        MathBlockFormulaSymbol symbol,
        List<FormulaXmlElement> arguments,
        bool elementForm,
        VisibleExpressionState state,
        MathBlockFormulaFormat format,
        int depth)
    {
        FormulaXmlElement? logBase = null;
        FormulaXmlElement value;
        if (elementForm)
        {
            var rest = arguments;
            if (arguments.Count > 0 && IsFormulaElement(arguments[0], "logbase", MathMlNamespace))
            {
                RequireFormulaWhitespace(arguments[0]);
                if (arguments[0].Children.Length != MathBlockSampleSizes.Single)
                    throw new FormatException("The base of a logarithm has to hold one number.");
                logBase = arguments[0].Children[0];
                rest = WithoutFirst(arguments);
            }
            if (rest.Count != MathBlockSampleSizes.Single)
                throw new FormatException($"The operator 'log' takes one value, not {rest.Count}.");
            value = rest[0];
        }
        else
        {
            if (arguments.Count != BinaryArity)
                throw new FormatException($"The symbol 'transc1:log' takes the base and the value, not {arguments.Count} arguments.");
            logBase = arguments[0];
            value = arguments[1];
        }
        var operationIdentifier = "scalar.common-logarithm";
        if (logBase is not null)
        {
            if (IsEulerNumber(logBase))
            {
                operationIdentifier = "scalar.natural-logarithm";
            }
            else
            {
                if (!IsFormulaNumber(logBase))
                    throw new FormatException("The base of a logarithm has to be a number written in the formula (10, 2) or e; no other base is imported.");
                var baseValue = ParseFormulaDouble(logBase);
                operationIdentifier = baseValue switch
                {
                    10f => "scalar.common-logarithm",
                    2f => "scalar.binary-logarithm",
                    _ => throw new FormatException($"The logarithm to base {baseValue.ToString("R", CultureInfo.InvariantCulture)} is not imported; only the bases 10, 2 and e are.")
                };
            }
        }
        var input = ParseExpression(value, state, format, depth + 1);
        return ApplyFunction(state, symbol, operationIdentifier, input);
    }

    private static bool IsEulerNumber(FormulaXmlElement element)
    {
        if (IsFormulaElement(element, "exponentiale", MathMlNamespace) && element.Children.Length == 0 && IsFormulaWhitespace(element.Text))
        {
            RequireOwnDefinition(element, new MathBlockFormulaSymbol(OfficialContentDictionaryBase, "nums1", "e"));
            return true;
        }
        if (!IsFormulaElement(element, "csymbol", MathMlNamespace) && !IsFormulaElement(element, "OMS", OpenMathNamespace))
            return false;
        return TryParseSymbol(element, 0, out var symbol) &&
            string.Equals(symbol.ContentDictionaryBase, OfficialContentDictionaryBase, StringComparison.Ordinal) &&
                string.Equals(symbol.Dictionary, "nums1", StringComparison.Ordinal) &&
                string.Equals(symbol.Name, "e", StringComparison.Ordinal);
    }

    private static int ApplyStandardOperation(
        VisibleExpressionState state,
        MathBlockFormulaSymbol symbol,
        MathBlockOperation operation,
        params int[] inputs)
    {
        // A symbol of the catalog's own dictionaries names exactly that operation; a standard one follows the types of its operands.
        if (!IsOfficialSymbol(symbol))
            return ApplyElement(state, symbol, operation.Identifier, operation.Version, inputs);
        return TryApplyToArrays(state, symbol, operation.Identifier, inputs, out var node)
            ? node
            : ApplyElement(state, symbol, operation.Identifier, operation.Version, Guard(state, symbol, operation.Identifier, inputs));
    }

    private static int ApplyFunction(VisibleExpressionState state, MathBlockFormulaSymbol symbol, string identifier, int input)
    {
        int[] inputs = [input];
        return TryApplyToArrays(state, symbol, identifier, inputs, out var node)
            ? node
            : ApplyElement(state, symbol, identifier, 1, Guard(state, symbol, identifier, inputs));
    }

    private static bool IsAssociativeFormulaOperation(
        MathBlockFormulaSymbol symbol,
        MathBlockOperation operation) => string.Equals(symbol.ContentDictionaryBase, OfficialContentDictionaryBase, StringComparison.Ordinal) &&
        (symbol.Dictionary, symbol.Name, operation.Identifier) is
            ("arith1", "plus", "scalar.add") or
            ("arith1", "times", "scalar.multiply") or
            ("logic1", "and", "boolean.and") or
            ("logic1", "or", "boolean.or") or
            ("logic1", "xor", "boolean.xor");

    // The symbol of an element that may be no symbol: the readers that only look for one form ask here.
    private static bool TryParseSymbol(FormulaXmlElement element, int applicationArity, out MathBlockFormulaSymbol symbol)
    {
        try
        {
            symbol = ParseFormulaSymbol(element, applicationArity, false);
            return true;
        }
        catch (FormatException)
        {
            symbol = default;
            return false;
        }
    }

    private static MathBlockFormulaSymbol ParseFormulaSymbol(
        FormulaXmlElement element,
        int applicationArity,
        bool allowPredefined)
    {
        if (IsFormulaElement(element, "OMS", OpenMathNamespace))
        {
            RequireNoFormulaChildrenOrText(element);
            var name = RequireFormulaAttribute(element, "name");
            var dictionary = GetFormulaAttribute(element, "cd") ?? throw new FormatException(
                    $"'{name}' is not an operation of the catalog, and the symbol has no cd. Accepted are the catalog's operations by name, such as statistics.pearson-correlation, and symbols with their cd, such as arith1.");
            return new MathBlockFormulaSymbol(
                FormulaDictionaryBase(element, dictionary),
                dictionary,
                name);
        }
        if (IsFormulaElement(element, "csymbol", MathMlNamespace))
        {
            if (element.Children.Length != 0)
                throw new FormatException("A Content MathML symbol is invalid.");
            var definitionUrl = GetFormulaAttribute(element, "definitionURL")?.Trim(XmlWhitespace);
            if (GetFormulaAttribute(element, "cd") is null && !string.IsNullOrEmpty(definitionUrl))
            {
                // MathML 3 section 4.2.3.2: without a cd, the definitionURL names the symbol; the text is only what is shown.
                if (!TryReadOpenMathSymbolUrl(definitionUrl, out var urlDictionary, out var urlName))
                {
                    throw new FormatException(
                        $"A Content MathML symbol has no cd attribute and its definitionURL '{definitionUrl}' does not name an OpenMath symbol; write cd=\"arith1\" with the symbol name, or a definitionURL such as {OfficialContentDictionaryBase}/arith1#plus.");
                }
                return new MathBlockFormulaSymbol(
                    FormulaDictionaryBase(element, urlDictionary),
                    urlDictionary,
                    urlName);
            }
            var dictionary = GetFormulaAttribute(element, "cd") ?? throw new FormatException(
                    $"'{element.Text.Trim()}' is not an operation of the catalog, and the symbol has no cd. Accepted are the catalog's operations by name, such as statistics.pearson-correlation, and symbols with their cd, such as arith1.");
            var name = element.Text.Trim();
            if (name.Length == 0)
                throw new FormatException("A Content MathML symbol name is empty.");
            return new MathBlockFormulaSymbol(
                FormulaDictionaryBase(element, dictionary),
                dictionary,
                name);
        }
        if (allowPredefined && string.Equals(element.NamespaceName, MathMlNamespace, StringComparison.Ordinal) &&
            element.Children.Length == 0 && IsFormulaWhitespace(element.Text) &&
            TryGetPredefinedSymbol(element.LocalName, applicationArity, out var symbol))
        {
            RequireOwnDefinition(element, symbol);
            return symbol;
        }
        throw new FormatException($"A formula application head is not supported: <{element.LocalName}>. It has to be an operator element or a csymbol (OpenMath: OMS).");
    }

    /// <summary>
    /// An operator element may carry a definitionURL that replaces its standard meaning. An absent or empty one, or one that names the
    /// element's own standard symbol, changes nothing; any other value is refused because the import would give a different meaning.
    /// </summary>
    private static void RequireOwnDefinition(FormulaXmlElement element, MathBlockFormulaSymbol symbol)
    {
        var url = GetFormulaAttribute(element, "definitionURL")?.Trim(XmlWhitespace);
        if (string.IsNullOrEmpty(url))
            return;
        if (NamesOwnDefinition(url, element.LocalName, symbol))
            return;
        throw new FormatException(
            $"The operator '{element.LocalName}' has definitionURL '{url}', which does not name its own standard meaning '{OfficialContentDictionaryBase}/{symbol.Dictionary}#{symbol.Name}'; an operator with another definition is not imported.");
    }

    private static bool NamesOwnDefinition(string url, string elementName, MathBlockFormulaSymbol symbol)
    {
        if (TryReadOpenMathSymbolUrl(url, out var dictionary, out var name))
        {
            return string.Equals(dictionary, symbol.Dictionary, StringComparison.Ordinal) &&
                (string.Equals(name, symbol.Name, StringComparison.Ordinal) ||
                 (string.Equals(elementName, "minus", StringComparison.Ordinal) &&
                  string.Equals(dictionary, "arith1", StringComparison.Ordinal) &&
                  (string.Equals(name, "minus", StringComparison.Ordinal) || string.Equals(name, "unary_minus", StringComparison.Ordinal))));
        }
        // MathML 2.0 names the default definition of every content element in its Appendix C (id "cedef.<element>").
        var hash = url.IndexOf('#', StringComparison.Ordinal);
        if (hash <= 0 || hash == url.Length - 1)
            return false;
        var location = url[..hash];
        var schemeEnd = location.IndexOf("://", StringComparison.Ordinal);
        if (schemeEnd <= 0)
            return false;
        var scheme = location[..schemeEnd];
        var rest = location[(schemeEnd + 3)..];
        var slash = rest.IndexOf('/', StringComparison.Ordinal);
        return (scheme.Equals("http", StringComparison.OrdinalIgnoreCase) || scheme.Equals("https", StringComparison.OrdinalIgnoreCase)) &&
            slash > 0 &&
            rest[..slash].Equals("www.w3.org", StringComparison.OrdinalIgnoreCase) &&
            rest[(slash + 1)..].StartsWith("TR/", StringComparison.Ordinal) &&
            rest.EndsWith("/appendixc.html", StringComparison.Ordinal) &&
            string.Equals(url[(hash + 1)..], "cedef." + elementName, StringComparison.Ordinal);
    }

    /// <summary>
    /// Reads a definitionURL that names an OpenMath symbol: the content dictionary URL of the OpenMath site (http or https, with or without
    /// www and the file extension) or, as MathML 3 section 4.2.3.2 resolves it against the default cdbase, the relative form cd#symbol.
    /// </summary>
    private static bool TryReadOpenMathSymbolUrl(string url, out string dictionary, out string name)
    {
        dictionary = string.Empty;
        name = string.Empty;
        var hash = url.IndexOf('#', StringComparison.Ordinal);
        if (hash <= 0 || hash == url.Length - 1)
            return false;
        var location = url[..hash];
        name = url[(hash + 1)..];
        var schemeEnd = location.IndexOf("://", StringComparison.Ordinal);
        string path;
        if (schemeEnd < 0)
        {
            path = location.StartsWith("./", StringComparison.Ordinal) ? location[2..] : location;
            if (path.StartsWith("cd/", StringComparison.Ordinal))
                path = path[3..];
        }
        else
        {
            var scheme = location[..schemeEnd];
            if (!scheme.Equals("http", StringComparison.OrdinalIgnoreCase) && !scheme.Equals("https", StringComparison.OrdinalIgnoreCase))
                return false;
            var rest = location[(schemeEnd + 3)..];
            var slash = rest.IndexOf('/', StringComparison.Ordinal);
            if (slash <= 0)
                return false;
            var host = rest[..slash];
            if (!host.Equals("www.openmath.org", StringComparison.OrdinalIgnoreCase) &&
                !host.Equals("openmath.org", StringComparison.OrdinalIgnoreCase))
            {
                return false;
            }
            path = rest[(slash + 1)..];
            if (!path.StartsWith("cd/", StringComparison.Ordinal))
                return false;
            path = path[3..];
        }
        foreach (var extension in new[] { ".ocd", ".xhtml", ".html", ".omcd" })
        {
            if (path.EndsWith(extension, StringComparison.Ordinal))
            {
                path = path[..^extension.Length];
                break;
            }
        }
        if (path.Length == 0 || path.Contains('/', StringComparison.Ordinal) || path.Contains(':', StringComparison.Ordinal) || path.Contains(' ', StringComparison.Ordinal))
            return false;
        dictionary = path;
        return true;
    }

    private static string FormulaDictionaryBase(
        FormulaXmlElement element,
        string dictionary)
    {
        if (element.ContentDictionaryBase is not null)
            return element.ContentDictionaryBase;

        var profiles = Profiles;
        if (element.ContentDictionaryGroup is not null)
        {
            for (var index = 0; index < profiles.Count; index++)
            {
                var profile = profiles[index];
                if (!string.Equals(element.ContentDictionaryGroup, profile.ContentDictionaryGroup, StringComparison.Ordinal))
                    continue;
                return profile.IsMathBlocksDictionary(dictionary)
                    ? profile.ContentDictionaryBase
                    : OfficialContentDictionaryBase;
            }
            return string.Empty;
        }

        for (var index = 0; index < profiles.Count; index++)
        {
            if (profiles[index].IsMathBlocksDictionary(dictionary))
                return string.Empty;
        }
        return OfficialContentDictionaryBase;
    }

    private static bool IsFormulaValueSymbol(MathBlockFormulaSymbol symbol)
    {
        var profiles = Profiles;
        for (var index = 0; index < profiles.Count; index++)
        {
            if (string.Equals(symbol.Dictionary, profiles[index].FormulaValueDictionary, StringComparison.Ordinal) &&
                string.Equals(symbol.ContentDictionaryBase, profiles[index].ContentDictionaryBase, StringComparison.Ordinal))
            {
                return true;
            }
        }
        return false;
    }

    private static bool TryGetAnyProfileOperation(
        MathBlockFormulaSymbol symbol,
        out MathBlockOperation? operation)
    {
        var profiles = Profiles;
        for (var index = 0; index < profiles.Count; index++)
        {
            if (profiles[index].TryGetOperation(symbol, out operation))
                return true;
        }
        operation = null;
        return false;
    }

    private static bool TryGetPredefinedSymbol(
        string localName,
        int arity,
        out MathBlockFormulaSymbol symbol)
    {
        var pair = localName switch
        {
            "abs" => ("arith1", "abs"),
            "and" => ("logic1", "and"),
            "arccos" => ("transc1", "arccos"),
            "arcsin" => ("transc1", "arcsin"),
            "arctan" => ("transc1", "arctan"),
            "arccosh" => ("transc1", "arccosh"),
            "arcsinh" => ("transc1", "arcsinh"),
            "arctanh" => ("transc1", "arctanh"),
            "arg" => ("complex1", "argument"),
            "ceiling" => ("rounding1", "ceiling"),
            "conjugate" => ("complex1", "conjugate"),
            "cos" => ("transc1", "cos"),
            "cosh" => ("transc1", "cosh"),
            "divide" => ("arith1", "divide"),
            "eq" => ("relation1", "eq"),
            "exp" => ("transc1", "exp"),
            "floor" => ("rounding1", "floor"),
            "geq" => ("relation1", "geq"),
            "gt" => ("relation1", "gt"),
            "leq" => ("relation1", "leq"),
            "ln" => ("transc1", "ln"),
            "log" => ("transc1", "log"),
            "max" => ("minmax1", "max"),
            "min" => ("minmax1", "min"),
            "rem" => ("integer1", "remainder"),
            "root" => ("arith1", "root"),
            "factorial" => ("integer1", "factorial"),
            "lt" => ("relation1", "lt"),
            "minus" when arity == UnaryArity => ("arith1", "unary_minus"),
            "minus" when arity == BinaryArity => ("arith1", "minus"),
            "neq" => ("relation1", "neq"),
            "not" => ("logic1", "not"),
            "or" => ("logic1", "or"),
            "plus" => ("arith1", "plus"),
            "power" => ("arith1", "power"),
            "sin" => ("transc1", "sin"),
            "sinh" => ("transc1", "sinh"),
            "tan" => ("transc1", "tan"),
            "tanh" => ("transc1", "tanh"),
            "times" => ("arith1", "times"),
            "xor" => ("logic1", "xor"),
            "real" => ("complex1", "real"),
            "imaginary" => ("complex1", "imaginary"),
            "mean" => ("s_data1", "mean"),
            "median" => ("s_data1", "median"),
            "sdev" => ("s_data1", "sdev"),
            "variance" => ("s_data1", "variance"),
            "moment" => ("s_data1", "moment"),
            "determinant" => ("linalg1", "determinant"),
            "transpose" => ("linalg1", "transpose"),
            "scalarproduct" => ("linalg1", "scalarproduct"),
            "outerproduct" => ("linalg1", "outerproduct"),
            "selector" => ("linalg1", "selector"),
            _ => default
        };
        if (pair == default)
        {
            symbol = default;
            return false;
        }
        symbol = new MathBlockFormulaSymbol(
            OfficialContentDictionaryBase,
            pair.Item1,
            pair.Item2);
        return true;
    }

    private static MathBlockValue ParseStructuredFormulaValue(
        FormulaXmlElement application,
        string name)
    {
        var children = application.Children;
        try
        {
            return name switch
            {
                "vector" => ParseFormulaVector(children),
                "matrix" => ParseFormulaMatrix(children),
                "complex" => MathBlockValue.Complex(ParseFormulaComplex(application)),
                "complex-vector" => ParseFormulaComplexVector(children),
                "complex-matrix" => ParseFormulaComplexMatrix(children),
                "point-set" => ParseFormulaPointSet(children),
                "graph" => ParseFormulaGraph(children),
                "run-set" => ParseFormulaRunSet(children),
                "boolean-vector" => ParseFormulaBooleanVector(children),
                _ => throw new FormatException(
                    $"Formula value symbol '{name}' is not supported.")
            };
        }
        catch (FormatException)
        {
            throw;
        }
        catch (Exception exception) when (
            exception is ArgumentException or InvalidDataException or ArithmeticException)
        {
            throw new FormatException("A structured formula constant is invalid.", exception);
        }
    }

    private static MathBlockValue ParseFormulaVector(FormulaXmlElement[] children)
    {
        var values = new float[children.Length - 1];
        for (var index = 0; index < values.Length; index++)
            values[index] = ParseFormulaDouble(children[index + 1]);
        return MathBlockValue.Vector(values);
    }

    private static MathBlockValue ParseFormulaMatrix(FormulaXmlElement[] children)
    {
        if (children.Length < MatrixHeadCount)
            throw new FormatException("A formula matrix is invalid.");
        var rows = ParseFormulaInteger(children[1]);
        var columns = ParseFormulaInteger(children[2]);
        if (rows <= 0 || columns <= 0 || rows > int.MaxValue / columns ||
            children.Length - 3 != rows * columns)
        {
            throw new FormatException("A formula matrix shape is invalid.");
        }
        var values = new float[rows * columns];
        for (var index = 0; index < values.Length; index++)
            values[index] = ParseFormulaDouble(children[index + 3]);
        return MathBlockValue.Matrix(new MathBlockMatrix(rows, columns, values));
    }

    private static MathBlockComplexValue ParseFormulaComplex(FormulaXmlElement element)
    {
        var children = element.Children;
        if (!IsFormulaApplication(element) || children.Length != ComplexChildren.Length)
            throw new FormatException("A formula complex value is invalid.");
        RequireFormulaWhitespace(element);
        var symbol = ParseFormulaSymbol(children[0], children.Length - 1, false);
        if (!IsFormulaValueSymbol(symbol) ||
!string.Equals(symbol.Name, "complex", StringComparison.Ordinal))
        {
            throw new FormatException("A formula complex value is invalid.");
        }
        return new MathBlockComplexValue(
            ParseFormulaDouble(children[1]),
            ParseFormulaDouble(children[2]));
    }

    private static MathBlockValue ParseFormulaComplexVector(FormulaXmlElement[] children)
    {
        var values = new MathBlockComplexValue[children.Length - 1];
        for (var index = 0; index < values.Length; index++)
            values[index] = ParseFormulaComplex(children[index + 1]);
        return MathBlockValue.ComplexVector(values);
    }

    private static MathBlockValue ParseFormulaComplexMatrix(FormulaXmlElement[] children)
    {
        if (children.Length < MatrixHeadCount)
            throw new FormatException("A formula complex matrix is invalid.");
        var rows = ParseFormulaInteger(children[1]);
        var columns = ParseFormulaInteger(children[2]);
        if (rows <= 0 || columns <= 0 || rows > int.MaxValue / columns ||
            children.Length - 3 != rows * columns)
        {
            throw new FormatException("A formula complex matrix shape is invalid.");
        }
        var values = new MathBlockComplexValue[rows * columns];
        for (var index = 0; index < values.Length; index++)
            values[index] = ParseFormulaComplex(children[index + 3]);
        return MathBlockValue.ComplexMatrix(new MathBlockComplexMatrix(rows, columns, values));
    }

    private static MathBlockValue ParseFormulaPointSet(FormulaXmlElement[] children)
    {
        var values = new MathBlockPoint[children.Length - 1];
        for (var index = 0; index < values.Length; index++)
        {
            var point = children[index + 1];
            if (!IsFormulaApplication(point) || point.Children.Length != PointChildren.Length)
                throw new FormatException("A formula point is invalid.");
            RequireFormulaWhitespace(point);
            var symbol = ParseFormulaSymbol(point.Children[0], point.Children.Length - 1, false);
            if (!IsFormulaValueSymbol(symbol) || !string.Equals(symbol.Name, "point", StringComparison.Ordinal))
            {
                throw new FormatException("A formula point is invalid.");
            }
            values[index] = new MathBlockPoint(
                ParseFormulaDouble(point.Children[1]),
                ParseFormulaDouble(point.Children[2]));
        }
        return MathBlockValue.PointSet(new MathBlockPointSet(values));
    }

    private static MathBlockValue ParseFormulaGraph(FormulaXmlElement[] children)
    {
        if (children.Length < GraphHeadCount)
            throw new FormatException("A formula graph is invalid.");
        var vertexCount = ParseFormulaInteger(children[1]);
        var edges = new MathBlockGraphEdge[children.Length - 2];
        for (var index = 0; index < edges.Length; index++)
        {
            var edge = children[index + 2];
            if (!IsFormulaApplication(edge) || edge.Children.Length != EdgeChildren.Length)
                throw new FormatException("A formula graph edge is invalid.");
            RequireFormulaWhitespace(edge);
            var symbol = ParseFormulaSymbol(edge.Children[0], edge.Children.Length - 1, false);
            if (!IsFormulaValueSymbol(symbol) || !string.Equals(symbol.Name, "edge", StringComparison.Ordinal))
            {
                throw new FormatException("A formula graph edge is invalid.");
            }
            edges[index] = new MathBlockGraphEdge(
                ParseFormulaInteger(edge.Children[1]),
                ParseFormulaInteger(edge.Children[2]),
                ParseFormulaDouble(edge.Children[3]));
        }
        return MathBlockValue.Graph(new MathBlockGraph(vertexCount, edges));
    }

    private static MathBlockValue ParseFormulaRunSet(FormulaXmlElement[] children)
    {
        var values = new MathBlockRun[children.Length - 1];
        for (var index = 0; index < values.Length; index++)
        {
            var run = children[index + 1];
            if (!IsFormulaApplication(run) || run.Children.Length != RunChildren.Length)
                throw new FormatException("A formula run is invalid.");
            RequireFormulaWhitespace(run);
            var symbol = ParseFormulaSymbol(run.Children[0], run.Children.Length - 1, false);
            if (!IsFormulaValueSymbol(symbol) || !string.Equals(symbol.Name, "run", StringComparison.Ordinal))
            {
                throw new FormatException("A formula run is invalid.");
            }
            values[index] = new MathBlockRun(
                ParseFormulaInteger(run.Children[1]),
                ParseFormulaInteger(run.Children[2]),
                ParseFormulaDouble(run.Children[3]));
        }
        return MathBlockValue.RunSet(new MathBlockRunSet(values));
    }

    private static MathBlockValue ParseFormulaBooleanVector(FormulaXmlElement[] children)
    {
        var values = new bool[children.Length - 1];
        for (var index = 0; index < values.Length; index++)
        {
            if (!TryParseFormulaBoolean(children[index + 1], out values[index]))
                throw new FormatException("A formula Boolean vector is invalid.");
        }
        return MathBlockValue.BooleanVector(values);
    }

    /// <summary>
    /// The constants pi, e, the Euler constant and the imaginary unit: the element, the nums1 symbol as a csymbol or an OpenMath symbol.
    /// A real constant is its exact value rounded once to a 32-bit float.
    /// </summary>
    private static bool TryParseFormulaNumberConstant(FormulaXmlElement element, out MathBlockValue value)
    {
        value = default;
        string name;
        if (string.Equals(element.NamespaceName, MathMlNamespace, StringComparison.Ordinal) &&
            element.Children.Length == 0 && IsFormulaWhitespace(element.Text) &&
            (string.Equals(element.LocalName, "pi", StringComparison.Ordinal) ||
             string.Equals(element.LocalName, "exponentiale", StringComparison.Ordinal) ||
             string.Equals(element.LocalName, "eulergamma", StringComparison.Ordinal) ||
             string.Equals(element.LocalName, "imaginaryi", StringComparison.Ordinal)))
        {
            name = element.LocalName switch
            {
                "pi" => "pi",
                "exponentiale" => "e",
                "eulergamma" => "gamma",
                _ => "i"
            };
            RequireOwnDefinition(element, new MathBlockFormulaSymbol(OfficialContentDictionaryBase, "nums1", name));
        }
        else if (IsFormulaElement(element, "csymbol", MathMlNamespace) || IsFormulaElement(element, "OMS", OpenMathNamespace))
        {
            if (!TryParseSymbol(element, 0, out var symbol))
                return false;
            if (!string.Equals(symbol.ContentDictionaryBase, OfficialContentDictionaryBase, StringComparison.Ordinal) ||
                !string.Equals(symbol.Dictionary, "nums1", StringComparison.Ordinal))
            {
                return false;
            }
            name = symbol.Name;
        }
        else
        {
            return false;
        }
        switch (name)
        {
            case "pi":
                value = MathBlockValue.Scalar(MathF.PI);
                return true;
            case "e":
                value = MathBlockValue.Scalar(MathF.E);
                return true;
            case "gamma":
                value = MathBlockValue.Scalar(EulerGamma);
                return true;
            case "i":
                value = MathBlockValue.Complex(new MathBlockComplexValue(0f, 1f));
                return true;
            default:
                return false;
        }
    }

    private static bool TryParseFormulaBoolean(
        FormulaXmlElement element,
        out bool value)
    {
        value = false;
        if (string.Equals(element.NamespaceName, MathMlNamespace, StringComparison.Ordinal) &&
            element.Children.Length == 0 && IsFormulaWhitespace(element.Text) &&
            (string.Equals(element.LocalName, "true", StringComparison.Ordinal) || string.Equals(element.LocalName, "false", StringComparison.Ordinal)))
        {
            value = string.Equals(element.LocalName, "true", StringComparison.Ordinal);
            return true;
        }
        if (!TryParseSymbol(element, 0, out var symbol))
            return false;
        if ((string.Equals(symbol.Dictionary, "logic1", StringComparison.Ordinal) &&
string.Equals(symbol.ContentDictionaryBase, OfficialContentDictionaryBase, StringComparison.Ordinal)) ||
            IsFormulaValueSymbol(symbol))
        {
            if (string.Equals(symbol.Name, "true", StringComparison.Ordinal))
            {
                value = true;
                return true;
            }
            if (string.Equals(symbol.Name, "false", StringComparison.Ordinal))
                return true;
        }
        return false;
    }

    private static bool IsFormulaNumber(FormulaXmlElement element) =>
        IsFormulaElement(element, "OMF", OpenMathNamespace) ||
        IsFormulaElement(element, "OMI", OpenMathNamespace) ||
        IsFormulaElement(element, "cn", MathMlNamespace);

    private static float ParseFormulaDouble(FormulaXmlElement element)
    {
        if (element.Children.Length != 0 &&
            !(IsFormulaElement(element, "cn", MathMlNamespace) &&
              HoldsOnlySeparators(element)))
        {
            throw new FormatException("A formula number is invalid.");
        }
        if (IsFormulaElement(element, "OMF", OpenMathNamespace))
        {
            RequireNoFormulaChildrenOrText(element);
            var hexadecimal = GetFormulaAttribute(element, "hex");
            var decimalValue = GetFormulaAttribute(element, "dec");
            if ((hexadecimal is null) == (decimalValue is null))
                throw new FormatException("An OpenMath formula float is invalid.");
            if (hexadecimal is not null)
                return ParseFormulaHexDouble(hexadecimal);
            if (!float.TryParse(
                    decimalValue,
                    NumberStyles.Float,
                    CultureInfo.InvariantCulture,
                    out var openMathValue) ||
                !float.IsFinite(openMathValue))
            {
                throw new FormatException("An OpenMath formula float is invalid.");
            }
            return openMathValue;
        }
        var text = element.Text.Trim();
        if (IsFormulaElement(element, "OMI", OpenMathNamespace))
            return ParseOpenMathInteger(element.Text);
        if (!IsFormulaElement(element, "cn", MathMlNamespace))
            throw new FormatException("A formula number is invalid.");
        var type = GetFormulaAttribute(element, "type") ?? "real";
        var baseText = GetFormulaAttribute(element, "base");
        var isENotation = string.Equals(type, "e-notation", StringComparison.Ordinal);
        var isRational = string.Equals(type, "rational", StringComparison.Ordinal);
        if (element.Children.Length != 0 && !isENotation && !isRational)
        {
            throw new FormatException(
                $"The separator <sep/> is used only by e-notation and rational numbers, not by the type '{type}' (text '{string.Join("<sep/>", element.TextParts)}').");
        }
        if (baseText is not null)
        {
            var radix = ParseFormulaRadix(baseText, text);
            if (radix != DecimalRadix)
            {
                if (type is not ("integer" or "real"))
                {
                    throw new FormatException(
                        $"A Content MathML number of type '{type}' cannot have base '{baseText}': only integer and real numbers are read in another base (text '{text}').");
                }
                return ParseFormulaRadixNumber(text, radix, string.Equals(type, "real", StringComparison.Ordinal), baseText);
            }
        }
        if (isENotation)
            return ParseENotation(element.TextParts, element.Children.Length);
        if (isRational)
            return ParseRational(element.TextParts, element.Children.Length);
        if (string.Equals(type, "hexdouble", StringComparison.Ordinal))
            return ParseFormulaHexDouble(text);
        if (string.Equals(type, "integer", StringComparison.Ordinal))
            return ParseFormulaArbitraryInteger(text, "A Content MathML integer is invalid.");
        if (type is not ("real" or "double") ||
            !float.TryParse(text, NumberStyles.Float, CultureInfo.InvariantCulture, out var value) ||
            !float.IsFinite(value))
        {
            throw new FormatException("A Content MathML number is invalid.");
        }
        return value;
    }

    private static int ParseFormulaRadix(string baseText, string numberText)
    {
        var trimmed = baseText.Trim(XmlWhitespace);
        if (trimmed.Length == 0 ||
            !int.TryParse(trimmed, NumberStyles.None, CultureInfo.InvariantCulture, out var radix) ||
            radix < SmallestRadix || radix > LargestRadix)
        {
            throw new FormatException(
                $"The Content MathML base '{baseText}' is not an integer from {SmallestRadix} to {LargestRadix} (number text '{numberText}'); digits above base {LargestRadix} are application specific and not supported.");
        }
        return radix;
    }

    private static int RadixDigit(char character, int radix)
    {
        var digit = char.IsAsciiDigit(character)
            ? character - '0'
            : char.IsAsciiLetterLower(character)
                ? character - 'a' + DecimalRadix
                : char.IsAsciiLetterUpper(character)
                    ? character - 'A' + DecimalRadix
                    : -1;
        return digit >= 0 && digit < radix ? digit : -1;
    }

    private static bool TryReadRadixDigits(
        string text,
        int radix,
        bool allowFraction,
        out bool negative,
        out List<int> digits,
        out int fractionDigits)
    {
        negative = false;
        digits = new List<int>(text.Length);
        fractionDigits = 0;
        var position = 0;
        if (text.Length > 0 && text[0] is '+' or '-')
        {
            negative = text[0] == '-';
            position = 1;
        }
        var seenPoint = false;
        for (; position < text.Length; position++)
        {
            var character = text[position];
            if (character == '.' && allowFraction && !seenPoint)
            {
                seenPoint = true;
                continue;
            }
            var digit = RadixDigit(character, radix);
            if (digit < 0)
                return false;
            digits.Add(digit);
            if (seenPoint)
                fractionDigits++;
        }
        return digits.Count > 0;
    }

    /// <summary>Reads an integer or real number written in the given base and rounds the exact value once to a 32-bit float, ties to even.</summary>
    private static float ParseFormulaRadixNumber(string text, int radix, bool allowFraction, string baseText)
    {
        if (!TryReadRadixDigits(text, radix, allowFraction, out var negative, out var digits, out var fractionDigits))
        {
            throw new FormatException(
                $"A Content MathML number is invalid: text '{text}' is not a {(allowFraction ? "real" : "integer")} number in base {radix} (base attribute '{baseText}').");
        }
        return RoundDigits(digits, fractionDigits, radix, negative, allowFraction, text, baseText);
    }

    private static float RoundDigits(
        List<int> digits,
        long fractionDigits,
        int radix,
        bool negative,
        bool keepNegativeZero,
        string text,
        string baseText)
    {
        var start = 0;
        while (start < digits.Count && digits[start] == 0)
            start++;
        if (start == digits.Count)
            return negative && keepNegativeZero ? -0f : 0f;
        var bits = RoundRadixValue(digits, start, digits.Count - start, fractionDigits, radix, text, baseText);
        return BitConverter.Int32BitsToSingle(negative ? bits | int.MinValue : bits);
    }

    private static float ParseENotation(string[] parts, int separators)
    {
        var shown = string.Join("<sep/>", parts);
        if (separators != MathBlockSampleSizes.Single)
        {
            throw new FormatException(
                $"An e-notation number needs one <sep/> between its significand and its exponent (text '{shown}').");
        }
        var significand = parts[0].Trim();
        var exponentText = parts[1].Trim();
        if (!TryReadRadixDigits(significand, DecimalRadix, true, out var negative, out var digits, out var fractionDigits))
        {
            throw new FormatException(
                $"An e-notation number is invalid: the significand '{significand}' is not a real number (text '{shown}').");
        }
        if (!TryReadRadixDigits(exponentText, DecimalRadix, false, out var exponentNegative, out var exponentDigits, out _))
        {
            throw new FormatException(
                $"An e-notation number is invalid: the exponent '{exponentText}' is not an integer (text '{shown}').");
        }
        var magnitude = 0L;
        for (var index = 0; index < exponentDigits.Count && magnitude < ExponentClamp; index++)
        {
            var next = (magnitude * DecimalRadix) + exponentDigits[index];
            magnitude = next < ExponentClamp ? next : ExponentClamp;
        }
        var clamped = exponentNegative ? -magnitude : magnitude;
        return RoundDigits(digits, fractionDigits - clamped, DecimalRadix, negative, true, shown, DecimalRadix.ToString(CultureInfo.InvariantCulture));
    }

    private static float ParseRational(string[] parts, int separators)
    {
        var shown = string.Join("<sep/>", parts);
        if (separators != MathBlockSampleSizes.Single)
        {
            throw new FormatException(
                $"A rational number needs two parts separated by one <sep/> (text '{shown}').");
        }
        var numeratorText = parts[0].Trim();
        var denominatorText = parts[1].Trim();
        if (!TryReadRadixDigits(numeratorText, DecimalRadix, false, out var numeratorNegative, out var numerator, out _))
        {
            throw new FormatException(
                $"A rational number is invalid: the numerator '{numeratorText}' is not an integer (text '{shown}').");
        }
        if (!TryReadRadixDigits(denominatorText, DecimalRadix, false, out var denominatorNegative, out var denominator, out _))
        {
            throw new FormatException(
                $"A rational number is invalid: the denominator '{denominatorText}' is not an integer (text '{shown}').");
        }
        var numeratorStart = FirstSignificantDigit(numerator);
        var denominatorStart = FirstSignificantDigit(denominator);
        if (denominatorStart == denominator.Count)
            throw new FormatException($"A rational number is invalid: the denominator is zero (text '{shown}').");
        if (numeratorStart == numerator.Count)
            return 0f;
        var bits = RequireFiniteSingle(
            RoundQuotient(numerator, numeratorStart, denominator, denominatorStart), shown, DecimalRadix.ToString(CultureInfo.InvariantCulture));
        return BitConverter.Int32BitsToSingle(numeratorNegative != denominatorNegative ? bits | int.MinValue : bits);
    }

    private static int FirstSignificantDigit(List<int> digits)
    {
        var start = 0;
        while (start < digits.Count && digits[start] == 0)
            start++;
        return start;
    }

    /// <summary>
    /// Rounds the quotient of two positive decimal integers. Their leading digits give a lower and an upper bound; when these round
    /// to different floats, the exact quotient is compared with the half-way point between them.
    /// </summary>
    private static int RoundQuotient(List<int> numerator, int numeratorStart, List<int> denominator, int denominatorStart)
    {
        var numeratorLength = numerator.Count - numeratorStart;
        var denominatorLength = denominator.Count - denominatorStart;
        var numeratorCount = Math.Min(numeratorLength, FirstRoundingDigits);
        var denominatorCount = Math.Min(denominatorLength, FirstRoundingDigits);
        var numeratorHead = new Natural();
        for (var index = 0; index < numeratorCount; index++)
            numeratorHead.MultiplyAdd((uint)DecimalRadix, (uint)numerator[numeratorStart + index]);
        var denominatorHead = new Natural();
        for (var index = 0; index < denominatorCount; index++)
            denominatorHead.MultiplyAdd((uint)DecimalRadix, (uint)denominator[denominatorStart + index]);
        var scale = (long)(numeratorLength - numeratorCount) - (denominatorLength - denominatorCount);
        // A head lies from 2^(length - 1) up to but below 2^length, so their ratio lies within one power of two of this.
        var headRatio = numeratorHead.BitLength - denominatorHead.BitLength;
        var scaleLog2 = scale * MathBlockScalar.BinaryLogarithm(DecimalRadix);
        if (headRatio - 1 + scaleLog2 > CertainOverflowLog2)
            return SingleInfinityBits;
        if (headRatio + 1 + scaleLog2 < CertainUnderflowLog2)
            return 0;
        var numeratorAbove = numeratorHead.Copy();
        if (numeratorLength > numeratorCount)
            numeratorAbove.MultiplyAdd(1, 1);
        var denominatorAbove = denominatorHead.Copy();
        if (denominatorLength > denominatorCount)
            denominatorAbove.MultiplyAdd(1, 1);
        if (scale > 0)
        {
            numeratorHead.MultiplyByPower(DecimalRadix, (int)scale);
            numeratorAbove.MultiplyByPower(DecimalRadix, (int)scale);
        }
        else
        {
            denominatorHead.MultiplyByPower(DecimalRadix, (int)-scale);
            denominatorAbove.MultiplyByPower(DecimalRadix, (int)-scale);
        }
        var low = RoundRatio(numeratorHead, denominatorAbove);
        var high = RoundRatio(numeratorAbove, denominatorHead);
        if (low == high)
            return low;
        var sign = CompareQuotientWithHalfway(numerator, numeratorStart, denominator, denominatorStart, low);
        if (sign != 0)
            return sign > 0 ? low + 1 : low;
        return (low & 1) == 0 ? low : low + 1;
    }

    /// <summary>
    /// Gets the sign of numerator / denominator minus the half-way point above the float <paramref name="low"/>. The difference of the
    /// cross products is built from the leading digits on and is decided as soon as the digits still unread cannot change its sign,
    /// so it stays bounded.
    /// </summary>
    private static int CompareQuotientWithHalfway(
        List<int> numerator,
        int numeratorStart,
        List<int> denominator,
        int denominatorStart,
        int low)
    {
        var (halfway, unit) = HalfwayAbove(low);
        var length = Math.Max(numerator.Count - numeratorStart, denominator.Count - denominatorStart);
        var numeratorOffset = numerator.Count - length;
        var denominatorOffset = denominator.Count - length;
        // The difference so far is its magnitude and its sign; the other number holds what is taken from it or given to it.
        var magnitude = new Natural();
        var other = new Natural();
        var negative = false;
        for (var index = 0; index < length; index++)
        {
            // The shorter number has leading zeros here.
            var above = numeratorOffset + index >= numeratorStart ? numerator[numeratorOffset + index] : 0;
            var below = denominatorOffset + index >= denominatorStart ? denominator[denominatorOffset + index] : 0;
            magnitude.MultiplyAdd((uint)DecimalRadix, 0);
            other.Clear();
            // difference * radix + above * unit - below * halfway, as one gain and one loss
            magnitude.AddMultiple(negative ? halfway : unit, (uint)(negative ? below : above));
            other.AddMultiple(negative ? unit : halfway, (uint)(negative ? above : below));
            if (magnitude.Compare(other) >= 0)
            {
                _ = magnitude.TrySubtract(other, 1);
            }
            else
            {
                _ = other.TrySubtract(magnitude, 1);
                (magnitude, other) = (other, magnitude);
                negative = !negative;
            }
            if (magnitude.IsZero)
                negative = false;
            else if (!negative && magnitude.Compare(halfway) >= 0)
                return 1;
            else if (negative && magnitude.Compare(unit) >= 0)
                return -1;
        }
        if (magnitude.IsZero)
            return 0;
        return negative ? -1 : 1;
    }

    /// <summary>Gets the half-way point between the float <paramref name="low"/> and the next one as a fraction.</summary>
    private static (Natural Numerator, Natural Denominator) HalfwayAbove(int low)
    {
        var field = low >> MathBlockBits32.ExponentShift;
        var mantissa = field == 0 ? low : (low & (int)MathBlockBits32.MantissaMask) | (int)MathBlockBits32.ImplicitBit;
        // The half-way point is (2 * mantissa + 1) * 2^exponent.
        var exponent = Math.Max(field, MathBlockBits32.SmallestNormalField) - (MathBlockBits32.Bias + MathBlockBits32.ExponentShift + 1);
        var numerator = new Natural();
        numerator.MultiplyAdd(0, (uint)((2 * mantissa) + 1));
        var denominator = new Natural();
        denominator.MultiplyAdd(0, 1);
        if (exponent >= 0)
            numerator.ShiftLeft(exponent);
        else
            denominator.ShiftLeft(-exponent);
        return (numerator, denominator);
    }

    /// <summary>
    /// Reads an OpenMath integer as the OpenMath schema writes it: an optional minus sign, then decimal digits or x and hexadecimal digits
    /// (0-9, A-F), with XML white space allowed between the digits. Around the integer any white space is
    /// trimmed. The exact value is rounded once to a 32-bit float.
    /// </summary>
    private static float ParseOpenMathInteger(string content)
    {
        var text = content.Trim();
        var failure = $"An OpenMath formula integer is invalid: '{text}' is not a decimal integer or x followed by hexadecimal digits 0-9 and A-F.";
        var position = 0;
        var negative = false;
        if (text.Length > 0 && text[0] is '-' or '+')
        {
            negative = text[0] == '-';
            position = 1;
        }
        var hexadecimal = position < text.Length && text[position] == 'x';
        if (hexadecimal)
            position++;
        var digits = new List<int>(text.Length);
        for (; position < text.Length; position++)
        {
            var character = text[position];
            if (XmlWhitespace.AsSpan().Contains(character))
                continue;
            var digit = char.IsAsciiDigit(character)
                ? character - '0'
                : hexadecimal && char.IsAsciiHexDigitUpper(character)
                    ? character - 'A' + DecimalRadix
                    : -1;
            if (digit < 0)
                throw new FormatException(failure);
            digits.Add(digit);
        }
        if (digits.Count == 0)
            throw new FormatException(failure);
        try
        {
            var radix = hexadecimal ? HexadecimalRadix : DecimalRadix;
            return RoundDigits(digits, 0, radix, negative, false, text, radix.ToString(CultureInfo.InvariantCulture));
        }
        catch (FormatException exception)
        {
            throw new FormatException($"An OpenMath formula integer is invalid: {exception.Message}", exception);
        }
    }

    private static int RoundRadixValue(
        List<int> digits,
        int start,
        int significant,
        long fractionDigits,
        int radix,
        string text,
        string baseText)
    {
        // fractionDigits holds an e-notation exponent too, so it and the scale are longs; past the two cut-offs both fit an int.
        // The value is M * radix^(-fractionDigits), M being the significant digits. Rounding is monotonic, so when the lower and the
        // upper bound given by the leading digits round to the same float, every longer text rounds to it too; otherwise the text
        // is compared with the half-way point between the two floats.
        var log2Radix = MathBlockScalar.BinaryLogarithm(radix);
        var count = Math.Min(significant, FirstRoundingDigits);
        var tail = significant - count;
        var head = new Natural();
        for (var index = 0; index < count; index++)
            head.MultiplyAdd((uint)radix, (uint)digits[start + index]);
        var scale = tail - fractionDigits;
        // The head lies from 2^(length - 1) up to but below 2^length, and the head plus one is at most 2^length.
        var headLength = head.BitLength;
        var lowEstimate = headLength - 1 + (scale * log2Radix);
        var highEstimate = headLength + (scale * log2Radix);
        if (lowEstimate > CertainOverflowLog2)
        {
            throw new FormatException(
                $"A number is invalid: text '{text}' in base {baseText} is too large for a 32-bit float.");
        }
        if (highEstimate < CertainUnderflowLog2)
            return 0;
        var denominator = new Natural();
        denominator.MultiplyAdd(0, 1);
        if (tail == 0)
        {
            if (fractionDigits >= 0)
                denominator.MultiplyByPower(radix, (int)fractionDigits);
            else
                head.MultiplyByPower(radix, (int)-fractionDigits);
            return RequireFiniteSingle(RoundRatio(head, denominator), text, baseText);
        }
        var above = head.Copy();
        above.MultiplyAdd(1, 1);
        if (scale >= 0)
        {
            head.MultiplyByPower(radix, (int)scale);
            above.MultiplyByPower(radix, (int)scale);
        }
        else
        {
            denominator.MultiplyByPower(radix, (int)-scale);
        }
        var low = RoundRatio(head, denominator);
        var high = RoundRatio(above, denominator);
        // The exact value lies between the two bounds, which are so close that unequal results are neighbouring floats.
        var bits = low == high
            ? low
            : RoundAtHalfway(digits, start, significant, (int)(significant - 1 - fractionDigits), radix, low);
        return RequireFiniteSingle(bits, text, baseText);
    }

    /// <summary>
    /// Rounds digits to the float <paramref name="low"/> or its upper neighbour. The digits of the half-way point between them come
    /// from a long division whose remainder stays below its divisor, so the text is read once with numbers of bounded size.
    /// </summary>
    private static int RoundAtHalfway(List<int> digits, int start, int significant, int leadingPlace, int radix, int low)
    {
        var (remainder, divisor) = HalfwayAbove(low);
        // Divided by radix^(leadingPlace + 1), so that its digits line up with the text's digits.
        if (leadingPlace >= 0)
            divisor.MultiplyByPower(radix, leadingPlace + 1);
        else
            remainder.MultiplyByPower(radix, -(leadingPlace + 1));
        if (remainder.Compare(divisor) >= 0)
            return low;
        for (var index = 0; index < significant; index++)
        {
            // The next digit of the half-way point is the quotient of remainder * radix by the divisor; it is not formed.
            remainder.MultiplyAdd((uint)radix, 0);
            if (!remainder.TrySubtract(divisor, (uint)digits[start + index]))
                return low + 1;
            if (remainder.Compare(divisor) >= 0)
                return low;
        }
        // Every digit of the text agrees, and the digits it does not have are zeros.
        if (!remainder.IsZero)
            return low;
        return (low & 1) == 0 ? low : low + 1;
    }

    // UGG override: UGG7001
    // Why: the IEEE single bit pattern of infinity.
    private const int SingleInfinityBits = 0x7F800000;

    private static int RequireFiniteSingle(int bits, string text, string baseText)
    {
        if (bits == SingleInfinityBits)
        {
            throw new FormatException(
                $"A number is invalid: text '{text}' in base {baseText} is too large for a 32-bit float.");
        }
        return bits;
    }

    /// <summary>Rounds the positive ratio to a 32-bit float, ties to even, and returns the bit pattern without sign; a value that rounds beyond the largest float gives the bits of infinity.</summary>
    private static int RoundRatio(Natural numerator, Natural denominator)
    {
        if (numerator.IsZero)
            return 0;
        var exponent = numerator.BitLength - denominator.BitLength;
        var remainder = numerator.Copy();
        var divisor = denominator.Copy();
        if (exponent >= 0)
            divisor.ShiftLeft(exponent);
        else
            remainder.ShiftLeft(-exponent);
        if (remainder.Compare(divisor) < 0)
        {
            exponent--;
            remainder.ShiftLeft(1);
        }
        // The ratio is (remainder / divisor) * 2^exponent, with remainder / divisor in [1, 2).
        var unitExponent = Math.Max(exponent, MathBlockBits32.SmallestNormalField - MathBlockBits32.Bias);
        var steps = exponent - unitExponent + MathBlockBits32.ExponentShift;
        if (steps < -MathBlockSampleSizes.Single)
            return 0;
        var significand = 0L;
        // Each step gives one bit and leaves twice what is left, so that what remains is compared with the divisor for the half.
        for (var step = 0; step <= steps; step++)
        {
            significand <<= 1;
            if (remainder.Compare(divisor) >= 0)
            {
                _ = remainder.TrySubtract(divisor, 1);
                significand |= 1;
            }
            remainder.ShiftLeft(1);
        }
        var comparison = remainder.Compare(divisor);
        if (comparison > 0 || (comparison == 0 && (significand & 1) != 0))
            significand++;
        if (significand >= ((long)MathBlockSampleSizes.Single << (MathBlockBits32.ExponentShift + MathBlockSampleSizes.Single)))
        {
            significand >>= 1;
            unitExponent++;
        }
        if (unitExponent > MathBlockBits32.Bias)
            return SingleInfinityBits;
        return significand < ((long)MathBlockSampleSizes.Single << MathBlockBits32.ExponentShift)
            ? (int)significand
            : ((unitExponent + MathBlockBits32.Bias) << MathBlockBits32.ExponentShift) | (int)(significand - ((long)MathBlockSampleSizes.Single << MathBlockBits32.ExponentShift));
    }

    /// <summary>A natural number of any length, with the few operations that reading a number in a base needs.</summary>
    private sealed class Natural
    {
        // Little endian; the limbs from the length on hold nothing, and the top limb below the length is not zero.
        private uint[] _limbs = new uint[MathBlockCollectionPrimitives.InitialCapacity];
        private int _length;

        public bool IsZero => _length == 0;

        public int BitLength
        {
            get
            {
                if (_length == 0)
                    return 0;
                var bits = 0;
                for (var top = _limbs[_length - 1]; top != 0; top >>= MathBlockSampleSizes.Single)
                    bits++;
                return ((_length - 1) * 32) + bits;
            }
        }

        public Natural Copy()
        {
            var copy = new Natural { _limbs = new uint[_limbs.Length], _length = _length };
            _limbs.AsSpan(0, _length).CopyTo(copy._limbs);
            return copy;
        }

        public void MultiplyAdd(uint multiplier, uint addend)
        {
            ulong carry = addend;
            for (var index = 0; index < _length; index++)
            {
                var value = ((ulong)_limbs[index] * multiplier) + carry;
                _limbs[index] = unchecked((uint)value);
                carry = value >> 32;
            }
            if (carry != 0)
            {
                Reserve(_length + 1);
                _limbs[_length++] = (uint)carry;
            }
            Trim();
        }

        public void MultiplyByPower(int radix, int exponent)
        {
            for (var index = 0; index < exponent; index++)
                MultiplyAdd((uint)radix, 0);
        }

        public void Clear() => _length = 0;

        public void AddMultiple(Natural other, uint multiplier)
        {
            var length = Math.Max(_length, other._length) + 2;
            Reserve(length);
            _limbs.AsSpan(_length, length - _length).Clear();
            ulong carry = 0;
            for (var index = 0; index < length; index++)
            {
                var value = _limbs[index] + carry;
                if (index < other._length)
                    value += (ulong)other._limbs[index] * multiplier;
                _limbs[index] = unchecked((uint)value);
                carry = value >> 32;
            }
            _length = length;
            Trim();
        }

        public void ShiftLeft(int bits)
        {
            var words = bits / 32;
            var rest = bits % 32;
            var length = _length + words + 1;
            Reserve(length);
            _limbs[length - 1] = 0;
            for (var index = _length - 1; index >= 0; index--)
            {
                var value = (ulong)_limbs[index] << rest;
                _limbs[index + words + 1] |= (uint)(value >> 32);
                _limbs[index + words] = unchecked((uint)value);
            }
            _limbs.AsSpan(0, words).Clear();
            _length = length;
            Trim();
        }

        public int Compare(Natural other)
        {
            if (_length != other._length)
                return _length < other._length ? -1 : 1;
            for (var index = _length - 1; index >= 0; index--)
            {
                if (_limbs[index] != other._limbs[index])
                    return _limbs[index] < other._limbs[index] ? -1 : 1;
            }
            return 0;
        }

        /// <summary>Subtracts a small multiple of another number. False when the result would be negative; this number then holds nothing of use.</summary>
        public bool TrySubtract(Natural other, uint multiplier)
        {
            if (multiplier == 0)
                return true;
            if (other._length > _length)
                return false;
            ulong carry = 0;
            long borrow = 0;
            for (var index = 0; index < _length; index++)
            {
                var product = carry;
                if (index < other._length)
                    product += (ulong)other._limbs[index] * multiplier;
                carry = product >> 32;
                var difference = (long)_limbs[index] - unchecked((uint)product) - borrow;
                _limbs[index] = unchecked((uint)difference);
                borrow = difference < 0 ? 1 : 0;
            }
            Trim();
            return carry == 0 && borrow == 0;
        }

        private void Reserve(int length)
        {
            if (length <= _limbs.Length)
                return;
            var larger = new uint[Math.Max(length, _limbs.Length * 2)];
            _limbs.AsSpan(0, _length).CopyTo(larger);
            _limbs = larger;
        }

        private void Trim()
        {
            while (_length > 0 && _limbs[_length - 1] == 0)
                _length--;
        }
    }

    private static float ParseFormulaArbitraryInteger(string text, string message)
    {
        var firstDigit = text.Length > 0 && text[0] is '+' or '-' ? 1 : 0;
        if (firstDigit == text.Length)
            throw new FormatException(message);
        for (var index = firstDigit; index < text.Length; index++)
        {
            if (!char.IsAsciiDigit(text[index]))
                throw new FormatException(message);
        }
        if (!float.TryParse(
                text,
                NumberStyles.AllowLeadingSign,
                CultureInfo.InvariantCulture,
                out var value) ||
            !float.IsFinite(value))
        {
            throw new FormatException(message);
        }
        // An integer has no sign of zero: "-0" is the integer 0, not negative zero.
        return value == 0f ? 0f : value;
    }

    private static float ParseFormulaHexDouble(string text)
    {
        if (text.Length != HexDoubleDigits || !string.Equals(text, text.ToUpperInvariant(), StringComparison.Ordinal) ||
            !ulong.TryParse(
                text,
                NumberStyles.AllowHexSpecifier,
                CultureInfo.InvariantCulture,
                out var bits))
        {
            throw new FormatException("A formula hexadecimal binary64 value is invalid.");
        }
        // The interchange text holds a binary64 pattern; a single written by this library is widened exactly, and any other value is rounded to the nearest single.
        var wide = BitConverter.Int64BitsToDouble(unchecked((long)bits));
        var value = (float)wide;
        if (!float.IsFinite(value))
            throw new FormatException("A formula binary64 value must be finite and within the single-precision range.");
        return value;
    }

    private static int ParseFormulaInteger(FormulaXmlElement element)
    {
        if (element.Children.Length != 0)
            throw new FormatException("A formula integer is invalid.");
        var text = element.Text.Trim();
        if (IsFormulaElement(element, "OMI", OpenMathNamespace) ||
            (IsFormulaElement(element, "cn", MathMlNamespace) &&
string.Equals(GetFormulaAttribute(element, "type"), "integer", StringComparison.Ordinal)))
        {
            var integerBase = GetFormulaAttribute(element, "base");
            if (integerBase is not null && ParseFormulaRadix(integerBase, text) != DecimalRadix)
                throw new FormatException($"A formula integer is invalid: base '{integerBase}' is not supported here (text '{text}').");
            if (int.TryParse(
                    text,
                    NumberStyles.AllowLeadingSign,
                    CultureInfo.InvariantCulture,
                    out var value) &&
string.Equals(text, value.ToString(CultureInfo.InvariantCulture), StringComparison.Ordinal))
            {
                return value;
            }
        }
        throw new FormatException("A formula integer is invalid.");
    }

    private static bool IsFormulaApplication(FormulaXmlElement element) =>
        IsFormulaElement(element, "OMA", OpenMathNamespace) ||
        IsFormulaElement(element, "apply", MathMlNamespace);

    private static void RegisterElementId(
        FormulaXmlElement element,
        int nodeIndex,
        VisibleExpressionState state)
    {
        var id = GetFormulaAttribute(element, "id");
        if (id is null)
            return;
        if (id.Length == 0 || !state.Ids.TryAdd(id, nodeIndex))
            throw new FormatException("A formula node identifier is invalid or duplicated.");
    }

    private static string RequireFormulaAttribute(
        FormulaXmlElement element,
        string name) =>
        GetFormulaAttribute(element, name) ??
        throw new FormatException($"The formula {name} attribute is missing.");

    private static string? GetFormulaAttribute(
        FormulaXmlElement element,
        string name)
    {
        for (var index = 0; index < element.Attributes.Length; index++)
        {
            var attribute = element.Attributes[index];
            if (!attribute.IsNamespaceDeclaration &&
                attribute.NamespaceName.Length == 0 &&
string.Equals(attribute.LocalName, name, StringComparison.Ordinal))
            {
                return attribute.Value;
            }
        }
        return null;
    }

    private static void RequireNoFormulaChildrenOrText(FormulaXmlElement element)
    {
        if (element.Children.Length != 0 || !IsFormulaWhitespace(element.Text))
            throw new FormatException("A formula token contains unsupported content.");
    }

    private static void RequireFormulaWhitespace(FormulaXmlElement element)
    {
        if (!IsFormulaWhitespace(element.Text))
            throw Located("A formula application contains text.", element);
    }

    private static bool IsFormulaWhitespace(string value)
    {
        for (var index = 0; index < value.Length; index++)
            if (!XmlWhitespace.AsSpan().Contains(value[index]))
                return false;
        return true;
    }

    private static bool IsFormulaElement(
        FormulaXmlElement element,
        string localName,
        string namespaceName) => string.Equals(element.LocalName, localName, StringComparison.Ordinal) && string.Equals(element.NamespaceName, namespaceName, StringComparison.Ordinal);

    private sealed class VisibleExpressionState(
        IReadOnlyDictionary<string, MathBlockType> bindings,
        int maximumDepth)
    {
        public int MaximumDepth { get; } = maximumDepth;
        public MathBlockProgramBuilder Builder { get; } =
            new(MathBlockCatalog.Standard);
        public IReadOnlyDictionary<string, MathBlockType> Bindings { get; } = bindings;
        public Dictionary<string, int> Variables { get; } = new(StringComparer.Ordinal);
        public Dictionary<string, int> Ids { get; } = new(StringComparer.Ordinal);

        /// <summary>The node that says whether the branch of a piecewise being read is the chosen one.</summary>
        public int? Active { get; set; }

        private readonly Dictionary<int, MathBlockValue> constants = [];
        private readonly Dictionary<int, (int Rows, int Columns)> shapes = [];

        public int Constant(MathBlockValue value)
        {
            var node = Builder.Constant(value);
            constants[node] = value;
            return node;
        }

        public bool TryGetConstant(int node, out MathBlockValue value) => constants.TryGetValue(node, out value);

        public int RowCount(int node) => shapes.TryGetValue(node, out var shape) ? shape.Rows : Builder.TypeOf(node).Rows;

        public int ColumnCount(int node) => shapes.TryGetValue(node, out var shape) ? shape.Columns : Builder.TypeOf(node).Columns;

        public void SetShape(int node, int rows, int columns) => shapes[node] = (rows, columns);

        public void KeepShape(int from, int to) => SetShape(to, RowCount(from), ColumnCount(from));
    }

    private sealed class FormulaXmlFrame
    {
        public FormulaXmlFrame(
            XmlReader reader,
            string? inheritedContentDictionaryBase,
            string? inheritedContentDictionaryGroup,
            string emptyNamespace)
        {
            LocalName = reader.LocalName;
            NamespaceName = reader.NamespaceURI.Length == 0 ? emptyNamespace : reader.NamespaceURI;
            ContentDictionaryBase =
                reader.GetAttribute("cdbase") ?? inheritedContentDictionaryBase;
            ContentDictionaryGroup =
                reader.GetAttribute("cdgroup") ?? inheritedContentDictionaryGroup;
            if (reader is IXmlLineInfo position)
            {
                Line = position.LineNumber;
                Column = position.LinePosition;
            }
            var attributes = new FormulaXmlAttribute[reader.AttributeCount];
            var index = 0;
            if (reader.MoveToFirstAttribute())
            {
                do
                {
                    var namespaceDeclaration = string.Equals(reader.Prefix, "xmlns", StringComparison.Ordinal) ||
                        (reader.Prefix.Length == 0 && string.Equals(reader.LocalName, "xmlns", StringComparison.Ordinal));
                    attributes[index++] = new FormulaXmlAttribute(
                        reader.LocalName,
                        reader.NamespaceURI,
                        reader.Value,
                        namespaceDeclaration);
                }
                while (reader.MoveToNextAttribute());
                reader.MoveToElement();
            }
            Attributes = attributes;
        }

        public int Line { get; }
        public int Column { get; }
        public string LocalName { get; }
        public string NamespaceName { get; }
        public string? ContentDictionaryBase { get; }
        public string? ContentDictionaryGroup { get; }
        public FormulaXmlAttribute[] Attributes { get; }
        public List<FormulaXmlElement> Children { get; } = [];
        public StringBuilder Text { get; } = new();
        public List<int> SeparatorOffsets { get; } = [];

        public FormulaXmlElement Complete()
        {
            var text = Text.ToString();
            var parts = new string[SeparatorOffsets.Count + 1];
            var start = 0;
            for (var index = 0; index < SeparatorOffsets.Count; index++)
            {
                parts[index] = text[start..SeparatorOffsets[index]];
                start = SeparatorOffsets[index];
            }
            parts[^1] = text[start..];
            return new FormulaXmlElement(
                LocalName,
                NamespaceName,
                ContentDictionaryBase,
                ContentDictionaryGroup,
                Attributes,
                Children.ToArray(),
                text,
                parts)
            {
                Line = Line,
                Column = Column
            };
        }
    }

    private sealed record FormulaXmlElement(
        string LocalName,
        string NamespaceName,
        string? ContentDictionaryBase,
        string? ContentDictionaryGroup,
        FormulaXmlAttribute[] Attributes,
        FormulaXmlElement[] Children,
        string Text,
        string[] TextParts)
    {
        public int Line { get; init; }
        public int Column { get; init; }
    }

    private readonly record struct FormulaXmlAttribute(
        string LocalName,
        string NamespaceName,
        string Value,
        bool IsNamespaceDeclaration);
}
