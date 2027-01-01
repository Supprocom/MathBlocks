using System.Buffers;
using System.Diagnostics.CodeAnalysis;
using System.Globalization;
using System.Text;
using System.Xml;
using static Supprocom.MathBlocks.MathBlockInterchangeShapes;
using Code = Supprocom.MathBlocks.MathBlockOpenMathDiagnosticCode;

namespace Supprocom.MathBlocks;

public static partial class MathBlockOpenMath
{
    // UGG override: UGG7001
    // Why: the byte counts of the prefixes that HasPrefix compares; each is the number of bytes it takes.
    private const int TwoByteLength = 2, ThreeByteLength = 3, FourByteLength = 4;

    // UGG override: UGG7001
    // Why: XML ends a comment and a CDATA section by one character twice and then '>'.
    private const int DelimiterRepeat = 2;

    private const string DiagnosticLineKey = "MathBlocks.OpenMath.Line";
    private const string DiagnosticCodeKey = "MathBlocks.OpenMath.Code";
    private const string DiagnosticColumnKey = "MathBlocks.OpenMath.Column";
    private const string DiagnosticPathKey = "MathBlocks.OpenMath.ProfilePath";
    private const string DiagnosticNodeKey = "MathBlocks.OpenMath.NodeIndex";
    private const string DiagnosticOperationKey = "MathBlocks.OpenMath.Operation";
    private const string DiagnosticDictionaryKey = "MathBlocks.OpenMath.Dictionary";
    private const string DiagnosticSymbolKey = "MathBlocks.OpenMath.Symbol";
    private const string CommentStart = "<!--";
    private const string CDataStart = "<![CDATA[";
    private const string ProcessingInstructionStart = "<?";
    private const string ProhibitedDtdPrefix = "<!D";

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
        var result = ImportForward(source, snapshot);
        if (snapshot.RequireCanonicalSource &&
            !string.Equals(source, ExportCore(result.Program, result.Profile), StringComparison.Ordinal))
        {
            throw InvalidFormat(Code.NoncanonicalSourceRequired, "The OpenMath source must use the canonical form.");
        }
        return result;
    }

    /// <summary>Imports a Profile 1 or Profile 2 document from contiguous UTF-8 bytes.</summary>
    public static unsafe MathBlockOpenMathImportResult ImportUtf8(
        ReadOnlySpan<byte> source,
        MathBlockOpenMathImportOptions? options = null)
    {
        var snapshot = CreateOptionsSnapshot(options);
        if (source.Length == 0)
            throw InvalidFormat(Code.SourceEmpty, "The OpenMath source is empty.");
        if (source.Length > snapshot.MaximumDocumentBytes)
            throw InvalidFormat(Code.DocumentByteLimitExceeded, "The OpenMath source exceeds the byte limit.");

        fixed (byte* pointer = source)
        {
            using var stream = new UnmanagedMemoryStream(
                pointer,
                source.Length,
                source.Length,
                FileAccess.Read);
            return ReadUtf8Core(stream, snapshot, false);
        }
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
        return ReadUtf8Core(source, snapshot, false);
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
        try
        {
            return await ReadUtf8CoreAsync(source, snapshot, cancellationToken)
                .ConfigureAwait(false);
        }
        catch (DecoderFallbackException exception)
        {
            throw InvalidFormat(Code.InvalidUtf8, "The OpenMath UTF-8 source is invalid.", exception);
        }
        catch (OpenMathByteLimitException)
        {
            throw InvalidFormat(Code.DocumentByteLimitExceeded, "The OpenMath source exceeds the byte limit.");
        }
        catch (OpenMathCharacterLimitException)
        {
            throw InvalidFormat(Code.DocumentCharacterLimitExceeded, "The OpenMath source exceeds the character limit.");
        }
    }

    /// <summary>Reads one Profile 1 or Profile 2 document from a caller-owned character reader.</summary>
    public static MathBlockOpenMathImportResult Read(
        TextReader source,
        MathBlockOpenMathImportOptions? options = null)
    {
        ArgumentNullException.ThrowIfNull(source);
        var snapshot = CreateOptionsSnapshot(options);
        using var limited = new LimitedTextReader(
            source,
            snapshot.MaximumDocumentCharacters,
            false,
            snapshot.RequireCanonicalSource,
            default);
        using var xmlReader = XmlReader.Create(
            limited,
            CreateReaderSettings(snapshot.MaximumDocumentCharacters));
        var result = ReadForward(xmlReader, snapshot, false, () => limited.UnitsRead == 0);
        RequireCanonicalText(result, limited.CapturedText, snapshot);
        return result;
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
        using var limited = new LimitedTextReader(
            source,
            snapshot.MaximumDocumentCharacters,
            true,
            snapshot.RequireCanonicalSource,
            cancellationToken);
        var prefix = await ReadCharacterPrefixAsync(
                limited,
                snapshot.MaximumDocumentCharacters,
                cancellationToken)
            .ConfigureAwait(false);
        using var replay = new PrefixReplayTextReader(limited, prefix.Buffer, prefix.Count);
        using var xmlReader = XmlReader.Create(
            replay,
            CreateReaderSettings(snapshot.MaximumDocumentCharacters, true));
        var result = await ReadForwardAsync(
                xmlReader,
                snapshot,
                false,
                () => limited.UnitsRead == 0,
                cancellationToken)
            .ConfigureAwait(false);
        RequireCanonicalText(result, limited.CapturedText, snapshot);
        return result;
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

    private static MathBlockOpenMathImportAttempt NullSourceAttempt() =>
        MathBlockOpenMathImportAttempt.Failure(new MathBlockOpenMathDiagnostic(
            MathBlockOpenMathDiagnosticCode.SourceNull,
            "The OpenMath source is null."));

    private static MathBlockOpenMathImportResult ImportForward(
        string source,
        OpenMathImportOptionsSnapshot snapshot)
    {
        using var textReader = new StringReader(source);
        using var limited = new LimitedTextReader(
            textReader,
            snapshot.MaximumDocumentCharacters,
            false,
            false,
            default);
        using var xmlReader = XmlReader.Create(
            limited,
            CreateReaderSettings(snapshot.MaximumDocumentCharacters));
        return ReadForward(xmlReader, snapshot, false);
    }

    private static MathBlockOpenMathImportResult ReadForward(
        XmlReader reader,
        OpenMathImportOptionsSnapshot snapshot,
        bool byteInput,
        Func<bool>? sourceIsEmpty = null)
    {
        var parser = new OpenMathTreeReader(snapshot, byteInput);
        FormatException? semanticException = null;
        try
        {
            while (reader.Read())
            {
                if (semanticException is not null)
                    continue;
                try
                {
                    parser.Accept(reader);
                }
                catch (FormatException exception)
                {
                    semanticException = exception;
                }
            }
            if (sourceIsEmpty?.Invoke() == true)
                throw InvalidFormat(Code.SourceEmpty, "The OpenMath source is empty.");
            return parser.Complete(semanticException);
        }
        catch (OpenMathCharacterLimitException)
        {
            throw InvalidFormat(Code.DocumentCharacterLimitExceeded, "The OpenMath source exceeds the character limit.");
        }
        catch (OpenMathByteLimitException)
        {
            throw InvalidFormat(Code.DocumentByteLimitExceeded, "The OpenMath source exceeds the byte limit.");
        }
        catch (DecoderFallbackException exception)
        {
            throw InvalidFormat(Code.InvalidUtf8, "The OpenMath UTF-8 source is invalid.", exception);
        }
        catch (XmlException exception)
        {
            if (sourceIsEmpty?.Invoke() == true)
                throw InvalidFormat(Code.SourceEmpty, "The OpenMath source is empty.");
            if (FindInnerException<OpenMathCharacterLimitException>(exception) is not null)
                throw InvalidFormat(Code.DocumentCharacterLimitExceeded, "The OpenMath source exceeds the character limit.");
            if (FindInnerException<OpenMathByteLimitException>(exception) is not null)
                throw InvalidFormat(Code.DocumentByteLimitExceeded, "The OpenMath source exceeds the byte limit.");
            if (FindInnerException<DecoderFallbackException>(exception) is { } decoder)
                throw InvalidFormat(Code.InvalidUtf8, "The OpenMath UTF-8 source is invalid.", decoder);
            if (FindInnerException<FormatException>(exception) is { } format &&
                TryReadDiagnostic<MathBlockOpenMathDiagnosticCode>(format, DiagnosticCodeKey, out var reported) &&
                reported == MathBlockOpenMathDiagnosticCode.UnsupportedDocumentContent)
            {
                throw UnsupportedDocumentContentFormat(exception);
            }
            throw InvalidFormat(Code.InvalidXml, "The OpenMath source is not valid XML.", exception);
        }
    }

    private static async Task<MathBlockOpenMathImportResult> ReadForwardAsync(
        XmlReader reader,
        OpenMathImportOptionsSnapshot snapshot,
        bool byteInput,
        Func<bool> sourceIsEmpty,
        CancellationToken cancellationToken)
    {
        var parser = new OpenMathTreeReader(snapshot, byteInput);
        FormatException? semanticException = null;
        try
        {
            while (await reader.ReadAsync().ConfigureAwait(false))
            {
                cancellationToken.ThrowIfCancellationRequested();
                if (semanticException is not null)
                    continue;
                try
                {
                    var value = reader.NodeType is
                        XmlNodeType.Text or
                        XmlNodeType.CDATA or
                        XmlNodeType.Whitespace or
                        XmlNodeType.SignificantWhitespace
                            ? await reader.GetValueAsync().ConfigureAwait(false)
                            : null;
                    parser.Accept(reader, value);
                }
                catch (FormatException exception)
                {
                    semanticException = exception;
                }
            }
            if (sourceIsEmpty())
                throw InvalidFormat(Code.SourceEmpty, "The OpenMath source is empty.");
            return parser.Complete(semanticException);
        }
        catch (OperationCanceledException)
        {
            throw;
        }
        catch (OpenMathCharacterLimitException)
        {
            throw InvalidFormat(Code.DocumentCharacterLimitExceeded, "The OpenMath source exceeds the character limit.");
        }
        catch (OpenMathByteLimitException)
        {
            throw InvalidFormat(Code.DocumentByteLimitExceeded, "The OpenMath source exceeds the byte limit.");
        }
        catch (DecoderFallbackException exception)
        {
            throw InvalidFormat(Code.InvalidUtf8, "The OpenMath UTF-8 source is invalid.", exception);
        }
        catch (XmlException exception)
        {
            if (sourceIsEmpty())
                throw InvalidFormat(Code.SourceEmpty, "The OpenMath source is empty.");
            if (FindInnerException<OperationCanceledException>(exception) is { } cancellation)
                throw cancellation;
            if (FindInnerException<OpenMathCharacterLimitException>(exception) is not null)
                throw InvalidFormat(Code.DocumentCharacterLimitExceeded, "The OpenMath source exceeds the character limit.");
            if (FindInnerException<OpenMathByteLimitException>(exception) is not null)
                throw InvalidFormat(Code.DocumentByteLimitExceeded, "The OpenMath source exceeds the byte limit.");
            if (FindInnerException<DecoderFallbackException>(exception) is { } decoder)
                throw InvalidFormat(Code.InvalidUtf8, "The OpenMath UTF-8 source is invalid.", decoder);
            if (FindInnerException<FormatException>(exception) is { } format &&
                TryReadDiagnostic<MathBlockOpenMathDiagnosticCode>(format, DiagnosticCodeKey, out var reported) &&
                reported == MathBlockOpenMathDiagnosticCode.UnsupportedDocumentContent)
            {
                throw UnsupportedDocumentContentFormat(exception);
            }
            throw InvalidFormat(Code.InvalidXml, "The OpenMath source is not valid XML.", exception);
        }
    }

    private static MathBlockOpenMathImportResult ReadUtf8Core(
        Stream source,
        OpenMathImportOptionsSnapshot snapshot,
        bool asyncOnly)
    {
        try
        {
            return ReadUtf8CoreUnchecked(source, snapshot, asyncOnly);
        }
        catch (DecoderFallbackException exception)
        {
            throw InvalidFormat(Code.InvalidUtf8, "The OpenMath UTF-8 source is invalid.", exception);
        }
        catch (OpenMathByteLimitException)
        {
            throw InvalidFormat(Code.DocumentByteLimitExceeded, "The OpenMath source exceeds the byte limit.");
        }
        catch (OpenMathCharacterLimitException)
        {
            throw InvalidFormat(Code.DocumentCharacterLimitExceeded, "The OpenMath source exceeds the character limit.");
        }
    }

    private static MathBlockOpenMathImportResult ReadUtf8CoreUnchecked(
        Stream source,
        OpenMathImportOptionsSnapshot snapshot,
        bool asyncOnly)
    {
        using var limitedBytes = new LimitedReadStream(
            source,
            snapshot.MaximumDocumentBytes,
            asyncOnly,
            snapshot.RequireCanonicalSource,
            default);
        var prefix = ReadUtf8Prefix(limitedBytes);
        using var replay = new PrefixReplayStream(limitedBytes, prefix, asyncOnly);
        using var utf8Reader = new StreamReader(
            replay,
            StrictUtf8,
            false,
            ReadBufferSize,
            false);
        using var limitedCharacters = new LimitedTextReader(
            utf8Reader,
            snapshot.MaximumDocumentCharacters,
            asyncOnly,
            false,
            default);
        using var xmlReader = XmlReader.Create(
            limitedCharacters,
            CreateReaderSettings(snapshot.MaximumDocumentCharacters));
        var result = ReadForward(
            xmlReader,
            snapshot,
            true,
            () => limitedBytes.UnitsRead == 0);
        RequireCanonicalUtf8(result, limitedBytes.CapturedBytes, snapshot);
        return result;
    }

    private static async Task<MathBlockOpenMathImportResult> ReadUtf8CoreAsync(
        Stream source,
        OpenMathImportOptionsSnapshot snapshot,
        CancellationToken cancellationToken)
    {
        using var limitedBytes = new LimitedReadStream(
            source,
            snapshot.MaximumDocumentBytes,
            true,
            snapshot.RequireCanonicalSource,
            cancellationToken);
        var prefix = await ReadUtf8PrefixAsync(limitedBytes, cancellationToken)
            .ConfigureAwait(false);
        using var replay = new PrefixReplayStream(limitedBytes, prefix, true);
        using var utf8Reader = new StreamReader(
            replay,
            StrictUtf8,
            false,
            ReadBufferSize,
            false);
        using var limitedCharacters = new LimitedTextReader(
            utf8Reader,
            snapshot.MaximumDocumentCharacters,
            true,
            false,
            cancellationToken);
        var characterPrefix = await ReadCharacterPrefixAsync(
                limitedCharacters,
                snapshot.MaximumDocumentCharacters,
                cancellationToken)
            .ConfigureAwait(false);
        using var characterReplay = new PrefixReplayTextReader(
            limitedCharacters,
            characterPrefix.Buffer,
            characterPrefix.Count);
        using var xmlReader = XmlReader.Create(
            characterReplay,
            CreateReaderSettings(snapshot.MaximumDocumentCharacters, true));
        var result = await ReadForwardAsync(
                xmlReader,
                snapshot,
                true,
                () => limitedBytes.UnitsRead == 0,
                cancellationToken)
            .ConfigureAwait(false);
        RequireCanonicalUtf8(result, limitedBytes.CapturedBytes, snapshot);
        return result;
    }

    // UGG override: UGG7001
    // Why: the read buffer size of the OpenMath and formula readers (bytes the UTF-8 decoder reads at once, and characters read ahead of the XML reader); a longer source takes more reads.
    internal const int ReadBufferSize = 4096;

    // UGG override: UGG7001
    // Why: the longest byte pattern ValidateUtf8Prefix compares: four bytes tell a byte-order mark or a UTF-16/32 or EBCDIC start.
    private const int EncodingSignatureBytes = 4;

    private static byte[] ReadUtf8Prefix(Stream source)
    {
        Span<byte> buffer = stackalloc byte[EncodingSignatureBytes];
        var count = 0;
        while (count < buffer.Length)
        {
            var read = source.Read(buffer[count..]);
            if (read == 0)
                break;
            count += read;
        }
        return ValidateUtf8Prefix(buffer[..count]);
    }

    private static async Task<byte[]> ReadUtf8PrefixAsync(
        Stream source,
        CancellationToken cancellationToken)
    {
        var buffer = new byte[EncodingSignatureBytes];
        var count = 0;
        while (count < buffer.Length)
        {
            var read = await source.ReadAsync(buffer.AsMemory(count), cancellationToken)
                .ConfigureAwait(false);
            if (read == 0)
                break;
            count += read;
        }
        return ValidateUtf8Prefix(buffer.AsSpan(0, count));
    }

    private static async Task<CharacterPrefix> ReadCharacterPrefixAsync(
        TextReader source,
        int maximumCharacters,
        CancellationToken cancellationToken)
    {
        var buffer = new char[Math.Min(ReadBufferSize, maximumCharacters)];
        var count = 0;
        while (count < buffer.Length)
        {
            var read = await source.ReadAsync(buffer.AsMemory(count), cancellationToken)
                .ConfigureAwait(false);
            if (read == 0)
                break;
            count += read;
        }
        return new CharacterPrefix(buffer, count);
    }

    private static byte[] ValidateUtf8Prefix(ReadOnlySpan<byte> prefix)
    {
        if (HasPrefix(prefix, 0xEF, 0xBB, 0xBF))
            return prefix[3..].ToArray();
        if (HasPrefix(prefix, 0xFF, 0xFE) ||
            HasPrefix(prefix, 0xFE, 0xFF) ||
            HasPrefix(prefix, 0x00, 0x00, 0xFE, 0xFF) ||
            HasPrefix(prefix, 0xFF, 0xFE, 0x00, 0x00) ||
            HasPrefix(prefix, 0x00, 0x00, 0x00, 0x3C) ||
            HasPrefix(prefix, 0x3C, 0x00, 0x00, 0x00) ||
            HasPrefix(prefix, 0x4C, 0x6F, 0xA7, 0x94) ||
            HasPrefix(prefix, 0x00, 0x3C) ||
            HasPrefix(prefix, 0x3C, 0x00))
        {
            throw InvalidFormat(Code.UnsupportedEncoding, "The OpenMath byte source uses an unsupported encoding.");
        }
        return prefix.ToArray();
    }

    private static bool HasPrefix(ReadOnlySpan<byte> value, byte first, byte second) =>
        value.Length >= TwoByteLength && value[0] == first && value[1] == second;

    private static bool HasPrefix(
        ReadOnlySpan<byte> value,
        byte first,
        byte second,
        byte third) =>
        value.Length >= ThreeByteLength &&
        value[0] == first &&
        value[1] == second &&
        value[2] == third;

    private static bool HasPrefix(
        ReadOnlySpan<byte> value,
        byte first,
        byte second,
        byte third,
        byte fourth) =>
        value.Length >= FourByteLength &&
        value[0] == first &&
        value[1] == second &&
        value[2] == third &&
        value[3] == fourth;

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
        string? source,
        OpenMathImportOptionsSnapshot options)
    {
        if (!options.RequireCanonicalSource)
            return;
        if (source is null ||
            !string.Equals(source, ExportCore(result.Program, result.Profile), StringComparison.Ordinal))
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
            // UGG override: UGG3103
            // Why: a failure that carries no code gets the general code; the diagnostic carries the message itself.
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

    private static FormatException UnsupportedDocumentContentFormat(
        XmlException? exception = null)
    {
        var result = InvalidFormat(Code.UnsupportedDocumentContent, "The OpenMath document contains unsupported content.");
        if (exception?.LineNumber > 0)
            result.Data[DiagnosticLineKey] = exception.LineNumber;
        if (exception?.LinePosition > 0)
            result.Data[DiagnosticColumnKey] = exception.LinePosition;
        return result;
    }


    // Exception.Data is an untyped dictionary; every diagnostic is read from it here.
    [UnnecessaryGuardGuard.GuardBoundary]
    private static bool TryReadDiagnostic<T>(Exception exception, string key, [MaybeNullWhen(false)] out T value)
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

    private static int? GetDiagnosticInteger(FormatException exception, string key)
    {
        return TryReadDiagnostic<int>(exception, key, out var value) ? value : null;
    }

    private static TException? FindInnerException<TException>(Exception exception)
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
                return InvalidFormat(Code.UnsupportedOperationSymbol,
                    $"OpenMath operation '{identifier}@{requestedVersion}' is not registered; available version(s): {versionsText}.");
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
        public MathBlockOpenMathImportResult Complete(FormatException? failure)
        {
            var result = root is { } tree ? Walk(tree.Element, tree.Profile) : null;
            if (failure is not null)
                throw failure;
            return result ?? throw InvalidFormat(Code.InvalidXml, "The OpenMath source is not valid XML.");
        }

        private void StartElement(XmlReader reader)
        {
            var element = ReadElement(reader);
            if (frames.Count == 0)
                profile = SelectRootProfile(element, options.Profiles);

            // The node and output collections keep their symbol and one item more than the limit,
            // which is enough to report it.
            var limit = int.MaxValue;
            if (frames.TryPeek(out var parent) && parent.IsProgram)
            {
                limit = parent.ChildCount switch
                {
                    ProgramNodesPosition => options.MaximumNodes,
                    ProgramOutputsPosition => options.MaximumOutputs,
                    _ => int.MaxValue
                };
            }
            var isProgram = frames.Count == 1 && parent is { ChildCount: 0 };
            var frame = new ElementFrame(element, isProgram, limit);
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
            MathBlockOpenMathProfileDescriptor selected)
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
            var nodeCount = WalkNodes(parts[ProgramNodesPosition], selected, builder, operations, occurrences, sourceLocations);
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
            Dictionary<string, MathBlockOpenMathSourceLocation>? sourceLocations)
        {
            RequireOnlyBufferedAttributes(collection);
            var children = ReadBufferedApplication(collection);
            RequireParsedSymbol(children[0], selected.ProgramDictionary, "nodes");
            var valueElementCount = 0;
            for (var index = 0; index < children.Length - 1; index++)
            {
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

    private sealed class LimitedReadStream(
        Stream source,
        int maximumBytes,
        bool asyncOnly,
        bool captureSource,
        CancellationToken cancellationToken) : Stream
    {
        private readonly ArrayBufferWriter<byte>? captured =
            captureSource ? new ArrayBufferWriter<byte>() : null;

        public long UnitsRead { get; private set; }
        public ReadOnlySpan<byte> CapturedBytes =>
            captured is null ? ReadOnlySpan<byte>.Empty : captured.WrittenSpan;
        public override bool CanRead => source.CanRead;
        public override bool CanSeek => false;
        public override bool CanWrite => false;
        public override long Length => throw new NotSupportedException();
        public override long Position
        {
            get => throw new NotSupportedException();
            set => throw new NotSupportedException();
        }

        public override int Read(byte[] buffer, int offset, int count) =>
            Read(buffer.AsSpan(offset, count));

        public override int Read(Span<byte> buffer)
        {
            if (asyncOnly)
                throw new InvalidOperationException("The asynchronous reader used synchronous input.");
            var allowed = AllowedCount(buffer.Length);
            var read = source.Read(buffer[..allowed]);
            Capture(buffer[..read]);
            AddCount(read);
            return read;
        }

        public override Task<int> ReadAsync(
            byte[] buffer,
            int offset,
            int count,
            CancellationToken token) =>
            ReadAsync(buffer.AsMemory(offset, count), token).AsTask();

        public override async ValueTask<int> ReadAsync(
            Memory<byte> buffer,
            CancellationToken token = default)
        {
            cancellationToken.ThrowIfCancellationRequested();
            var allowed = AllowedCount(buffer.Length);
            var read = await source.ReadAsync(
                    buffer[..allowed],
                    cancellationToken.CanBeCanceled ? cancellationToken : token)
                .ConfigureAwait(false);
            Capture(buffer.Span[..read]);
            AddCount(read);
            return read;
        }

        public override int ReadByte()
        {
            Span<byte> value = stackalloc byte[sizeof(byte)];
            return Read(value) == 0 ? -1 : value[0];
        }

        public override void Flush() => throw new NotSupportedException();
        public override long Seek(long offset, SeekOrigin origin) =>
            throw new NotSupportedException();
        public override void SetLength(long value) => throw new NotSupportedException();
        public override void Write(byte[] buffer, int offset, int count) =>
            throw new NotSupportedException();

        private int AllowedCount(int requested)
        {
            if (requested == 0)
                return 0;
            var remaining = maximumBytes - UnitsRead;
            if (remaining < 0)
                throw new OpenMathByteLimitException();
            return (int)Math.Min(requested, remaining + 1);
        }

        private void AddCount(int count)
        {
            UnitsRead += count;
            if (UnitsRead > maximumBytes)
                throw new OpenMathByteLimitException();
        }

        private void Capture(ReadOnlySpan<byte> value)
        {
            if (captured is not null)
                captured.Write(value);
        }
    }

    private sealed class PrefixReplayStream(
        Stream source,
        byte[] prefix,
        bool asyncOnly) : Stream
    {
        private int prefixOffset;

        public override bool CanRead => true;
        public override bool CanSeek => false;
        public override bool CanWrite => false;
        public override long Length => throw new NotSupportedException();
        public override long Position
        {
            get => throw new NotSupportedException();
            set => throw new NotSupportedException();
        }

        public override int Read(byte[] buffer, int offset, int count) =>
            Read(buffer.AsSpan(offset, count));

        public override int Read(Span<byte> buffer)
        {
            if (asyncOnly)
                throw new InvalidOperationException("The asynchronous reader used synchronous input.");
            var copied = CopyPrefix(buffer);
            if (copied == buffer.Length)
                return copied;
            return copied + source.Read(buffer[copied..]);
        }

        public override Task<int> ReadAsync(
            byte[] buffer,
            int offset,
            int count,
            CancellationToken token) =>
            ReadAsync(buffer.AsMemory(offset, count), token).AsTask();

        public override async ValueTask<int> ReadAsync(
            Memory<byte> buffer,
            CancellationToken token = default)
        {
            var copied = CopyPrefix(buffer.Span);
            if (copied == buffer.Length)
                return copied;
            return copied + await source.ReadAsync(buffer[copied..], token).ConfigureAwait(false);
        }

        public override void Flush() => throw new NotSupportedException();
        public override long Seek(long offset, SeekOrigin origin) =>
            throw new NotSupportedException();
        public override void SetLength(long value) => throw new NotSupportedException();
        public override void Write(byte[] buffer, int offset, int count) =>
            throw new NotSupportedException();

        private int CopyPrefix(Span<byte> destination)
        {
            var count = Math.Min(destination.Length, prefix.Length - prefixOffset);
            prefix.AsSpan(prefixOffset, count).CopyTo(destination);
            prefixOffset += count;
            return count;
        }
    }

    private sealed class PrefixReplayTextReader(
        TextReader source,
        char[] prefix,
        int prefixCount) : TextReader
    {
        private int prefixOffset;

        public override int Peek()
        {
            if (prefixOffset < prefixCount)
                return prefix[prefixOffset];
            throw new InvalidOperationException(
                "The asynchronous reader used synchronous input.");
        }

        public override int Read()
        {
            if (prefixOffset < prefixCount)
                return prefix[prefixOffset++];
            throw new InvalidOperationException(
                "The asynchronous reader used synchronous input.");
        }

        public override int Read(char[] buffer, int index, int count) =>
            Read(buffer.AsSpan(index, count));

        public override int Read(Span<char> buffer)
        {
            if (prefixOffset >= prefixCount)
            {
                throw new InvalidOperationException(
                    "The asynchronous reader used synchronous input.");
            }
            var count = Math.Min(buffer.Length, prefixCount - prefixOffset);
            prefix.AsSpan(prefixOffset, count).CopyTo(buffer);
            prefixOffset += count;
            return count;
        }

        public override Task<int> ReadAsync(char[] buffer, int index, int count) =>
            ReadAsync(buffer.AsMemory(index, count)).AsTask();

        public override ValueTask<int> ReadAsync(
            Memory<char> buffer,
            CancellationToken cancellationToken = default)
        {
            cancellationToken.ThrowIfCancellationRequested();
            if (prefixOffset < prefixCount)
            {
                var count = Math.Min(buffer.Length, prefixCount - prefixOffset);
                prefix.AsMemory(prefixOffset, count).CopyTo(buffer);
                prefixOffset += count;
                return ValueTask.FromResult(count);
            }
            return source.ReadAsync(buffer, cancellationToken);
        }
    }

    private sealed class LimitedTextReader(
        TextReader source,
        int maximumCharacters,
        bool asyncOnly,
        bool captureSource,
        CancellationToken cancellationToken) : TextReader
    {
        private readonly StringBuilder? captured = captureSource ? new StringBuilder() : null;
        private int commentStartMatchLength;
        private int commentEndMatchLength;
        private int cDataStartMatchLength;
        private int cDataEndMatchLength;
        private int processingInstructionStartMatchLength;
        private int processingInstructionEndMatchLength;
        private int prohibitedDtdMatchLength;
        private bool insideComment;
        private bool insideCData;
        private bool insideProcessingInstruction;

        public long UnitsRead { get; private set; }
        public string? CapturedText => captured?.ToString();

        public override int Peek()
        {
            if (asyncOnly)
                throw new InvalidOperationException("The asynchronous reader used synchronous input.");
            return source.Peek();
        }

        public override int Read()
        {
            if (asyncOnly)
                throw new InvalidOperationException("The asynchronous reader used synchronous input.");
            var value = source.Read();
            if (value >= 0)
            {
                captured?.Append((char)value);
                AddCount(1);
                RejectProhibitedDtd((char)value);
            }
            return value;
        }

        public override int Read(char[] buffer, int index, int count) =>
            Read(buffer.AsSpan(index, count));

        public override int Read(Span<char> buffer)
        {
            if (asyncOnly)
                throw new InvalidOperationException("The asynchronous reader used synchronous input.");
            var allowed = AllowedCount(buffer.Length);
            var read = source.Read(buffer[..allowed]);
            captured?.Append(buffer[..read]);
            AddCount(read);
            RejectProhibitedDtd(buffer[..read]);
            return read;
        }

        public override Task<int> ReadAsync(char[] buffer, int index, int count) =>
            ReadAsync(buffer.AsMemory(index, count), cancellationToken).AsTask();

        public override async ValueTask<int> ReadAsync(
            Memory<char> buffer,
            CancellationToken token = default)
        {
            cancellationToken.ThrowIfCancellationRequested();
            var allowed = AllowedCount(buffer.Length);
            var read = await source.ReadAsync(
                    buffer[..allowed],
                    cancellationToken.CanBeCanceled ? cancellationToken : token)
                .ConfigureAwait(false);
            captured?.Append(buffer.Span[..read]);
            AddCount(read);
            RejectProhibitedDtd(buffer.Span[..read]);
            return read;
        }

        private int AllowedCount(int requested)
        {
            if (requested == 0)
                return 0;
            var remaining = maximumCharacters - UnitsRead;
            if (remaining < 0)
                throw new OpenMathCharacterLimitException();
            return (int)Math.Min(requested, remaining + 1);
        }

        private void AddCount(int count)
        {
            UnitsRead += count;
            if (UnitsRead > maximumCharacters)
                throw new OpenMathCharacterLimitException();
        }

        private void RejectProhibitedDtd(char value)
        {
            if (insideComment)
            {
                if (AdvanceDelimitedEnd(value, '-', '>', ref commentEndMatchLength))
                    insideComment = false;
                return;
            }

            if (insideCData)
            {
                if (AdvanceDelimitedEnd(value, ']', '>', ref cDataEndMatchLength))
                    insideCData = false;
                return;
            }

            if (insideProcessingInstruction)
            {
                if (AdvanceProcessingInstructionEnd(value))
                    insideProcessingInstruction = false;
                return;
            }

            if (AdvanceStart(value, CommentStart, ref commentStartMatchLength))
            {
                ResetStartMatches();
                insideComment = true;
                return;
            }

            if (AdvanceStart(
                    value,
                    ProcessingInstructionStart,
                    ref processingInstructionStartMatchLength))
            {
                ResetStartMatches();
                insideProcessingInstruction = true;
                return;
            }

            if (AdvanceStart(value, CDataStart, ref cDataStartMatchLength))
            {
                ResetStartMatches();
                insideCData = true;
                return;
            }

            if (AdvanceStart(value, ProhibitedDtdPrefix, ref prohibitedDtdMatchLength))
                throw UnsupportedDocumentContentFormat();
        }

        private void RejectProhibitedDtd(ReadOnlySpan<char> value)
        {
            for (var index = 0; index < value.Length; index++)
                RejectProhibitedDtd(value[index]);
        }

        private static bool AdvanceStart(
            char value,
            string sequence,
            ref int matchLength)
        {
            if (value == sequence[matchLength])
            {
                matchLength++;
                if (matchLength < sequence.Length)
                    return false;
                matchLength = 0;
                return true;
            }
            matchLength = value == sequence[0] ? 1 : 0;
            return false;
        }

        private static bool AdvanceDelimitedEnd(
            char value,
            char repeated,
            char terminal,
            ref int matchLength)
        {
            if (value == repeated)
            {
                matchLength = Math.Min(matchLength + 1, DelimiterRepeat);
                return false;
            }
            if (value == terminal && matchLength == DelimiterRepeat)
            {
                matchLength = 0;
                return true;
            }
            matchLength = 0;
            return false;
        }

        private bool AdvanceProcessingInstructionEnd(char value)
        {
            if (value == '?')
            {
                processingInstructionEndMatchLength = 1;
                return false;
            }
            if (value == '>' && processingInstructionEndMatchLength == 1)
            {
                processingInstructionEndMatchLength = 0;
                return true;
            }
            processingInstructionEndMatchLength = 0;
            return false;
        }

        private void ResetStartMatches()
        {
            commentStartMatchLength = 0;
            cDataStartMatchLength = 0;
            processingInstructionStartMatchLength = 0;
            prohibitedDtdMatchLength = 0;
        }
    }

    private sealed class OpenMathByteLimitException : IOException
    {
        public OpenMathByteLimitException() { }

        public OpenMathByteLimitException(string message) : base(message) { }

        public OpenMathByteLimitException(string message, Exception innerException)
            : base(message, innerException) { }

        public OpenMathByteLimitException(string message, int hresult)
            : base(message, hresult) { }
    }

    private sealed class OpenMathCharacterLimitException : IOException
    {
        public OpenMathCharacterLimitException() { }

        public OpenMathCharacterLimitException(string message) : base(message) { }

        public OpenMathCharacterLimitException(string message, Exception innerException)
            : base(message, innerException) { }

        public OpenMathCharacterLimitException(string message, int hresult)
            : base(message, hresult) { }
    }

    private readonly record struct OpenMathImportOptionsSnapshot(
        int MaximumDocumentCharacters,
        int MaximumDocumentBytes,
        int MaximumNodes,
        int MaximumOutputs,
        int MaximumValueElements,
        bool RequireCanonicalSource,
        bool CaptureSourceLocations,
        Lazy<MathBlockOpenMathProfileDescriptor>[] Profiles);

    private readonly record struct CharacterPrefix(char[] Buffer, int Count);
}
