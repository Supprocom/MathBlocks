using System.Globalization;
using System.Reflection;
using System.Security.Cryptography;
using System.Text;
using System.Xml.Linq;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Contains regression tests for the frozen Profile 1 and the Profile 2 and Profile 3 interchange profiles.</summary>
public sealed class MathBlockInterchangeProfileTests
{
    // SHA-256 of the 337 Profile 1 identities, each followed by a line feed, in ordinal order.
    private const string Profile1IdentityListSha256 =
        "AC690A7C8AC7884CC8F22A6954D38C83A1E837C487344A7065763774234CAA63";

    // The ordered mapping fingerprint that formula/v1/mathblocks_formula_mappings1.xml publishes.
    private const string FormulaProfile1Fingerprint =
        "ACE8E3B8527B432BA4E6C8EB7BECE3C1CC2FF2E0F6C36873AF89D630627B73A6";

    private const string RetiredProfile1Identity = "statistics.pseudomedian@1";
    private const string RetiredAssignmentIdentity = "transport.minimum-assignment@1";

    private const string OpenMathBase = "https://raw.githubusercontent.com/Supprocom/MathBlocks/main/openmath/v";
    private const string FormulaBase = "https://raw.githubusercontent.com/Supprocom/MathBlocks/main/formula/v";

    private static readonly MathBlockFormulaFormat[] Formats =
    [
        MathBlockFormulaFormat.OpenMath,
        MathBlockFormulaFormat.ContentMathMl
    ];

    /// <summary>Verifies the active Profile 1 list matches the published 337-entry artifacts minus the two retired entries.</summary>
    [Fact]
    public void Profile1OperationListMatchesThePublishedHashLocks()
    {
        var manifest = XDocument.Load(TrackedPath("formula", 1, "mathblocks_formula_mappings1.xml"));
        var root = Assert.IsType<XElement>(manifest.Root);
        Assert.Equal(FormulaProfile1Fingerprint, root.Attribute("fingerprint")?.Value);
        var publishedIdentities = root.Elements()
            .Select(entry => entry.Attribute("identity")?.Value!)
            .ToArray();
        Assert.Equal(337, publishedIdentities.Length);
        Assert.Equal(
            Profile1IdentityListSha256,
            Convert.ToHexString(SHA256.HashData(Encoding.UTF8.GetBytes(
                string.Concat(publishedIdentities.Select(identity => string.Concat(identity, "\n")))))));

        var resolved = ResolveProfile1(MathBlockCatalog.Standard);
        var identities = resolved.Select(operation => operation.Identity).ToArray();
        Assert.Equal(335, identities.Length);
        Assert.Equal(identities.Order(StringComparer.Ordinal), identities, StringComparer.Ordinal);
        Assert.DoesNotContain(RetiredProfile1Identity, identities, StringComparer.Ordinal);
        Assert.DoesNotContain(RetiredAssignmentIdentity, identities, StringComparer.Ordinal);
        Assert.Equal(
            identities,
            publishedIdentities.Where(identity => identity is not (RetiredProfile1Identity or RetiredAssignmentIdentity)),
            StringComparer.Ordinal);
    }

    /// <summary>Verifies Profile 1 resolves only its frozen identities when a registry contains more operations.</summary>
    [Fact]
    public void Profile1IgnoresOperationsAddedAfterTheFrozenList()
    {
        var registry = CreateTestRegistry();
        var standardProfile1 = ResolveProfile1(MathBlockCatalog.Standard);
        var resolved = ResolveProfile1(registry);

        Assert.Equal(335, resolved.Length);
        Assert.Equal(
            standardProfile1.Select(operation => operation.Identity),
            resolved.Select(operation => operation.Identity),
            StringComparer.Ordinal);
        Assert.DoesNotContain(resolved, operation => operation.Identifier.StartsWith("test.", StringComparison.Ordinal));
        Assert.All(resolved, operation => Assert.Same(operation, registry.Get(operation.Identifier, operation.Version)));
    }

    /// <summary>Verifies the embedded artifacts of each published profile match the tracked files and manifests.</summary>
    [Theory]
    [InlineData(1)]
    [InlineData(2)]
    public void EmbeddedArtifactsMatchTrackedFilesAndManifests(int version)
    {
        var suffix = version.ToString(CultureInfo.InvariantCulture);
        string[] openMathNames =
        [
            $"mathblocks_operations{suffix}.ocd",
            $"mathblocks_profile{suffix}.cdg",
            $"mathblocks_profile{suffix}.rnc",
            $"mathblocks_program{suffix}.ocd",
            $"mathblocks_types{suffix}.ocd",
            $"mathblocks_values{suffix}.ocd",
            "README.md"
        ];
        string[] formulaNames =
        [
            $"mathblocks_formula{suffix}.ocd",
            $"mathblocks_formula_mappings{suffix}.xml",
            $"mathblocks_formula_mappings{suffix}.rnc",
            $"mathblocks_formula_mathml{suffix}.rnc",
            $"mathblocks_formula_openmath{suffix}.rnc",
            $"mathblocks_formula_operations{suffix}.ocd",
            $"mathblocks_formula_profile{suffix}.cdg",
            $"mathblocks_formula_values{suffix}.ocd",
            "README.md"
        ];

        AssertEmbeddedMatch("OpenMath", "openmath", version, openMathNames);
        AssertEmbeddedMatch("Formula", "formula", version, formulaNames);
        if (version == 1)
            return;

        string[] formula3Names =
        [
            "mathblocks_formula3.ocd",
            "mathblocks_formula_mappings3.xml",
            "mathblocks_formula_mappings3.rnc",
            "mathblocks_formula_mathml3.rnc",
            "mathblocks_formula_openmath3.rnc",
            "mathblocks_formula_operations3.ocd",
            "mathblocks_formula_profile3.cdg",
            "mathblocks_formula_values3.ocd",
            "README.md"
        ];
        AssertEmbeddedMatch("Formula", "formula", 3, formula3Names);
        AssertFormulaManifest(2);
        AssertFormulaManifest(3);
    }

    /// <summary>Verifies Profile 2 and Profile 3 bind every standard operation and import cleanly across profiles.</summary>
    [Fact]
    public void Profile2BindsEveryStandardOperationUnderVersionedNames()
    {
        var standard = MathBlockCatalog.Standard.Operations;
        var openMathDoc = XDocument.Load(TrackedPath("openmath", 2, "mathblocks_operations2.ocd"));
        XNamespace cd = "http://www.openmath.org/OpenMathCD";
        var openMathNames = openMathDoc.Descendants(cd + "CDDefinition")
            .Select(element => element.Element(cd + "Name")?.Value!)
            .ToArray();
        Assert.Equal(standard.Count, openMathNames.Length);
        for (var index = 0; index < standard.Count; index++)
        {
            Assert.Equal(
                string.Concat("op.", standard[index].Identifier, ".v", standard[index].Version.ToString(CultureInfo.InvariantCulture)),
                openMathNames[index]);
        }

        AssertFormulaMappingsMatchStandard(2, standard);
        AssertFormulaMappingsMatchStandard(3, standard);

        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var input = builder.Input("x", MathBlockType.Vector());
        var program = builder.Output("result", builder.Apply("statistics.pseudomedian", 2, input)).Build();

        var profile2OpenMath = MathBlockFormulaInterchange.Export(program, MathBlockFormulaFormat.OpenMath, "result");
        var profile3OpenMath = Replace(
            profile2OpenMath,
            ("formula/v2", "formula/v3"),
            ("mathblocks_formula_profile2.cdg", "mathblocks_formula_profile3.cdg"),
            ("cd=\"mathblocks_formula2\" name=\"profile2\"", "cd=\"mathblocks_formula3\" name=\"profile3\""),
            ("cd=\"mathblocks_formula_operations2\"", "cd=\"mathblocks_formula_operations3\""));
        Assert.Equal(program.Fingerprint, MathBlockFormulaInterchange.Import(profile3OpenMath).Fingerprint);

        var profile2MathMl = MathBlockFormulaInterchange.Export(program, MathBlockFormulaFormat.ContentMathMl, "result");
        var profile3MathMl = Replace(
            profile2MathMl,
            ("formula/v2/mathblocks_formula_profile2.cdg", "formula/v3/mathblocks_formula_profile3.cdg"),
            ("openmath-profile2+xml", "openmath-profile3+xml"),
            ("cd=\"mathblocks_formula_operations2\"", "cd=\"mathblocks_formula_operations3\""));
        Assert.Equal(program.Fingerprint, MathBlockFormulaInterchange.Import(profile3MathMl).Fingerprint);
    }

    /// <summary>Verifies the Profile 2 schemas are the Profile 1 schemas with versioned names only.</summary>
    [Fact]
    public void Profile2SchemasAreProfile1SchemasWithVersionedNames()
    {
        Assert.Equal(
            Replace(
                File.ReadAllText(TrackedPath("openmath", 1, "mathblocks_profile1.rnc")),
                ("openmath/v1", "openmath/v2"),
                ("mathblocks_profile1.cdg", "mathblocks_profile2.cdg"),
                ("mathblocks_program1", "mathblocks_program2"),
                ("mathblocks_operations1", "mathblocks_operations2"),
                ("mathblocks_types1", "mathblocks_types2"),
                ("mathblocks_values1", "mathblocks_values2")),
            File.ReadAllText(TrackedPath("openmath", 2, "mathblocks_profile2.rnc")));
        Assert.Equal(
            Replace(
                File.ReadAllText(TrackedPath("formula", 1, "mathblocks_formula_openmath1.rnc")),
                ("formula/v1", "formula/v2"),
                ("mathblocks_formula_profile1.cdg", "mathblocks_formula_profile2.cdg"),
                ("\"mathblocks_formula1\"", "\"mathblocks_formula2\""),
                ("name { \"profile1\" }", "name { \"profile2\" }")),
            File.ReadAllText(TrackedPath("formula", 2, "mathblocks_formula_openmath2.rnc")));
        Assert.Equal(
            Replace(
                File.ReadAllText(TrackedPath("formula", 1, "mathblocks_formula_mathml1.rnc")),
                ("formula/v1", "formula/v2"),
                ("mathblocks_formula_profile1.cdg", "mathblocks_formula_profile2.cdg"),
                ("openmath-profile1+xml", "openmath-profile2+xml")),
            File.ReadAllText(TrackedPath("formula", 2, "mathblocks_formula_mathml2.rnc")));
        Assert.Equal(
            Replace(
                File.ReadAllText(TrackedPath("formula", 1, "mathblocks_formula_mappings1.rnc")),
                ("formula-mapping/1\"", "formula-mapping/2\""),
                ("attribute profile { \"1\" }", "attribute profile { \"2\" }"),
                ("attribute count { \"337\" }", string.Concat(
                    "attribute count { \"",
                    MathBlockCatalog.Standard.Operations.Count.ToString(CultureInfo.InvariantCulture),
                    "\" }"))),
            File.ReadAllText(TrackedPath("formula", 2, "mathblocks_formula_mappings2.rnc")));
    }

    /// <summary>Verifies a program of Profile 1 operations exports as Profile 1 across OpenMath and formula formats.</summary>
    [Fact]
    public void LowestProfileExportKeepsProfile1ProgramsInProfile1()
    {
        foreach (var operation in ResolveProfile1(MathBlockCatalog.Standard))
        {
            var program = CreateRegressionProgram(MathBlockCatalog.Standard, operation);
            var source = MathBlockFormulaInterchange.Export(program, MathBlockFormulaFormat.OpenMath);
            Assert.Contains(
                string.Concat("cdbase=\"", OpenMathBase, "1\""),
                source,
                StringComparison.Ordinal);
            Assert.DoesNotContain("mathblocks_operations2", source, StringComparison.Ordinal);
            Assert.Equal(program.Fingerprint, MathBlockFormulaInterchange.Import(source).Fingerprint);

            foreach (var format in Formats)
            {
                var formula = MathBlockFormulaInterchange.Export(program, format, "result");
                Assert.Contains("mathblocks_formula_profile1.cdg", formula, StringComparison.Ordinal);
                Assert.DoesNotContain("mathblocks_formula_profile2.cdg", formula, StringComparison.Ordinal);
                Assert.Equal(program.Fingerprint, MathBlockFormulaInterchange.Import(formula).Fingerprint);
            }
        }
    }

    /// <summary>Verifies every standard operation round trips canonically across OpenMath and Content MathML.</summary>
    [Fact]
    public void EveryStandardOperationRoundTripsThroughProfile2()
    {
        var options = new MathBlockFormulaInterchangeOptions { RequireCanonicalSource = true };
        var sawProfile2 = false;
        foreach (var operation in MathBlockCatalog.Standard.Operations)
        {
            var program = CreateRegressionProgram(MathBlockCatalog.Standard, operation);
            var source = MathBlockFormulaInterchange.Export(program, MathBlockFormulaFormat.OpenMath);
            var imported = MathBlockFormulaInterchange.Import(source, options);

            Assert.Equal(program.Fingerprint, imported.Fingerprint);
            Assert.Equal(source, MathBlockFormulaInterchange.Export(imported, MathBlockFormulaFormat.OpenMath));
            var isProfile2 = source.Contains(string.Concat("cdbase=\"", OpenMathBase, "2\""), StringComparison.Ordinal);
            if (isProfile2)
                sawProfile2 = true;

            foreach (var format in Formats)
            {
                var formula = MathBlockFormulaInterchange.Export(program, format, "result");
                var formulaImported = MathBlockFormulaInterchange.Import(formula);
                Assert.Equal(program.Fingerprint, formulaImported.Fingerprint);
                Assert.Equal(formula, MathBlockFormulaInterchange.Export(formulaImported, format, "result"));
                if (isProfile2)
                {
                    Assert.Contains("mathblocks_formula_profile2.cdg", formula, StringComparison.Ordinal);
                    Assert.DoesNotContain("profile1", formula, StringComparison.Ordinal);
                }
            }
        }

        Assert.True(sawProfile2);
    }

    /// <summary>Verifies import rejects documents that mix Profile 1 and Profile 2 identifiers.</summary>
    [Fact]
    public void ImportRejectsMixedProfileIdentifiers()
    {
        var profile1Program = CreateRegressionProgram(
            MathBlockCatalog.Standard,
            MathBlockCatalog.Standard.Get("scalar.add"));
        var profile2Program = CreateRegressionProgram(
            MathBlockCatalog.Standard,
            MathBlockCatalog.Standard.Get("statistics.pseudomedian", 2));
        var profile1 = MathBlockFormulaInterchange.Export(profile1Program, MathBlockFormulaFormat.OpenMath);
        var profile2 = MathBlockFormulaInterchange.Export(profile2Program, MathBlockFormulaFormat.OpenMath);

        AssertImportFails(
            profile2.Replace("openmath/v2/mathblocks_profile2.cdg", "openmath/v1/mathblocks_profile1.cdg", StringComparison.Ordinal));
        AssertImportFails(
            profile1.Replace("cd=\"mathblocks_operations1\"", "cd=\"mathblocks_operations2\"", StringComparison.Ordinal));
        AssertImportFails(
            profile2.Replace("cd=\"mathblocks_types2\"", "cd=\"mathblocks_types1\"", StringComparison.Ordinal));
        AssertImportFails(
            profile2.Replace("openmath/v2\"", "openmath/v3\"", StringComparison.Ordinal));

        foreach (var format in Formats)
        {
            var formula = MathBlockFormulaInterchange.Export(profile2Program, format, "result");
            var mixed = formula.Replace(
                "formula/v2/mathblocks_formula_profile2.cdg",
                "formula/v1/mathblocks_formula_profile1.cdg",
                StringComparison.Ordinal);
            AssertImportFails(mixed);
        }
    }

    /// <summary>Verifies exporting an operation outside published profiles names the operation and the profile.</summary>
    [Fact]
    public void ExportOutsideAProfileNamesTheOperationAndTheProfile()
    {
        var registry = CreateTestRegistry();
        var program = CreateTestProgram(registry);

        var openMathException = Assert.Throws<InvalidOperationException>(
            () => MathBlockFormulaInterchange.Export(program, MathBlockFormulaFormat.OpenMath));
        Assert.Equal(
            "The program contains operation 'test.profile2-identity@1', which is outside MathBlocks OpenMath Profile 2, the highest supported profile.",
            openMathException.Message);

        foreach (var format in Formats)
        {
            var formulaException = Assert.Throws<InvalidOperationException>(
                () => MathBlockFormulaInterchange.Export(program, format, "result"));
            Assert.Equal(
                "The formula contains operation 'test.profile2-identity@1', which is outside MathBlocks Formula Interchange Profile 3, the highest supported profile.",
                formulaException.Message);
        }
    }

    /// <summary>Verifies lowest-profile selection upgrades for Profile 2 operations and refuses unregistered symbols.</summary>
    [Fact]
    public void LowestProfileChoiceAndProfile2HandleANewIdentity()
    {
        var profile1Program = CreateRegressionProgram(
            MathBlockCatalog.Standard,
            MathBlockCatalog.Standard.Get("scalar.add"));
        var profile2Program = CreateRegressionProgram(
            MathBlockCatalog.Standard,
            MathBlockCatalog.Standard.Get("statistics.pseudomedian", 2));

        Assert.Contains("mathblocks_profile1.cdg", MathBlockFormulaInterchange.Export(profile1Program, MathBlockFormulaFormat.OpenMath), StringComparison.Ordinal);
        var profile2Source = MathBlockFormulaInterchange.Export(profile2Program, MathBlockFormulaFormat.OpenMath);
        Assert.Contains("mathblocks_profile2.cdg", profile2Source, StringComparison.Ordinal);
        Assert.Contains("op.statistics.pseudomedian.v2", profile2Source, StringComparison.Ordinal);

        var unregisteredOpenMath = profile2Source.Replace(
            "op.statistics.pseudomedian.v2",
            "op.test.profile2-identity.v1",
            StringComparison.Ordinal);
        AssertImportFails(unregisteredOpenMath);

        foreach (var format in Formats)
        {
            var formula = MathBlockFormulaInterchange.Export(profile2Program, format, "result");
            Assert.Contains("mathblocks_formula_profile2.cdg", formula, StringComparison.Ordinal);
            var unregisteredFormula = formula.Replace(
                "op.statistics.pseudomedian.v2",
                "op.test.profile2-identity.v1",
                StringComparison.Ordinal);
            AssertImportFails(unregisteredFormula);
        }
    }

    private static MathBlockOperation[] ResolveProfile1(MathBlockRegistry registry)
    {
        var profiles = typeof(MathBlockCatalog).Assembly.GetType("Supprocom.MathBlocks.MathBlockInterchangeProfiles", true)!;
        var method = profiles.GetMethod("ResolveProfile1", BindingFlags.Static | BindingFlags.NonPublic, [typeof(MathBlockRegistry)])!;
        return (MathBlockOperation[])method.Invoke(null, [registry])!;
    }

    private static void AssertEmbeddedMatch(string resourceFamily, string diskFamily, int version, string[] names)
    {
        var assembly = typeof(MathBlockFormulaInterchange).Assembly;
        var prefix = string.Concat("Supprocom.MathBlocks.", resourceFamily, ".v", version.ToString(CultureInfo.InvariantCulture), ".");
        foreach (var name in names)
        {
            using var stream = assembly.GetManifestResourceStream(string.Concat(prefix, name));
            Assert.NotNull(stream);
            Assert.Equal(File.ReadAllBytes(TrackedPath(diskFamily, version, name)), ReadAll(stream));
        }
    }

    private static void AssertFormulaManifest(int version)
    {
        var suffix = version.ToString(CultureInfo.InvariantCulture);
        var manifest = XDocument.Load(TrackedPath("formula", version, $"mathblocks_formula_mappings{suffix}.xml"));
        var root = Assert.IsType<XElement>(manifest.Root);
        Assert.Equal($"https://supprocom.github.io/MathBlocks/formula-mapping/{suffix}", root.Name.NamespaceName);
        Assert.Equal(suffix, root.Attribute("profile")?.Value);
        Assert.Equal(
            MathBlockCatalog.Standard.Operations.Count.ToString(CultureInfo.InvariantCulture),
            root.Attribute("count")?.Value);
    }

    private static void AssertFormulaMappingsMatchStandard(int version, IReadOnlyList<MathBlockOperation> standard)
    {
        var suffix = version.ToString(CultureInfo.InvariantCulture);
        var manifest = XDocument.Load(TrackedPath("formula", version, $"mathblocks_formula_mappings{suffix}.xml"));
        var entries = Assert.IsType<XElement>(manifest.Root).Elements().ToArray();
        Assert.Equal(standard.Count, entries.Length);
        for (var index = 0; index < standard.Count; index++)
        {
            var entry = entries[index];
            Assert.Equal(standard[index].Identity, entry.Attribute("identity")?.Value);
            if (string.Equals(entry.Attribute("kind")?.Value, "mathblocks-extension", StringComparison.Ordinal))
            {
                Assert.Equal(string.Concat(FormulaBase, suffix), entry.Attribute("cdbase")?.Value);
                Assert.Equal(string.Concat("mathblocks_formula_operations", suffix), entry.Attribute("cd")?.Value);
            }
        }
    }

    private static void AssertImportFails(string source)
    {
        Assert.False(MathBlockFormulaInterchange.TryImport(source, out var program, out var diagnostic));
        Assert.Null(program);
        Assert.NotEmpty(diagnostic.Message);
    }

    private static MathBlockRegistry CreateTestRegistry()
    {
        var identity = new MathBlockOperation(
            "test.profile2-identity",
            1,
            1,
            types => types[0],
            inputs => inputs[0],
            [new MathBlockRegressionCase(
                "identity",
                [MathBlockValue.Scalar(1f)],
                MathBlockValue.Scalar(1f))],
            new MathBlockPerformanceCase([MathBlockValue.Scalar(1f)]));
        return new MathBlockRegistry(MathBlockCatalog.Standard.Operations.Append(identity));
    }

    private static MathBlockProgram CreateTestProgram(MathBlockRegistry registry)
    {
        var builder = new MathBlockProgramBuilder(registry);
        var input = builder.Input("x", MathBlockType.Scalar());
        var identity = builder.Apply("test.profile2-identity", inputs: [input]);
        var result = builder.Apply("scalar.add", inputs: [identity, input]);
        return builder.Output("result", result).Build();
    }

    private static MathBlockProgram CreateRegressionProgram(
        MathBlockRegistry registry,
        MathBlockOperation operation)
    {
        var regression = operation.RegressionCases[0];
        var builder = new MathBlockProgramBuilder(registry);
        var inputs = new int[regression.Inputs.Count];
        for (var index = 0; index < inputs.Length; index++)
            inputs[index] = builder.Constant(regression.Inputs[index]);
        var result = builder.Apply(operation.Identifier, operation.Version, inputs);
        return builder.Output("result", result).Build();
    }

    private static string Replace(string source, params (string Old, string New)[] replacements)
    {
        var result = source;
        foreach (var (oldValue, newValue) in replacements)
        {
            Assert.Contains(oldValue, result, StringComparison.Ordinal);
            result = result.Replace(oldValue, newValue, StringComparison.Ordinal);
        }
        return result;
    }

    private static byte[] ReadAll(Stream stream)
    {
        using var buffer = new MemoryStream();
        stream.CopyTo(buffer);
        return buffer.ToArray();
    }

    private static string TrackedPath(string family, int version, string name) =>
        Path.Combine(
            AppContext.BaseDirectory,
            family,
            string.Concat("v", version.ToString(CultureInfo.InvariantCulture)),
            name);
}
