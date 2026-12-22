using System.Globalization;
using System.Runtime.CompilerServices;
using System.Text;
using System.Xml;

namespace Supprocom.MathBlocks;

public static partial class MathBlockFormulaInterchange
{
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
            var program = state.Builder.Output(outputName, output).Build();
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
            throw new FormatException("The visible formula expression is invalid.", exception);
        }
        catch (InsufficientExecutionStackException exception)
        {
            throw new FormatException("The formula expression nests deeper than the stack allows.", exception);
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
                    throw new FormatException(
                        "The formula document contains unsupported content.");
                }
                if (reader.NodeType == XmlNodeType.Element)
                {
                    if (root is not null)
                        throw new FormatException("The formula source is not valid XML.");
                    root = BufferCurrentElement(reader, options.MaximumExpressionElements);
                    continue;
                }
                if ((reader.NodeType is XmlNodeType.Text or XmlNodeType.CDATA) &&
                    !IsFormulaWhitespace(reader.Value))
                {
                    throw new FormatException("The formula source is not valid XML.");
                }
            }
            return root is null
                ? throw new FormatException("The formula source is not valid XML.")
                : LocateVisibleExpression(root, format);
        }
        catch (XmlException exception)
        {
            throw new FormatException("The formula source is not valid XML.", exception);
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
        if (!IsFormulaElement(root, rootName, rootNamespace))
            throw new FormatException("The formula document root does not match its format.");
        RequireFormulaWhitespace(root);
        if (root.Children.Length != 1)
            throw new FormatException("The formula visible expression is missing.");

        var child = root.Children[0];

        if (format == MathBlockFormulaFormat.ContentMathMl &&
            IsFormulaElement(child, "semantics", MathMlNamespace))
            return RequireMathMlSemanticBody(child);

        if (format == MathBlockFormulaFormat.OpenMath &&
            IsFormulaElement(child, "OMATTR", OpenMathNamespace))
        {
            RequireFormulaWhitespace(child);
            if (child.Children.Length != 2 ||
                !IsFormulaElement(child.Children[0], "OMATP", OpenMathNamespace))
            {
                throw new FormatException("The OpenMath formula attribution is invalid.");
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
                throw new FormatException("The formula expression mixes XML vocabularies.");
            if (format == MathBlockFormulaFormat.ContentMathMl &&
                IsFormulaElement(element, "semantics", MathMlNamespace))
            {
                pending.Push(RequireMathMlSemanticBody(element));
                continue;
            }
            if (format == MathBlockFormulaFormat.OpenMath &&
                IsFormulaElement(element, "OMATTR", OpenMathNamespace))
            {
                if (element.Children.Length != 2 ||
                    !IsFormulaElement(element.Children[0], "OMATP", OpenMathNamespace))
                {
                    throw new FormatException("An OpenMath attribution is invalid.");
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
            throw new FormatException("A Content MathML semantics element is empty.");
        for (var index = 1; index < element.Children.Length; index++)
        {
            var annotation = element.Children[index];
            if (!string.Equals(annotation.NamespaceName, MathMlNamespace, StringComparison.Ordinal) ||
                annotation.LocalName is not ("annotation" or "annotation-xml"))
            {
                throw new FormatException("A Content MathML semantics element is invalid.");
            }
        }
        return element.Children[0];
    }

    private static FormulaXmlElement BufferCurrentElement(XmlReader reader, int maximumElements)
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
                        throw new FormatException("The formula expression exceeds the element limit.");
                    var frame = new FormulaXmlFrame(
                        subtree,
                        frames.Count == 0 ? null : frames.Peek().ContentDictionaryBase,
                        frames.Count == 0 ? null : frames.Peek().ContentDictionaryGroup);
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
                        throw new FormatException("The formula source is not valid XML.");
                    AddCompletedFormulaElement(frames, ref root, frames.Pop().Complete());
                    break;
                case XmlNodeType.Text:
                case XmlNodeType.CDATA:
                case XmlNodeType.Whitespace:
                case XmlNodeType.SignificantWhitespace:
                    if (frames.Count == 0)
                    {
                        if (!IsFormulaWhitespace(subtree.Value))
                            throw new FormatException("The formula expression is invalid.");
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
                    throw new FormatException(
                        "The formula document contains unsupported content.");
            }
        }
        if (frames.Count != 0 || root is null)
            throw new FormatException("The formula source is not valid XML.");
        return root;
    }

    private static void AddCompletedFormulaElement(
        Stack<FormulaXmlFrame> frames,
        ref FormulaXmlElement? root,
        FormulaXmlElement element)
    {
        if (frames.Count != 0)
        {
            frames.Peek().Children.Add(element);
            return;
        }
        if (root is not null)
            throw new FormatException("The formula expression contains multiple roots.");
        root = element;
    }

    private static int ParseExpression(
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
            if (element.Children.Length != 2 ||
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
            if (!reference.StartsWith('#') || reference.Length == 1 ||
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
            var result = state.Builder.Constant(MathBlockValue.Scalar(ParseFormulaDouble(element)));
            RegisterElementId(element, result, state);
            return result;
        }
        if (TryParseFormulaBoolean(element, out var boolean))
        {
            var result = state.Builder.Constant(MathBlockValue.Boolean(boolean));
            RegisterElementId(element, result, state);
            return result;
        }
        if (IsFormulaApplication(element))
            return ParseApplication(element, state, format, depth);

        throw new FormatException("A formula expression element is not supported.");
    }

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
                throw new FormatException($"Formula input '{wireName}' has no type binding.");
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
        var symbol = ParseFormulaSymbol(
            element.Children[0],
            element.Children.Length - 1,
            true);
        if (IsFormulaValueSymbol(symbol))
        {
            var value = ParseStructuredFormulaValue(element, symbol.Name);
            var constant = state.Builder.Constant(value);
            RegisterElementId(element, constant, state);
            return constant;
        }
        if (!TryGetAnyProfileOperation(symbol, out var operation) || operation is null)
        {
            throw new FormatException(
                $"Formula operation symbol '{symbol.Dictionary}:{symbol.Name}' is not supported.");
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
                foldedResult = state.Builder.Apply(
                    operation.Identifier,
                    operation.Version,
                    foldedResult,
                    right);
            }
            RegisterElementId(element, foldedResult, state);
            return foldedResult;
        }
        if (argumentCount != operation.Arity)
            throw new FormatException("A formula operation has the wrong arity.");
        var inputs = new int[argumentCount];
        for (var index = 0; index < inputs.Length; index++)
        {
            inputs[index] = ParseExpression(
                element.Children[index + 1],
                state,
                format,
                depth + 1);
        }
        var result = state.Builder.Apply(operation.Identifier, operation.Version, inputs);
        RegisterElementId(element, result, state);
        return result;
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

    private static MathBlockFormulaSymbol ParseFormulaSymbol(
        FormulaXmlElement element,
        int applicationArity,
        bool allowPredefined)
    {
        if (IsFormulaElement(element, "OMS", OpenMathNamespace))
        {
            RequireNoFormulaChildrenOrText(element);
            var dictionary = RequireFormulaAttribute(element, "cd");
            var name = RequireFormulaAttribute(element, "name");
            return new MathBlockFormulaSymbol(
                FormulaDictionaryBase(element, dictionary),
                dictionary,
                name);
        }
        if (IsFormulaElement(element, "csymbol", MathMlNamespace))
        {
            if (element.Children.Length != 0)
                throw new FormatException("A Content MathML symbol is invalid.");
            var dictionary = RequireFormulaAttribute(element, "cd");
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
        throw new FormatException("A formula application head is not supported.");
    }

    /// <summary>
    /// An operator element may carry a definitionURL that replaces its standard meaning. An absent or empty one, or one that names the
    /// element's own standard symbol, changes nothing; any other value is refused because the import would give a different meaning.
    /// </summary>
    private static void RequireOwnDefinition(FormulaXmlElement element, MathBlockFormulaSymbol symbol)
    {
        var url = GetFormulaAttribute(element, "definitionURL")?.Trim(' ', '\t', '\r', '\n');
        if (string.IsNullOrEmpty(url))
            return;
        if (NamesOwnDefinition(url, element.LocalName, symbol))
            return;
        throw new FormatException(
            $"The operator '{element.LocalName}' has definitionURL '{url}', which does not name its own standard meaning '{OfficialContentDictionaryBase}/{symbol.Dictionary}#{symbol.Name}'; an operator with another definition is not imported.");
    }

    private static bool NamesOwnDefinition(string url, string elementName, MathBlockFormulaSymbol symbol)
    {
        var hash = url.IndexOf('#', StringComparison.Ordinal);
        if (hash <= 0 || hash == url.Length - 1)
            return false;
        var location = url[..hash];
        var fragment = url[(hash + 1)..];
        var schemeEnd = location.IndexOf("://", StringComparison.Ordinal);
        if (schemeEnd <= 0)
            return false;
        var scheme = location[..schemeEnd];
        if (!scheme.Equals("http", StringComparison.OrdinalIgnoreCase) && !scheme.Equals("https", StringComparison.OrdinalIgnoreCase))
            return false;
        var rest = location[(schemeEnd + 3)..];
        var slash = rest.IndexOf('/', StringComparison.Ordinal);
        if (slash <= 0)
            return false;
        var host = rest[..slash];
        var path = rest[(slash + 1)..];
        if (host.Equals("www.openmath.org", StringComparison.OrdinalIgnoreCase) ||
            host.Equals("openmath.org", StringComparison.OrdinalIgnoreCase))
        {
            // OpenMath content dictionary: <cdbase>/<cd>#<symbol>, the CD file name optionally with its extension (cd/arith1.ocd#plus).
            if (!path.StartsWith("cd/", StringComparison.Ordinal))
                return false;
            var dictionary = path[3..];
            foreach (var extension in new[] { ".ocd", ".xhtml", ".html", ".omcd" })
            {
                if (dictionary.EndsWith(extension, StringComparison.Ordinal))
                {
                    dictionary = dictionary[..^extension.Length];
                    break;
                }
            }
            if (!string.Equals(dictionary, symbol.Dictionary, StringComparison.Ordinal))
                return false;
            return string.Equals(fragment, symbol.Name, StringComparison.Ordinal) ||
                (string.Equals(elementName, "minus", StringComparison.Ordinal) &&
                 (string.Equals(fragment, "minus", StringComparison.Ordinal) || string.Equals(fragment, "unary_minus", StringComparison.Ordinal)));
        }
        // MathML 2.0 names the default definition of every content element in its Appendix C (id "cedef.<element>").
        return host.Equals("www.w3.org", StringComparison.OrdinalIgnoreCase) &&
            path.EndsWith("/appendixc.html", StringComparison.Ordinal) &&
            path.StartsWith("TR/", StringComparison.Ordinal) &&
            string.Equals(fragment, "cedef." + elementName, StringComparison.Ordinal);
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
            "lt" => ("relation1", "lt"),
            "minus" when arity == 1 => ("arith1", "unary_minus"),
            "minus" when arity == 2 => ("arith1", "minus"),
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
        if (children.Length < 3)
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
        if (!IsFormulaApplication(element) || children.Length != 3)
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
        if (children.Length < 3)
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
            if (!IsFormulaApplication(point) || point.Children.Length != 3)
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
        if (children.Length < 2)
            throw new FormatException("A formula graph is invalid.");
        var vertexCount = ParseFormulaInteger(children[1]);
        var edges = new MathBlockGraphEdge[children.Length - 2];
        for (var index = 0; index < edges.Length; index++)
        {
            var edge = children[index + 2];
            if (!IsFormulaApplication(edge) || edge.Children.Length != 4)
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
            if (!IsFormulaApplication(run) || run.Children.Length != 4)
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
        MathBlockFormulaSymbol symbol;
        try
        {
            symbol = ParseFormulaSymbol(element, 0, false);
        }
        catch (FormatException)
        {
            return false;
        }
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
        if (element.Children.Length != 0)
            throw new FormatException("A formula number is invalid.");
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
            return ParseFormulaArbitraryInteger(text, "An OpenMath formula integer is invalid.");
        if (!IsFormulaElement(element, "cn", MathMlNamespace))
            throw new FormatException("A formula number is invalid.");
        var type = GetFormulaAttribute(element, "type") ?? "real";
        var baseText = GetFormulaAttribute(element, "base");
        if (baseText is not null)
        {
            var radix = ParseFormulaRadix(baseText, text);
            if (radix != 10)
            {
                if (type is not ("integer" or "real"))
                {
                    throw new FormatException(
                        $"A Content MathML number of type '{type}' cannot have base '{baseText}': only integer and real numbers are read in another base (text '{text}').");
                }
                return ParseFormulaRadixNumber(text, radix, string.Equals(type, "real", StringComparison.Ordinal), baseText);
            }
        }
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
        var trimmed = baseText.Trim(' ', '\t', '\r', '\n');
        if (trimmed.Length == 0 ||
            !int.TryParse(trimmed, NumberStyles.None, CultureInfo.InvariantCulture, out var radix) ||
            radix < 2 || radix > 36)
        {
            throw new FormatException(
                $"The Content MathML base '{baseText}' is not an integer from 2 to 36 (number text '{numberText}'); digits above base 36 are application specific and not supported.");
        }
        return radix;
    }

    private static int RadixDigit(char character, int radix)
    {
        var digit = character is >= '0' and <= '9'
            ? character - '0'
            : character is >= 'a' and <= 'z'
                ? character - 'a' + 10
                : character is >= 'A' and <= 'Z'
                    ? character - 'A' + 10
                    : -1;
        return digit >= 0 && digit < radix ? digit : -1;
    }

    /// <summary>Reads an integer or real number written in the given base and rounds the exact value once to a 32-bit float, ties to even.</summary>
    private static float ParseFormulaRadixNumber(string text, int radix, bool allowFraction, string baseText)
    {
        var failure = $"A Content MathML number is invalid: text '{text}' is not a {(allowFraction ? "real" : "integer")} number in base {radix} (base attribute '{baseText}').";
        var position = 0;
        var negative = false;
        if (text.Length > 0 && text[0] is '+' or '-')
        {
            negative = text[0] == '-';
            position = 1;
        }
        var digits = new List<int>(text.Length);
        var fractionDigits = 0;
        var seenPoint = false;
        var integerDigitCount = 0;
        for (; position < text.Length; position++)
        {
            var character = text[position];
            if (character == '.' && allowFraction && !seenPoint)
            {
                if (integerDigitCount == 0)
                    throw new FormatException(failure);
                seenPoint = true;
                continue;
            }
            var digit = RadixDigit(character, radix);
            if (digit < 0)
                throw new FormatException(failure);
            digits.Add(digit);
            if (seenPoint)
                fractionDigits++;
            else
                integerDigitCount++;
        }
        if (integerDigitCount == 0 || (seenPoint && fractionDigits == 0))
            throw new FormatException(failure);
        var start = 0;
        while (start < digits.Count && digits[start] == 0)
            start++;
        if (start == digits.Count)
            return negative && allowFraction ? -0f : 0f;
        var bits = RoundRadixValue(digits, start, digits.Count - start, fractionDigits, radix, text, baseText);
        return BitConverter.Int32BitsToSingle(negative ? bits | int.MinValue : bits);
    }

    private static int RoundRadixValue(
        List<int> digits,
        int start,
        int significant,
        int fractionDigits,
        int radix,
        string text,
        string baseText)
    {
        // The value is M * radix^(-fractionDigits), M being the significant digits. The first 64 of them give a lower and an upper
        // bound, and rounding is monotonic: when both bounds round to the same float, so does the whole text. Otherwise the text
        // is compared with the half-way point between the two floats.
        var log2Radix = Math.Log2(radix);
        var count = Math.Min(significant, 64);
        var tail = significant - count;
        var head = new Natural();
        for (var index = 0; index < count; index++)
            head.MultiplyAdd((uint)radix, (uint)digits[start + index]);
        var scale = tail - fractionDigits;
        // The head lies from 2^(length - 1) up to but below 2^length, and the head plus one is at most 2^length.
        var headLength = head.BitLength;
        var lowEstimate = headLength - 1 + (scale * log2Radix);
        var highEstimate = headLength + (scale * log2Radix);
        if (lowEstimate > 130)
        {
            throw new FormatException(
                $"A Content MathML number is invalid: text '{text}' in base {baseText} is too large for a 32-bit float.");
        }
        if (highEstimate < -160)
            return 0;
        var denominator = new Natural();
        denominator.MultiplyAdd(0, 1);
        if (tail == 0)
        {
            denominator.MultiplyByPower(radix, fractionDigits);
            return RequireFiniteSingle(RoundRatio(head, denominator), text, baseText);
        }
        var above = head.Copy();
        above.MultiplyAdd(1, 1);
        if (scale >= 0)
        {
            head.MultiplyByPower(radix, scale);
            above.MultiplyByPower(radix, scale);
        }
        else
        {
            denominator.MultiplyByPower(radix, -scale);
        }
        var low = RoundRatio(head, denominator);
        var high = RoundRatio(above, denominator);
        // The exact value lies between the two bounds, which are so close that unequal results are neighbouring floats.
        var bits = low == high ? low : RoundAtHalfway(digits, start, significant, significant - 1 - fractionDigits, radix, low);
        return RequireFiniteSingle(bits, text, baseText);
    }

    /// <summary>
    /// Rounds digits to the float <paramref name="low"/> or its upper neighbour. The digits of the half-way point between them come
    /// from a long division whose remainder stays below its divisor, so the text is read once with numbers of bounded size.
    /// </summary>
    private static int RoundAtHalfway(List<int> digits, int start, int significant, int leadingPlace, int radix, int low)
    {
        var field = low >> 23;
        var mantissa = field == 0 ? low : (low & 0x7FFFFF) | 0x800000;
        // The half-way point is (2 * mantissa + 1) * 2^exponent.
        var exponent = Math.Max(field, 1) - 151;
        var remainder = new Natural();
        remainder.MultiplyAdd(0, (uint)((2 * mantissa) + 1));
        var divisor = new Natural();
        divisor.MultiplyAdd(0, 1);
        if (exponent >= 0)
            remainder.ShiftLeft(exponent);
        else
            divisor.ShiftLeft(-exponent);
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

    private const int SingleInfinityBits = 0x7F800000;

    private static int RequireFiniteSingle(int bits, string text, string baseText)
    {
        if (bits == SingleInfinityBits)
        {
            throw new FormatException(
                $"A Content MathML number is invalid: text '{text}' in base {baseText} is too large for a 32-bit float.");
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
        var unitExponent = Math.Max(exponent, -126);
        var steps = exponent - unitExponent + 23;
        if (steps < -1)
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
        if (significand >= (1L << 24))
        {
            significand >>= 1;
            unitExponent++;
        }
        if (unitExponent > 127)
            return SingleInfinityBits;
        return significand < (1L << 23)
            ? (int)significand
            : ((unitExponent + 127) << 23) | (int)(significand - (1L << 23));
    }

    /// <summary>A natural number of any length, with the few operations that reading a number in a base needs.</summary>
    private sealed class Natural
    {
        // Little endian; the limbs from the length on hold nothing, and the top limb below the length is not zero.
        private uint[] _limbs = new uint[4];
        private int _length;

        public bool IsZero => _length == 0;

        public int BitLength
        {
            get
            {
                if (_length == 0)
                    return 0;
                var bits = 0;
                for (var top = _limbs[_length - 1]; top != 0; top >>= 1)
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

        public void ShiftLeft(int bits)
        {
            if (_length == 0 || bits == 0)
                return;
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
            if (text[index] is < '0' or > '9')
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
        if (text.Length != 16 || !string.Equals(text, text.ToUpperInvariant(), StringComparison.Ordinal) ||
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
        if (!double.IsFinite(wide) || !float.IsFinite(value))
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
            if (integerBase is not null && ParseFormulaRadix(integerBase, text) != 10)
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
            throw new FormatException("A formula application contains text.");
    }

    private static bool IsFormulaWhitespace(string value)
    {
        for (var index = 0; index < value.Length; index++)
            if (value[index] is not (' ' or '\t' or '\r' or '\n'))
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
    }

    private sealed class FormulaXmlFrame
    {
        public FormulaXmlFrame(
            XmlReader reader,
            string? inheritedContentDictionaryBase,
            string? inheritedContentDictionaryGroup)
        {
            LocalName = reader.LocalName;
            NamespaceName = reader.NamespaceURI;
            ContentDictionaryBase =
                reader.GetAttribute("cdbase") ?? inheritedContentDictionaryBase;
            ContentDictionaryGroup =
                reader.GetAttribute("cdgroup") ?? inheritedContentDictionaryGroup;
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

        public string LocalName { get; }
        public string NamespaceName { get; }
        public string? ContentDictionaryBase { get; }
        public string? ContentDictionaryGroup { get; }
        public FormulaXmlAttribute[] Attributes { get; }
        public List<FormulaXmlElement> Children { get; } = [];
        public StringBuilder Text { get; } = new();

        public FormulaXmlElement Complete() => new(
            LocalName,
            NamespaceName,
            ContentDictionaryBase,
            ContentDictionaryGroup,
            Attributes,
            Children.ToArray(),
            Text.ToString());
    }

    private sealed record FormulaXmlElement(
        string LocalName,
        string NamespaceName,
        string? ContentDictionaryBase,
        string? ContentDictionaryGroup,
        FormulaXmlAttribute[] Attributes,
        FormulaXmlElement[] Children,
        string Text);

    private readonly record struct FormulaXmlAttribute(
        string LocalName,
        string NamespaceName,
        string Value,
        bool IsNamespaceDeclaration);
}
