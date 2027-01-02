using System.Buffers;
using System.Diagnostics.CodeAnalysis;
using System.Globalization;
using System.Text;
using System.Text.Unicode;
using System.Xml;
using static Supprocom.MathBlocks.MathBlockInterchangeShapes;
using Code = Supprocom.MathBlocks.MathBlockOpenMathDiagnosticCode;

namespace Supprocom.MathBlocks;

internal static partial class MathBlockOpenMath
{
    internal const string DiagnosticLineKey = "MathBlocks.OpenMath.Line";
    internal const string DiagnosticCodeKey = "MathBlocks.OpenMath.Code";
    internal const string DiagnosticColumnKey = "MathBlocks.OpenMath.Column";
    private const string DiagnosticPathKey = "MathBlocks.OpenMath.ProfilePath";
    private const string DiagnosticNodeKey = "MathBlocks.OpenMath.NodeIndex";
    private const string DiagnosticOperationKey = "MathBlocks.OpenMath.Operation";
    private const string DiagnosticDictionaryKey = "MathBlocks.OpenMath.Dictionary";
    private const string DiagnosticSymbolKey = "MathBlocks.OpenMath.Symbol";

    // Marks the refusal of an operation version that is not registered; the formula importer passes its message on.
    internal const string UnregisteredVersionKey = "MathBlocks.OpenMath.UnregisteredVersion";

    /// <summary>Imports a Profile 1 or Profile 2 document with the specified options.</summary>
    public static MathBlockOpenMathImportResult Import(
        string source,
        MathBlockOpenMathImportOptions? options)
    {
        ArgumentNullException.ThrowIfNull(source);
        var snapshot = CreateOptionsSnapshot(options);
        return ImportText(source, snapshot);
    }

    // Imports with an explicit ascending profile list instead of the published profiles.
    internal static MathBlockOpenMathImportResult Import(
        string source,
        MathBlockOpenMathImportOptions? options,
        MathBlockOpenMathProfileDescriptor[] profiles)
    {
        ArgumentNullException.ThrowIfNull(source);
        var snapshot = CreateOptionsSnapshot(options) with { Profiles = CreateCandidates(profiles) };
        return ImportText(source, snapshot);
    }

    private static MathBlockOpenMathImportResult ImportText(
        string source,
        OpenMathImportOptionsSnapshot snapshot)
    {
        if (source.Length == 0)
            throw InvalidFormat(Code.SourceEmpty, "The OpenMath source is empty.");
        if (source.Length > snapshot.MaximumDocumentCharacters)
            throw InvalidFormat(Code.DocumentCharacterLimitExceeded, "The OpenMath source exceeds the character limit.");
        var result = Parse(source, null, false, snapshot, CancellationToken.None);
        RequireCanonicalText(result, source, snapshot);
        return result;
    }

    /// <summary>Imports a Profile 1 or Profile 2 document from contiguous UTF-8 bytes.</summary>
    public static MathBlockOpenMathImportResult ImportUtf8(
        ReadOnlySpan<byte> source,
        MathBlockOpenMathImportOptions? options = null)
    {
        var snapshot = CreateOptionsSnapshot(options);
        if (source.Length == 0)
            throw InvalidFormat(Code.SourceEmpty, "The OpenMath source is empty.");
        if (source.Length > snapshot.MaximumDocumentBytes)
            throw InvalidFormat(Code.DocumentByteLimitExceeded, "The OpenMath source exceeds the byte limit.");
        return ImportBytes(source, false, snapshot, CancellationToken.None);
    }

    /// <summary>Imports a Profile 1 or Profile 2 document from segmented UTF-8 bytes.</summary>
    public static MathBlockOpenMathImportResult ImportUtf8(
        ReadOnlySequence<byte> source,
        MathBlockOpenMathImportOptions? options = null)
    {
        var snapshot = CreateOptionsSnapshot(options);
        if (source.IsEmpty)
            throw InvalidFormat(Code.SourceEmpty, "The OpenMath source is empty.");
        if (source.Length > snapshot.MaximumDocumentBytes)
            throw InvalidFormat(Code.DocumentByteLimitExceeded, "The OpenMath source exceeds the byte limit.");
        return ImportUtf8(source.ToArray(), options);
    }

    /// <summary>Reads one Profile 1 or Profile 2 UTF-8 document from a caller-owned stream.</summary>
    public static MathBlockOpenMathImportResult ReadUtf8(
        Stream source,
        MathBlockOpenMathImportOptions? options = null)
    {
        ArgumentNullException.ThrowIfNull(source);
        if (!source.CanRead)
            throw new ArgumentException("The source stream must support reading.", nameof(source));
        var snapshot = CreateOptionsSnapshot(options);
        var (bytes, cut) = MathBlockFormulaInterchange.ReadBytes(source, snapshot.MaximumDocumentBytes);
        return ImportBytes(bytes, cut, snapshot, CancellationToken.None);
    }

    /// <summary>Reads one Profile 1 or Profile 2 UTF-8 document asynchronously.</summary>
    public static async Task<MathBlockOpenMathImportResult> ReadUtf8Async(
        Stream source,
        MathBlockOpenMathImportOptions? options = null,
        CancellationToken cancellationToken = default)
    {
        ArgumentNullException.ThrowIfNull(source);
        if (!source.CanRead)
            throw new ArgumentException("The source stream must support reading.", nameof(source));
        var snapshot = CreateOptionsSnapshot(options);
        cancellationToken.ThrowIfCancellationRequested();
        var (bytes, cut) = await MathBlockFormulaInterchange
            .ReadBytesAsync(source, snapshot.MaximumDocumentBytes, cancellationToken)
            .ConfigureAwait(false);
        return ImportBytes(bytes, cut, snapshot, cancellationToken);
    }

    /// <summary>Reads one Profile 1 or Profile 2 document from a caller-owned character reader.</summary>
    public static MathBlockOpenMathImportResult Read(
        TextReader source,
        MathBlockOpenMathImportOptions? options = null)
    {
        ArgumentNullException.ThrowIfNull(source);
        var snapshot = CreateOptionsSnapshot(options);
        var (text, cut) = MathBlockFormulaInterchange.ReadCharacters(source, snapshot.MaximumDocumentCharacters);
        return ImportCharacters(text, cut, snapshot, CancellationToken.None);
    }

    /// <summary>Reads one Profile 1 or Profile 2 document asynchronously from a character reader.</summary>
    public static async Task<MathBlockOpenMathImportResult> ReadAsync(
        TextReader source,
        MathBlockOpenMathImportOptions? options = null,
        CancellationToken cancellationToken = default)
    {
        ArgumentNullException.ThrowIfNull(source);
        var snapshot = CreateOptionsSnapshot(options);
        cancellationToken.ThrowIfCancellationRequested();
        var (text, cut) = await MathBlockFormulaInterchange
            .ReadCharactersAsync(source, snapshot.MaximumDocumentCharacters, cancellationToken)
            .ConfigureAwait(false);
        return ImportCharacters(text, cut, snapshot, cancellationToken);
    }

    /// <summary>Attempts to import a Profile 1 or Profile 2 character document.</summary>
    public static MathBlockOpenMathImportAttempt TryImport(
        string? source,
        MathBlockOpenMathImportOptions? options = null)
    {
        _ = CreateOptionsSnapshot(options);
        if (source is null)
            return NullSourceAttempt();
        try
        {
            return MathBlockOpenMathImportAttempt.Success(Import(source, options));
        }
        catch (FormatException exception)
        {
            return MathBlockOpenMathImportAttempt.Failure(CreateDiagnostic(exception));
        }
    }

    /// <summary>Attempts to import contiguous Profile 1 or Profile 2 UTF-8 bytes.</summary>
    public static MathBlockOpenMathImportAttempt TryImportUtf8(
        ReadOnlySpan<byte> source,
        MathBlockOpenMathImportOptions? options = null)
    {
        try
        {
            return MathBlockOpenMathImportAttempt.Success(ImportUtf8(source, options));
        }
        catch (FormatException exception)
        {
            return MathBlockOpenMathImportAttempt.Failure(CreateDiagnostic(exception));
        }
    }

    /// <summary>Attempts to import segmented Profile 1 or Profile 2 UTF-8 bytes.</summary>
    public static MathBlockOpenMathImportAttempt TryImportUtf8(
        ReadOnlySequence<byte> source,
        MathBlockOpenMathImportOptions? options = null)
    {
        try
        {
            return MathBlockOpenMathImportAttempt.Success(ImportUtf8(source, options));
        }
        catch (FormatException exception)
        {
            return MathBlockOpenMathImportAttempt.Failure(CreateDiagnostic(exception));
        }
    }

    /// <summary>Attempts to read one Profile 1 or Profile 2 UTF-8 document.</summary>
    public static MathBlockOpenMathImportAttempt TryReadUtf8(
        Stream? source,
        MathBlockOpenMathImportOptions? options = null)
    {
        _ = CreateOptionsSnapshot(options);
        if (source is null)
            return NullSourceAttempt();
        try
        {
            return MathBlockOpenMathImportAttempt.Success(ReadUtf8(source, options));
        }
        catch (FormatException exception)
        {
            return MathBlockOpenMathImportAttempt.Failure(CreateDiagnostic(exception));
        }
    }

    /// <summary>Attempts to read one Profile 1 or Profile 2 UTF-8 document asynchronously.</summary>
    public static async Task<MathBlockOpenMathImportAttempt> TryReadUtf8Async(
        Stream? source,
        MathBlockOpenMathImportOptions? options = null,
        CancellationToken cancellationToken = default)
    {
        _ = CreateOptionsSnapshot(options);
        if (source is null)
            return NullSourceAttempt();
        try
        {
            var result = await ReadUtf8Async(source, options, cancellationToken)
                .ConfigureAwait(false);
            return MathBlockOpenMathImportAttempt.Success(result);
        }
        catch (FormatException exception)
        {
            return MathBlockOpenMathImportAttempt.Failure(CreateDiagnostic(exception));
        }
    }

    /// <summary>Attempts to read one Profile 1 or Profile 2 character document.</summary>
    public static MathBlockOpenMathImportAttempt TryRead(
        TextReader? source,
        MathBlockOpenMathImportOptions? options = null)
    {
        _ = CreateOptionsSnapshot(options);
        if (source is null)
            return NullSourceAttempt();
        try
        {
            return MathBlockOpenMathImportAttempt.Success(Read(source, options));
        }
        catch (FormatException exception)
        {
            return MathBlockOpenMathImportAttempt.Failure(CreateDiagnostic(exception));
        }
    }

    /// <summary>Attempts to read one Profile 1 or Profile 2 character document asynchronously.</summary>
    public static async Task<MathBlockOpenMathImportAttempt> TryReadAsync(
        TextReader? source,
        MathBlockOpenMathImportOptions? options = null,
        CancellationToken cancellationToken = default)
    {
        _ = CreateOptionsSnapshot(options);
        if (source is null)
            return NullSourceAttempt();
        try
        {
            var result = await ReadAsync(source, options, cancellationToken)
                .ConfigureAwait(false);
            return MathBlockOpenMathImportAttempt.Success(result);
        }
        catch (FormatException exception)
        {
            return MathBlockOpenMathImportAttempt.Failure(CreateDiagnostic(exception));
        }
    }

    private static MathBlockOpenMathDiagnostic NullSourceDiagnostic() =>
        new(
            MathBlockOpenMathDiagnosticCode.SourceNull,
            "The OpenMath source is null.");

    private static MathBlockOpenMathImportAttempt NullSourceAttempt() =>
        MathBlockOpenMathImportAttempt.Failure(NullSourceDiagnostic());

    private static MathBlockOpenMathImportResult ImportCharacters(
        string text,
        bool cut,
        OpenMathImportOptionsSnapshot snapshot,
        CancellationToken cancellationToken)
    {
        if (text.Length == 0)
            throw InvalidFormat(Code.SourceEmpty, "The OpenMath source is empty.");
        var failureAtEnd = cut ? CharacterLimitExceeded() : null;
        var result = Parse(text, failureAtEnd, false, snapshot, cancellationToken);
        RequireCanonicalText(result, text, snapshot);
        return result;
    }

    // The bytes are the whole source, or its start up to the byte limit when cut.
    private static MathBlockOpenMathImportResult ImportBytes(
        ReadOnlySpan<byte> source,
        bool cut,
        OpenMathImportOptionsSnapshot snapshot,
        CancellationToken cancellationToken)
    {
        if (source.Length == 0)
            throw InvalidFormat(Code.SourceEmpty, "The OpenMath source is empty.");
        const string byteLimit = "The OpenMath source exceeds the byte limit.";
        if (cut && source.Length < EncodingSignatureBytes)
            throw InvalidFormat(Code.DocumentByteLimitExceeded, byteLimit);
        var body = SkipByteOrderMark(source);
        var characters = new char[body.Length];
        var status = Utf8.ToUtf16(body, characters, out _, out var length, false, !cut);
        var failureAtEnd = status == OperationStatus.InvalidData
            ? InvalidFormat(Code.InvalidUtf8, "The OpenMath UTF-8 source is invalid.")
            : cut ? InvalidFormat(Code.DocumentByteLimitExceeded, byteLimit) : null;
        if (length > snapshot.MaximumDocumentCharacters)
        {
            length = snapshot.MaximumDocumentCharacters;
            failureAtEnd = CharacterLimitExceeded();
        }

        var result = Parse(new string(characters, 0, length), failureAtEnd, true, snapshot, cancellationToken);
        RequireCanonicalUtf8(result, source, snapshot);
        return result;
    }

    private static FormatException CharacterLimitExceeded() => InvalidFormat(
        Code.DocumentCharacterLimitExceeded,
        "The OpenMath source exceeds the character limit.");

    // Parses the text that was read. A failure at its end is reported when the parser gets there.
    private static MathBlockOpenMathImportResult Parse(
        string text,
        FormatException? failureAtEnd,
        bool byteInput,
        OpenMathImportOptionsSnapshot snapshot,
        CancellationToken cancellationToken)
    {
        var parser = new OpenMathTreeReader(snapshot, byteInput);
        FormatException? readingFailure = null;
        using var source = failureAtEnd is null ? new StringReader(text) : new CutReader(text, failureAtEnd);
        using var reader = XmlReader.Create(
            source,
            CreateReaderSettings(snapshot.MaximumDocumentCharacters));
        try
        {
            while (reader.Read())
            {
                cancellationToken.ThrowIfCancellationRequested();
                if (readingFailure is not null)
                    continue;
                try
                {
                    parser.Accept(reader);
                }
                catch (FormatException exception)
                {
                    readingFailure = exception;
                }
            }
        }
        catch (XmlException exception)
        {
            if (IsAtDocumentType(text, exception))
                throw InvalidFormat(Code.UnsupportedDocumentContent, "The OpenMath document contains unsupported content.");
            throw InvalidFormat(Code.InvalidXml, "The OpenMath source is not valid XML.", exception);
        }
        return parser.Complete(readingFailure, cancellationToken);
    }

    // XmlReader gives the position of a DTD's name inside the root element, and no position outside it.
    internal static bool IsAtDocumentType(string text, XmlException exception)
    {
        const string start = "<!D";
        if (exception.LineNumber == 0)
            return HasDocumentType(text);
        var lineStart = 0;
        for (var line = 1; line < exception.LineNumber; line++)
        {
            lineStart += text.AsSpan(lineStart).IndexOfAny('\r', '\n');
            lineStart += text.AsSpan(lineStart).StartsWith("\r\n", StringComparison.Ordinal) ? 2 : 1;
        }
        var at = lineStart + exception.LinePosition - start.Length;
        return at >= 0 && at <= text.Length && text.AsSpan(at).StartsWith(start, StringComparison.Ordinal);
    }

    // A DTD start that does not stand in a comment, a CDATA section or a processing instruction.
    private static bool HasDocumentType(string text)
    {
        var at = text.IndexOf('<', StringComparison.Ordinal);
        while (at >= 0)
        {
            var rest = text.AsSpan(at);
            if (rest.StartsWith("<!D", StringComparison.Ordinal))
                return true;
            var end = rest.StartsWith("<!--", StringComparison.Ordinal) ? "-->"
                : rest.StartsWith("<![CDATA[", StringComparison.Ordinal) ? "]]>"
                : rest.StartsWith("<?", StringComparison.Ordinal) ? "?>"
                : string.Empty;
            var close = end.Length == 0 ? at : text.IndexOf(end, at, StringComparison.Ordinal);
            at = close < 0 ? -1 : text.IndexOf('<', close + 1);
        }
        return false;
    }

    // The start of a source that is over a limit: the failure comes where the text ends.
    private sealed class CutReader(string text, FormatException failure) : StringReader(text)
    {
        public override int Read(char[] buffer, int index, int count)
        {
            var read = base.Read(buffer, index, count);
            return read > 0 ? read : throw failure;
        }
    }

    private const int ReadBufferSizeValue = 4096;

    // The bytes or characters that the OpenMath and formula readers take from their source at once; a longer source takes more reads.
    internal static int ReadBufferSize => ReadBufferSizeValue;

    // Four bytes tell a byte-order mark or a UTF-16/32 or EBCDIC start, so a byte limit below four is met before the encoding.
    private const int EncodingSignatureBytes = 4;

    // Refuses the encodings that are not UTF-8 by their first bytes.
    private static ReadOnlySpan<byte> SkipByteOrderMark(ReadOnlySpan<byte> source)
    {
        ReadOnlySpan<byte> byteOrderMark = [0xEF, 0xBB, 0xBF];
        if (source.StartsWith(byteOrderMark))
            return source[byteOrderMark.Length..];
        if (source.StartsWith((ReadOnlySpan<byte>)[0xFF, 0xFE]) ||
            source.StartsWith((ReadOnlySpan<byte>)[0xFE, 0xFF]) ||
            source.StartsWith((ReadOnlySpan<byte>)[0x00, 0x00, 0xFE, 0xFF]) ||
            source.StartsWith((ReadOnlySpan<byte>)[0x00, 0x00, 0x00, 0x3C]) ||
            source.StartsWith((ReadOnlySpan<byte>)[0x3C, 0x00, 0x00, 0x00]) ||
            source.StartsWith((ReadOnlySpan<byte>)[0x4C, 0x6F, 0xA7, 0x94]) ||
            source.StartsWith((ReadOnlySpan<byte>)[0x00, 0x3C]) ||
            source.StartsWith((ReadOnlySpan<byte>)[0x3C, 0x00]))
        {
            throw InvalidFormat(Code.UnsupportedEncoding, "The OpenMath byte source uses an unsupported encoding.");
        }
        return source;
    }

    // Validates import options without importing, for callers that carry them.
    internal static void RequireOptions(MathBlockOpenMathImportOptions? options) =>
        _ = CreateOptionsSnapshot(options);

    private static OpenMathImportOptionsSnapshot CreateOptionsSnapshot(
        MathBlockOpenMathImportOptions? options)
    {
        var value = options ?? MathBlockOpenMathImportOptions.Default;
        if (value.MaximumDocumentCharacters <= 0 ||
            value.MaximumDocumentCharacters > MathBlockOpenMathImportOptions.MaximumStringLength)
        {
            throw new ArgumentOutOfRangeException(
                nameof(options),
                value.MaximumDocumentCharacters,
                "The maximum document character count must be from 1 to " +
                MathBlockOpenMathImportOptions.MaximumStringLength.ToString("N0", CultureInfo.InvariantCulture) +
                ", the longest .NET string.");
        }
        if (value.MaximumDocumentBytes <= 0 ||
            value.MaximumDocumentBytes > Array.MaxLength)
        {
            throw new ArgumentOutOfRangeException(
                nameof(options),
                value.MaximumDocumentBytes,
                "The maximum document byte count must be from 1 to " +
                Array.MaxLength.ToString("N0", CultureInfo.InvariantCulture) +
                ", the longest .NET byte array.");
        }
        if (value.MaximumNodes <= 0)
        {
            throw new ArgumentOutOfRangeException(
                nameof(options),
                "The maximum node count must be positive.");
        }
        if (value.MaximumOutputs <= 0)
        {
            throw new ArgumentOutOfRangeException(
                nameof(options),
                "The maximum output count must be positive.");
        }
        if (value.MaximumValueElements <= 0)
        {
            throw new ArgumentOutOfRangeException(
                nameof(options),
                "The maximum value-element count must be positive.");
        }
        return new OpenMathImportOptionsSnapshot(
            value.MaximumDocumentCharacters,
            value.MaximumDocumentBytes,
            value.MaximumNodes,
            value.MaximumOutputs,
            value.MaximumValueElements,
            value.RequireCanonicalSource,
            value.CaptureSourceLocations,
            PublishedProfiles);
    }

    private static void RequireCanonicalText(
        MathBlockOpenMathImportResult result,
        string source,
        OpenMathImportOptionsSnapshot options)
    {
        if (!options.RequireCanonicalSource)
            return;
        if (!string.Equals(source, ExportCore(result.Program, result.Profile), StringComparison.Ordinal))
        {
            throw InvalidFormat(Code.NoncanonicalSourceRequired, "The OpenMath source must use the canonical form.");
        }
    }

    private static void RequireCanonicalUtf8(
        MathBlockOpenMathImportResult result,
        ReadOnlySpan<byte> source,
        OpenMathImportOptionsSnapshot options)
    {
        if (!options.RequireCanonicalSource)
            return;
        if (!source.SequenceEqual(ExportUtf8Core(result.Program, result.Profile)))
            throw InvalidFormat(Code.NoncanonicalSourceRequired, "The OpenMath source must use the canonical form.");
    }

    private static MathBlockOpenMathDiagnostic CreateDiagnostic(FormatException exception)
    {
        var xml = FindInnerException<XmlException>(exception);
        var line = GetDiagnosticInteger(exception, DiagnosticLineKey);
        var column = GetDiagnosticInteger(exception, DiagnosticColumnKey);
        if (xml is not null)
        {
            line ??= xml.LineNumber > 0 ? xml.LineNumber : null;
            column ??= xml.LinePosition > 0 ? xml.LinePosition : null;
        }
        return new MathBlockOpenMathDiagnostic(
            // A failure that carries no code gets the general code; the diagnostic carries the message itself.
            TryReadDiagnostic<Code>(exception, DiagnosticCodeKey, out var code) ? code : Code.InvalidProgram,
            exception.Message,
            line,
            column,
            GetDiagnosticReference<string>(exception, DiagnosticPathKey),
            GetDiagnosticInteger(exception, DiagnosticNodeKey),
            GetDiagnosticReference<string>(exception, DiagnosticOperationKey),
            GetDiagnosticReference<string>(exception, DiagnosticDictionaryKey),
            GetDiagnosticReference<string>(exception, DiagnosticSymbolKey));
    }

    // Exception.Data is an untyped dictionary; every diagnostic is read from it here.
    [UnnecessaryGuardGuard.GuardBoundary]
    internal static bool TryReadDiagnostic<T>(Exception exception, string key, [MaybeNullWhen(false)] out T value)
    {
        if (exception.Data[key] is T found)
        {
            value = found;
            return true;
        }

        value = default;
        return false;
    }

    private static T? GetDiagnosticReference<T>(FormatException exception, string key)
        where T : class => TryReadDiagnostic<T>(exception, key, out var value) ? value : null;

    internal static int? GetDiagnosticInteger(FormatException exception, string key)
    {
        return TryReadDiagnostic<int>(exception, key, out var value) ? value : null;
    }

    internal static TException? FindInnerException<TException>(Exception exception)
        where TException : Exception
    {
        for (Exception? current = exception; current is not null; current = current.InnerException)
            if (current is TException result)
                return result;
        return null;
    }

    private static void ParseNode(
        BufferedElement element,
        int nodeIndex,
        MathBlockProgramBuilder builder,
        MathBlockOpenMathProfileDescriptor profile,
        List<MathBlockOperation> operations,
        List<MathBlockOpenMathOperationOccurrence> occurrences,
        Dictionary<string, MathBlockOpenMathSourceLocation>? sourceLocations,
        int maximumValueElements,
        ref int valueElementCount)
    {
        AddSourceLocation(
            sourceLocations,
            string.Concat("/program/nodes/", NodeIdentifier(nodeIndex)),
            element.Line,
            element.Column);
        RequireOnlyBufferedAttributes(element, "id");
        RequireBufferedElement(element, "OMA");
        if (!string.Equals(RequireBufferedAttribute(element, "id"), NodeIdentifier(nodeIndex), StringComparison.Ordinal))
            throw InvalidFormat(Code.InvalidNodeIdentifier, "An OpenMath node identifier is invalid.");

        var children = ReadBufferedChildren(element);
        if (children.Length == 0)
            throw InvalidFormat(Code.InvalidNodeCollection, "An OpenMath node is empty.");
        var head = ParseSymbol(children[0]);

        try
        {
            if (string.Equals(head.Dictionary, profile.ProgramDictionary, StringComparison.Ordinal) && string.Equals(head.Name, "input", StringComparison.Ordinal))
            {
                if (children.Length != NodeChildren.Length)
                    throw InvalidFormat(Code.InvalidInputNode, "An OpenMath input node is invalid.");
                var name = ParseName(children[1], "input");
                var type = ParseType(children[2], profile);
                if (builder.Input(name, type) != nodeIndex)
                    throw InvalidFormat(Code.InvalidNodeOrder, "The OpenMath input order is invalid.");
                return;
            }

            if (string.Equals(head.Dictionary, profile.ProgramDictionary, StringComparison.Ordinal) && string.Equals(head.Name, "constant", StringComparison.Ordinal))
            {
                if (children.Length != NodeChildren.Length)
                    throw InvalidFormat(Code.InvalidConstantNode, "An OpenMath constant node is invalid.");
                var type = ParseType(children[1], profile);
                var elements = GetValueElementCount(children[2], type.Kind);
                if (elements > maximumValueElements - valueElementCount)
                    throw InvalidFormat(Code.ValueElementLimitExceeded, "The OpenMath source exceeds the value-element limit.");
                valueElementCount += (int)elements;
                var value = ParseValue(children[2], type, profile);
                if (builder.Constant(value) != nodeIndex)
                    throw InvalidFormat(Code.InvalidNodeOrder, "The OpenMath constant order is invalid.");
                return;
            }

            if (!string.Equals(head.Dictionary, profile.OperationDictionary, StringComparison.Ordinal) ||
                !profile.OperationSymbols.TryGetValue(head.Name, out var operation))
            {
                throw CreateUnsupportedOperationException(profile, head);
            }

            var inputCount = children.Length - 1;
            if (inputCount != operation.Arity)
                throw InvalidFormat(Code.OperationArityMismatch, "An OpenMath operation has the wrong arity.");
            var inputs = new int[inputCount];
            for (var inputIndex = 0; inputIndex < inputCount; inputIndex++)
                inputs[inputIndex] = ParseReference(
                    children[inputIndex + 1],
                    nodeIndex,
                    true);
            if (builder.Apply(operation.Identifier, operation.Version, inputs) != nodeIndex)
                throw InvalidFormat(Code.InvalidNodeOrder, "The OpenMath operation order is invalid.");
            operations.Add(operation);
            var symbol = new MathBlockOpenMathOperationSymbol(profile.OperationDictionary, head.Name);
            occurrences.Add(new MathBlockOpenMathOperationOccurrence(
                occurrences.Count,
                nodeIndex,
                operation,
                symbol));
            AddSourceLocation(
                sourceLocations,
                string.Concat("/program/nodes/", NodeIdentifier(nodeIndex), "/operation"),
                children[0].Line,
                children[0].Column);
        }
        catch (ArgumentException exception)
        {
            throw InvalidFormat(Code.InvalidNodeCollection, "An OpenMath node is invalid.", exception);
        }
        catch (KeyNotFoundException exception)
        {
            throw InvalidFormat(Code.UnsupportedOperationSymbol, "An OpenMath operation is not registered.", exception);
        }
        catch (InvalidOperationException exception)
        {
            throw InvalidFormat(Code.IncompatibleNodeTypes, "An OpenMath node has incompatible types.", exception);
        }
        catch (ArithmeticException exception)
        {
            // The result has no such unit.
            throw InvalidFormat(Code.IncompatibleNodeTypes, "An OpenMath node has incompatible types.", exception);
        }
    }

    private static FormatException CreateUnsupportedOperationException(
        MathBlockOpenMathProfileDescriptor profile,
        OpenMathSymbol head)
    {
        if (string.Equals(head.Dictionary, profile.OperationDictionary, StringComparison.Ordinal) &&
            MathBlockInterchangeProfiles.TryParseOperationSymbolName(head.Name, out var identifier, out var version))
        {
            var versions = MathBlockInterchangeProfiles.GetRegisteredVersions(profile.Registry, identifier);
            if (versions.Length > 0 && Array.IndexOf(versions, version) < 0)
            {
                var requestedVersion = version.ToString(CultureInfo.InvariantCulture);
                var versionsText = MathBlockInterchangeProfiles.FormatVersions(versions);
                var refusal = InvalidFormat(Code.UnsupportedOperationSymbol,
                    $"OpenMath operation '{identifier}@{requestedVersion}' is not registered; available version(s): {versionsText}.");
                refusal.Data[UnregisteredVersionKey] = true;
                return refusal;
            }
        }
        return InvalidFormat(Code.UnsupportedOperationSymbol, "An OpenMath operation symbol is not supported.");
    }

    private static void ParseOutput(
        BufferedElement element,
        MathBlockProgramBuilder builder,
        int nodeCount,
        int outputIndex,
        Dictionary<string, MathBlockOpenMathSourceLocation>? sourceLocations,
        MathBlockOpenMathProfileDescriptor profile)
    {
        AddSourceLocation(
            sourceLocations,
            string.Concat(
                "/program/outputs/",
                outputIndex.ToString(CultureInfo.InvariantCulture)),
            element.Line,
            element.Column);
        RequireOnlyBufferedAttributes(element);
        var children = ReadBufferedApplication(element);
        if (children.Length != NodeChildren.Length)
            throw InvalidFormat(Code.InvalidOutput, "An OpenMath output is invalid.");
        RequireParsedSymbol(children[0], profile.ProgramDictionary, "output");
        var name = ParseName(children[1], "output");
        var node = ParseReference(children[2], nodeCount);
        try
        {
            builder.Output(name, node);
        }
        catch (ArgumentException exception)
        {
            throw InvalidFormat(Code.InvalidOutput, "An OpenMath output is invalid.", exception);
        }
    }

    private static void AddSourceLocation(
        Dictionary<string, MathBlockOpenMathSourceLocation>? locations,
        string profilePath,
        int line,
        int column)
    {
        if (locations is null)
            return;
        locations.Add(
            profilePath,
            new MathBlockOpenMathSourceLocation(profilePath, line, column));
    }

    private static MathBlockType ParseType(
        BufferedElement element,
        MathBlockOpenMathProfileDescriptor profile)
    {
        RequireOnlyBufferedAttributes(element);
        var children = ReadBufferedApplication(element);
        if (children.Length != TypeChildren.Length)
            throw InvalidFormat(Code.UnsupportedType, "An OpenMath type is invalid.");
        RequireParsedSymbol(children[0], profile.TypeDictionary, "type");
        var kindSymbol = ParseSymbol(children[1]);
        if (!string.Equals(kindSymbol.Dictionary, profile.TypeDictionary, StringComparison.Ordinal))
            throw InvalidFormat(Code.InvalidValueKind, "An OpenMath value kind is invalid.");
        var type = new MathBlockType(
            ReadKind(kindSymbol.Name),
            ParseUnit(children[2], profile),
            ParseInteger(children[3]),
            ParseInteger(children[4]));
        RequireSupportedType(type, true);
        return type;
    }

    private static MathBlockUnit ParseUnit(
        BufferedElement element,
        MathBlockOpenMathProfileDescriptor profile)
    {
        RequireOnlyBufferedAttributes(element);
        var children = ReadBufferedApplication(element);
        if (children.Length != UnitChildren.Length)
            throw InvalidFormat(Code.InvalidUnit, "An OpenMath unit is invalid.");
        RequireParsedSymbol(children[0], profile.TypeDictionary, "unit");
        return new MathBlockUnit(
            ParseRational(children[1], profile),
            ParseRational(children[2], profile),
            ParseRational(children[3], profile),
            ParseRational(children[4], profile));
    }

    private static MathRational ParseRational(
        BufferedElement element,
        MathBlockOpenMathProfileDescriptor profile)
    {
        RequireOnlyBufferedAttributes(element);
        var children = ReadBufferedApplication(element);
        if (children.Length != RationalChildren.Length)
            throw InvalidFormat(Code.InvalidRational, "An OpenMath rational is invalid.");
        RequireParsedSymbol(children[0], profile.TypeDictionary, "rational");
        var numerator = ParseInteger(children[1]);
        var denominator = ParseInteger(children[2]);
        if (denominator <= 0)
            throw InvalidFormat(Code.InvalidRational, "An OpenMath rational denominator must be positive.");
        try
        {
            var result = new MathRational(numerator, denominator);
            if (result.Numerator != numerator || result.Denominator != denominator)
                throw InvalidFormat(Code.InvalidRational, "An OpenMath rational must be normalized.");
            return result;
        }
        catch (ArithmeticException exception)
        {
            throw InvalidFormat(Code.InvalidRational, "An OpenMath rational is outside the supported range.", exception);
        }
    }

    private static MathBlockValue ParseValue(
        BufferedElement element,
        MathBlockType type,
        MathBlockOpenMathProfileDescriptor profile)
    {
        MathBlockValue value;
        try
        {
            var source = new ProfileValueSource(type, profile);
            value = type.Kind switch
            {
                MathBlockValueKind.Scalar => MathBlockValue.Scalar(ParseDouble(element), type.Unit),
                MathBlockValueKind.Boolean => MathBlockValue.Boolean(ParseBoolean(element, profile)),
                MathBlockValueKind.Complex => MathBlockValue.Complex(
                    MathBlockValueReader.Complex(element, source), type.Unit),
                MathBlockValueKind.Vector => MathBlockValueReader.Vector(
                    ReadBufferedValueApplication(element, "vector", profile), source, type.Unit),
                MathBlockValueKind.Matrix => MathBlockValueReader.Matrix(
                    ReadBufferedValueApplication(element, "matrix", profile), source, type.Unit),
                MathBlockValueKind.ComplexVector => MathBlockValueReader.ComplexVector(
                    ReadBufferedValueApplication(element, "complex-vector", profile), source, type.Unit),
                MathBlockValueKind.ComplexMatrix => MathBlockValueReader.ComplexMatrix(
                    ReadBufferedValueApplication(element, "complex-matrix", profile), source, type.Unit),
                MathBlockValueKind.PointSet => MathBlockValueReader.PointSet(
                    ReadBufferedValueApplication(element, "point-set", profile), source, type.Unit),
                MathBlockValueKind.Graph => MathBlockValueReader.Graph(
                    ReadBufferedValueApplication(element, "graph", profile), source, type.Unit),
                MathBlockValueKind.RunSet => MathBlockValueReader.RunSet(
                    ReadBufferedValueApplication(element, "run-set", profile), source, type.Unit),
                MathBlockValueKind.BooleanVector => MathBlockValueReader.BooleanVector(
                    ReadBufferedValueApplication(element, "boolean-vector", profile), source),
                _ => throw InvalidFormat(Code.InvalidValueKind, "The OpenMath constant value kind is not supported.")
            };
        }
        catch (ArgumentException exception)
        {
            throw InvalidFormat(Code.InvalidValue, "An OpenMath constant is invalid.", exception);
        }
        catch (InvalidDataException exception)
        {
            throw InvalidFormat(Code.InvalidValue, "An OpenMath constant is invalid.", exception);
        }

        if (!value.IsValid || value.Type != type)
            throw InvalidFormat(Code.InvalidValue, "An OpenMath constant does not match its type.");
        return value;
    }

    private static long GetValueElementCount(
        BufferedElement element,
        MathBlockValueKind kind) => kind switch
        {
            MathBlockValueKind.Scalar or
            MathBlockValueKind.Boolean or
            MathBlockValueKind.Complex => MathBlockSampleSizes.Single,
            MathBlockValueKind.Graph => GetGraphElementCount(element),
            MathBlockValueKind.Vector or
            MathBlockValueKind.Matrix or
            MathBlockValueKind.ComplexVector or
            MathBlockValueKind.ComplexMatrix or
            MathBlockValueKind.PointSet or
            MathBlockValueKind.RunSet or
            MathBlockValueKind.BooleanVector => Math.Max(0, element.Children.Length - MathBlockSampleSizes.Single),
            _ => 0
        };

    // Each vertex takes a place in the results of the graph operations, so it counts like an edge.
    private static long GetGraphElementCount(BufferedElement element) => element.Children.Length < MathBlockSampleSizes.Pair
        ? 0
        : (long)Math.Max(0, ParseInteger(element.Children[1])) + element.Children.Length - MathBlockSampleSizes.Pair;

    // The matrix shape of a profile value is the one of its type.
    private readonly struct ProfileValueSource(
        MathBlockType type,
        MathBlockOpenMathProfileDescriptor profile) : IMathBlockValueSource<BufferedElement>
    {
        public string Subject => "An OpenMath";

        public FormatException Invalid(string noun) => InvalidFormat(Code.InvalidValue, $"{Subject} {noun} is invalid.");

        public float Number(BufferedElement item) => ParseDouble(item);

        public int Integer(BufferedElement item) => ParseInteger(item);

        public bool Boolean(BufferedElement item) => ParseBoolean(item, profile);

        public BufferedElement[] Application(BufferedElement item, string symbol, string noun, int length)
        {
            var children = ReadBufferedValueApplication(item, symbol, profile);
            if (children.Length != length)
                throw Invalid(noun);
            return children;
        }

        public (int Rows, int Columns, int First) MatrixShape(BufferedElement[] children, string noun)
        {
            RequireMatrixElementCount(type, children.Length - 1);
            return (type.Rows, type.Columns, 1);
        }
    }

    private static BufferedElement[] ReadBufferedValueApplication(
        BufferedElement element,
        string name,
        MathBlockOpenMathProfileDescriptor profile)
    {
        RequireOnlyBufferedAttributes(element);
        var children = ReadBufferedApplication(element);
        RequireParsedSymbol(children[0], profile.ValueDictionary, name);
        return children;
    }

    private static float ParseDouble(BufferedElement element)
    {
        RequireBufferedElement(element, "OMF");
        RequireOnlyBufferedAttributes(element, "hex");
        RequireNoBufferedContent(element);
        var text = RequireBufferedAttribute(element, "hex");
        if (text.Length != HexDoubleDigits || !string.Equals(text, text.ToUpperInvariant(), StringComparison.Ordinal) ||
            !ulong.TryParse(
                text,
                NumberStyles.AllowHexSpecifier,
                CultureInfo.InvariantCulture,
                out var bits))
        {
            throw InvalidFormat(Code.InvalidBinary64, "An OpenMath float has an invalid hexadecimal value.");
        }
        // An OpenMath float is a binary64 pattern; a single written by this library is widened exactly, and any other value is rounded to the nearest single.
        var wide = BitConverter.Int64BitsToDouble(unchecked((long)bits));
        var value = (float)wide;
        if (!float.IsFinite(value))
            throw InvalidFormat(Code.NonfiniteBinary64, "An OpenMath float must be finite and within the single-precision range.");
        return value;
    }

    private static bool ParseBoolean(
        BufferedElement element,
        MathBlockOpenMathProfileDescriptor profile)
    {
        var symbol = ParseSymbol(element);
        if (!string.Equals(symbol.Dictionary, profile.ValueDictionary, StringComparison.Ordinal))
            throw InvalidFormat(Code.InvalidValue, "An OpenMath Boolean value is invalid.");
        return symbol.Name switch
        {
            "true" => true,
            "false" => false,
            _ => throw InvalidFormat(Code.InvalidValue, "An OpenMath Boolean value is invalid.")
        };
    }

    private static int ParseInteger(BufferedElement element)
    {
        RequireBufferedElement(element, "OMI");
        RequireOnlyBufferedAttributes(element);
        var text = RequireBufferedTextOnly(element);
        if (!int.TryParse(
                text,
                NumberStyles.AllowLeadingSign,
                CultureInfo.InvariantCulture,
                out var value) ||
!string.Equals(text, value.ToString(CultureInfo.InvariantCulture), StringComparison.Ordinal))
        {
            throw InvalidFormat(Code.InvalidValue, "An OpenMath integer is invalid.");
        }
        return value;
    }

    private static string ParseName(BufferedElement element, string role)
    {
        RequireBufferedElement(element, "OMSTR");
        RequireOnlyBufferedAttributes(element);
        var value = RequireBufferedTextOnly(element);
        if (string.IsNullOrWhiteSpace(value) || !string.Equals(value, value.Trim(), StringComparison.Ordinal) || value.Contains('\r', StringComparison.Ordinal))
            throw InvalidFormat(Code.InvalidValue, $"An OpenMath {role} name is invalid.");
        return value;
    }

    private static int ParseReference(
        BufferedElement element,
        int maximumExclusive,
        bool forwardReference = false)
    {
        RequireBufferedElement(element, "OMR");
        RequireOnlyBufferedAttributes(element, "href");
        RequireNoBufferedContent(element);
        var href = RequireBufferedAttribute(element, "href");
        if (!href.StartsWith("#n", StringComparison.Ordinal) ||
            !int.TryParse(
                href.AsSpan(2),
                NumberStyles.None,
                CultureInfo.InvariantCulture,
                out var nodeIndex) ||
            nodeIndex < 0 ||
!string.Equals(href, string.Concat("#", NodeIdentifier(nodeIndex)), StringComparison.Ordinal))
        {
            throw InvalidFormat(Code.InvalidReference, "An OpenMath node reference is invalid.");
        }
        if (nodeIndex >= maximumExclusive)
        {
            throw InvalidFormat(
                forwardReference ? Code.ForwardReference : Code.InvalidReference,
                "An OpenMath node reference is invalid.");
        }
        return nodeIndex;
    }

    private static BufferedElement[] ReadBufferedApplication(BufferedElement element)
    {
        RequireBufferedElement(element, "OMA");
        var children = ReadBufferedChildren(element);
        if (children.Length == 0)
            throw InvalidFormat(Code.InvalidProgramEnvelope, "An OpenMath application is empty.");
        return children;
    }

    private static OpenMathSymbol ParseSymbol(BufferedElement element)
    {
        RequireBufferedElement(element, "OMS");
        RequireOnlyBufferedAttributes(element, "cd", "name");
        RequireNoBufferedContent(element);
        return new OpenMathSymbol(
            RequireBufferedAttribute(element, "cd"),
            RequireBufferedAttribute(element, "name"));
    }

    private static void RequireParsedSymbol(
        BufferedElement element,
        string dictionary,
        string name)
    {
        var symbol = ParseSymbol(element);
        if (!string.Equals(symbol.Dictionary, dictionary, StringComparison.Ordinal) || !string.Equals(symbol.Name, name, StringComparison.Ordinal))
            throw InvalidFormat(Code.InvalidValue, "An OpenMath symbol is invalid.");
    }

    private static BufferedElement[] ReadBufferedChildren(BufferedElement element)
    {
        if (element.HasUnsupportedContent || !IsXmlWhitespace(element.Text))
            throw InvalidFormat(Code.InvalidValue, "OpenMath element content is invalid.");
        return element.Children;
    }

    private static void RequireNoBufferedContent(BufferedElement element)
    {
        if (element.Children.Length != 0 ||
            element.HasUnsupportedContent ||
            !IsXmlWhitespace(element.Text))
        {
            throw InvalidFormat(Code.InvalidValue, "An OpenMath token contains unsupported content.");
        }
    }

    private static string RequireBufferedTextOnly(BufferedElement element)
    {
        if (element.Children.Length != 0 || element.HasUnsupportedContent)
            throw InvalidFormat(Code.InvalidValue, "An OpenMath token contains unsupported content.");
        return element.Text;
    }

    private static void RequireBufferedElement(BufferedElement element, string localName)
    {
        if (!string.Equals(element.LocalName, localName, StringComparison.Ordinal) || !string.Equals(element.NamespaceName, NamespaceUri, StringComparison.Ordinal))
            throw InvalidFormat(Code.UnexpectedElement, $"Expected the OpenMath {localName} element.");
    }

    private static string RequireBufferedAttribute(BufferedElement element, string name) =>
        FindBufferedAttribute(element, name) ??
        throw InvalidFormat(Code.MissingAttribute, $"The OpenMath {name} attribute is missing.");

    private static string? FindBufferedAttribute(BufferedElement element, string name)
    {
        for (var index = 0; index < element.Attributes.Count; index++)
        {
            var attribute = element.Attributes[index];
            if (attribute.NamespaceName.Length == 0 && string.Equals(attribute.LocalName, name, StringComparison.Ordinal))
                return attribute.Value;
        }
        return null;
    }

    private static void RequireOnlyBufferedAttributes(
        BufferedElement element,
        params string[] names)
    {
        var attributes = element.Attributes;
        for (var attributeIndex = 0; attributeIndex < attributes.Count; attributeIndex++)
        {
            var attribute = attributes[attributeIndex];
            if (attribute.IsNamespaceDeclaration)
                continue;
            if (attribute.NamespaceName.Length != 0)
                throw InvalidFormat(Code.UnsupportedAttributeNamespace, "An OpenMath attribute namespace is invalid.");

            var supported = false;
            for (var nameIndex = 0; nameIndex < names.Length; nameIndex++)
            {
                if (!string.Equals(attribute.LocalName, names[nameIndex], StringComparison.Ordinal))
                    continue;
                supported = true;
                break;
            }
            if (!supported)
                throw InvalidFormat(Code.UnsupportedAttribute, "An OpenMath attribute is not supported.");
        }
    }

    // The document is first built as a tree and then read by the walk in Complete.
    private sealed class OpenMathTreeReader(
        OpenMathImportOptionsSnapshot options,
        bool byteInput)
    {
        // UGG override: UGG7001
        // Why: the root, the program and a node or output collection are the elements that hold the program.
        private const int HoldingDepth = 3;

        private readonly Stack<ElementFrame> frames = new();
        private (BufferedElement Element, MathBlockOpenMathProfileDescriptor Profile)? root;
        private MathBlockOpenMathProfileDescriptor? profile;

        public void Accept(XmlReader reader, string? asynchronousValue = null)
        {
            switch (reader.NodeType)
            {
                case XmlNodeType.Element:
                    StartElement(reader);
                    return;
                case XmlNodeType.EndElement:
                    CompleteElement(frames.Pop().ToElement());
                    return;
                case XmlNodeType.Text:
                case XmlNodeType.CDATA:
                case XmlNodeType.Whitespace:
                case XmlNodeType.SignificantWhitespace:
                    AddText(asynchronousValue ?? reader.Value);
                    return;
                case XmlNodeType.XmlDeclaration:
                    if (byteInput &&
                        reader.GetAttribute("encoding") is { } encoding &&
                        !string.Equals(encoding, "utf-8", StringComparison.OrdinalIgnoreCase))
                    {
                        throw InvalidFormat(
                            Code.UnsupportedEncoding,
                            "The OpenMath byte source uses an unsupported encoding.");
                    }
                    return;
                case XmlNodeType.None:
                    return;
                default:
                    if (!frames.TryPeek(out var frame))
                        throw InvalidFormat(Code.UnsupportedDocumentContent, "The OpenMath document contains unsupported content.");
                    frame.HasUnsupportedContent = true;
                    return;
            }
        }

        // A failure met while reading stands outside the root element: before it, when there is no tree,
        // or after it, where a failure inside the root element goes first.
        public MathBlockOpenMathImportResult Complete(FormatException? failure, CancellationToken cancellationToken)
        {
            var result = root is { } tree ? Walk(tree.Element, tree.Profile, cancellationToken) : null;
            if (failure is not null)
                throw failure;
            return result ?? throw InvalidFormat(Code.InvalidXml, "The OpenMath source is not valid XML.");
        }

        private void StartElement(XmlReader reader)
        {
            var element = ReadElement(reader);
            ElementFrame frame;
            if (frames.TryPeek(out var parent))
            {
                // The node and output collections keep their symbol and one item more than the limit,
                // which is enough to report it.
                var limit = parent.IsProgram
                    ? parent.ChildCount switch
                    {
                        ProgramNodesPosition => options.MaximumNodes,
                        ProgramOutputsPosition => options.MaximumOutputs,
                        _ => int.MaxValue
                    }
                    : int.MaxValue;
                // UGG override: UGG7001
                // Why: the program application is the first child of the root, so only the root is open above it.
                var isProgram = frames.Count == 1 && parent.ChildCount == 0;
                frame = new ElementFrame(element, isProgram, limit);
            }
            else
            {
                profile = SelectRootProfile(element, options.Profiles);
                frame = new ElementFrame(element, false, int.MaxValue);
            }

            if (reader.IsEmptyElement)
                CompleteElement(frame.ToElement());
            else
                frames.Push(frame);
        }

        private void CompleteElement(BufferedElement element)
        {
            if (frames.TryPeek(out var parent))
                parent.Add(element);
            else if (profile is not null)
                root = (element, profile);
        }

        private void AddText(string value)
        {
            // White space between the elements that hold the program is not kept.
            if (frames.TryPeek(out var frame) && (frames.Count > HoldingDepth || !IsXmlWhitespace(value)))
                frame.AddText(value);
        }

        private MathBlockOpenMathImportResult Walk(
            BufferedElement element,
            MathBlockOpenMathProfileDescriptor selected,
            CancellationToken cancellationToken)
        {
            var rootChildren = ReadBufferedChildren(element);
            if (rootChildren.Length != RootChildren.Length)
                throw InvalidFormat(Code.InvalidProgramEnvelope, "The OpenMath root must contain one object.");

            var program = rootChildren[0];
            RequireOnlyBufferedAttributes(program);
            var parts = ReadBufferedApplication(program);
            if (parts.Length != ProgramChildCount)
                throw InvalidFormat(Code.InvalidProgramEnvelope, "The OpenMath program must contain nodes and outputs.");
            RequireParsedSymbol(parts[0], selected.ProgramDictionary, "program");

            var builder = new MathBlockProgramBuilder(selected.Registry);
            var operations = new List<MathBlockOperation>();
            var occurrences = new List<MathBlockOpenMathOperationOccurrence>();
            var sourceLocations = options.CaptureSourceLocations
                ? new Dictionary<string, MathBlockOpenMathSourceLocation>(StringComparer.Ordinal)
                : null;
            var nodeCount = WalkNodes(parts[ProgramNodesPosition], selected, builder, operations, occurrences, sourceLocations, cancellationToken);
            WalkOutputs(parts[ProgramOutputsPosition], selected, builder, nodeCount, sourceLocations);

            try
            {
                return new MathBlockOpenMathImportResult(
                    builder.Build(),
                    selected,
                    operations,
                    occurrences,
                    sourceLocations);
            }
            catch (InvalidOperationException exception)
            {
                throw InvalidFormat(Code.InvalidProgram, "The OpenMath program is invalid.", exception);
            }
        }

        private int WalkNodes(
            BufferedElement collection,
            MathBlockOpenMathProfileDescriptor selected,
            MathBlockProgramBuilder builder,
            List<MathBlockOperation> operations,
            List<MathBlockOpenMathOperationOccurrence> occurrences,
            Dictionary<string, MathBlockOpenMathSourceLocation>? sourceLocations,
            CancellationToken cancellationToken)
        {
            RequireOnlyBufferedAttributes(collection);
            var children = ReadBufferedApplication(collection);
            RequireParsedSymbol(children[0], selected.ProgramDictionary, "nodes");
            var valueElementCount = 0;
            for (var index = 0; index < children.Length - 1; index++)
            {
                cancellationToken.ThrowIfCancellationRequested();
                if (index >= options.MaximumNodes)
                    throw InvalidFormat(Code.NodeLimitExceeded, "The OpenMath source exceeds the node limit.");
                var node = children[index + 1];
                try
                {
                    ParseNode(
                        node,
                        index,
                        builder,
                        selected,
                        operations,
                        occurrences,
                        sourceLocations,
                        options.MaximumValueElements,
                        ref valueElementCount);
                }
                catch (FormatException exception)
                {
                    AttachNodeDiagnosticContext(exception, node, index, selected);
                    throw;
                }
            }
            return children.Length - 1;
        }

        private void WalkOutputs(
            BufferedElement collection,
            MathBlockOpenMathProfileDescriptor selected,
            MathBlockProgramBuilder builder,
            int nodeCount,
            Dictionary<string, MathBlockOpenMathSourceLocation>? sourceLocations)
        {
            RequireOnlyBufferedAttributes(collection);
            var children = ReadBufferedApplication(collection);
            if (children.Length < ProgramPrefixCount)
                throw InvalidFormat(Code.InvalidProgramEnvelope, "The OpenMath program requires an output.");
            RequireParsedSymbol(children[0], selected.ProgramDictionary, "outputs");
            for (var index = 0; index < children.Length - 1; index++)
            {
                if (index >= options.MaximumOutputs)
                    throw InvalidFormat(Code.OutputLimitExceeded, "The OpenMath source exceeds the output limit.");
                var output = children[index + 1];
                try
                {
                    ParseOutput(output, builder, nodeCount, index, sourceLocations, selected);
                }
                catch (FormatException exception)
                {
                    AttachElementDiagnosticContext(
                        exception,
                        output,
                        string.Concat("/program/outputs/", index.ToString(CultureInfo.InvariantCulture)),
                        null);
                    throw;
                }
            }
        }

        private static void AttachNodeDiagnosticContext(
            FormatException exception,
            BufferedElement node,
            int nodeIndex,
            MathBlockOpenMathProfileDescriptor profile)
        {
            AttachElementDiagnosticContext(
                exception,
                node,
                string.Concat("/program/nodes/", NodeIdentifier(nodeIndex)),
                nodeIndex);
            if (node.Children.Length == 0)
                return;
            var head = node.Children[0];
            if (!string.Equals(head.LocalName, "OMS", StringComparison.Ordinal) || !string.Equals(head.NamespaceName, NamespaceUri, StringComparison.Ordinal))
                return;
            var dictionary = FindBufferedAttribute(head, "cd");
            var symbol = FindBufferedAttribute(head, "name");
            if (dictionary is not null)
                exception.Data[DiagnosticDictionaryKey] = dictionary;
            if (symbol is not null)
                exception.Data[DiagnosticSymbolKey] = symbol;
            if (string.Equals(dictionary, profile.OperationDictionary, StringComparison.Ordinal) &&
                symbol is not null &&
                profile.OperationSymbols.TryGetValue(symbol, out var operation))
            {
                exception.Data[DiagnosticOperationKey] = operation.Identity;
            }
        }

        private static void AttachElementDiagnosticContext(
            FormatException exception,
            BufferedElement element,
            string profilePath,
            int? nodeIndex)
        {
            if (element.Line > 0)
                exception.Data[DiagnosticLineKey] = element.Line;
            if (element.Column > 0)
                exception.Data[DiagnosticColumnKey] = element.Column;
            exception.Data[DiagnosticPathKey] = profilePath;
            if (nodeIndex is not null)
                exception.Data[DiagnosticNodeKey] = nodeIndex.Value;
        }

        // The content dictionary base selects the profile; its group must then match that
        // profile. Profiles are tried in ascending order, so a Profile 1 document never
        // constructs a higher profile.
        private static MathBlockOpenMathProfileDescriptor SelectRootProfile(
            BufferedElement element,
            Lazy<MathBlockOpenMathProfileDescriptor>[] profiles)
        {
            RequireBufferedElement(element, "OMOBJ");
            RequireOnlyBufferedAttributes(element, "version", "cdbase", "cdgroup");
            if (!string.Equals(RequireBufferedAttribute(element, "version"), StandardVersion, StringComparison.Ordinal))
                throw InvalidFormat(Code.UnsupportedOpenMathVersion, "The OpenMath version is not supported.");
            var contentDictionaryBase = RequireBufferedAttribute(element, "cdbase");
            MathBlockOpenMathProfileDescriptor? selected = null;
            for (var index = 0; index < profiles.Length && selected is null; index++)
            {
                var candidate = profiles[index].Value;
                if (string.Equals(contentDictionaryBase, candidate.ContentDictionaryBase, StringComparison.Ordinal))
                    selected = candidate;
            }
            if (selected is null)
                throw InvalidFormat(Code.UnsupportedContentDictionaryBase, "The OpenMath content dictionary base is not supported.");
            if (!string.Equals(RequireBufferedAttribute(element, "cdgroup"), selected.ContentDictionaryGroup, StringComparison.Ordinal))
                throw InvalidFormat(Code.UnsupportedContentDictionaryGroup, "The OpenMath content dictionary group is not supported.");
            return selected;
        }

        // The element without its content, which ElementFrame adds.
        private static BufferedElement ReadElement(XmlReader reader)
        {
            var lineInfo = (IXmlLineInfo)reader;
            var line = lineInfo.HasLineInfo() ? lineInfo.LineNumber : 0;
            var column = lineInfo.HasLineInfo() ? lineInfo.LinePosition : 0;
            var localName = reader.LocalName;
            var namespaceName = reader.NamespaceURI;
            var attributes = new BufferedAttribute[reader.AttributeCount];
            var attributeIndex = 0;
            if (reader.MoveToFirstAttribute())
            {
                do
                {
                    var namespaceDeclaration = string.Equals(reader.Prefix, "xmlns", StringComparison.Ordinal) ||
                        (reader.Prefix.Length == 0 && string.Equals(reader.LocalName, "xmlns", StringComparison.Ordinal));
                    attributes[attributeIndex++] = new BufferedAttribute(
                        reader.LocalName,
                        reader.NamespaceURI,
                        reader.Value,
                        namespaceDeclaration);
                }
                while (reader.MoveToNextAttribute());
                reader.MoveToElement();
            }
            return new BufferedElement(localName, namespaceName, attributes, [], string.Empty, false, line, column);
        }
    }

    private sealed class ElementFrame(BufferedElement start, bool isProgram, int maximumItems)
    {
        private List<BufferedElement>? children;
        private string? text;
        private StringBuilder? textBuilder;

        public bool IsProgram { get; } = isProgram;
        public int ChildCount => children?.Count ?? 0;
        public bool HasUnsupportedContent { get; set; }

        // The first child is the symbol of a collection; the others are its items.
        public void Add(BufferedElement element)
        {
            // UGG override: UGG7001
            // Why: one child, the symbol, is not an item.
            if (ChildCount - 1 <= maximumItems)
                (children ??= []).Add(element);
        }

        public void AddText(string value)
        {
            if (text is null)
            {
                text = value;
                return;
            }
            textBuilder ??= new StringBuilder(text);
            textBuilder.Append(value);
        }

        public BufferedElement ToElement() => start with
        {
            Children = children?.ToArray() ?? [],
            Text = textBuilder?.ToString() ?? text ?? string.Empty,
            HasUnsupportedContent = HasUnsupportedContent
        };
    }

    private readonly record struct BufferedAttribute(
        string LocalName,
        string NamespaceName,
        string Value,
        bool IsNamespaceDeclaration);

    private sealed record BufferedElement(
        string LocalName,
        string NamespaceName,
        IReadOnlyList<BufferedAttribute> Attributes,
        BufferedElement[] Children,
        string Text,
        bool HasUnsupportedContent,
        int Line,
        int Column);

    private readonly record struct OpenMathImportOptionsSnapshot(
        int MaximumDocumentCharacters,
        int MaximumDocumentBytes,
        int MaximumNodes,
        int MaximumOutputs,
        int MaximumValueElements,
        bool RequireCanonicalSource,
        bool CaptureSourceLocations,
        Lazy<MathBlockOpenMathProfileDescriptor>[] Profiles);
}
