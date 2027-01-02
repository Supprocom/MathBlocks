using System.Buffers;

namespace Supprocom.MathBlocks;

internal static partial class MathBlockOpenMath
{
    /// <summary>Validates a profile character document and its canonical state in that profile.</summary>
    public static MathBlockOpenMathValidationResult Validate(
        string? source,
        MathBlockOpenMathImportOptions? options = null)
    {
        var validationOptions = CreateValidationOptions(options);
        if (source is null)
            return InvalidValidation(NullSourceDiagnostic());
        var attempt = TryImport(source, validationOptions);
        if (!attempt.Succeeded)
            return InvalidValidation(attempt.Diagnostic);
        var canonical = ExportCore(attempt.Result.Program, attempt.Result.Profile);
        var difference = FindDifference(source.AsSpan(), canonical.AsSpan());
        return ValidValidation(difference, MathBlockOpenMathDifferenceUnit.Character);
    }

    /// <summary>Validates contiguous profile UTF-8 bytes and their canonical state in that profile.</summary>
    public static MathBlockOpenMathValidationResult ValidateUtf8(
        ReadOnlySpan<byte> source,
        MathBlockOpenMathImportOptions? options = null)
    {
        var validationOptions = CreateValidationOptions(options);
        var attempt = TryImportUtf8(source, validationOptions);
        if (!attempt.Succeeded)
            return InvalidValidation(attempt.Diagnostic);
        var canonical = ExportUtf8Core(attempt.Result.Program, attempt.Result.Profile);
        var difference = FindDifference(source, canonical);
        return ValidValidation(difference, MathBlockOpenMathDifferenceUnit.Byte);
    }

    /// <summary>Validates segmented profile UTF-8 bytes and their canonical state in that profile.</summary>
    public static MathBlockOpenMathValidationResult ValidateUtf8(
        ReadOnlySequence<byte> source,
        MathBlockOpenMathImportOptions? options = null)
    {
        var validationOptions = CreateValidationOptions(options);
        var attempt = TryImportUtf8(source, validationOptions);
        if (!attempt.Succeeded)
            return InvalidValidation(attempt.Diagnostic);
        var canonical = ExportUtf8Core(attempt.Result.Program, attempt.Result.Profile);
        var difference = FindDifference(source, canonical);
        return ValidValidation(difference, MathBlockOpenMathDifferenceUnit.Byte);
    }

    /// <summary>Normalizes one valid profile character document within its profile.</summary>
    public static string Normalize(
        string source,
        MathBlockOpenMathImportOptions? options = null)
    {
        ArgumentNullException.ThrowIfNull(source);
        var result = Import(source, CreateValidationOptions(options));
        return ExportCore(result.Program, result.Profile);
    }

    /// <summary>Normalizes contiguous profile UTF-8 bytes within their profile.</summary>
    public static byte[] NormalizeUtf8(
        ReadOnlySpan<byte> source,
        MathBlockOpenMathImportOptions? options = null)
    {
        var result = ImportUtf8(source, CreateValidationOptions(options));
        return ExportUtf8Core(result.Program, result.Profile);
    }

    /// <summary>Normalizes segmented profile UTF-8 bytes within their profile.</summary>
    public static byte[] NormalizeUtf8(
        ReadOnlySequence<byte> source,
        MathBlockOpenMathImportOptions? options = null)
    {
        var result = ImportUtf8(source, CreateValidationOptions(options));
        return ExportUtf8Core(result.Program, result.Profile);
    }

    /// <summary>Normalizes a character document between caller-owned endpoints.</summary>
    public static void Normalize(
        TextReader source,
        TextWriter destination,
        MathBlockOpenMathImportOptions? options = null)
    {
        ArgumentNullException.ThrowIfNull(source);
        ArgumentNullException.ThrowIfNull(destination);
        if (ReferenceEquals(source, destination))
            throw new ArgumentException("The source and destination must be different objects.");
        var result = Read(source, CreateValidationOptions(options));
        WriteCore(result.Program, result.Profile, destination);
    }

    /// <summary>Normalizes a character document asynchronously.</summary>
    public static async Task NormalizeAsync(
        TextReader source,
        TextWriter destination,
        MathBlockOpenMathImportOptions? options = null,
        CancellationToken cancellationToken = default)
    {
        ArgumentNullException.ThrowIfNull(source);
        ArgumentNullException.ThrowIfNull(destination);
        if (ReferenceEquals(source, destination))
            throw new ArgumentException("The source and destination must be different objects.");
        cancellationToken.ThrowIfCancellationRequested();
        var result = await ReadAsync(
                source,
                CreateValidationOptions(options),
                cancellationToken)
            .ConfigureAwait(false);
        await WriteCoreAsync(result.Program, result.Profile, destination, cancellationToken)
            .ConfigureAwait(false);
    }

    /// <summary>Normalizes a UTF-8 document between caller-owned streams.</summary>
    public static void NormalizeUtf8(
        Stream source,
        Stream destination,
        MathBlockOpenMathImportOptions? options = null)
    {
        ArgumentNullException.ThrowIfNull(source);
        ArgumentNullException.ThrowIfNull(destination);
        if (ReferenceEquals(source, destination))
            throw new ArgumentException("The source and destination streams must be different.");
        var result = ReadUtf8(source, CreateValidationOptions(options));
        WriteUtf8Core(result.Program, result.Profile, destination);
    }

    /// <summary>Normalizes a UTF-8 document asynchronously.</summary>
    public static async Task NormalizeUtf8Async(
        Stream source,
        Stream destination,
        MathBlockOpenMathImportOptions? options = null,
        CancellationToken cancellationToken = default)
    {
        ArgumentNullException.ThrowIfNull(source);
        ArgumentNullException.ThrowIfNull(destination);
        if (ReferenceEquals(source, destination))
            throw new ArgumentException("The source and destination streams must be different.");
        cancellationToken.ThrowIfCancellationRequested();
        var result = await ReadUtf8Async(
                source,
                CreateValidationOptions(options),
                cancellationToken)
            .ConfigureAwait(false);
        await WriteUtf8CoreAsync(result.Program, result.Profile, destination, cancellationToken)
            .ConfigureAwait(false);
    }

    private static MathBlockOpenMathValidationResult InvalidValidation(
        MathBlockOpenMathDiagnostic diagnostic) => new(
            false,
            MathBlockOpenMathCanonicality.NotApplicable,
            diagnostic,
            null,
            null);

    private static MathBlockOpenMathValidationResult ValidValidation(
        long? difference,
        MathBlockOpenMathDifferenceUnit unit) => new(
            true,
            difference is null
                ? MathBlockOpenMathCanonicality.Canonical
                : MathBlockOpenMathCanonicality.Noncanonical,
            null,
            difference,
            difference is null ? null : unit);

    private static long? FindDifference(ReadOnlySpan<char> source, ReadOnlySpan<char> canonical)
    {
        var count = Math.Min(source.Length, canonical.Length);
        for (var index = 0; index < count; index++)
            if (source[index] != canonical[index])
                return index;
        return source.Length == canonical.Length ? null : count;
    }

    private static long? FindDifference(ReadOnlySpan<byte> source, ReadOnlySpan<byte> canonical)
    {
        var count = Math.Min(source.Length, canonical.Length);
        for (var index = 0; index < count; index++)
            if (source[index] != canonical[index])
                return index;
        return source.Length == canonical.Length ? null : count;
    }

    private static long? FindDifference(ReadOnlySequence<byte> source, ReadOnlySpan<byte> canonical)
    {
        long index = 0;
        foreach (var segment in source)
        {
            var value = segment.Span;
            for (var offset = 0; offset < value.Length; offset++, index++)
            {
                if (index >= canonical.Length || value[offset] != canonical[(int)index])
                    return index;
            }
        }
        return index == canonical.Length ? null : index;
    }

    private static MathBlockOpenMathImportOptions CreateValidationOptions(
        MathBlockOpenMathImportOptions? options)
    {
        var snapshot = CreateOptionsSnapshot(options);
        // RequireCanonicalSource and CaptureSourceLocations stay at their default false:
        // validation reads any accepted form and needs no source positions.
        return new MathBlockOpenMathImportOptions
        {
            MaximumDocumentCharacters = snapshot.MaximumDocumentCharacters,
            MaximumDocumentBytes = snapshot.MaximumDocumentBytes,
            MaximumNodes = snapshot.MaximumNodes,
            MaximumOutputs = snapshot.MaximumOutputs,
            MaximumValueElements = snapshot.MaximumValueElements
        };
    }
}
