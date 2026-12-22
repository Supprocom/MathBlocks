using System.Buffers;
using System.Text;
using SharpFuzz;
using Supprocom.MathBlocks;

const int MaximumInputBytes = 262_144;
// --replay and the corpus directory.
const int ReplayArgumentCount = 2;

if (args.Length != 0)
{
    if (args.Length != ReplayArgumentCount || !string.Equals(args[0], "--replay", StringComparison.Ordinal))
        throw new ArgumentException("Use --replay with one corpus directory.");

    var files = Directory.EnumerateFiles(args[1]).Order(StringComparer.Ordinal).ToArray();
    foreach (var file in files)
        Exercise(File.ReadAllBytes(file));
    Console.WriteLine($"replayed={files.Length}");
    Console.WriteLine("status=passed");
    return;
}

Fuzzer.LibFuzzer.Run(source =>
{
    // UGG override: UGG7001
    // Why: this is the fuzzer's own input size, chosen to keep each run short, and it limits nothing in the library.
    if (source.Length <= MaximumInputBytes)
        Exercise(source.ToArray());
});

static void Exercise(byte[] source)
{
    ExerciseOpenMath(source);
    ExerciseFormulaInterchange(source);
}

static void ExerciseOpenMath(byte[] source)
{
    var options = CreateOptions();
    var contiguous = MathBlockOpenMath.TryImportUtf8(source, options);
    CheckAttempt(contiguous);

    var sequence = CreateSequence(source, source.Length == 0 ? 1 : source[0] % 31 + 1);
    var segmented = MathBlockOpenMath.TryImportUtf8(sequence, options);
    CheckEquivalent(contiguous, segmented);

    using var byteStream = new MemoryStream(source, false);
    var streamed = MathBlockOpenMath.TryReadUtf8(byteStream, options);
    CheckEquivalent(contiguous, streamed);

    var contiguousValidation = MathBlockOpenMath.ValidateUtf8(source, options);
    var segmentedValidation = MathBlockOpenMath.ValidateUtf8(sequence, options);
    CheckValidation(contiguous, contiguousValidation);
    CheckValidation(segmented, segmentedValidation);

    var text = Encoding.UTF8.GetString(source);
    var characters = MathBlockOpenMath.TryImport(text, options);
    CheckAttempt(characters);
    using var characterReader = new StringReader(text);
    var characterStream = MathBlockOpenMath.TryRead(characterReader, options);
    CheckEquivalent(characters, characterStream);
    CheckValidation(characters, MathBlockOpenMath.Validate(text, options));

    if (contiguous.Succeeded)
    {
        var result = Present(contiguous.Result);
        Require(MathBlockOpenMath.ValidateProgram(result.Program).IsValid);
        var canonical = MathBlockOpenMath.NormalizeUtf8(source, options);
        Require(
            MathBlockOpenMath.ValidateUtf8(canonical, options).Canonicality ==
            MathBlockOpenMathCanonicality.Canonical);

        using var normalizationSource = new MemoryStream(source, false);
        using var normalizationDestination = new MemoryStream();
        MathBlockOpenMath.NormalizeUtf8(
            normalizationSource,
            normalizationDestination,
            options);
        Require(canonical.AsSpan().SequenceEqual(normalizationDestination.ToArray()));
    }

    if (characters.Succeeded)
    {
        var canonical = MathBlockOpenMath.Normalize(text, options);
        Require(
            MathBlockOpenMath.Validate(canonical, options).Canonicality ==
            MathBlockOpenMathCanonicality.Canonical);
    }
}

static void ExerciseFormulaInterchange(byte[] source)
{
    foreach (var format in new[]
             {
                 MathBlockFormulaFormat.OpenMath,
                 MathBlockFormulaFormat.ContentMathMl
             })
    {
        var contiguous = MathBlockFormulaInterchange.TryImportUtf8(source, format);
        CheckFormulaAttempt(contiguous);

        var sequence = CreateSequence(source, source.Length == 0 ? 1 : source[0] % 31 + 1);
        var segmented = MathBlockFormulaInterchange.TryImportUtf8(sequence, format);
        CheckFormulaEquivalent(contiguous, segmented);

        using var stream = new MemoryStream(source, false);
        var streamed = MathBlockFormulaInterchange.TryReadUtf8(stream, format);
        CheckFormulaEquivalent(contiguous, streamed);
        Require(
            contiguous.Succeeded ==
            MathBlockFormulaInterchange.ValidateUtf8(source, format).IsValid);

        ExerciseVisibleFormulaUtf8(source, format);

        string text;
        try
        {
            text = new UTF8Encoding(false, true).GetString(source);
        }
        catch (DecoderFallbackException)
        {
            continue;
        }

        var characters = MathBlockFormulaInterchange.TryImport(text, format);
        CheckFormulaAttempt(characters);
        using var reader = new StringReader(text);
        var characterStream = MathBlockFormulaInterchange.TryRead(reader, format);
        CheckFormulaEquivalent(characters, characterStream);
        Require(
            characters.Succeeded ==
            MathBlockFormulaInterchange.Validate(text, format).IsValid);
        ExerciseVisibleFormulaText(text, format);

        if (contiguous.Succeeded)
        {
            var result = Present(contiguous.Result);
            var canonical = MathBlockFormulaInterchange.ExportUtf8(
                result.Program,
                result.OutputName,
                format);
            Require(canonical.AsSpan().SequenceEqual(source));
            Require(
string.Equals(MathBlockFormulaInterchange.ImportUtf8(canonical, format).Program.Fingerprint, result.Program.Fingerprint, StringComparison.Ordinal));
        }
    }
}

static void ExerciseVisibleFormulaUtf8(byte[] source, MathBlockFormulaFormat format)
{
    try
    {
        var result = MathBlockFormulaInterchange.ImportUtf8(
            source,
            format,
            new Dictionary<string, MathBlockType>(StringComparer.Ordinal),
            "result");
        CheckVisibleFormulaResult(result, format);
    }
    catch (FormatException)
    {
    }
}

static void ExerciseVisibleFormulaText(string source, MathBlockFormulaFormat format)
{
    try
    {
        var result = MathBlockFormulaInterchange.Import(
            source,
            format,
            new Dictionary<string, MathBlockType>(StringComparer.Ordinal),
            "result");
        CheckVisibleFormulaResult(result, format);
    }
    catch (FormatException)
    {
    }
}

static void CheckVisibleFormulaResult(
    MathBlockFormulaImportResult result,
    MathBlockFormulaFormat format)
{
    var canonical = MathBlockFormulaInterchange.Export(
        result.Program,
        result.OutputName,
        format);
    var exact = MathBlockFormulaInterchange.Import(canonical, format);
    Require(string.Equals(exact.Program.Fingerprint, result.Program.Fingerprint, StringComparison.Ordinal));
}

static MathBlockOpenMathImportOptions CreateOptions() => new()
{
    MaximumDocumentCharacters = MaximumInputBytes,
    MaximumDocumentBytes = MaximumInputBytes,
    MaximumNodes = 512,
    MaximumOutputs = 512,
    MaximumValueElements = 4_096,
    CaptureSourceLocations = true
};

static void CheckAttempt(MathBlockOpenMathImportAttempt attempt)
{
    Require(attempt.Succeeded == (attempt.Result is not null));
    Require(attempt.Succeeded == (attempt.Diagnostic is null));
}

static void CheckFormulaAttempt(MathBlockFormulaImportAttempt attempt)
{
    Require(attempt.Succeeded == (attempt.Result is not null));
    Require(attempt.Succeeded == (attempt.Diagnostic is null));
}

static void CheckEquivalent(
    MathBlockOpenMathImportAttempt expected,
    MathBlockOpenMathImportAttempt actual)
{
    CheckAttempt(actual);
    Require(expected.Succeeded == actual.Succeeded);
    if (expected.Succeeded)
    {
        Require(string.Equals(Present(expected.Result).Program.Fingerprint, Present(actual.Result).Program.Fingerprint, StringComparison.Ordinal));
        Require(Present(expected.Result).Operations.Count == Present(actual.Result).Operations.Count);
        Require(
            Present(expected.Result).OperationOccurrences.Count ==
            Present(actual.Result).OperationOccurrences.Count);
    }
    else
    {
        Require(Present(expected.Diagnostic).Code == Present(actual.Diagnostic).Code);
    }
}

static void CheckFormulaEquivalent(
    MathBlockFormulaImportAttempt expected,
    MathBlockFormulaImportAttempt actual)
{
    CheckFormulaAttempt(actual);
    Require(expected.Succeeded == actual.Succeeded);
    if (expected.Succeeded)
    {
        Require(string.Equals(Present(expected.Result).Program.Fingerprint, Present(actual.Result).Program.Fingerprint, StringComparison.Ordinal));
        Require(string.Equals(Present(expected.Result).OutputName, Present(actual.Result).OutputName, StringComparison.Ordinal));
        Require(Present(expected.Result).Format == Present(actual.Result).Format);
    }
    else
    {
        Require(Present(expected.Diagnostic).Code == Present(actual.Diagnostic).Code);
    }
}

static void CheckValidation(
    MathBlockOpenMathImportAttempt attempt,
    MathBlockOpenMathValidationResult validation)
{
    Require(attempt.Succeeded == validation.IsValid);
    Require(validation.IsValid == (validation.Diagnostic is null));
    if (!validation.IsValid)
        Require(Present(attempt.Diagnostic).Code == Present(validation.Diagnostic).Code);
}

static ReadOnlySequence<byte> CreateSequence(byte[] source, int maximumSegment)
{
    if (source.Length == 0)
        return ReadOnlySequence<byte>.Empty;

    ByteSegment? first = null;
    ByteSegment? last = null;
    for (var offset = 0; offset < source.Length; offset += maximumSegment)
    {
        var count = Math.Min(maximumSegment, source.Length - offset);
        var segment = new ByteSegment(source.AsMemory(offset, count));
        if (first is null)
            first = segment;
        else
            Present(last).Append(segment);
        last = segment;
    }
    return new ReadOnlySequence<byte>(Present(first), 0, Present(last), Present(last).Memory.Length);
}

// UGG override: UGG4003
// Why: each caller has already required that the attempt succeeded, or failed, which sets the value asked for.
static T Present<T>(T? value)
    where T : class => value!;

static void Require(bool condition)
{
    if (!condition)
        throw new InvalidOperationException("A notation fuzz invariant failed.");
}
