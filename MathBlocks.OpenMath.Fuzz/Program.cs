using System.Text;
using SharpFuzz;
using Supprocom.MathBlocks;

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
    if (source.Length <= FuzzLimits.Default.MaximumInputBytes)
        Exercise(source.ToArray());
});

static void Exercise(byte[] source)
{
    var replacementText = Encoding.UTF8.GetString(source);
    ExerciseText(replacementText);

    try
    {
        var strictText = new UTF8Encoding(false, true).GetString(source);
        if (!string.Equals(strictText, replacementText, StringComparison.Ordinal))
            ExerciseText(strictText);
    }
    catch (DecoderFallbackException)
    {
    }
}

static void ExerciseText(string text)
{
    var options = CreateOptions();
    if (MathBlockFormulaInterchange.TryImport(text, out var program, out var diagnostic, options))
    {
        Require(diagnostic is null);
        CheckRoundTrip(program, options);
    }
    else
    {
        Require(program is null);
        Require(!string.IsNullOrEmpty(diagnostic.Message));
    }

    var visibleOptions = CreateVisibleOptions();
    if (MathBlockFormulaInterchange.TryImport(text, out var visibleProgram, out var visibleDiagnostic, visibleOptions))
    {
        Require(visibleDiagnostic is null);
        CheckRoundTrip(visibleProgram, options);
    }
    else
    {
        Require(visibleProgram is null);
        Require(!string.IsNullOrEmpty(visibleDiagnostic.Message));
    }
}

static void CheckRoundTrip(MathBlockProgram program, MathBlockFormulaInterchangeOptions options)
{
    var fullOpenMath = MathBlockFormulaInterchange.Export(program, MathBlockFormulaFormat.OpenMath);
    var importedFull = MathBlockFormulaInterchange.Import(fullOpenMath, options);
    Require(string.Equals(importedFull.Fingerprint, program.Fingerprint, StringComparison.Ordinal));

    if (program.OutputCount == 1)
    {
        var outputName = program.GetOutputName(0);
        foreach (var format in new[]
                 {
                     MathBlockFormulaFormat.OpenMath,
                     MathBlockFormulaFormat.ContentMathMl
                 })
        {
            var exported = MathBlockFormulaInterchange.Export(program, format, outputName);
            var imported = MathBlockFormulaInterchange.Import(exported, options);
            Require(string.Equals(imported.Fingerprint, program.Fingerprint, StringComparison.Ordinal));
            var canonicalAgain = MathBlockFormulaInterchange.Export(imported, format, outputName);
            Require(string.Equals(exported, canonicalAgain, StringComparison.Ordinal));
        }
    }
}

static MathBlockFormulaInterchangeOptions CreateOptions() => new()
{
    MaximumDocumentCharacters = FuzzLimits.Default.MaximumInputBytes,
    MaximumNodes = FuzzLimits.Default.MaximumNodes,
    MaximumOutputs = FuzzLimits.Default.MaximumOutputs,
    MaximumValueElements = FuzzLimits.Default.MaximumValueElements
};

static MathBlockFormulaInterchangeOptions CreateVisibleOptions() => new()
{
    MaximumDocumentCharacters = FuzzLimits.Default.MaximumInputBytes,
    MaximumNodes = FuzzLimits.Default.MaximumNodes,
    MaximumOutputs = FuzzLimits.Default.MaximumOutputs,
    MaximumValueElements = FuzzLimits.Default.MaximumValueElements,
    InputTypes = new Dictionary<string, MathBlockType>(StringComparer.Ordinal),
    OutputName = "result"
};

static void Require(bool condition)
{
    if (!condition)
        throw new InvalidOperationException("A notation fuzz invariant failed.");
}

#pragma warning disable MA0048
[UnnecessaryGuardGuard.Configuration]
internal sealed class FuzzLimits
{
    public static FuzzLimits Default { get; } = new();

    public int MaximumInputBytes { get; init; } = 262_144;

    public int MaximumNodes { get; init; } = 512;

    public int MaximumOutputs { get; init; } = 512;

    public int MaximumValueElements { get; init; } = 4_096;
}

namespace UnnecessaryGuardGuard
{
    [System.AttributeUsage(System.AttributeTargets.Class | System.AttributeTargets.Struct)]
    internal sealed class ConfigurationAttribute : System.Attribute
    {
    }
}
#pragma warning restore MA0048
