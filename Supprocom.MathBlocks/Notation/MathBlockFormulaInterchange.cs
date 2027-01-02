using System.Buffers;
using System.Diagnostics;
using System.Diagnostics.CodeAnalysis;
using System.Globalization;
using System.Text;
using System.Xml;
using Code = Supprocom.MathBlocks.MathBlockFormulaDiagnosticCode;

namespace Supprocom.MathBlocks;

/// <summary>
/// Exports and imports MathBlocks programs and formulas as OpenMath or Content MathML.
/// </summary>
public static partial class MathBlockFormulaInterchange
{
    /// <summary>Gets the maximum accepted formula-document character count.</summary>
    internal static int MaximumDocumentCharacters =>
        MathBlockFormulaInterchangeOptions.Default.MaximumDocumentCharacters;

    /// <summary>Gets the maximum accepted UTF-8 formula-document byte count.</summary>
    internal static int MaximumDocumentUtf8Bytes =>
        MathBlockFormulaInterchangeOptions.Default.MaximumDocumentUtf8Bytes;

    /// <summary>Gets the maximum number of buffered visible-expression elements.</summary>
    internal static int MaximumExpressionElements =>
        MathBlockFormulaInterchangeOptions.Default.MaximumExpressionElements;

    /// <summary>Gets the maximum visible-expression nesting depth.</summary>
    internal static int MaximumExpressionDepth =>
        MathBlockFormulaInterchangeOptions.Default.MaximumExpressionDepth;

    private const string OpenMathNamespace = "http://www.openmath.org/OpenMath";
    private const string MathMlNamespace = "http://www.w3.org/1998/Math/MathML";
    private const string DefaultOutputName = "result";
    private const string ExactAnnotationMediaTypePrefix =
        "application/vnd.supprocom.mathblocks.openmath-profile";
    private static readonly Encoding StrictUtf8 = new UTF8Encoding(false, true);
    private static readonly Dictionary<string, MathBlockType> EmptyBindings = new(StringComparer.Ordinal);

    /// <summary>
    /// Exports a program or one selected output as canonical OpenMath or Content MathML in the oldest
    /// published profile that contains every exported operation.
    /// </summary>
    public static string Export(
        MathBlockProgram program,
        MathBlockFormulaFormat format,
        string? output = null)
    {
        ArgumentNullException.ThrowIfNull(program);
        RequireFormat(format);
        if (output is not null)
        {
            if (string.IsNullOrWhiteSpace(output) || !string.Equals(output, output.Trim(), StringComparison.Ordinal))
                throw new ArgumentException("A canonical output name is required.", nameof(output));
            return ExportCore(program, output, format, null);
        }
        if (format == MathBlockFormulaFormat.OpenMath)
            return MathBlockOpenMath.Export(program);
        if (program.OutputCount == MathBlockInterchangeShapes.AnnotationOutputCount)
            return ExportCore(program, program.GetOutputName(0), MathBlockFormulaFormat.ContentMathMl, null);
        throw new InvalidOperationException(
            "Content MathML export requires a single output; specify an output name.");
    }

    /// <summary>
    /// Imports an OpenMath or Content MathML document, auto-detecting its format and profile.
    /// </summary>
    public static MathBlockProgram Import(
        string source,
        MathBlockFormulaInterchangeOptions? options = null)
    {
        ArgumentNullException.ThrowIfNull(source);
        var effectiveOptions = options ?? MathBlockFormulaInterchangeOptions.Default;
        RequireOptions(effectiveOptions);
        if (source.Length == 0)
            throw MathBlockOpenMath.InvalidFormat(Code.SourceEmpty, "The formula source is empty.");
        if (source.Length > effectiveOptions.MaximumDocumentCharacters)
            throw MathBlockOpenMath.InvalidFormat(Code.DocumentCharacterLimitExceeded, "The formula source exceeds the character limit.");

        var kind = InspectDocument(source, effectiveOptions);
        var outputName = effectiveOptions.OutputName ?? DefaultOutputName;
        if (effectiveOptions.InputTypes is { } inputTypes)
        {
            var format = kind is DocumentKind.AnnotatedOpenMath or
                DocumentKind.OpenMathProgram or
                DocumentKind.StandardOpenMath
                ? MathBlockFormulaFormat.OpenMath
                : MathBlockFormulaFormat.ContentMathMl;
            return Import(source, format, inputTypes, outputName, effectiveOptions).Program;
        }

        return kind switch
        {
            DocumentKind.OpenMathProgram =>
                MathBlockOpenMath.Import(source, effectiveOptions.OpenMathOptions).Program,
            DocumentKind.AnnotatedOpenMath =>
                ImportCore(source, MathBlockFormulaFormat.OpenMath, PublishedProfiles, effectiveOptions).Program,
            DocumentKind.AnnotatedContentMathMl =>
                ImportCore(source, MathBlockFormulaFormat.ContentMathMl, PublishedProfiles, effectiveOptions).Program,
            DocumentKind.StandardOpenMath =>
                Import(source, MathBlockFormulaFormat.OpenMath, EmptyBindings, outputName, effectiveOptions).Program,
            DocumentKind.StandardContentMathMl =>
                Import(source, MathBlockFormulaFormat.ContentMathMl, EmptyBindings, outputName, effectiveOptions).Program,
            _ => throw new UnreachableException("Unknown formula document kind.")
        };
    }

    /// <summary>
    /// Attempts to import an OpenMath or Content MathML document, auto-detecting its format and profile.
    /// </summary>
    public static bool TryImport(
        string? source,
        [NotNullWhen(true)] out MathBlockProgram? program,
        [NotNullWhen(false)] out MathBlockFormulaDiagnostic? diagnostic,
        MathBlockFormulaInterchangeOptions? options = null)
    {
        var effectiveOptions = options ?? MathBlockFormulaInterchangeOptions.Default;
        RequireOptions(effectiveOptions);
        if (source is null)
        {
            program = null;
            diagnostic = new MathBlockFormulaDiagnostic(
                Code.SourceNull,
                "The formula source is null.");
            return false;
        }
        try
        {
            program = Import(source, effectiveOptions);
            diagnostic = null;
            return true;
        }
        catch (FormatException exception)
        {
            program = null;
            diagnostic = CreateDiagnostic(exception);
            return false;
        }
    }

    /// <summary>
    /// Exports one selected output as a canonical formula document in the lowest profile that
    /// contains every operation reachable from that output.
    /// </summary>
    internal static string Export(
        MathBlockProgram program,
        string outputName,
        MathBlockFormulaFormat format) =>
        ExportCore(program, outputName, format, null);

    /// <summary>Exports one selected output as a canonical formula document in the specified profile.</summary>
    internal static string Export(
        MathBlockProgram program,
        string outputName,
        MathBlockFormulaFormat format,
        MathBlockFormulaProfileDescriptor profile)
    {
        ArgumentNullException.ThrowIfNull(profile);
        return ExportCore(program, outputName, format, profile);
    }

    /// <summary>Exports one selected output as canonical UTF-8 in its lowest covering profile.</summary>
    internal static byte[] ExportUtf8(
        MathBlockProgram program,
        string outputName,
        MathBlockFormulaFormat format) =>
        StrictUtf8.GetBytes(ExportCore(program, outputName, format, null));

    /// <summary>Exports one selected output as canonical UTF-8 in the specified profile.</summary>
    internal static byte[] ExportUtf8(
        MathBlockProgram program,
        string outputName,
        MathBlockFormulaFormat format,
        MathBlockFormulaProfileDescriptor profile) =>
        StrictUtf8.GetBytes(Export(program, outputName, format, profile));

    /// <summary>Gets the exact canonical UTF-8 byte count in the lowest covering profile.</summary>
    internal static int GetUtf8ByteCount(
        MathBlockProgram program,
        string outputName,
        MathBlockFormulaFormat format) =>
        StrictUtf8.GetByteCount(ExportCore(program, outputName, format, null));

    /// <summary>Gets the exact canonical UTF-8 byte count in the specified profile.</summary>
    internal static int GetUtf8ByteCount(
        MathBlockProgram program,
        string outputName,
        MathBlockFormulaFormat format,
        MathBlockFormulaProfileDescriptor profile) =>
        StrictUtf8.GetByteCount(Export(program, outputName, format, profile));

    /// <summary>Tries to write one canonical formula into a supplied UTF-8 destination.</summary>
    internal static bool TryWriteUtf8(
        MathBlockProgram program,
        string outputName,
        MathBlockFormulaFormat format,
        Span<byte> destination,
        out int bytesWritten) =>
        TryWriteUtf8(
            ExportCore(program, outputName, format, null),
            destination,
            out bytesWritten);

    /// <summary>Tries to write one canonical formula in the specified profile into a UTF-8 destination.</summary>
    internal static bool TryWriteUtf8(
        MathBlockProgram program,
        string outputName,
        MathBlockFormulaFormat format,
        MathBlockFormulaProfileDescriptor profile,
        Span<byte> destination,
        out int bytesWritten) =>
        TryWriteUtf8(
            Export(program, outputName, format, profile),
            destination,
            out bytesWritten);

    /// <summary>Writes one canonical formula through a caller-owned buffer writer.</summary>
    internal static void WriteUtf8(
        MathBlockProgram program,
        string outputName,
        MathBlockFormulaFormat format,
        IBufferWriter<byte> destination)
    {
        ArgumentNullException.ThrowIfNull(destination);
        destination.Write(StrictUtf8.GetBytes(ExportCore(program, outputName, format, null)));
    }

    /// <summary>Writes one canonical formula in the specified profile through a buffer writer.</summary>
    internal static void WriteUtf8(
        MathBlockProgram program,
        string outputName,
        MathBlockFormulaFormat format,
        MathBlockFormulaProfileDescriptor profile,
        IBufferWriter<byte> destination)
    {
        ArgumentNullException.ThrowIfNull(destination);
        destination.Write(ExportUtf8(program, outputName, format, profile));
    }

    /// <summary>Writes one canonical formula to a caller-owned character writer.</summary>
    internal static void Write(
        MathBlockProgram program,
        string outputName,
        MathBlockFormulaFormat format,
        TextWriter destination)
    {
        ArgumentNullException.ThrowIfNull(destination);
        destination.Write(ExportCore(program, outputName, format, null));
    }

    /// <summary>Writes one canonical formula in the specified profile to a character writer.</summary>
    internal static void Write(
        MathBlockProgram program,
        string outputName,
        MathBlockFormulaFormat format,
        MathBlockFormulaProfileDescriptor profile,
        TextWriter destination)
    {
        ArgumentNullException.ThrowIfNull(destination);
        destination.Write(Export(program, outputName, format, profile));
    }

    /// <summary>Writes one canonical formula to a caller-owned byte stream.</summary>
    internal static void WriteUtf8(
        MathBlockProgram program,
        string outputName,
        MathBlockFormulaFormat format,
        Stream destination)
    {
        ArgumentNullException.ThrowIfNull(destination);
        if (!destination.CanWrite)
            throw new ArgumentException("The destination stream must support writing.", nameof(destination));
        destination.Write(StrictUtf8.GetBytes(ExportCore(program, outputName, format, null)));
    }

    /// <summary>Writes one canonical formula in the specified profile to a byte stream.</summary>
    internal static void WriteUtf8(
        MathBlockProgram program,
        string outputName,
        MathBlockFormulaFormat format,
        MathBlockFormulaProfileDescriptor profile,
        Stream destination)
    {
        ArgumentNullException.ThrowIfNull(destination);
        if (!destination.CanWrite)
            throw new ArgumentException("The destination stream must support writing.", nameof(destination));
        destination.Write(ExportUtf8(program, outputName, format, profile));
    }

    /// <summary>Writes one canonical formula asynchronously to a caller-owned byte stream.</summary>
    internal static async Task WriteUtf8Async(
        MathBlockProgram program,
        string outputName,
        MathBlockFormulaFormat format,
        Stream destination,
        CancellationToken cancellationToken = default)
    {
        ArgumentNullException.ThrowIfNull(destination);
        if (!destination.CanWrite)
            throw new ArgumentException("The destination stream must support writing.", nameof(destination));
        cancellationToken.ThrowIfCancellationRequested();
        var source = StrictUtf8.GetBytes(ExportCore(program, outputName, format, null));
        await destination.WriteAsync(source, cancellationToken).ConfigureAwait(false);
    }

    /// <summary>Writes one canonical formula asynchronously to a caller-owned character writer.</summary>
    internal static async Task WriteAsync(
        MathBlockProgram program,
        string outputName,
        MathBlockFormulaFormat format,
        TextWriter destination,
        CancellationToken cancellationToken = default)
    {
        ArgumentNullException.ThrowIfNull(destination);
        cancellationToken.ThrowIfCancellationRequested();
        var source = ExportCore(program, outputName, format, null);
        await destination.WriteAsync(source.AsMemory(), cancellationToken).ConfigureAwait(false);
    }

    /// <summary>
    /// Gets the lowest supported profile that contains every operation reachable from one output.
    /// </summary>
    internal static MathBlockFormulaProfileDescriptor SelectProfile(
        MathBlockProgram program,
        string outputName) =>
        CreateSelection(program, outputName, PublishedProfiles, null).Profile;

    internal static MathBlockFormulaProfileDescriptor SelectProfile(
        MathBlockProgram program,
        string outputName,
        MathBlockFormulaProfileDescriptor[] profiles) =>
        CreateSelection(program, outputName, CreateCandidates(profiles), null).Profile;

    private static string ExportCore(
        MathBlockProgram program,
        string outputName,
        MathBlockFormulaFormat format,
        MathBlockFormulaProfileDescriptor? profile)
    {
        var selection = CreateSelection(program, outputName, PublishedProfiles, profile);
        return ExportSelection(selection, format);
    }

    private static string ExportSelection(
        FormulaSelection selection,
        MathBlockFormulaFormat format)
    {
        var exact = MathBlockOpenMath.Export(selection.Program, selection.Profile.OpenMathProfile);
        var result = new StringBuilder();
        using (var writer = XmlWriter.Create(result, CreateWriterSettings()))
            WriteDocument(writer, selection, exact, format);
        return result.ToString();
    }

    private static bool TryWriteUtf8(
        string source,
        Span<byte> destination,
        out int bytesWritten)
    {
        var required = StrictUtf8.GetByteCount(source);
        if (destination.Length < required)
        {
            bytesWritten = 0;
            return false;
        }
        bytesWritten = StrictUtf8.GetBytes(source, destination);
        return true;
    }

    /// <summary>Imports one canonical formula document.</summary>
    internal static MathBlockFormulaImportResult Import(
        string source,
        MathBlockFormulaFormat format) =>
        Import(source, format, MathBlockFormulaInterchangeOptions.Default);

    /// <summary>Imports one canonical formula document with the specified size ceilings.</summary>
    /// <exception cref="ArgumentOutOfRangeException">A ceiling is above the .NET limit it is bounded by.</exception>
    internal static MathBlockFormulaImportResult Import(
        string source,
        MathBlockFormulaFormat format,
        MathBlockFormulaInterchangeOptions options)
    {
        ArgumentNullException.ThrowIfNull(source);
        RequireOptions(options);
        RequireFormat(format);
        if (source.Length == 0)
            throw MathBlockOpenMath.InvalidFormat(Code.SourceEmpty, "The formula source is empty.");
        if (source.Length > options.MaximumDocumentCharacters)
            throw MathBlockOpenMath.InvalidFormat(Code.DocumentCharacterLimitExceeded, "The formula source exceeds the character limit.");

        return ImportCore(source, format, PublishedProfiles, options);
    }

    // Imports with an explicit ascending profile list instead of the published profiles.
    internal static MathBlockFormulaImportResult Import(
        string source,
        MathBlockFormulaFormat format,
        MathBlockFormulaProfileDescriptor[] profiles)
    {
        ArgumentNullException.ThrowIfNull(source);
        RequireFormat(format);
        if (source.Length == 0)
            throw MathBlockOpenMath.InvalidFormat(Code.SourceEmpty, "The formula source is empty.");
        if (source.Length > MathBlockFormulaInterchangeOptions.Default.MaximumDocumentCharacters)
            throw MathBlockOpenMath.InvalidFormat(Code.DocumentCharacterLimitExceeded, "The formula source exceeds the character limit.");
        return ImportCore(source, format, CreateCandidates(profiles), MathBlockFormulaInterchangeOptions.Default);
    }

    // The document's cdgroup selects the profile, and the exact annotation must be a canonical
    // program of that profile's OpenMath profile. A source whose cdgroup matches no profile is
    // checked against the lowest profile, so it fails the canonical comparison.
    private static MathBlockFormulaImportResult ImportCore(
        string source,
        MathBlockFormulaFormat format,
        Lazy<MathBlockFormulaProfileDescriptor>[] profiles,
        MathBlockFormulaInterchangeOptions options)
    {
        var exact = ExtractExactAnnotation(source, format, profiles, options, out var profile);
        MathBlockOpenMathImportResult imported;
        try
        {
            imported = MathBlockOpenMath.Import(exact, options.OpenMathOptions, [profile.OpenMathProfile]);
        }
        catch (FormatException exception)
        {
            var message = exception.Data.Contains(MathBlockOpenMath.UnregisteredVersionKey)
                ? string.Concat("The formula exact annotation is invalid: ", exception.Message)
                : "The formula exact annotation is invalid.";
            throw MathBlockOpenMath.InvalidFormat(Code.InvalidExactAnnotation, message, exception);
        }
        if (imported.Program.OutputCount != MathBlockInterchangeShapes.AnnotationOutputCount)
            throw MathBlockOpenMath.InvalidFormat(Code.InvalidExactAnnotation, "A formula annotation must contain exactly one output.");
        var outputName = imported.Program.GetOutputName(0);
        var canonical = ExportSelection(
            CreateSelection(imported.Program, outputName, profiles, profile),
            format);
        if (!string.Equals(source, canonical, StringComparison.Ordinal))
        {
            throw MathBlockOpenMath.InvalidFormat(
                Code.VisibleExpressionMismatch,
                "The formula expression does not match its exact annotation or canonical form.");
        }
        return new MathBlockFormulaImportResult(imported, profile, outputName, format);
    }

    /// <summary>Imports one canonical formula from contiguous UTF-8.</summary>
    internal static MathBlockFormulaImportResult ImportUtf8(
        ReadOnlySpan<byte> source,
        MathBlockFormulaFormat format) =>
        ImportUtf8(source, format, MathBlockFormulaInterchangeOptions.Default);

    /// <summary>Imports one canonical formula from contiguous UTF-8 with the specified size ceilings.</summary>
    /// <exception cref="ArgumentOutOfRangeException">A ceiling is above the .NET limit it is bounded by.</exception>
    internal static MathBlockFormulaImportResult ImportUtf8(
        ReadOnlySpan<byte> source,
        MathBlockFormulaFormat format,
        MathBlockFormulaInterchangeOptions options)
    {
        RequireOptions(options);
        if (source.Length == 0)
            throw MathBlockOpenMath.InvalidFormat(Code.SourceEmpty, "The formula source is empty.");
        if (source.Length > options.MaximumDocumentUtf8Bytes)
            throw MathBlockOpenMath.InvalidFormat(Code.DocumentByteLimitExceeded, "The formula source exceeds the byte limit.");
        try
        {
            return Import(StrictUtf8.GetString(source), format, options);
        }
        catch (DecoderFallbackException exception)
        {
            throw MathBlockOpenMath.InvalidFormat(Code.InvalidUtf8, "The formula UTF-8 source is invalid.", exception);
        }
    }

    /// <summary>Imports one canonical formula from segmented UTF-8.</summary>
    internal static MathBlockFormulaImportResult ImportUtf8(
        ReadOnlySequence<byte> source,
        MathBlockFormulaFormat format) =>
        ImportUtf8(source, format, MathBlockFormulaInterchangeOptions.Default);

    /// <summary>Imports one canonical formula from segmented UTF-8 with the specified size ceilings.</summary>
    /// <exception cref="ArgumentOutOfRangeException">A ceiling is above the .NET limit it is bounded by.</exception>
    internal static MathBlockFormulaImportResult ImportUtf8(
        ReadOnlySequence<byte> source,
        MathBlockFormulaFormat format,
        MathBlockFormulaInterchangeOptions options)
    {
        RequireOptions(options);
        if (source.IsEmpty)
            throw MathBlockOpenMath.InvalidFormat(Code.SourceEmpty, "The formula source is empty.");
        if (source.Length > options.MaximumDocumentUtf8Bytes)
            throw MathBlockOpenMath.InvalidFormat(Code.DocumentByteLimitExceeded, "The formula source exceeds the byte limit.");
        return ImportUtf8(source.ToArray(), format, options);
    }

    /// <summary>Normalizes an already canonical formula and verifies its exact annotation.</summary>
    internal static string Normalize(string source, MathBlockFormulaFormat format) =>
        Normalize(source, format, MathBlockFormulaInterchangeOptions.Default);

    /// <summary>Normalizes an already canonical formula with the specified size ceilings and verifies its exact annotation.</summary>
    /// <exception cref="ArgumentOutOfRangeException">A ceiling is above the .NET limit it is bounded by.</exception>
    internal static string Normalize(
        string source,
        MathBlockFormulaFormat format,
        MathBlockFormulaInterchangeOptions options)
    {
        // The import accepts a source only when it equals the canonical document, so there is nothing to write again.
        _ = Import(source, format, options);
        return source;
    }

    /// <summary>Normalizes a canonical UTF-8 formula.</summary>
    internal static byte[] NormalizeUtf8(
        ReadOnlySpan<byte> source,
        MathBlockFormulaFormat format) =>
        NormalizeUtf8(source, format, MathBlockFormulaInterchangeOptions.Default);

    /// <summary>Normalizes a canonical UTF-8 formula with the specified size ceilings.</summary>
    /// <exception cref="ArgumentOutOfRangeException">A ceiling is above the .NET limit it is bounded by.</exception>
    internal static byte[] NormalizeUtf8(
        ReadOnlySpan<byte> source,
        MathBlockFormulaFormat format,
        MathBlockFormulaInterchangeOptions options)
    {
        var result = ImportUtf8(source, format, options);
        return ExportUtf8(result.Program, result.OutputName, format, result.Profile);
    }

    /// <summary>Reads one canonical formula from a caller-owned character reader.</summary>
    internal static MathBlockFormulaImportResult Read(
        TextReader source,
        MathBlockFormulaFormat format) =>
        Read(source, format, MathBlockFormulaInterchangeOptions.Default);

    /// <summary>Reads one canonical formula from a caller-owned character reader with the specified size ceilings.</summary>
    /// <exception cref="ArgumentOutOfRangeException">A ceiling is above the .NET limit it is bounded by.</exception>
    internal static MathBlockFormulaImportResult Read(
        TextReader source,
        MathBlockFormulaFormat format,
        MathBlockFormulaInterchangeOptions options)
    {
        ArgumentNullException.ThrowIfNull(source);
        RequireOptions(options);
        RequireFormat(format);
        return Import(Uncut(ReadCharacters(source, options.MaximumDocumentCharacters), Code.DocumentCharacterLimitExceeded, "The formula source exceeds the character limit."), format, options);
    }

    /// <summary>Reads one canonical formula asynchronously from a character reader.</summary>
    internal static Task<MathBlockFormulaImportResult> ReadAsync(
        TextReader source,
        MathBlockFormulaFormat format,
        CancellationToken cancellationToken = default) =>
        ReadAsync(source, format, MathBlockFormulaInterchangeOptions.Default, cancellationToken);

    /// <summary>Reads one canonical formula asynchronously from a character reader with the specified size ceilings.</summary>
    /// <exception cref="ArgumentOutOfRangeException">A ceiling is above the .NET limit it is bounded by.</exception>
    internal static async Task<MathBlockFormulaImportResult> ReadAsync(
        TextReader source,
        MathBlockFormulaFormat format,
        MathBlockFormulaInterchangeOptions options,
        CancellationToken cancellationToken)
    {
        ArgumentNullException.ThrowIfNull(source);
        RequireOptions(options);
        RequireFormat(format);
        cancellationToken.ThrowIfCancellationRequested();
        return Import(
            Uncut(
                await ReadCharactersAsync(source, options.MaximumDocumentCharacters, cancellationToken).ConfigureAwait(false),
                Code.DocumentCharacterLimitExceeded,
                "The formula source exceeds the character limit."),
            format,
            options);
    }

    /// <summary>Reads one canonical UTF-8 formula from a caller-owned stream.</summary>
    internal static MathBlockFormulaImportResult ReadUtf8(
        Stream source,
        MathBlockFormulaFormat format) =>
        ReadUtf8(source, format, MathBlockFormulaInterchangeOptions.Default);

    /// <summary>Reads one canonical UTF-8 formula from a caller-owned stream with the specified size ceilings.</summary>
    /// <exception cref="ArgumentOutOfRangeException">A ceiling is above the .NET limit it is bounded by.</exception>
    internal static MathBlockFormulaImportResult ReadUtf8(
        Stream source,
        MathBlockFormulaFormat format,
        MathBlockFormulaInterchangeOptions options)
    {
        ArgumentNullException.ThrowIfNull(source);
        RequireOptions(options);
        RequireFormat(format);
        if (!source.CanRead)
            throw new ArgumentException("The source stream must support reading.", nameof(source));
        return ImportUtf8(Uncut(ReadBytes(source, options.MaximumDocumentUtf8Bytes), Code.DocumentByteLimitExceeded, "The formula source exceeds the byte limit."), format, options);
    }

    /// <summary>Reads one canonical UTF-8 formula asynchronously from a caller-owned stream.</summary>
    internal static Task<MathBlockFormulaImportResult> ReadUtf8Async(
        Stream source,
        MathBlockFormulaFormat format,
        CancellationToken cancellationToken = default) =>
        ReadUtf8Async(source, format, MathBlockFormulaInterchangeOptions.Default, cancellationToken);

    /// <summary>Reads one canonical UTF-8 formula asynchronously from a caller-owned stream with the specified size ceilings.</summary>
    /// <exception cref="ArgumentOutOfRangeException">A ceiling is above the .NET limit it is bounded by.</exception>
    internal static async Task<MathBlockFormulaImportResult> ReadUtf8Async(
        Stream source,
        MathBlockFormulaFormat format,
        MathBlockFormulaInterchangeOptions options,
        CancellationToken cancellationToken)
    {
        ArgumentNullException.ThrowIfNull(source);
        RequireOptions(options);
        RequireFormat(format);
        if (!source.CanRead)
            throw new ArgumentException("The source stream must support reading.", nameof(source));
        cancellationToken.ThrowIfCancellationRequested();
        return ImportUtf8(
            Uncut(
                await ReadBytesAsync(source, options.MaximumDocumentUtf8Bytes, cancellationToken).ConfigureAwait(false),
                Code.DocumentByteLimitExceeded,
                "The formula source exceeds the byte limit."),
            format,
            options);
    }

    /// <summary>Attempts to import one canonical formula document.</summary>
    internal static MathBlockFormulaImportAttempt TryImport(
        string? source,
        MathBlockFormulaFormat format) =>
        TryImport(source, format, MathBlockFormulaInterchangeOptions.Default);

    /// <summary>Attempts to import one canonical formula document with the specified size ceilings.</summary>
    /// <exception cref="ArgumentOutOfRangeException">A ceiling is above the .NET limit it is bounded by.</exception>
    internal static MathBlockFormulaImportAttempt TryImport(
        string? source,
        MathBlockFormulaFormat format,
        MathBlockFormulaInterchangeOptions options)
    {
        RequireOptions(options);
        RequireFormat(format);
        if (source is null)
        {
            return MathBlockFormulaImportAttempt.Failure(
                new MathBlockFormulaDiagnostic(
                    MathBlockFormulaDiagnosticCode.SourceNull,
                    "The formula source is null."));
        }
        try
        {
            return MathBlockFormulaImportAttempt.Success(Import(source, format, options));
        }
        catch (FormatException exception)
        {
            return MathBlockFormulaImportAttempt.Failure(CreateDiagnostic(exception));
        }
    }

    /// <summary>Attempts to import one canonical formula from contiguous UTF-8.</summary>
    internal static MathBlockFormulaImportAttempt TryImportUtf8(
        ReadOnlySpan<byte> source,
        MathBlockFormulaFormat format) =>
        TryImportUtf8(source, format, MathBlockFormulaInterchangeOptions.Default);

    /// <summary>Attempts to import one canonical formula from contiguous UTF-8 with the specified size ceilings.</summary>
    /// <exception cref="ArgumentOutOfRangeException">A ceiling is above the .NET limit it is bounded by.</exception>
    internal static MathBlockFormulaImportAttempt TryImportUtf8(
        ReadOnlySpan<byte> source,
        MathBlockFormulaFormat format,
        MathBlockFormulaInterchangeOptions options)
    {
        RequireOptions(options);
        try
        {
            return MathBlockFormulaImportAttempt.Success(ImportUtf8(source, format, options));
        }
        catch (FormatException exception)
        {
            return MathBlockFormulaImportAttempt.Failure(CreateDiagnostic(exception));
        }
    }

    /// <summary>Attempts to import one canonical formula from segmented UTF-8.</summary>
    internal static MathBlockFormulaImportAttempt TryImportUtf8(
        ReadOnlySequence<byte> source,
        MathBlockFormulaFormat format) =>
        TryImportUtf8(source, format, MathBlockFormulaInterchangeOptions.Default);

    /// <summary>Attempts to import one canonical formula from segmented UTF-8 with the specified size ceilings.</summary>
    /// <exception cref="ArgumentOutOfRangeException">A ceiling is above the .NET limit it is bounded by.</exception>
    internal static MathBlockFormulaImportAttempt TryImportUtf8(
        ReadOnlySequence<byte> source,
        MathBlockFormulaFormat format,
        MathBlockFormulaInterchangeOptions options)
    {
        RequireOptions(options);
        try
        {
            return MathBlockFormulaImportAttempt.Success(ImportUtf8(source, format, options));
        }
        catch (FormatException exception)
        {
            return MathBlockFormulaImportAttempt.Failure(CreateDiagnostic(exception));
        }
    }

    /// <summary>Attempts to read one canonical formula from a character reader.</summary>
    internal static MathBlockFormulaImportAttempt TryRead(
        TextReader? source,
        MathBlockFormulaFormat format) =>
        TryRead(source, format, MathBlockFormulaInterchangeOptions.Default);

    /// <summary>Attempts to read one canonical formula from a character reader with the specified size ceilings.</summary>
    /// <exception cref="ArgumentOutOfRangeException">A ceiling is above the .NET limit it is bounded by.</exception>
    internal static MathBlockFormulaImportAttempt TryRead(
        TextReader? source,
        MathBlockFormulaFormat format,
        MathBlockFormulaInterchangeOptions options)
    {
        RequireOptions(options);
        RequireFormat(format);
        if (source is null)
        {
            return MathBlockFormulaImportAttempt.Failure(
                new MathBlockFormulaDiagnostic(
                    MathBlockFormulaDiagnosticCode.SourceNull,
                    "The formula source is null."));
        }
        try
        {
            return MathBlockFormulaImportAttempt.Success(Read(source, format, options));
        }
        catch (FormatException exception)
        {
            return MathBlockFormulaImportAttempt.Failure(CreateDiagnostic(exception));
        }
    }

    /// <summary>Attempts to read one canonical UTF-8 formula from a stream.</summary>
    internal static MathBlockFormulaImportAttempt TryReadUtf8(
        Stream? source,
        MathBlockFormulaFormat format) =>
        TryReadUtf8(source, format, MathBlockFormulaInterchangeOptions.Default);

    /// <summary>Attempts to read one canonical UTF-8 formula from a stream with the specified size ceilings.</summary>
    /// <exception cref="ArgumentOutOfRangeException">A ceiling is above the .NET limit it is bounded by.</exception>
    internal static MathBlockFormulaImportAttempt TryReadUtf8(
        Stream? source,
        MathBlockFormulaFormat format,
        MathBlockFormulaInterchangeOptions options)
    {
        RequireOptions(options);
        RequireFormat(format);
        if (source is null)
        {
            return MathBlockFormulaImportAttempt.Failure(
                new MathBlockFormulaDiagnostic(
                    MathBlockFormulaDiagnosticCode.SourceNull,
                    "The formula source is null."));
        }
        try
        {
            return MathBlockFormulaImportAttempt.Success(ReadUtf8(source, format, options));
        }
        catch (FormatException exception)
        {
            return MathBlockFormulaImportAttempt.Failure(CreateDiagnostic(exception));
        }
    }

    /// <summary>Validates one formula document completely.</summary>
    internal static MathBlockFormulaValidationResult Validate(
        string? source,
        MathBlockFormulaFormat format) =>
        Validate(source, format, MathBlockFormulaInterchangeOptions.Default);

    /// <summary>Validates one formula document completely with the specified size ceilings.</summary>
    /// <exception cref="ArgumentOutOfRangeException">A ceiling is above the .NET limit it is bounded by.</exception>
    internal static MathBlockFormulaValidationResult Validate(
        string? source,
        MathBlockFormulaFormat format,
        MathBlockFormulaInterchangeOptions options)
    {
        var attempt = TryImport(source, format, options);
        return new MathBlockFormulaValidationResult(attempt.Succeeded, attempt.Diagnostic);
    }

    /// <summary>Validates one contiguous UTF-8 formula completely.</summary>
    internal static MathBlockFormulaValidationResult ValidateUtf8(
        ReadOnlySpan<byte> source,
        MathBlockFormulaFormat format) =>
        ValidateUtf8(source, format, MathBlockFormulaInterchangeOptions.Default);

    /// <summary>Validates one contiguous UTF-8 formula completely with the specified size ceilings.</summary>
    /// <exception cref="ArgumentOutOfRangeException">A ceiling is above the .NET limit it is bounded by.</exception>
    internal static MathBlockFormulaValidationResult ValidateUtf8(
        ReadOnlySpan<byte> source,
        MathBlockFormulaFormat format,
        MathBlockFormulaInterchangeOptions options)
    {
        var attempt = TryImportUtf8(source, format, options);
        return new MathBlockFormulaValidationResult(attempt.Succeeded, attempt.Diagnostic);
    }

    // The readers of both notations: a source over its limit is read up to the limit and reported as cut.
    internal static (string Text, bool Cut) ReadCharacters(TextReader source, int maximumCharacters)
    {
        var result = new StringBuilder();
        var buffer = new char[MathBlockOpenMath.ReadBufferSize];
        while (true)
        {
            var count = source.Read(buffer, 0, buffer.Length);
            var room = maximumCharacters - result.Length;
            result.Append(buffer, 0, Math.Min(count, room));
            if (count == 0 || count > room)
                return (result.ToString(), count > room);
        }
    }

    internal static async Task<(string Text, bool Cut)> ReadCharactersAsync(
        TextReader source,
        int maximumCharacters,
        CancellationToken cancellationToken)
    {
        var result = new StringBuilder();
        var buffer = new char[MathBlockOpenMath.ReadBufferSize];
        while (true)
        {
            cancellationToken.ThrowIfCancellationRequested();
            var count = await source.ReadAsync(buffer.AsMemory(), cancellationToken)
                .ConfigureAwait(false);
            var room = maximumCharacters - result.Length;
            result.Append(buffer, 0, Math.Min(count, room));
            if (count == 0 || count > room)
                return (result.ToString(), count > room);
        }
    }

    internal static (byte[] Bytes, bool Cut) ReadBytes(Stream source, int maximumBytes)
    {
        var result = new ArrayBufferWriter<byte>();
        var buffer = new byte[MathBlockOpenMath.ReadBufferSize];
        while (true)
        {
            var count = source.Read(buffer, 0, buffer.Length);
            var room = maximumBytes - result.WrittenCount;
            result.Write(buffer.AsSpan(0, Math.Min(count, room)));
            if (count == 0 || count > room)
                return (result.WrittenSpan.ToArray(), count > room);
        }
    }

    internal static async Task<(byte[] Bytes, bool Cut)> ReadBytesAsync(
        Stream source,
        int maximumBytes,
        CancellationToken cancellationToken)
    {
        var result = new ArrayBufferWriter<byte>();
        var buffer = new byte[MathBlockOpenMath.ReadBufferSize];
        while (true)
        {
            cancellationToken.ThrowIfCancellationRequested();
            var count = await source.ReadAsync(buffer.AsMemory(), cancellationToken)
                .ConfigureAwait(false);
            var room = maximumBytes - result.WrittenCount;
            result.Write(buffer.AsSpan(0, Math.Min(count, room)));
            if (count == 0 || count > room)
                return (result.WrittenSpan.ToArray(), count > room);
        }
    }

    private static T Uncut<T>((T Content, bool Cut) read, Code code, string message) =>
        read.Cut ? throw MathBlockOpenMath.InvalidFormat(code, message) : read.Content;

    private static MathBlockFormulaDiagnostic CreateDiagnostic(FormatException exception)
    {
        var xml = MathBlockOpenMath.FindInnerException<XmlException>(exception);
        var line = MathBlockOpenMath.GetDiagnosticInteger(exception, MathBlockOpenMath.DiagnosticLineKey);
        var column = MathBlockOpenMath.GetDiagnosticInteger(exception, MathBlockOpenMath.DiagnosticColumnKey);
        if (xml is not null)
        {
            line ??= xml.LineNumber > 0 ? xml.LineNumber : null;
            column ??= xml.LinePosition > 0 ? xml.LinePosition : null;
        }
        return new MathBlockFormulaDiagnostic(
            ReadFormulaDiagnosticCode(exception),
            exception.Message,
            line,
            column);
    }

    // Exception.Data is an untyped dictionary; the diagnostic code is read and normalized here.
    [UnnecessaryGuardGuard.GuardBoundary]
    private static Code ReadFormulaDiagnosticCode(FormatException exception)
    {
        var raw = exception.Data[MathBlockOpenMath.DiagnosticCodeKey];
        if (raw is Code formulaCode)
            return formulaCode;
        if (raw is MathBlockOpenMathDiagnosticCode openMathCode)
        {
            return openMathCode switch
            {
                MathBlockOpenMathDiagnosticCode.SourceNull => Code.SourceNull,
                MathBlockOpenMathDiagnosticCode.SourceEmpty => Code.SourceEmpty,
                MathBlockOpenMathDiagnosticCode.DocumentCharacterLimitExceeded => Code.DocumentCharacterLimitExceeded,
                MathBlockOpenMathDiagnosticCode.DocumentByteLimitExceeded => Code.DocumentByteLimitExceeded,
                MathBlockOpenMathDiagnosticCode.InvalidUtf8 => Code.InvalidUtf8,
                MathBlockOpenMathDiagnosticCode.InvalidXml => Code.InvalidXml,
                MathBlockOpenMathDiagnosticCode.UnsupportedDocumentContent => Code.UnsupportedDocumentContent,
                MathBlockOpenMathDiagnosticCode.NoncanonicalSourceRequired => Code.NoncanonicalSource,
                MathBlockOpenMathDiagnosticCode.ProgramNull => Code.ProgramNull,
                MathBlockOpenMathDiagnosticCode.OperationOutsideProfile => Code.OperationOutsideProfile,
                _ => Code.InvalidProgram
            };
        }
        if (raw is null && MathBlockOpenMath.FindInnerException<XmlException>(exception) is not null)
            return Code.InvalidXml;
        return Code.InvalidProgram;
    }

    private static FormatException InvalidLocatedFormat(
        Code code,
        string message,
        IXmlLineInfo? position,
        Exception? innerException = null)
    {
        var exception = MathBlockOpenMath.InvalidFormat(code, message, innerException);
        if (position is not null && position.LineNumber > 0)
        {
            exception.Data[MathBlockOpenMath.DiagnosticLineKey] = position.LineNumber;
            exception.Data[MathBlockOpenMath.DiagnosticColumnKey] = position.LinePosition;
        }
        return exception;
    }

    private static DocumentKind InspectDocument(string source, MathBlockFormulaInterchangeOptions options)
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
            while (reader.Read())
            {
                if (reader.NodeType is XmlNodeType.Comment or
                    XmlNodeType.ProcessingInstruction or
                    XmlNodeType.DocumentType)
                {
                    if (options.InputTypes is not null)
                        throw Located("The formula document contains unsupported content.", reader);
                    throw InvalidLocatedFormat(
                        Code.UnsupportedDocumentContent,
                        "The formula document contains unsupported content.",
                        reader as IXmlLineInfo);
                }
                if (reader.NodeType != XmlNodeType.Element)
                    continue;
                if (options.InputTypes is not null)
                {
                    var isOpenMath =
                        (string.Equals(reader.LocalName, "OMOBJ", StringComparison.Ordinal) &&
                            (reader.NamespaceURI.Length == 0 || string.Equals(reader.NamespaceURI, OpenMathNamespace, StringComparison.Ordinal))) ||
                        string.Equals(reader.NamespaceURI, OpenMathNamespace, StringComparison.Ordinal) ||
                        (reader.NamespaceURI.Length == 0 && IsBareOpenMathElement(reader.LocalName));
                    return isOpenMath ? DocumentKind.StandardOpenMath : DocumentKind.StandardContentMathMl;
                }
                return ClassifyRootElement(reader);
            }
            throw MathBlockOpenMath.InvalidFormat(Code.InvalidXml, "The formula source is not valid XML.");
        }
        catch (XmlException exception)
        {
            throw InvalidXmlOrDtd(source, exception, options.InputTypes is not null);
        }
    }

    private static FormatException InvalidXmlOrDtd(string source, XmlException exception, bool includeMessage = false)
    {
        if (MathBlockOpenMath.IsAtDocumentType(source, exception))
        {
            return MathBlockOpenMath.InvalidFormat(
                Code.UnsupportedDocumentContent,
                "The formula document contains unsupported content.");
        }
        if (includeMessage)
        {
            return exception.LineNumber > 0
                ? Located($"The formula source is not valid XML. {exception.Message}", null, exception.LineNumber, exception.LinePosition, exception)
                : MathBlockOpenMath.InvalidFormat(Code.InvalidXml, $"The formula source is not valid XML. {exception.Message}", exception);
        }
        return MathBlockOpenMath.InvalidFormat(Code.InvalidXml, "The formula source is not valid XML.", exception);
    }

    private static DocumentKind ClassifyRootElement(XmlReader reader)
    {
        if (string.Equals(reader.LocalName, "OMOBJ", StringComparison.Ordinal) &&
            string.Equals(reader.NamespaceURI, OpenMathNamespace, StringComparison.Ordinal))
        {
            return ClassifyOpenMathRoot(reader);
        }
        if (string.Equals(reader.LocalName, "math", StringComparison.Ordinal) &&
            string.Equals(reader.NamespaceURI, MathMlNamespace, StringComparison.Ordinal))
        {
            return ClassifyMathMlRoot(reader);
        }
        if ((reader.NamespaceURI.Length == 0 || string.Equals(reader.NamespaceURI, OpenMathNamespace, StringComparison.Ordinal)) &&
            IsBareOpenMathElement(reader.LocalName))
        {
            return DocumentKind.StandardOpenMath;
        }
        if ((reader.NamespaceURI.Length == 0 || string.Equals(reader.NamespaceURI, MathMlNamespace, StringComparison.Ordinal)) &&
            IsBareContentElement(reader.LocalName))
        {
            return DocumentKind.StandardContentMathMl;
        }
        throw InvalidLocatedFormat(
            Code.InvalidXml,
            "The formula document root does not match its format.",
            reader as IXmlLineInfo);
    }

    private static DocumentKind ClassifyOpenMathRoot(XmlReader reader)
    {
        var contentDictionaryGroup = reader.GetAttribute("cdgroup");
        var contentDictionaryBase = reader.GetAttribute("cdbase");
        if (contentDictionaryGroup is not null &&
            contentDictionaryGroup.Contains("mathblocks_formula_profile", StringComparison.Ordinal))
        {
            return DocumentKind.AnnotatedOpenMath;
        }
        if ((contentDictionaryGroup is not null &&
                contentDictionaryGroup.Contains("mathblocks_profile", StringComparison.Ordinal)) ||
            (contentDictionaryBase is not null &&
                contentDictionaryBase.Contains("/openmath/v", StringComparison.Ordinal)))
        {
            return DocumentKind.OpenMathProgram;
        }
        if (reader.IsEmptyElement)
            return DocumentKind.StandardOpenMath;
        var childDepth = reader.Depth + 1;
        if (!TryReadChildElement(reader, childDepth))
            return DocumentKind.StandardOpenMath;
        if (string.Equals(reader.LocalName, "OMA", StringComparison.Ordinal) &&
            string.Equals(reader.NamespaceURI, OpenMathNamespace, StringComparison.Ordinal) &&
            !reader.IsEmptyElement &&
            TryReadChildElement(reader, childDepth + 1) &&
            string.Equals(reader.LocalName, "OMS", StringComparison.Ordinal) &&
            string.Equals(reader.NamespaceURI, OpenMathNamespace, StringComparison.Ordinal) &&
            reader.GetAttribute("cd") is { } dictionary &&
            dictionary.StartsWith("mathblocks_program", StringComparison.Ordinal))
        {
            return DocumentKind.OpenMathProgram;
        }
        return DocumentKind.StandardOpenMath;
    }

    private static DocumentKind ClassifyMathMlRoot(XmlReader reader)
    {
        var contentDictionaryGroup = reader.GetAttribute("cdgroup");
        if (contentDictionaryGroup is not null &&
            contentDictionaryGroup.Contains("mathblocks_formula_profile", StringComparison.Ordinal))
        {
            return DocumentKind.AnnotatedContentMathMl;
        }
        if (reader.IsEmptyElement)
            return DocumentKind.StandardContentMathMl;
        var semanticsDepth = reader.Depth + 1;
        if (!TryReadChildElement(reader, semanticsDepth))
            return DocumentKind.StandardContentMathMl;
        if (!string.Equals(reader.LocalName, "semantics", StringComparison.Ordinal) ||
            !string.Equals(reader.NamespaceURI, MathMlNamespace, StringComparison.Ordinal) ||
            reader.IsEmptyElement)
        {
            return DocumentKind.StandardContentMathMl;
        }
        var annotationDepth = semanticsDepth + 1;
        while (reader.Read())
        {
            if (reader.NodeType is XmlNodeType.Comment or
                XmlNodeType.ProcessingInstruction or
                XmlNodeType.DocumentType)
            {
                throw InvalidLocatedFormat(
                    Code.UnsupportedDocumentContent,
                    "The formula document contains unsupported content.",
                    reader as IXmlLineInfo);
            }
            if (reader.NodeType == XmlNodeType.EndElement && reader.Depth == semanticsDepth)
                break;
            if (reader.NodeType == XmlNodeType.Element &&
                reader.Depth == annotationDepth &&
                string.Equals(reader.LocalName, "annotation", StringComparison.Ordinal) &&
                string.Equals(reader.NamespaceURI, MathMlNamespace, StringComparison.Ordinal) &&
                reader.GetAttribute("encoding") is { } encoding &&
                encoding.StartsWith(ExactAnnotationMediaTypePrefix, StringComparison.Ordinal))
            {
                return DocumentKind.AnnotatedContentMathMl;
            }
        }
        return DocumentKind.StandardContentMathMl;
    }

    private static bool TryReadChildElement(XmlReader reader, int childDepth)
    {
        while (reader.Read())
        {
            if (reader.NodeType is XmlNodeType.Comment or
                XmlNodeType.ProcessingInstruction or
                XmlNodeType.DocumentType)
            {
                throw InvalidLocatedFormat(
                    Code.UnsupportedDocumentContent,
                    "The formula document contains unsupported content.",
                    reader as IXmlLineInfo);
            }
            if (reader.NodeType == XmlNodeType.EndElement && reader.Depth < childDepth)
                return false;
            if (reader.NodeType == XmlNodeType.Element && reader.Depth == childDepth)
                return true;
        }
        return false;
    }

    private static FormulaSelection CreateSelection(
        MathBlockProgram program,
        string outputName,
        Lazy<MathBlockFormulaProfileDescriptor>[] profiles,
        MathBlockFormulaProfileDescriptor? requiredProfile)
    {
        ArgumentNullException.ThrowIfNull(program);
        if (string.IsNullOrWhiteSpace(outputName) || !string.Equals(outputName, outputName.Trim(), StringComparison.Ordinal))
            throw new ArgumentException("A canonical output name is required.", nameof(outputName));
        if (!program.OutputNodeIndexes.TryGetValue(outputName, out var rootNode))
            throw new KeyNotFoundException($"Program output '{outputName}' is missing.");

        var nodes = program.Nodes;
        var reachable = new bool[nodes.Length];
        var pending = new Stack<int>();
        pending.Push(rootNode);
        while (pending.Count != 0)
        {
            var index = pending.Pop();
            if ((uint)index >= (uint)nodes.Length)
                throw new InvalidOperationException("The formula output has an invalid node.");
            if (reachable[index])
                continue;
            reachable[index] = true;
            var node = nodes[index];
            for (var inputIndex = 0; inputIndex < node.Inputs.Length; inputIndex++)
            {
                var input = node.Inputs[inputIndex];
                if (input < 0 || input >= index)
                {
                    throw new InvalidOperationException(
                        "A formula operation must reference an earlier node.");
                }
                pending.Push(input);
            }
        }

        var profile = requiredProfile is null
            ? SelectReachableProfile(nodes, reachable, profiles)
            : RequireReachableProfile(nodes, reachable, requiredProfile);
        var builder = new MathBlockProgramBuilder(profile.OpenMathProfile.Registry);
        var indexes = new int[nodes.Length];
        for (var index = 0; index < indexes.Length; index++)
            indexes[index] = -1;

        for (var index = 0; index < nodes.Length; index++)
        {
            if (!reachable[index])
                continue;
            var node = nodes[index];
            indexes[index] = node.Kind switch
            {
                MathBlockProgramBuilder.NodeKind.Input =>
                    builder.Input(node.InputName, node.Type),
                MathBlockProgramBuilder.NodeKind.Constant =>
                    builder.Constant(node.Value),
                MathBlockProgramBuilder.NodeKind.Operation =>
                    CopyOperation(builder, node, indexes, profile),
                _ => throw new InvalidOperationException(
                    "The formula contains an unsupported node kind.")
            };
        }

        var selectedRoot = indexes[rootNode];
        if (selectedRoot < 0)
            throw new InvalidOperationException("The formula output has an invalid node.");
        return new FormulaSelection(
            builder.Output(outputName, selectedRoot).Build(),
            selectedRoot,
            profile);
    }

    // Profiles are tried in ascending order, so an output that a lower profile covers never
    // constructs a higher one.
    private static MathBlockFormulaProfileDescriptor SelectReachableProfile(
        MathBlockProgram.Node[] nodes,
        bool[] reachable,
        Lazy<MathBlockFormulaProfileDescriptor>[] profiles)
    {
        var tried = profiles[0].Value;
        if (FindReachableOperationOutside(nodes, reachable, tried) < 0)
            return tried;
        for (var index = 1; index < profiles.Length; index++)
        {
            tried = profiles[index].Value;
            if (FindReachableOperationOutside(nodes, reachable, tried) < 0)
                return tried;
        }
        var outside = FindReachableOperationOutside(nodes, reachable, tried);
        _ = RequireMapping(tried, nodes[outside].Operation, true);
        return tried;
    }

    private static MathBlockFormulaProfileDescriptor RequireReachableProfile(
        MathBlockProgram.Node[] nodes,
        bool[] reachable,
        MathBlockFormulaProfileDescriptor profile)
    {
        var outside = FindReachableOperationOutside(nodes, reachable, profile);
        if (outside >= 0)
            _ = RequireMapping(profile, nodes[outside].Operation, false);
        return profile;
    }

    private static int FindReachableOperationOutside(
        MathBlockProgram.Node[] nodes,
        bool[] reachable,
        MathBlockFormulaProfileDescriptor profile)
    {
        for (var index = 0; index < nodes.Length; index++)
        {
            if (reachable[index] &&
                nodes[index].Kind == MathBlockProgramBuilder.NodeKind.Operation &&
                !profile.Contains(nodes[index].Operation))
            {
                return index;
            }
        }
        return -1;
    }

    private static int CopyOperation(
        MathBlockProgramBuilder builder,
        MathBlockProgram.Node node,
        int[] indexes,
        MathBlockFormulaProfileDescriptor profile)
    {
        var mapping = RequireMapping(profile, node.Operation, false);
        var inputs = new int[node.Inputs.Length];
        for (var index = 0; index < inputs.Length; index++)
        {
            inputs[index] = indexes[node.Inputs[index]];
            if (inputs[index] < 0)
                throw new InvalidOperationException("A formula operation input is unavailable.");
        }
        return builder.Apply(
            mapping.Operation.Identifier,
            mapping.Operation.Version,
            inputs);
    }

    private static void WriteDocument(
        XmlWriter writer,
        FormulaSelection selection,
        string exact,
        MathBlockFormulaFormat format)
    {
        RequireFormat(format);
        switch (format)
        {
            case MathBlockFormulaFormat.OpenMath:
                WriteOpenMathDocument(writer, selection, exact, selection.Profile);
                break;
            case MathBlockFormulaFormat.ContentMathMl:
                WriteMathMlDocument(writer, selection, exact, selection.Profile);
                break;
        }
    }

    private static void WriteOpenMathDocument(
        XmlWriter writer,
        FormulaSelection selection,
        string exact,
        MathBlockFormulaProfileDescriptor profile)
    {
        writer.WriteStartElement("OMOBJ", OpenMathNamespace);
        writer.WriteAttributeString("xmlns", OpenMathNamespace);
        writer.WriteAttributeString("cdbase", profile.ContentDictionaryBase);
        writer.WriteAttributeString("cdgroup", profile.ContentDictionaryGroup);
        writer.WriteAttributeString("version", OpenMathVersion);

        writer.WriteStartElement("OMATTR", OpenMathNamespace);
        writer.WriteStartElement("OMATP", OpenMathNamespace);
        WriteOpenMathSymbol(writer, profile, profile.FormulaDictionary, profile.AnnotationSymbol, null);
        writer.WriteStartElement("OMSTR", OpenMathNamespace);
        writer.WriteString(exact);
        writer.WriteEndElement();
        writer.WriteEndElement();
        WriteExpression(writer, selection, MathBlockFormulaFormat.OpenMath);
        writer.WriteEndElement();
        writer.WriteEndElement();
    }

    private static void WriteMathMlDocument(
        XmlWriter writer,
        FormulaSelection selection,
        string exact,
        MathBlockFormulaProfileDescriptor profile)
    {
        writer.WriteStartElement("math", MathMlNamespace);
        writer.WriteAttributeString("xmlns", MathMlNamespace);
        writer.WriteAttributeString("cdgroup", profile.ContentDictionaryGroup);
        writer.WriteStartElement("semantics", MathMlNamespace);
        WriteExpression(writer, selection, MathBlockFormulaFormat.ContentMathMl);
        writer.WriteStartElement("annotation", MathMlNamespace);
        writer.WriteAttributeString("encoding", profile.ExactAnnotationMediaType);
        writer.WriteString(exact);
        writer.WriteEndElement();
        writer.WriteEndElement();
        writer.WriteEndElement();
    }

    private static void WriteExpression(
        XmlWriter writer,
        FormulaSelection selection,
        MathBlockFormulaFormat format)
    {
        var nodes = selection.Program.Nodes;
        var emitted = new bool[nodes.Length];
        var frames = new Stack<ExpressionFrame>();
        frames.Push(new ExpressionFrame(new FormulaPart(selection.RootNode), false));
        while (frames.Count != 0)
        {
            var frame = frames.Pop();
            if (frame.Close)
            {
                writer.WriteEndElement();
                continue;
            }

            var part = frame.Part;
            if (part.Node is not { } nodeIndex)
            {
                if (part.Number is { } number)
                {
                    WriteDouble(writer, number, null, format);
                }
                else
                {
                    var symbol = part.Symbol ?? throw new UnreachableException("A formula part without a node or number holds a symbol.");
                    if (part.Arguments is null)
                    {
                        WriteOperationSymbol(writer, selection.Profile, symbol, format);
                    }
                    else
                    {
                        WriteApplicationStart(writer, null, format);
                        WriteOperationSymbol(writer, selection.Profile, symbol, format);
                        PushArguments(frames, part.Arguments);
                    }
                }
                continue;
            }

            if (emitted[nodeIndex])
            {
                WriteReference(writer, nodeIndex, format);
                continue;
            }
            emitted[nodeIndex] = true;
            var node = nodes[nodeIndex];
            switch (node.Kind)
            {
                case MathBlockProgramBuilder.NodeKind.Input:
                    WriteVariable(writer, nodeIndex, node.InputName, format);
                    break;
                case MathBlockProgramBuilder.NodeKind.Constant:
                    WriteValue(writer, selection.Profile, nodeIndex, node.Value, format);
                    break;
                case MathBlockProgramBuilder.NodeKind.Operation:
                    var (symbol, arguments) = WrittenApplication(selection, nodeIndex);
                    WriteApplicationStart(writer, nodeIndex, format);
                    WriteOperationSymbol(writer, selection.Profile, symbol, format);
                    PushArguments(frames, arguments);
                    break;
                default:
                    throw new InvalidOperationException(
                        "The formula contains an unsupported node kind.");
            }
        }
    }

    private static void PushArguments(Stack<ExpressionFrame> frames, FormulaPart[] arguments)
    {
        frames.Push(new ExpressionFrame(new FormulaPart(null), true));
        for (var index = arguments.Length - 1; index >= 0; index--)
            frames.Push(new ExpressionFrame(arguments[index], false));
    }

    private static void WriteApplicationStart(
        XmlWriter writer,
        int? nodeIndex,
        MathBlockFormulaFormat format)
    {
        writer.WriteStartElement(
            format == MathBlockFormulaFormat.OpenMath ? "OMA" : "apply",
            format == MathBlockFormulaFormat.OpenMath ? OpenMathNamespace : MathMlNamespace);
        if (nodeIndex is { } identified)
            writer.WriteAttributeString("id", NodeIdentifier(identified));
    }

    private static void WriteVariable(
        XmlWriter writer,
        int nodeIndex,
        string name,
        MathBlockFormulaFormat format)
    {
        var formulaName = XmlConvert.EncodeLocalName(name);
        if (format == MathBlockFormulaFormat.OpenMath)
        {
            writer.WriteStartElement("OMV", OpenMathNamespace);
            writer.WriteAttributeString("id", NodeIdentifier(nodeIndex));
            writer.WriteAttributeString("name", formulaName);
            writer.WriteFullEndElement();
            return;
        }
        writer.WriteStartElement("ci", MathMlNamespace);
        writer.WriteAttributeString("id", NodeIdentifier(nodeIndex));
        writer.WriteString(formulaName);
        writer.WriteEndElement();
    }

    private static void WriteReference(
        XmlWriter writer,
        int nodeIndex,
        MathBlockFormulaFormat format)
    {
        writer.WriteStartElement(
            format == MathBlockFormulaFormat.OpenMath ? "OMR" : "share",
            format == MathBlockFormulaFormat.OpenMath ? OpenMathNamespace : MathMlNamespace);
        writer.WriteAttributeString(
            format == MathBlockFormulaFormat.OpenMath ? "href" : "src",
            string.Concat("#", NodeIdentifier(nodeIndex)));
        writer.WriteFullEndElement();
    }

    private static void WriteOperationSymbol(
        XmlWriter writer,
        MathBlockFormulaProfileDescriptor profile,
        MathBlockFormulaSymbol symbol,
        MathBlockFormulaFormat format)
    {
        if (format == MathBlockFormulaFormat.OpenMath)
        {
            WriteOpenMathSymbol(writer, profile, symbol.Dictionary, symbol.Name, symbol.ContentDictionaryBase);
            return;
        }
        WriteMathMlSymbol(writer, symbol.Dictionary, symbol.Name, null);
    }

    private static void WriteValue(
        XmlWriter writer,
        MathBlockFormulaProfileDescriptor profile,
        int nodeIndex,
        MathBlockValue value,
        MathBlockFormulaFormat format)
    {
        if (!value.IsValid)
            throw new InvalidOperationException("A formula constant must be valid.");
        var sink = new FormulaValueSink(writer, profile, NodeIdentifier(nodeIndex), format);
        if (!MathBlockValueWriter.TryWrite(ref sink, value))
        {
            throw new InvalidOperationException(
                "The formula constant value kind is not supported.");
        }
    }

    // Writes a value as OpenMath or MathML. The first element written carries the identifier of the node.
    private struct FormulaValueSink(
        XmlWriter writer,
        MathBlockFormulaProfileDescriptor profile,
        string id,
        MathBlockFormulaFormat format) : IMathBlockValueSink
    {
        private string? pendingId = id;

        public void Start(string symbol) =>
            WriteValueApplicationStart(writer, profile, symbol, TakeId(), format);

        public readonly void End() => writer.WriteEndElement();

        public void Float(float value) => WriteDouble(writer, value, TakeId(), format);

        public readonly void Integer(int value) => WriteInteger(writer, value, format);

        public void Boolean(bool value) => WriteBoolean(writer, profile, value, TakeId(), format);

        public readonly void Shape(int rows, int columns)
        {
            WriteInteger(writer, rows, format);
            WriteInteger(writer, columns, format);
        }

        private string? TakeId()
        {
            var taken = pendingId;
            pendingId = null;
            return taken;
        }
    }

    private static void WriteValueApplicationStart(
        XmlWriter writer,
        MathBlockFormulaProfileDescriptor profile,
        string name,
        string? id,
        MathBlockFormulaFormat format)
    {
        writer.WriteStartElement(
            format == MathBlockFormulaFormat.OpenMath ? "OMA" : "apply",
            format == MathBlockFormulaFormat.OpenMath ? OpenMathNamespace : MathMlNamespace);
        if (id is not null)
            writer.WriteAttributeString("id", id);
        if (format == MathBlockFormulaFormat.OpenMath)
            WriteOpenMathSymbol(writer, profile, profile.FormulaValueDictionary, name, null);
        else
            WriteMathMlSymbol(writer, profile.FormulaValueDictionary, name, null);
    }

    private static void WriteDouble(
        XmlWriter writer,
        float value,
        string? id,
        MathBlockFormulaFormat format)
    {
        if (!float.IsFinite(value))
            throw new InvalidOperationException("A formula float must be finite.");
        // The interchange text holds a binary64 pattern: the single is widened, which is exact.
        var bits = BitConverter.DoubleToUInt64Bits(value)
            .ToString("X16", CultureInfo.InvariantCulture);
        if (format == MathBlockFormulaFormat.OpenMath)
        {
            writer.WriteStartElement("OMF", OpenMathNamespace);
            writer.WriteAttributeString("hex", bits);
            if (id is not null)
                writer.WriteAttributeString("id", id);
            writer.WriteFullEndElement();
            return;
        }
        writer.WriteStartElement("cn", MathMlNamespace);
        if (id is not null)
            writer.WriteAttributeString("id", id);
        writer.WriteAttributeString("type", "hexdouble");
        writer.WriteString(bits);
        writer.WriteEndElement();
    }

    private static void WriteBoolean(
        XmlWriter writer,
        MathBlockFormulaProfileDescriptor profile,
        bool value,
        string? id,
        MathBlockFormulaFormat format)
    {
        if (format == MathBlockFormulaFormat.OpenMath)
        {
            WriteOpenMathSymbol(
                writer,
                profile,
                profile.FormulaValueDictionary,
                value ? "true" : "false",
                null,
                id);
            return;
        }
        WriteMathMlSymbol(
            writer,
            "logic1",
            value ? "true" : "false",
            id);
    }

    private static void WriteInteger(
        XmlWriter writer,
        int value,
        MathBlockFormulaFormat format)
    {
        if (format == MathBlockFormulaFormat.OpenMath)
        {
            writer.WriteStartElement("OMI", OpenMathNamespace);
            writer.WriteString(value.ToString(CultureInfo.InvariantCulture));
            writer.WriteEndElement();
            return;
        }
        writer.WriteStartElement("cn", MathMlNamespace);
        writer.WriteAttributeString("type", "integer");
        writer.WriteString(value.ToString(CultureInfo.InvariantCulture));
        writer.WriteEndElement();
    }

    private static void WriteOpenMathSymbol(
        XmlWriter writer,
        MathBlockFormulaProfileDescriptor profile,
        string dictionary,
        string name,
        string? dictionaryBase,
        string? id = null)
    {
        writer.WriteStartElement("OMS", OpenMathNamespace);
        writer.WriteAttributeString("cd", dictionary);
        if (dictionaryBase is not null && !string.Equals(dictionaryBase, profile.ContentDictionaryBase, StringComparison.Ordinal))
            writer.WriteAttributeString("cdbase", dictionaryBase);
        if (id is not null)
            writer.WriteAttributeString("id", id);
        writer.WriteAttributeString("name", name);
        writer.WriteFullEndElement();
    }

    private static void WriteMathMlSymbol(
        XmlWriter writer,
        string dictionary,
        string name,
        string? id)
    {
        writer.WriteStartElement("csymbol", MathMlNamespace);
        writer.WriteAttributeString("cd", dictionary);
        if (id is not null)
            writer.WriteAttributeString("id", id);
        writer.WriteString(name);
        writer.WriteEndElement();
    }

    private static string ExtractExactAnnotation(
        string source,
        MathBlockFormulaFormat format,
        Lazy<MathBlockFormulaProfileDescriptor>[] profiles,
        MathBlockFormulaInterchangeOptions options,
        out MathBlockFormulaProfileDescriptor profile)
    {
        profile = profiles[0].Value;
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
            string? exact = null;
            var rootSeen = false;
            var awaitingOpenMathValue = false;
            // Reading the content of an annotation leaves the reader on the node behind it, which is still to be seen.
            var standing = false;
            while (standing || reader.Read())
            {
                standing = false;
                if (reader.NodeType is XmlNodeType.Comment or
                    XmlNodeType.ProcessingInstruction or
                    XmlNodeType.DocumentType)
                {
                    throw InvalidLocatedFormat(
                        Code.UnsupportedDocumentContent,
                        "The formula document contains unsupported content.",
                        reader as IXmlLineInfo);
                }
                if (reader.NodeType != XmlNodeType.Element)
                    continue;
                if (!rootSeen)
                {
                    rootSeen = true;
                    var expectedName = format == MathBlockFormulaFormat.OpenMath
                        ? "OMOBJ"
                        : "math";
                    var expectedNamespace = format == MathBlockFormulaFormat.OpenMath
                        ? OpenMathNamespace
                        : MathMlNamespace;
                    if (!string.Equals(reader.LocalName, expectedName, StringComparison.Ordinal) ||
!string.Equals(reader.NamespaceURI, expectedNamespace, StringComparison.Ordinal))
                    {
                        throw InvalidLocatedFormat(
                            Code.InvalidXml,
                            "The formula document root does not match its format.",
                            reader as IXmlLineInfo);
                    }
                    profile = SelectDocumentProfile(reader.GetAttribute("cdgroup"), profiles);
                }

                if (format == MathBlockFormulaFormat.OpenMath)
                {
                    if (awaitingOpenMathValue &&
string.Equals(reader.LocalName, "OMSTR", StringComparison.Ordinal) &&
string.Equals(reader.NamespaceURI, OpenMathNamespace, StringComparison.Ordinal))
                    {
                        if (exact is not null)
                            throw InvalidLocatedFormat(Code.DuplicateExactAnnotation, "The formula has duplicate exact annotations.", reader as IXmlLineInfo);
                        exact = reader.ReadElementContentAsString();
                        awaitingOpenMathValue = false;
                        standing = true;
                        continue;
                    }
                    awaitingOpenMathValue =
string.Equals(reader.LocalName, "OMS", StringComparison.Ordinal) &&
string.Equals(reader.NamespaceURI, OpenMathNamespace, StringComparison.Ordinal) &&
string.Equals(reader.GetAttribute("cd"), profile.FormulaDictionary, StringComparison.Ordinal) &&
string.Equals(reader.GetAttribute("name"), profile.AnnotationSymbol, StringComparison.Ordinal);
                    continue;
                }

                if (string.Equals(reader.LocalName, "annotation", StringComparison.Ordinal) &&
string.Equals(reader.NamespaceURI, MathMlNamespace, StringComparison.Ordinal) &&
string.Equals(reader.GetAttribute("encoding"), profile.ExactAnnotationMediaType, StringComparison.Ordinal))
                {
                    if (exact is not null)
                        throw InvalidLocatedFormat(Code.DuplicateExactAnnotation, "The formula has duplicate exact annotations.", reader as IXmlLineInfo);
                    exact = reader.ReadElementContentAsString();
                    standing = true;
                }
            }
            if (!rootSeen)
                throw MathBlockOpenMath.InvalidFormat(Code.InvalidXml, "The formula source is not valid XML.");
            return exact ?? throw MathBlockOpenMath.InvalidFormat(
                Code.MissingExactAnnotation,
                "The formula exact annotation is missing.");
        }
        catch (XmlException exception)
        {
            throw InvalidXmlOrDtd(source, exception);
        }
    }

    private static MathBlockFormulaProfileDescriptor SelectDocumentProfile(
        string? contentDictionaryGroup,
        Lazy<MathBlockFormulaProfileDescriptor>[] profiles)
    {
        if (contentDictionaryGroup is not null)
        {
            for (var index = 0; index < profiles.Length; index++)
            {
                var candidate = profiles[index].Value;
                if (string.Equals(contentDictionaryGroup, candidate.ContentDictionaryGroup, StringComparison.Ordinal))
                    return candidate;
            }
        }
        return profiles[0].Value;
    }

    // Validates the size ceilings and the OpenMath options of the exact annotation before any source is read.
    private static void RequireOptions(MathBlockFormulaInterchangeOptions options)
    {
        ArgumentNullException.ThrowIfNull(options);
        options.Validate();
        if (options.OutputName is { } outputName &&
            (string.IsNullOrWhiteSpace(outputName) || !string.Equals(outputName, outputName.Trim(), StringComparison.Ordinal)))
        {
            throw new ArgumentException("A canonical output name is required.", nameof(options));
        }
        MathBlockOpenMath.RequireOptions(options.OpenMathOptions);
    }

    private static void RequireFormat(MathBlockFormulaFormat format)
    {
        if (format is not MathBlockFormulaFormat.OpenMath and
            not MathBlockFormulaFormat.ContentMathMl)
        {
            throw new ArgumentOutOfRangeException(nameof(format));
        }
    }

    private static string NodeIdentifier(int index) =>
        string.Concat("n", index.ToString(CultureInfo.InvariantCulture));

    private static XmlWriterSettings CreateWriterSettings() => new()
    {
        OmitXmlDeclaration = true,
        Indent = false,
        NewLineHandling = NewLineHandling.None,
        NamespaceHandling = NamespaceHandling.OmitDuplicates,
        CheckCharacters = true,
        CloseOutput = false
    };

    private sealed record FormulaSelection(
        MathBlockProgram Program,
        int RootNode,
        MathBlockFormulaProfileDescriptor Profile);

    private readonly record struct ExpressionFrame(FormulaPart Part, bool Close);

    private enum DocumentKind
    {
        OpenMathProgram,
        AnnotatedOpenMath,
        AnnotatedContentMathMl,
        StandardOpenMath,
        StandardContentMathMl
    }
}
