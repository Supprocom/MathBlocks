using System.Globalization;
using System.Text;
using MathBlocks.ProfileGenerator;
using Supprocom.MathBlocks;

if (args is not ["--kind", "openmath" or "formula", .. var options])
{
    Console.Error.WriteLine("Start with --kind openmath or --kind formula.");
    return 2;
}

var formula = string.Equals(args[1], "formula", StringComparison.Ordinal);
var label = formula ? "formula profile" : "profile";
if (options.Length == 0 || options.Length % 2 != 0)
{
    Console.Error.WriteLine($"Use paired {label} generator options.");
    return 2;
}

string? outputOption = null;
var samples = new Dictionary<string, string>(StringComparer.Ordinal);
var profileVersion = 1;
// Command-line options are passed as name-value pairs.
var index = 0;
while (index < options.Length)
{
    var optionName = options[index];
    index++;
    var optionValue = options[index];
    index++;
    switch (optionName)
    {
        case "--output":
            outputOption = optionValue;
            break;
        case "--sample" or "--catalog-sample" when !formula:
        case "--openmath-sample" or "--mathml-sample" when formula:
            samples[optionName] = optionValue;
            break;
        case "--profile":
            if (optionValue is not ("1" or "2") && !(formula && optionValue is "3"))
            {
                Console.Error.WriteLine($"The {label} version '{optionValue}' is not supported.");
                return 2;
            }
            profileVersion = int.Parse(optionValue, CultureInfo.InvariantCulture);
            break;
        default:
            Console.Error.WriteLine($"The {label} generator option '{optionName}' is not supported.");
            return 2;
    }
}

if (outputOption is null)
{
    Console.Error.WriteLine("The --output option is required.");
    return 2;
}

var outputDirectory = Path.GetFullPath(outputOption);
Directory.CreateDirectory(outputDirectory);

foreach (var artifact in formula
             ? FormulaProfileArtifacts.Create(profileVersion, FormulaProfileArtifacts.Mappings(profileVersion))
             : OpenMathProfileArtifacts.Create(profileVersion, OpenMathProfileArtifacts.Operations(profileVersion)))
{
    File.WriteAllBytes(Path.Combine(outputDirectory, artifact.Name), artifact.Content);
}

// The samples use the published descriptor, so a Profile 2 sample requires that the embedded
// Profile 2 artifacts and their hash locks are current.
if (formula)
    WriteFormulaSamples();
else
    WriteOpenMathSamples();

Console.WriteLine(
    $"Generated {(formula ? "Formula Interchange" : "MathBlocks OpenMath")} Profile {profileVersion.ToString(CultureInfo.InvariantCulture)} in '{outputDirectory}'.");
return 0;

void WriteOpenMathSamples()
{
    if (samples.TryGetValue("--sample", out var samplePath))
        WriteSample(samplePath, MathBlockOpenMath.Export(CreateSampleProgram(), PublishedOpenMathProfile()));
    if (samples.TryGetValue("--catalog-sample", out var catalogSamplePath))
    {
        var profile = PublishedOpenMathProfile();
        WriteSample(catalogSamplePath, MathBlockOpenMath.Export(CreateCatalogSampleProgram(profile), profile));
    }
}

void WriteFormulaSamples()
{
    var sample = CreateFormulaSampleProgram();
    if (samples.TryGetValue("--openmath-sample", out var openMathPath))
        WriteFormulaSample(openMathPath, sample, MathBlockFormulaFormat.OpenMath);
    if (samples.TryGetValue("--mathml-sample", out var mathMlPath))
        WriteFormulaSample(mathMlPath, sample, MathBlockFormulaFormat.ContentMathMl);
}

void WriteFormulaSample(string path, MathBlockProgram program, MathBlockFormulaFormat format) =>
    WriteSample(
        path,
        MathBlockFormulaInterchange.Export(
            program,
            "result",
            format,
            PublishedFormulaProfile(profileVersion)));

static MathBlockFormulaProfileDescriptor PublishedFormulaProfile(int version) => version switch
{
    FormulaProfileArtifacts.FirstProfileVersion => MathBlockFormulaInterchange.Profile,
    FormulaProfileArtifacts.SecondProfileVersion => MathBlockFormulaInterchange.Profile2,
    FormulaProfileArtifacts.ThirdProfileVersion => MathBlockFormulaInterchange.Profile3,
    _ => throw new ArgumentOutOfRangeException(nameof(version))
};

MathBlockOpenMathProfileDescriptor PublishedOpenMathProfile() =>
    profileVersion == OpenMathProfileArtifacts.FirstProfileVersion ? MathBlockOpenMath.Profile : MathBlockOpenMath.Profile2;

static MathBlockProgram CreateSampleProgram()
{
    var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
    var left = builder.Input("left", MathBlockType.Scalar());
    var right = builder.Input("right", MathBlockType.Scalar());
    var sum = builder.Apply("scalar.add", inputs: [left, right]);
    var square = builder.Apply("scalar.multiply", inputs: [sum, sum]);
    return builder.Output("sum", sum).Output("square", square).Build();
}

static MathBlockProgram CreateFormulaSampleProgram()
{
    var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
    var left = builder.Input("left", MathBlockType.Scalar());
    var right = builder.Input("right", MathBlockType.Scalar());
    var sum = builder.Apply("scalar.add", inputs: [left, right]);
    var square = builder.Apply("scalar.multiply", inputs: [sum, sum]);
    var result = builder.Apply("scalar.softplus", inputs: [square]);
    return builder.Output("result", result).Build();
}

static MathBlockProgram CreateCatalogSampleProgram(MathBlockOpenMathProfileDescriptor profile)
{
    var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
    var operations = profile.Operations;
    for (var operationIndex = 0; operationIndex < operations.Count; operationIndex++)
    {
        var operation = operations[operationIndex].Operation;
        var regressionCase = operation.RegressionCases[0];
        var inputs = new int[regressionCase.Inputs.Count];
        for (var inputIndex = 0; inputIndex < inputs.Length; inputIndex++)
            inputs[inputIndex] = builder.Constant(regressionCase.Inputs[inputIndex]);
        var result = builder.Apply(operation.Identifier, operation.Version, inputs);
        builder.Output(
            string.Concat("operation-", operationIndex.ToString("D3", CultureInfo.InvariantCulture)),
            result);
    }
    return builder.Build();
}

static void WriteSample(string sourcePath, string source)
{
    var path = Path.GetFullPath(sourcePath);
    var directory = Path.GetDirectoryName(path) ??
        throw new InvalidOperationException("The sample path has no directory.");
    Directory.CreateDirectory(directory);
    File.WriteAllText(path, source, new UTF8Encoding(false));
}
