using System.Buffers;
using System.Diagnostics.CodeAnalysis;
using System.Globalization;
using System.Text;
using System.Xml;
using static Supprocom.MathBlocks.MathBlockInterchangeShapes;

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
        if (source.Length == 0)
            throw InvalidFormat("The OpenMath source is empty.");
        if (source.Length > snapshot.MaximumDocumentCharacters)
            throw InvalidFormat("The OpenMath source exceeds the character limit.");
        var result = ImportForward(source, snapshot);
        if (snapshot.RequireCanonicalSource &&
            !string.Equals(source, ExportCore(result.Program, result.Profile), StringComparison.Ordinal))
        {
            throw InvalidFormat("The OpenMath source must use the canonical form.");
        }
        return result;
    }

    // Imports with an explicit ascending profile list instead of the published profiles.
    internal static MathBlockOpenMathImportResult Import(
        string source,
        MathBlockOpenMathImportOptions? options,
        MathBlockOpenMathProfileDescriptor[] profiles)
    {
        ArgumentNullException.ThrowIfNull(source);
        var snapshot = CreateOptionsSnapshot(options) with { Profiles = CreateCandidates(profiles) };
        if (source.Length == 0)
            throw InvalidFormat("The OpenMath source is empty.");
        if (source.Length > snapshot.MaximumDocumentCharacters)
            throw InvalidFormat("The OpenMath source exceeds the character limit.");
        var result = ImportForward(source, snapshot);
        if (snapshot.RequireCanonicalSource &&
            !string.Equals(source, ExportCore(result.Program, result.Profile), StringComparison.Ordinal))
        {
            throw InvalidFormat("The OpenMath source must use the canonical form.");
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
            throw InvalidFormat("The OpenMath source is empty.");
        if (source.Length > snapshot.MaximumDocumentBytes)
            throw InvalidFormat("The OpenMath source exceeds the byte limit.");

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
            throw InvalidFormat("The OpenMath source is empty.");
        if (source.Length > snapshot.MaximumDocumentBytes)
            throw InvalidFormat("The OpenMath source exceeds the byte limit.");
        using var stream = new ReadOnlySequenceStream(source);
        return ReadUtf8Core(stream, snapshot, false);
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
            throw InvalidFormat("The OpenMath UTF-8 source is invalid.", exception);
        }
        catch (OpenMathByteLimitException)
        {
            throw InvalidFormat("The OpenMath source exceeds the byte limit.");
        }
        catch (OpenMathCharacterLimitException)
        {
            throw InvalidFormat("The OpenMath source exceeds the character limit.");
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
        var parser = new OpenMathSemanticReader(snapshot, byteInput);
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
                throw InvalidFormat("The OpenMath source is empty.");
            if (semanticException is not null)
                throw semanticException;
            return parser.Complete();
        }
        catch (OpenMathCharacterLimitException)
        {
            throw InvalidFormat("The OpenMath source exceeds the character limit.");
        }
        catch (OpenMathByteLimitException)
        {
            throw InvalidFormat("The OpenMath source exceeds the byte limit.");
        }
        catch (DecoderFallbackException exception)
        {
            throw InvalidFormat("The OpenMath UTF-8 source is invalid.", exception);
        }
        catch (XmlException exception)
        {
            if (sourceIsEmpty?.Invoke() == true)
                throw InvalidFormat("The OpenMath source is empty.");
            if (FindInnerException<OpenMathCharacterLimitException>(exception) is not null)
                throw InvalidFormat("The OpenMath source exceeds the character limit.");
            if (FindInnerException<OpenMathByteLimitException>(exception) is not null)
                throw InvalidFormat("The OpenMath source exceeds the byte limit.");
            if (FindInnerException<DecoderFallbackException>(exception) is { } decoder)
                throw InvalidFormat("The OpenMath UTF-8 source is invalid.", decoder);
            if (FindInnerException<FormatException>(exception) is { } format &&
                TryReadDiagnostic<MathBlockOpenMathDiagnosticCode>(format, DiagnosticCodeKey, out var reported) &&
                reported == MathBlockOpenMathDiagnosticCode.UnsupportedDocumentContent)
            {
                throw UnsupportedDocumentContentFormat(exception);
            }
            throw InvalidFormat("The OpenMath source is not valid XML.", exception);
        }
    }

    private static async Task<MathBlockOpenMathImportResult> ReadForwardAsync(
        XmlReader reader,
        OpenMathImportOptionsSnapshot snapshot,
        bool byteInput,
        Func<bool> sourceIsEmpty,
        CancellationToken cancellationToken)
    {
        var parser = new OpenMathSemanticReader(snapshot, byteInput);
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
                throw InvalidFormat("The OpenMath source is empty.");
            if (semanticException is not null)
                throw semanticException;
            return parser.Complete();
        }
        catch (OperationCanceledException)
        {
            throw;
        }
        catch (OpenMathCharacterLimitException)
        {
            throw InvalidFormat("The OpenMath source exceeds the character limit.");
        }
        catch (OpenMathByteLimitException)
        {
            throw InvalidFormat("The OpenMath source exceeds the byte limit.");
        }
        catch (DecoderFallbackException exception)
        {
            throw InvalidFormat("The OpenMath UTF-8 source is invalid.", exception);
        }
        catch (XmlException exception)
        {
            if (sourceIsEmpty())
                throw InvalidFormat("The OpenMath source is empty.");
            if (FindInnerException<OperationCanceledException>(exception) is { } cancellation)
                throw cancellation;
            if (FindInnerException<OpenMathCharacterLimitException>(exception) is not null)
                throw InvalidFormat("The OpenMath source exceeds the character limit.");
            if (FindInnerException<OpenMathByteLimitException>(exception) is not null)
                throw InvalidFormat("The OpenMath source exceeds the byte limit.");
            if (FindInnerException<DecoderFallbackException>(exception) is { } decoder)
                throw InvalidFormat("The OpenMath UTF-8 source is invalid.", decoder);
            if (FindInnerException<FormatException>(exception) is { } format &&
                TryReadDiagnostic<MathBlockOpenMathDiagnosticCode>(format, DiagnosticCodeKey, out var reported) &&
                reported == MathBlockOpenMathDiagnosticCode.UnsupportedDocumentContent)
            {
                throw UnsupportedDocumentContentFormat(exception);
            }
            throw InvalidFormat("The OpenMath source is not valid XML.", exception);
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
            throw InvalidFormat("The OpenMath UTF-8 source is invalid.", exception);
        }
        catch (OpenMathByteLimitException)
        {
            throw InvalidFormat("The OpenMath source exceeds the byte limit.");
        }
        catch (OpenMathCharacterLimitException)
        {
            throw InvalidFormat("The OpenMath source exceeds the character limit.");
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

    // Bytes the UTF-8 decoder reads at once, and characters read ahead of the XML reader.
    // UGG override: UGG7001
    // Why: the read buffer size of the OpenMath and formula readers; a longer source takes more reads.
    internal const int ReadBufferSize = 4096;

    // The longest byte pattern ValidateUtf8Prefix compares: four bytes tell a byte-order mark or a UTF-16/32 or EBCDIC start.
    // UGG override: UGG7001
    // Why: the longest byte-order mark or encoding start that is compared.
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
            throw InvalidFormat("The OpenMath byte source uses an unsupported encoding.");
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
            throw InvalidFormat("The OpenMath source must use the canonical form.");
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
            throw InvalidFormat("The OpenMath source must use the canonical form.");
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
            TryReadDiagnostic<MathBlockOpenMathDiagnosticCode>(exception, DiagnosticCodeKey, out var code)
                ? code
                : GetDiagnosticCode(exception.Message),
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
        var result = InvalidFormat("The OpenMath document contains unsupported content.");
        result.Data[DiagnosticCodeKey] =
            MathBlockOpenMathDiagnosticCode.UnsupportedDocumentContent;
        if (exception?.LineNumber > 0)
            result.Data[DiagnosticLineKey] = exception.LineNumber;
        if (exception?.LinePosition > 0)
            result.Data[DiagnosticColumnKey] = exception.LinePosition;
        return result;
    }

    // Keep the complete message-to-code mapping contiguous for auditability.
#pragma warning disable MA0051
    private static MathBlockOpenMathDiagnosticCode GetDiagnosticCode(string message) =>
        message switch
        {
            "The OpenMath source is empty." => MathBlockOpenMathDiagnosticCode.SourceEmpty,
            "The OpenMath source exceeds the character limit." =>
                MathBlockOpenMathDiagnosticCode.DocumentCharacterLimitExceeded,
            "The OpenMath source exceeds the byte limit." =>
                MathBlockOpenMathDiagnosticCode.DocumentByteLimitExceeded,
            "The OpenMath source exceeds the node limit." =>
                MathBlockOpenMathDiagnosticCode.NodeLimitExceeded,
            "The OpenMath source exceeds the output limit." =>
                MathBlockOpenMathDiagnosticCode.OutputLimitExceeded,
            "The OpenMath source exceeds the value-element limit." =>
                MathBlockOpenMathDiagnosticCode.ValueElementLimitExceeded,
            "The OpenMath UTF-8 source is invalid." =>
                MathBlockOpenMathDiagnosticCode.InvalidUtf8,
            "The OpenMath byte source uses an unsupported encoding." =>
                MathBlockOpenMathDiagnosticCode.UnsupportedEncoding,
            "The OpenMath source is not valid XML." =>
                MathBlockOpenMathDiagnosticCode.InvalidXml,
            "The OpenMath document contains unsupported content." =>
                MathBlockOpenMathDiagnosticCode.UnsupportedDocumentContent,
            "The OpenMath version is not supported." =>
                MathBlockOpenMathDiagnosticCode.UnsupportedOpenMathVersion,
            "The OpenMath content dictionary base is not supported." =>
                MathBlockOpenMathDiagnosticCode.UnsupportedContentDictionaryBase,
            "The OpenMath content dictionary group is not supported." =>
                MathBlockOpenMathDiagnosticCode.UnsupportedContentDictionaryGroup,
            "The OpenMath root must contain one object." or
            "The OpenMath program must contain nodes and outputs." or
            "The OpenMath program requires an output." or
            "An OpenMath application is empty." =>
                MathBlockOpenMathDiagnosticCode.InvalidProgramEnvelope,
            "The OpenMath node collection is invalid." =>
                MathBlockOpenMathDiagnosticCode.InvalidNodeCollection,
            "An OpenMath node identifier is invalid." =>
                MathBlockOpenMathDiagnosticCode.InvalidNodeIdentifier,
            "The OpenMath input order is invalid." or
            "The OpenMath constant order is invalid." or
            "The OpenMath operation order is invalid." =>
                MathBlockOpenMathDiagnosticCode.InvalidNodeOrder,
            "An OpenMath input node is invalid." =>
                MathBlockOpenMathDiagnosticCode.InvalidInputNode,
            "An OpenMath constant node is invalid." =>
                MathBlockOpenMathDiagnosticCode.InvalidConstantNode,
            "An OpenMath operation symbol is not supported." or
            "An OpenMath operation is not registered." =>
                MathBlockOpenMathDiagnosticCode.UnsupportedOperationSymbol,
            "An OpenMath operation has the wrong arity." =>
                MathBlockOpenMathDiagnosticCode.OperationArityMismatch,
            "An OpenMath node reference is invalid." =>
                MathBlockOpenMathDiagnosticCode.InvalidReference,
            "An OpenMath node has incompatible types." =>
                MathBlockOpenMathDiagnosticCode.IncompatibleNodeTypes,
            "An OpenMath output is invalid." => MathBlockOpenMathDiagnosticCode.InvalidOutput,
            "An OpenMath type is not supported." or
            "An OpenMath type is invalid." => MathBlockOpenMathDiagnosticCode.UnsupportedType,
            "An OpenMath unit is invalid." => MathBlockOpenMathDiagnosticCode.InvalidUnit,
            "An OpenMath rational is invalid." or
            "An OpenMath rational denominator must be positive." or
            "An OpenMath rational must be normalized." or
            "An OpenMath rational is outside the supported range." =>
                MathBlockOpenMathDiagnosticCode.InvalidRational,
            "An OpenMath value kind is invalid." or
            "An OpenMath value kind is not supported." or
            "The OpenMath constant value kind is not supported." =>
                MathBlockOpenMathDiagnosticCode.InvalidValueKind,
            "An OpenMath matrix shape is invalid." or
            "An OpenMath matrix value count is invalid." =>
                MathBlockOpenMathDiagnosticCode.InvalidShape,
            "An OpenMath float has an invalid hexadecimal value." =>
                MathBlockOpenMathDiagnosticCode.InvalidBinary64,
            "An OpenMath float must be finite." =>
                MathBlockOpenMathDiagnosticCode.NonfiniteBinary64,
            "The OpenMath source must use the canonical form." =>
                MathBlockOpenMathDiagnosticCode.NoncanonicalSourceRequired,
            "The OpenMath program is invalid." => MathBlockOpenMathDiagnosticCode.InvalidProgram,
            "An OpenMath attribute namespace is invalid." =>
                MathBlockOpenMathDiagnosticCode.UnsupportedAttributeNamespace,
            "An OpenMath attribute is not supported." =>
                MathBlockOpenMathDiagnosticCode.UnsupportedAttribute,
            "OpenMath element content is invalid." or
            "An OpenMath token contains unsupported content." or
            "An OpenMath symbol is invalid." => MathBlockOpenMathDiagnosticCode.InvalidValue,
            "An OpenMath node is empty." or
            "An OpenMath node is invalid." => MathBlockOpenMathDiagnosticCode.InvalidNodeCollection,
            "An OpenMath complex value is invalid." or
            "An OpenMath point is invalid." or
            "An OpenMath graph is invalid." or
            "An OpenMath graph edge is invalid." or
            "An OpenMath run is invalid." or
            "An OpenMath value application is empty." or
            "An OpenMath Boolean value is invalid." or
            "An OpenMath integer is invalid." or
            "An OpenMath constant is invalid." or
            "An OpenMath constant does not match its type." =>
                MathBlockOpenMathDiagnosticCode.InvalidValue,
            _ when message.StartsWith("Expected the OpenMath ", StringComparison.Ordinal) =>
                MathBlockOpenMathDiagnosticCode.UnexpectedElement,
            _ when message.StartsWith("The OpenMath ", StringComparison.Ordinal) &&
                   message.EndsWith(" attribute is missing.", StringComparison.Ordinal) =>
                MathBlockOpenMathDiagnosticCode.MissingAttribute,
            _ when message.StartsWith("An OpenMath ", StringComparison.Ordinal) &&
                   message.EndsWith(" name is invalid.", StringComparison.Ordinal) =>
                MathBlockOpenMathDiagnosticCode.InvalidValue,
            _ when message.StartsWith("OpenMath operation '", StringComparison.Ordinal) &&
                   message.Contains("is not registered", StringComparison.Ordinal) =>
                MathBlockOpenMathDiagnosticCode.UnsupportedOperationSymbol,
            // UGG override: UGG3103
            // Why: a failure that is not listed gets the general code; the diagnostic carries the message itself.
            _ => MathBlockOpenMathDiagnosticCode.InvalidProgram
        };
#pragma warning restore MA0051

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
            throw InvalidFormat("An OpenMath node identifier is invalid.");

        var children = ReadBufferedChildren(element);
        if (children.Length == 0)
            throw InvalidFormat("An OpenMath node is empty.");
        var head = ParseSymbol(children[0]);

        try
        {
            if (string.Equals(head.Dictionary, profile.ProgramDictionary, StringComparison.Ordinal) && string.Equals(head.Name, "input", StringComparison.Ordinal))
            {
                if (children.Length != NodeChildren.Length)
                    throw InvalidFormat("An OpenMath input node is invalid.");
                var name = ParseName(children[1], "input");
                var type = ParseType(children[2], profile);
                if (builder.Input(name, type) != nodeIndex)
                    throw InvalidFormat("The OpenMath input order is invalid.");
                return;
            }

            if (string.Equals(head.Dictionary, profile.ProgramDictionary, StringComparison.Ordinal) && string.Equals(head.Name, "constant", StringComparison.Ordinal))
            {
                if (children.Length != NodeChildren.Length)
                    throw InvalidFormat("An OpenMath constant node is invalid.");
                var type = ParseType(children[1], profile);
                var elements = GetValueElementCount(children[2], type.Kind);
                if (elements > maximumValueElements - valueElementCount)
                    throw InvalidFormat("The OpenMath source exceeds the value-element limit.");
                valueElementCount += (int)elements;
                var value = ParseValue(children[2], type, profile);
                if (builder.Constant(value) != nodeIndex)
                    throw InvalidFormat("The OpenMath constant order is invalid.");
                return;
            }

            if (!string.Equals(head.Dictionary, profile.OperationDictionary, StringComparison.Ordinal) ||
                !profile.OperationSymbols.TryGetValue(head.Name, out var operation))
            {
                throw CreateUnsupportedOperationException(profile, head);
            }

            var inputCount = children.Length - 1;
            if (inputCount != operation.Arity)
                throw InvalidFormat("An OpenMath operation has the wrong arity.");
            var inputs = new int[inputCount];
            for (var inputIndex = 0; inputIndex < inputCount; inputIndex++)
                inputs[inputIndex] = ParseReference(
                    children[inputIndex + 1],
                    nodeIndex,
                    true);
            if (builder.Apply(operation.Identifier, operation.Version, inputs) != nodeIndex)
                throw InvalidFormat("The OpenMath operation order is invalid.");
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
            throw InvalidFormat("An OpenMath node is invalid.", exception);
        }
        catch (KeyNotFoundException exception)
        {
            throw InvalidFormat("An OpenMath operation is not registered.", exception);
        }
        catch (InvalidOperationException exception)
        {
            throw InvalidFormat("An OpenMath node has incompatible types.", exception);
        }
        catch (ArithmeticException exception)
        {
            // The result has no such unit.
            throw InvalidFormat("An OpenMath node has incompatible types.", exception);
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
                return InvalidFormat(
                    $"OpenMath operation '{identifier}@{requestedVersion}' is not registered; available version(s): {versionsText}.");
            }
        }
        return InvalidFormat("An OpenMath operation symbol is not supported.");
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
            throw InvalidFormat("An OpenMath output is invalid.");
        RequireParsedSymbol(children[0], profile.ProgramDictionary, "output");
        var name = ParseName(children[1], "output");
        var node = ParseReference(children[2], nodeCount);
        try
        {
            builder.Output(name, node);
        }
        catch (ArgumentException exception)
        {
            throw InvalidFormat("An OpenMath output is invalid.", exception);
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
            throw InvalidFormat("An OpenMath type is invalid.");
        RequireParsedSymbol(children[0], profile.TypeDictionary, "type");
        var kindSymbol = ParseSymbol(children[1]);
        if (!string.Equals(kindSymbol.Dictionary, profile.TypeDictionary, StringComparison.Ordinal))
            throw InvalidFormat("An OpenMath value kind is invalid.");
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
            throw InvalidFormat("An OpenMath unit is invalid.");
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
            throw InvalidFormat("An OpenMath rational is invalid.");
        RequireParsedSymbol(children[0], profile.TypeDictionary, "rational");
        var numerator = ParseInteger(children[1]);
        var denominator = ParseInteger(children[2]);
        if (denominator <= 0)
            throw InvalidFormat("An OpenMath rational denominator must be positive.");
        try
        {
            var result = new MathRational(numerator, denominator);
            if (result.Numerator != numerator || result.Denominator != denominator)
                throw InvalidFormat("An OpenMath rational must be normalized.");
            return result;
        }
        catch (ArithmeticException exception)
        {
            throw InvalidFormat("An OpenMath rational is outside the supported range.", exception);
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
            value = type.Kind switch
            {
                MathBlockValueKind.Scalar => MathBlockValue.Scalar(ParseDouble(element), type.Unit),
                MathBlockValueKind.Boolean => MathBlockValue.Boolean(ParseBoolean(element, profile)),
                MathBlockValueKind.Complex => MathBlockValue.Complex(ParseComplex(element, profile), type.Unit),
                MathBlockValueKind.Vector => ParseVector(element, type, profile),
                MathBlockValueKind.Matrix => ParseMatrix(element, type, profile),
                MathBlockValueKind.ComplexVector => ParseComplexVector(element, type, profile),
                MathBlockValueKind.ComplexMatrix => ParseComplexMatrix(element, type, profile),
                MathBlockValueKind.PointSet => ParsePointSet(element, type, profile),
                MathBlockValueKind.Graph => ParseGraph(element, type, profile),
                MathBlockValueKind.RunSet => ParseRunSet(element, type, profile),
                MathBlockValueKind.BooleanVector => ParseBooleanVector(element, profile),
                _ => throw InvalidFormat("The OpenMath constant value kind is not supported.")
            };
        }
        catch (ArgumentException exception)
        {
            throw InvalidFormat("An OpenMath constant is invalid.", exception);
        }
        catch (InvalidDataException exception)
        {
            throw InvalidFormat("An OpenMath constant is invalid.", exception);
        }

        if (!value.IsValid || value.Type != type)
            throw InvalidFormat("An OpenMath constant does not match its type.");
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

    private static MathBlockValue ParseVector(
        BufferedElement element,
        MathBlockType type,
        MathBlockOpenMathProfileDescriptor profile)
    {
        var children = ReadBufferedValueApplication(element, "vector", profile);
        var values = new float[children.Length - 1];
        for (var index = 0; index < values.Length; index++)
            values[index] = ParseDouble(children[index + 1]);
        return MathBlockValue.Vector(values, type.Unit);
    }

    private static MathBlockValue ParseMatrix(
        BufferedElement element,
        MathBlockType type,
        MathBlockOpenMathProfileDescriptor profile)
    {
        var children = ReadBufferedValueApplication(element, "matrix", profile);
        var count = RequireMatrixElementCount(type, children.Length - 1);
        var values = new float[count];
        for (var index = 0; index < values.Length; index++)
            values[index] = ParseDouble(children[index + 1]);
        return MathBlockValue.Matrix(new MathBlockMatrix(type.Rows, type.Columns, values), type.Unit);
    }

    private static MathBlockComplexValue ParseComplex(
        BufferedElement element,
        MathBlockOpenMathProfileDescriptor profile)
    {
        var children = ReadBufferedValueApplication(element, "complex", profile);
        if (children.Length != ComplexChildren.Length)
            throw InvalidFormat("An OpenMath complex value is invalid.");
        return new MathBlockComplexValue(ParseDouble(children[1]), ParseDouble(children[2]));
    }

    private static MathBlockValue ParseComplexVector(
        BufferedElement element,
        MathBlockType type,
        MathBlockOpenMathProfileDescriptor profile)
    {
        var children = ReadBufferedValueApplication(element, "complex-vector", profile);
        var values = new MathBlockComplexValue[children.Length - 1];
        for (var index = 0; index < values.Length; index++)
            values[index] = ParseComplex(children[index + 1], profile);
        return MathBlockValue.ComplexVector(values, type.Unit);
    }

    private static MathBlockValue ParseComplexMatrix(
        BufferedElement element,
        MathBlockType type,
        MathBlockOpenMathProfileDescriptor profile)
    {
        var children = ReadBufferedValueApplication(element, "complex-matrix", profile);
        var count = RequireMatrixElementCount(type, children.Length - 1);
        var values = new MathBlockComplexValue[count];
        for (var index = 0; index < values.Length; index++)
            values[index] = ParseComplex(children[index + 1], profile);
        return MathBlockValue.ComplexMatrix(
            new MathBlockComplexMatrix(type.Rows, type.Columns, values),
            type.Unit);
    }

    private static MathBlockValue ParsePointSet(
        BufferedElement element,
        MathBlockType type,
        MathBlockOpenMathProfileDescriptor profile)
    {
        var children = ReadBufferedValueApplication(element, "point-set", profile);
        var values = new MathBlockPoint[children.Length - 1];
        for (var index = 0; index < values.Length; index++)
        {
            var pointChildren = ReadBufferedValueApplication(children[index + 1], "point", profile);
            if (pointChildren.Length != PointChildren.Length)
                throw InvalidFormat("An OpenMath point is invalid.");
            values[index] = new MathBlockPoint(
                ParseDouble(pointChildren[1]),
                ParseDouble(pointChildren[2]));
        }
        return MathBlockValue.PointSet(new MathBlockPointSet(values), type.Unit);
    }

    private static MathBlockValue ParseGraph(
        BufferedElement element,
        MathBlockType type,
        MathBlockOpenMathProfileDescriptor profile)
    {
        var children = ReadBufferedValueApplication(element, "graph", profile);
        if (children.Length < GraphHeadCount)
            throw InvalidFormat("An OpenMath graph is invalid.");
        var vertexCount = ParseInteger(children[1]);
        var edges = new MathBlockGraphEdge[children.Length - 2];
        for (var index = 0; index < edges.Length; index++)
        {
            var edgeChildren = ReadBufferedValueApplication(children[index + 2], "edge", profile);
            if (edgeChildren.Length != EdgeChildren.Length)
                throw InvalidFormat("An OpenMath graph edge is invalid.");
            edges[index] = new MathBlockGraphEdge(
                ParseInteger(edgeChildren[1]),
                ParseInteger(edgeChildren[2]),
                ParseDouble(edgeChildren[3]));
        }
        return MathBlockValue.Graph(new MathBlockGraph(vertexCount, edges), type.Unit);
    }

    private static MathBlockValue ParseRunSet(
        BufferedElement element,
        MathBlockType type,
        MathBlockOpenMathProfileDescriptor profile)
    {
        var children = ReadBufferedValueApplication(element, "run-set", profile);
        var values = new MathBlockRun[children.Length - 1];
        for (var index = 0; index < values.Length; index++)
        {
            var runChildren = ReadBufferedValueApplication(children[index + 1], "run", profile);
            if (runChildren.Length != RunChildren.Length)
                throw InvalidFormat("An OpenMath run is invalid.");
            values[index] = new MathBlockRun(
                ParseInteger(runChildren[1]),
                ParseInteger(runChildren[2]),
                ParseDouble(runChildren[3]));
        }
        return MathBlockValue.RunSet(new MathBlockRunSet(values), type.Unit);
    }

    private static MathBlockValue ParseBooleanVector(
        BufferedElement element,
        MathBlockOpenMathProfileDescriptor profile)
    {
        var children = ReadBufferedValueApplication(element, "boolean-vector", profile);
        var values = new bool[children.Length - 1];
        for (var index = 0; index < values.Length; index++)
            values[index] = ParseBoolean(children[index + 1], profile);
        return MathBlockValue.BooleanVector(values);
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
            throw InvalidFormat("An OpenMath float has an invalid hexadecimal value.");
        }
        // An OpenMath float is a binary64 pattern; a single written by this library is widened exactly, and any other value is rounded to the nearest single.
        var wide = BitConverter.Int64BitsToDouble(unchecked((long)bits));
        var value = (float)wide;
        if (!float.IsFinite(value))
            throw InvalidFormat("An OpenMath float must be finite and within the single-precision range.");
        return value;
    }

    private static bool ParseBoolean(
        BufferedElement element,
        MathBlockOpenMathProfileDescriptor profile)
    {
        var symbol = ParseSymbol(element);
        if (!string.Equals(symbol.Dictionary, profile.ValueDictionary, StringComparison.Ordinal))
            throw InvalidFormat("An OpenMath Boolean value is invalid.");
        return symbol.Name switch
        {
            "true" => true,
            "false" => false,
            _ => throw InvalidFormat("An OpenMath Boolean value is invalid.")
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
            throw InvalidFormat("An OpenMath integer is invalid.");
        }
        return value;
    }

    private static string ParseName(BufferedElement element, string role)
    {
        RequireBufferedElement(element, "OMSTR");
        RequireOnlyBufferedAttributes(element);
        var value = RequireBufferedTextOnly(element);
        if (string.IsNullOrWhiteSpace(value) || !string.Equals(value, value.Trim(), StringComparison.Ordinal) || value.Contains('\r', StringComparison.Ordinal))
            throw InvalidFormat($"An OpenMath {role} name is invalid.");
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
            throw InvalidFormat("An OpenMath node reference is invalid.");
        }
        if (nodeIndex >= maximumExclusive)
        {
            var exception = InvalidFormat("An OpenMath node reference is invalid.");
            if (forwardReference)
            {
                exception.Data[DiagnosticCodeKey] =
                    MathBlockOpenMathDiagnosticCode.ForwardReference;
            }
            throw exception;
        }
        return nodeIndex;
    }

    private static BufferedElement[] ReadBufferedApplication(BufferedElement element)
    {
        RequireBufferedElement(element, "OMA");
        var children = ReadBufferedChildren(element);
        if (children.Length == 0)
            throw InvalidFormat("An OpenMath application is empty.");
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
            throw InvalidFormat("An OpenMath symbol is invalid.");
    }

    private static BufferedElement[] ReadBufferedChildren(BufferedElement element)
    {
        if (element.HasUnsupportedContent || !IsXmlWhitespace(element.Text))
            throw InvalidFormat("OpenMath element content is invalid.");
        return element.Children;
    }

    private static void RequireNoBufferedContent(BufferedElement element)
    {
        if (element.Children.Length != 0 ||
            element.HasUnsupportedContent ||
            !IsXmlWhitespace(element.Text))
        {
            throw InvalidFormat("An OpenMath token contains unsupported content.");
        }
    }

    private static string RequireBufferedTextOnly(BufferedElement element)
    {
        if (element.Children.Length != 0 || element.HasUnsupportedContent)
            throw InvalidFormat("An OpenMath token contains unsupported content.");
        return element.Text;
    }

    private static void RequireBufferedElement(BufferedElement element, string localName)
    {
        if (!string.Equals(element.LocalName, localName, StringComparison.Ordinal) || !string.Equals(element.NamespaceName, NamespaceUri, StringComparison.Ordinal))
            throw InvalidFormat($"Expected the OpenMath {localName} element.");
    }

    private static string RequireBufferedAttribute(BufferedElement element, string name)
    {
        for (var index = 0; index < element.Attributes.Count; index++)
        {
            var attribute = element.Attributes[index];
            if (attribute.NamespaceName.Length == 0 && string.Equals(attribute.LocalName, name, StringComparison.Ordinal))
                return attribute.Value;
        }
        throw InvalidFormat($"The OpenMath {name} attribute is missing.");
    }

    private static void RequireOnlyBufferedAttributes(
        BufferedElement element,
        params string[] names) =>
        RequireOnlyBufferedAttributes(element.Attributes, names);

    private static void RequireOnlyBufferedAttributes(
        IReadOnlyList<BufferedAttribute> attributes,
        params string[] names)
    {
        for (var attributeIndex = 0; attributeIndex < attributes.Count; attributeIndex++)
        {
            var attribute = attributes[attributeIndex];
            if (attribute.IsNamespaceDeclaration)
                continue;
            if (attribute.NamespaceName.Length != 0)
                throw InvalidFormat("An OpenMath attribute namespace is invalid.");

            var supported = false;
            for (var nameIndex = 0; nameIndex < names.Length; nameIndex++)
            {
                if (!string.Equals(attribute.LocalName, names[nameIndex], StringComparison.Ordinal))
                    continue;
                supported = true;
                break;
            }
            if (!supported)
                throw InvalidFormat("An OpenMath attribute is not supported.");
        }
    }

    private sealed class OpenMathSemanticReader(
        OpenMathImportOptionsSnapshot options,
        bool byteInput)
    {
        private readonly Stack<ElementFrame> frames = new();
        private readonly List<MathBlockOperation> operations = [];
        private readonly List<MathBlockOpenMathOperationOccurrence> occurrences = [];
        private readonly Dictionary<string, MathBlockOpenMathSourceLocation>? sourceLocations =
            options.CaptureSourceLocations
                ? new Dictionary<string, MathBlockOpenMathSourceLocation>(StringComparer.Ordinal)
                : null;
        private MathBlockOpenMathProfileDescriptor? profile;
        private MathBlockProgramBuilder? builder;

        // UGG override: UGG4003
        // Why: the root element sets the profile before any element inside it is completed.
        private MathBlockOpenMathProfileDescriptor RootProfile => profile!;

        // UGG override: UGG4003
        // Why: the root element sets the builder before any element inside it is completed.
        private MathBlockProgramBuilder RootBuilder => builder!;
        private int valueElementCount;
        private int nodeCount;
        private bool rootSeen;
        private bool rootComplete;
        private MathBlockOpenMathImportResult? result;

        public void Accept(XmlReader reader, string? asynchronousValue = null)
        {
            switch (reader.NodeType)
            {
                case XmlNodeType.Element:
                    StartElement(reader);
                    return;
                case XmlNodeType.EndElement:
                    EndElement(reader);
                    return;
                case XmlNodeType.Text:
                case XmlNodeType.CDATA:
                case XmlNodeType.Whitespace:
                case XmlNodeType.SignificantWhitespace:
                    AddText(asynchronousValue ?? reader.Value);
                    return;
                case XmlNodeType.XmlDeclaration:
                    if (frames.Count != 0 || rootSeen)
                        RejectUnsupportedContent();
                    if (byteInput &&
                        reader.GetAttribute("encoding") is { } encoding &&
                        !string.Equals(encoding, "utf-8", StringComparison.OrdinalIgnoreCase))
                    {
                        throw InvalidFormat(
                            "The OpenMath byte source uses an unsupported encoding.");
                    }
                    return;
                case XmlNodeType.None:
                    return;
                default:
                    AddUnsupportedContent();
                    return;
            }
        }

        public MathBlockOpenMathImportResult Complete()
        {
            if (frames.Count != 0)
                throw InvalidFormat("The OpenMath source is not valid XML.");
            if (!rootSeen || !rootComplete || result is null)
                throw InvalidFormat("The OpenMath source is not valid XML.");
            return result;
        }

        private void StartElement(XmlReader reader)
        {
            var header = ReadHeader(reader);
            ElementRole role;
            if (frames.Count == 0)
            {
                if (rootSeen)
                    throw InvalidFormat("The OpenMath document contains unsupported content.");
                rootSeen = true;
                role = ElementRole.Root;
                profile = SelectRootProfile(header, options.Profiles);
                builder = new MathBlockProgramBuilder(profile.Registry);
            }
            else
            {
                role = frames.Peek().NextChildRole();
            }

            var frame = new ElementFrame(header, role);
            if (!reader.IsEmptyElement)
            {
                frames.Push(frame);
                return;
            }
            CompleteFrame(frame);
        }

        private void EndElement(XmlReader reader)
        {
            if (frames.Count == 0)
                throw InvalidFormat("The OpenMath source is not valid XML.");
            var frame = frames.Pop();
            if (!string.Equals(frame.Header.LocalName, reader.LocalName, StringComparison.Ordinal) ||
!string.Equals(frame.Header.NamespaceName, reader.NamespaceURI, StringComparison.Ordinal))
            {
                throw InvalidFormat("The OpenMath source is not valid XML.");
            }
            CompleteFrame(frame);
        }

        private void AddText(string value)
        {
            // UGG override: UGG3105
            // Why: white space outside the document element carries nothing in the notation; other text is refused here.
            if (frames.Count == 0)
            {
                if (!IsXmlWhitespace(value))
                    RejectUnsupportedContent();
                return;
            }
            frames.Peek().AddText(value);
        }

        private void AddUnsupportedContent()
        {
            if (frames.Count == 0)
            {
                RejectUnsupportedContent();
                return;
            }
            frames.Peek().AddUnsupportedContent();
        }

        private static void RejectUnsupportedContent() =>
            throw InvalidFormat("The OpenMath document contains unsupported content.");

        private void CompleteFrame(ElementFrame frame)
        {
            object completed = frame.Role switch
            {
                ElementRole.Root => CompleteRoot(frame),
                ElementRole.Program => CompleteProgram(frame),
                ElementRole.Nodes => CompleteNodeCollection(frame),
                ElementRole.Outputs => CompleteOutputs(frame),
                _ => frame.CreateBufferedElement()
            };

            if (frame.Role == ElementRole.Root)
            {
                rootComplete = true;
                return;
            }
            if (frames.Count == 0)
                throw InvalidFormat("The OpenMath source is not valid XML.");
            AddCompletedChild(frames.Peek(), completed);
        }

        private Supprocom.MathBlocks.MathBlockOpenMath.RootResult CompleteRoot(ElementFrame frame)
        {
            RequireStructuralContent(frame);
            if (frame.ChildCount != RootChildren.Length)
                throw InvalidFormat("The OpenMath root must contain one object.");
            if (frame.Children[0] is not ProgramResult program)
                throw InvalidFormat("The OpenMath root must contain one object.");
            if (program.Error is not null)
                throw program.Error;

            try
            {
                result = new MathBlockOpenMathImportResult(
                    RootBuilder.Build(),
                    RootProfile,
                    operations,
                    occurrences,
                    sourceLocations);
            }
            catch (InvalidOperationException exception)
            {
                throw InvalidFormat("The OpenMath program is invalid.", exception);
            }
            return RootResult.Instance;
        }

        // The failure of a part of the program is kept in the part's result and thrown when the program element completes.
        private static FormatException? Deferred(Action complete)
        {
            try
            {
                complete();
                return null;
            }
            // UGG override: UGG3103
            // Why: the failure is returned and kept in the result of the part; the program element throws it.
            catch (FormatException exception)
            {
                return exception;
            }
        }

        private Supprocom.MathBlocks.MathBlockOpenMath.ProgramResult CompleteProgram(ElementFrame frame)
        {
            return new ProgramResult(Deferred(() => CompleteProgramCore(frame, RootProfile)));
        }

        private static void CompleteProgramCore(
            ElementFrame frame,
            MathBlockOpenMathProfileDescriptor profile)
        {
            RequireOnlyBufferedAttributes(frame.Header.Attributes);
            RequireStructuralElement(frame, "OMA");
            RequireStructuralContent(frame);
            if (frame.ChildCount == 0)
                throw InvalidFormat("An OpenMath application is empty.");
            if (frame.ChildCount != ProgramChildCount)
                throw InvalidFormat("The OpenMath program must contain nodes and outputs.");
            if (frame.Children[0] is not BufferedElement head)
                throw InvalidFormat("An OpenMath symbol is invalid.");
            RequireParsedSymbol(head, profile.ProgramDictionary, "program");
            if (frame.Children[1] is not NodesResult nodes ||
                frame.Children[2] is not OutputsResult outputs)
            {
                throw InvalidFormat("The OpenMath program must contain nodes and outputs.");
            }
            if (nodes.Error is not null)
                throw nodes.Error;
            if (outputs.Error is not null)
                throw outputs.Error;
        }

        private static int CompleteNodes(
            ElementFrame frame,
            MathBlockOpenMathProfileDescriptor profile)
        {
            RequireOnlyBufferedAttributes(frame.Header.Attributes);
            RequireStructuralElement(frame, "OMA");
            RequireStructuralContent(frame);
            if (frame.ChildCount == 0)
                throw InvalidFormat("An OpenMath application is empty.");
            if (frame.Children[0] is not BufferedElement head)
                throw InvalidFormat("An OpenMath symbol is invalid.");
            RequireParsedSymbol(head, profile.ProgramDictionary, "nodes");
            return frame.ChildCount - 1;
        }

        private Supprocom.MathBlocks.MathBlockOpenMath.NodesResult CompleteNodeCollection(ElementFrame frame)
        {
            var error = Deferred(() => nodeCount = CompleteNodes(frame, RootProfile));
            return error is null ? new NodesResult(nodeCount, frame.DeferredError) : new NodesResult(0, error);
        }

        private static void CompleteOutputsCore(
            ElementFrame frame,
            MathBlockOpenMathProfileDescriptor profile)
        {
            RequireOnlyBufferedAttributes(frame.Header.Attributes);
            RequireStructuralElement(frame, "OMA");
            RequireStructuralContent(frame);
            if (frame.ChildCount == 0)
                throw InvalidFormat("An OpenMath application is empty.");
            if (frame.ChildCount < ProgramPrefixCount)
                throw InvalidFormat("The OpenMath program requires an output.");
            if (frame.Children[0] is not BufferedElement head)
                throw InvalidFormat("An OpenMath symbol is invalid.");
            RequireParsedSymbol(head, profile.ProgramDictionary, "outputs");
            if (frame.DeferredError is not null)
                throw frame.DeferredError;
        }

        private Supprocom.MathBlocks.MathBlockOpenMath.OutputsResult CompleteOutputs(ElementFrame frame)
        {
            return new OutputsResult(Deferred(() => CompleteOutputsCore(frame, RootProfile)));
        }

        private void AddCompletedChild(ElementFrame parent, object child)
        {
            switch (parent.Role)
            {
                case ElementRole.Node:
                case ElementRole.Output:
                case ElementRole.Buffered:
                    // UGG override: UGG4002
                    // Why: a node, an output and a buffered element have only buffered elements as children.
                    parent.AddBufferedChild((BufferedElement)child);
                    break;
                case ElementRole.Nodes when parent.ChildCount > 0:
                    if (parent.ChildCount - MathBlockSampleSizes.Single >= options.MaximumNodes)
                    {
                        parent.RecordError(
                            InvalidFormat("The OpenMath source exceeds the node limit."));
                    }
                    // UGG override: UGG4002
                    // Why: a child of another kind is recorded as an invalid node.
                    if (child is not BufferedElement node)
                    {
                        parent.RecordError(InvalidFormat("An OpenMath node is invalid."));
                    }
                    else if (parent.DeferredError is null)
                    {
                        try
                        {
                            ParseNode(
                                node,
                                parent.ChildCount - 1,
                                RootBuilder,
                                RootProfile,
                                operations,
                                occurrences,
                                sourceLocations,
                                options.MaximumValueElements,
                                ref valueElementCount);
                        }
                        catch (FormatException exception)
                        {
                            AttachNodeDiagnosticContext(
                                exception,
                                node,
                                parent.ChildCount - 1,
                                RootProfile);
                            parent.RecordError(exception);
                        }
                    }
                    parent.Children.Add(NodeResult.Instance);
                    break;
                case ElementRole.Outputs when parent.ChildCount > 0:
                    if (parent.ChildCount - MathBlockSampleSizes.Single >= options.MaximumOutputs)
                    {
                        parent.RecordError(
                            InvalidFormat("The OpenMath source exceeds the output limit."));
                    }
                    // UGG override: UGG4002
                    // Why: a child of another kind is recorded as an invalid output.
                    if (child is not BufferedElement output)
                    {
                        parent.RecordError(InvalidFormat("An OpenMath output is invalid."));
                    }
                    else if (parent.DeferredError is null)
                    {
                        try
                        {
                            ParseOutput(
                                output,
                                RootBuilder,
                                nodeCount,
                                parent.ChildCount - 1,
                                sourceLocations,
                                RootProfile);
                        }
                        catch (FormatException exception)
                        {
                            AttachElementDiagnosticContext(
                                exception,
                                output,
                                string.Concat(
                                    "/program/outputs/",
                                    (parent.ChildCount - 1).ToString(
                                        CultureInfo.InvariantCulture)),
                                null);
                            parent.RecordError(exception);
                        }
                    }
                    parent.Children.Add(OutputResult.Instance);
                    break;
                default:
                    parent.Children.Add(child);
                    break;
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
            var dictionary = TryGetBufferedAttribute(head, "cd");
            var symbol = TryGetBufferedAttribute(head, "name");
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

        private static string? TryGetBufferedAttribute(
            BufferedElement element,
            string name)
        {
            for (var index = 0; index < element.Attributes.Count; index++)
            {
                var attribute = element.Attributes[index];
                if (attribute.NamespaceName.Length == 0 && string.Equals(attribute.LocalName, name, StringComparison.Ordinal))
                    return attribute.Value;
            }
            return null;
        }

        // The content dictionary base selects the profile; its group must then match that
        // profile. Profiles are tried in ascending order, so a Profile 1 document never
        // constructs a higher profile.
        private static MathBlockOpenMathProfileDescriptor SelectRootProfile(
            BufferedHeader header,
            Lazy<MathBlockOpenMathProfileDescriptor>[] profiles)
        {
            if (!string.Equals(header.LocalName, "OMOBJ", StringComparison.Ordinal) || !string.Equals(header.NamespaceName, NamespaceUri, StringComparison.Ordinal))
                throw InvalidFormat("Expected the OpenMath OMOBJ element.");
            RequireOnlyBufferedAttributes(header.Attributes, "version", "cdbase", "cdgroup");
            if (!string.Equals(RequireBufferedAttribute(header, "version"), StandardVersion, StringComparison.Ordinal))
                throw InvalidFormat("The OpenMath version is not supported.");
            var contentDictionaryBase = RequireBufferedAttribute(header, "cdbase");
            MathBlockOpenMathProfileDescriptor? selected = null;
            for (var index = 0; index < profiles.Length && selected is null; index++)
            {
                var candidate = profiles[index].Value;
                if (string.Equals(contentDictionaryBase, candidate.ContentDictionaryBase, StringComparison.Ordinal))
                    selected = candidate;
            }
            if (selected is null)
                throw InvalidFormat("The OpenMath content dictionary base is not supported.");
            if (!string.Equals(RequireBufferedAttribute(header, "cdgroup"), selected.ContentDictionaryGroup, StringComparison.Ordinal))
                throw InvalidFormat("The OpenMath content dictionary group is not supported.");
            return selected;
        }

        private static string RequireBufferedAttribute(BufferedHeader header, string name)
        {
            for (var index = 0; index < header.Attributes.Count; index++)
            {
                var attribute = header.Attributes[index];
                if (attribute.NamespaceName.Length == 0 && string.Equals(attribute.LocalName, name, StringComparison.Ordinal))
                    return attribute.Value;
            }
            throw InvalidFormat($"The OpenMath {name} attribute is missing.");
        }

        private static void RequireStructuralElement(ElementFrame frame, string localName)
        {
            if (!string.Equals(frame.Header.LocalName, localName, StringComparison.Ordinal) ||
!string.Equals(frame.Header.NamespaceName, NamespaceUri, StringComparison.Ordinal))
            {
                throw InvalidFormat($"Expected the OpenMath {localName} element.");
            }
        }

        private static void RequireStructuralContent(ElementFrame frame)
        {
            if (frame.HasUnsupportedContent)
                throw InvalidFormat("OpenMath element content is invalid.");
        }

        private static BufferedHeader ReadHeader(XmlReader reader)
        {
            var lineInfo = (IXmlLineInfo)reader;
            var line = lineInfo.HasLineInfo() ? lineInfo.LineNumber : 0;
            var column = lineInfo.HasLineInfo() ? lineInfo.LinePosition : 0;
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
            return new BufferedHeader(
                reader.LocalName,
                reader.NamespaceURI,
                attributes,
                line,
                column);
        }
    }

    private sealed class ElementFrame(BufferedHeader header, ElementRole role)
    {
        private List<BufferedElement>? bufferedChildren;
        private List<object>? children;
        private string? bufferedText;
        private System.Text.StringBuilder? bufferedTextBuilder;

        public BufferedHeader Header { get; } = header;
        public ElementRole Role { get; } = role;
        public List<object> Children => children ??= [];
        public int ChildCount => children?.Count ?? 0;
        public FormatException? DeferredError { get; private set; }
        public bool HasUnsupportedContent { get; private set; }

        public ElementRole NextChildRole() => Role switch
        {
            ElementRole.Root when ChildCount == 0 => ElementRole.Program,
            ElementRole.Program when ChildCount == ProgramNodesPosition => ElementRole.Nodes,
            ElementRole.Program when ChildCount == ProgramOutputsPosition => ElementRole.Outputs,
            ElementRole.Nodes when ChildCount > 0 => ElementRole.Node,
            ElementRole.Outputs when ChildCount > 0 => ElementRole.Output,
            _ => ElementRole.Buffered
        };

        public void AddText(string value)
        {
            if (Role is ElementRole.Node or ElementRole.Output or ElementRole.Buffered)
            {
                if (bufferedText is null)
                {
                    bufferedText = value;
                }
                else
                {
                    bufferedTextBuilder ??= new System.Text.StringBuilder(bufferedText);
                    bufferedTextBuilder.Append(value);
                }
                return;
            }
            if (!IsXmlWhitespace(value))
                HasUnsupportedContent = true;
        }

        public void AddUnsupportedContent()
        {
            if (Role is ElementRole.Node or ElementRole.Output or ElementRole.Buffered)
            {
                HasUnsupportedContent = true;
                return;
            }
            HasUnsupportedContent = true;
        }

        public void AddBufferedChild(BufferedElement element) =>
            (bufferedChildren ??= []).Add(element);

        public void RecordError(FormatException exception) =>
            DeferredError ??= exception;

        public BufferedElement CreateBufferedElement() =>
            new(
                Header.LocalName,
                Header.NamespaceName,
                Header.Attributes,
                bufferedChildren?.ToArray() ?? [],
                bufferedTextBuilder?.ToString() ?? bufferedText ?? string.Empty,
                HasUnsupportedContent,
                Header.Line,
                Header.Column);
    }

    private readonly record struct BufferedHeader(
        string LocalName,
        string NamespaceName,
        IReadOnlyList<BufferedAttribute> Attributes,
        int Line,
        int Column);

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

    private sealed record RootResult
    {
        public static RootResult Instance { get; } = new();
    }

    private sealed record ProgramResult(FormatException? Error);

    private sealed record NodesResult(int Count, FormatException? Error);

    private sealed record NodeResult
    {
        public static NodeResult Instance { get; } = new();
    }

    private sealed record OutputsResult(FormatException? Error);

    private sealed record OutputResult
    {
        public static OutputResult Instance { get; } = new();
    }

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

    private sealed class ReadOnlySequenceStream : Stream
    {
        private readonly long length;
        private ReadOnlySequence<byte> remaining;

        public ReadOnlySequenceStream(ReadOnlySequence<byte> source)
        {
            length = source.Length;
            remaining = source;
        }

        public override bool CanRead => true;
        public override bool CanSeek => false;
        public override bool CanWrite => false;
        public override long Length => length;
        public override long Position
        {
            get => length - remaining.Length;
            set => throw new NotSupportedException();
        }

        public override int Read(byte[] buffer, int offset, int count) =>
            Read(buffer.AsSpan(offset, count));

        public override int Read(Span<byte> buffer)
        {
            if (buffer.Length == 0 || remaining.IsEmpty)
                return 0;
            var count = (int)Math.Min(buffer.Length, remaining.Length);
            remaining.Slice(0, count).CopyTo(buffer);
            remaining = remaining.Slice(count);
            return count;
        }

        public override void Flush() => throw new NotSupportedException();
        public override long Seek(long offset, SeekOrigin origin) =>
            throw new NotSupportedException();
        public override void SetLength(long value) => throw new NotSupportedException();
        public override void Write(byte[] buffer, int offset, int count) =>
            throw new NotSupportedException();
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

    private enum ElementRole
    {
        Root,
        Program,
        Nodes,
        Node,
        Outputs,
        Output,
        Buffered
    }
}
