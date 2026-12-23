using System.Text.Json;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// SymPy reads the Profile 3 export of the fifteen formulas and gets the values the program gives. SymPy does not run in the test: the
/// exports and the values SymPy computed from them are saved beside SymPy/read_export.py, and the test holds the export to those bytes.
/// Set MATHBLOCKS_SYMPY_EXPORTS to a directory to write the exports, then run read_export.py on it.
/// </summary>
public sealed class MathBlockFormulaExportSymPyTests
{
    private static readonly string[] Formulas =
    [
        "<apply><plus/><ci>x</ci><ci>y</ci></apply>",
        "<apply><plus/><apply><times/><ci>x</ci><ci>y</ci></apply><ci>x</ci></apply>",
        "<apply><plus/><ci>x</ci><ci>y</ci><ci>z</ci></apply>",
        "<apply><times/><ci>x</ci><ci>y</ci><ci>z</ci></apply>",
        "<apply><root/><apply><plus/><apply><power/><ci>x</ci><cn>2</cn></apply><apply><power/><ci>y</ci><cn>2</cn></apply></apply></apply>",
        "<apply><divide/><ci>x</ci><ci>y</ci></apply>",
        "<apply><power/><ci>x</ci><cn>3</cn></apply>",
        "<apply><divide/><apply><sin/><ci>x</ci></apply><apply><exp/><ci>y</ci></apply></apply>",
        "<apply><ln/><ci>x</ci></apply>",
        "<apply><abs/><ci>x</ci></apply>",
        "<apply><min/><ci>x</ci><ci>y</ci></apply>",
        "<apply><max/><ci>x</ci><ci>y</ci><ci>z</ci></apply>",
        "<apply><times/><cn>0.10000000000000000002</cn><ci>x</ci></apply>",
        "<apply><divide/><ci>x</ci><cn>3</cn></apply>",
        "<apply><times/><pi/><ci>x</ci></apply>"
    ];

    public static TheoryData<string, int> Cases()
    {
        var cases = new TheoryData<string, int>();
        for (var index = 0; index < Formulas.Length; index++)
        {
            cases.Add("numbers", index);
            cases.Add("vectors", index);
        }
        return cases;
    }

    [Theory]
    [MemberData(nameof(Cases))]
    public void SymPyReadsTheExportAndGetsTheSameValues(string kind, int index)
    {
        var values = new Dictionary<string, MathBlockValue>(StringComparer.Ordinal);
        foreach (var (name, first, second) in new[] { ("x", 6f, 8f), ("y", 8f, 6f), ("z", 2f, 1f) })
        {
            values[name] = kind == "numbers" ? MathBlockValue.Scalar(first) : MathBlockValue.Vector([first, second]);
        }
        var types = values.ToDictionary(item => item.Key, item => item.Value.Type with { Rows = 0 }, StringComparer.Ordinal);
        var program = MathBlockFormulaInterchange.Import(Formulas[index], MathBlockFormulaFormat.ContentMathMl, types, "result").Program;
        var result = program.Evaluate(values)["result"];
        Assert.True(result.IsValid, result.InvalidReason);
        var ours = kind == "numbers" ? [result.AsScalar()] : result.AsVector().ToArray();

        var exports = new[] { MathBlockFormulaFormat.ContentMathMl, MathBlockFormulaFormat.OpenMath }.Select(format => (
            File: $"{kind}-{index:D2}.{(format == MathBlockFormulaFormat.OpenMath ? "openmath" : "mathml")}.xml",
            Text: MathBlockFormulaInterchange.Export(program, "result", format, MathBlockFormulaInterchange.Profile3))).ToList();
        if (Environment.GetEnvironmentVariable("MATHBLOCKS_SYMPY_EXPORTS") is { Length: > 0 } target)
        {
            foreach (var (file, exported) in exports)
                File.WriteAllText(Path.Combine(target, file), exported);
        }

        var folder = Path.Combine(AppContext.BaseDirectory, "SymPy");
        using var saved = JsonDocument.Parse(File.ReadAllText(Path.Combine(folder, "values.json")));
        foreach (var (file, exported) in exports)
        {
            Assert.Equal(File.ReadAllText(Path.Combine(folder, "exports", file)), exported);

            var theirs = saved.RootElement.GetProperty("values").GetProperty(file);
            Assert.Equal(ours.Length, theirs.GetArrayLength());
            for (var element = 0; element < ours.Length; element++)
            {
                var expected = theirs[element].GetSingle();
                Assert.InRange(ours[element], expected - (Math.Abs(expected) * 1e-5f), expected + (Math.Abs(expected) * 1e-5f));
            }
        }
    }
}
