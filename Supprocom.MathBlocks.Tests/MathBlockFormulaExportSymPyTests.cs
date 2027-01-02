using System.Globalization;
using System.Text.Json;
using System.Xml.Linq;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Verifies that the Profile 3 export of the fifteen SymPy formulas uses only the vocabulary understood by
/// <c>SymPy/read_export.py</c>, evaluates to the same values, and round-trips to the same program. When the saved
/// <c>SymPy/values.json</c> and <c>SymPy/exports/*.xml</c> files exist beside the script, the export bytes and saved
/// SymPy values are checked as well. Set <c>MATHBLOCKS_SYMPY_EXPORTS</c> to a directory to write the exports.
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

    private static readonly Dictionary<string, double>[] NumberRows =
    [
        new(StringComparer.Ordinal) { ["x"] = 6d, ["y"] = 8d, ["z"] = 2d }
    ];

    private static readonly Dictionary<string, double>[] VectorRows =
    [
        new(StringComparer.Ordinal) { ["x"] = 6d, ["y"] = 8d, ["z"] = 2d },
        new(StringComparer.Ordinal) { ["x"] = 8d, ["y"] = 6d, ["z"] = 1d }
    ];

    /// <summary>Gets the scalar and vector cases for all fifteen formulas.</summary>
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

    /// <summary>Verifies each Profile 3 export uses only SymPy-reader symbols, evaluates consistently, and round-trips.</summary>
    [Theory]
    [MemberData(nameof(Cases))]
    public void SymPyReadsTheExportAndGetsTheSameValues(string kind, int index)
    {
        var values = new Dictionary<string, MathBlockValue>(StringComparer.Ordinal);
        foreach (var (name, first, second) in new[] { ("x", 6f, 8f), ("y", 8f, 6f), ("z", 2f, 1f) })
        {
            values[name] = string.Equals(kind, "numbers", StringComparison.Ordinal)
                ? MathBlockValue.Scalar(first)
                : MathBlockValue.Vector([first, second]);
        }
        var types = values.ToDictionary(item => item.Key, item => item.Value.Type with { Rows = 0 }, StringComparer.Ordinal);
        var program = MathBlockFormulaInterchange.Import(
            Formulas[index],
            new MathBlockFormulaInterchangeOptions { InputTypes = types, OutputName = "result" });
        var result = program.Evaluate(values)["result"];
        Assert.True(result.IsValid, result.InvalidReason);
        float[] ours = string.Equals(kind, "numbers", StringComparison.Ordinal)
            ? [result.AsScalar()]
            : result.AsVector().ToArray();

        var exports = new[] { MathBlockFormulaFormat.ContentMathMl, MathBlockFormulaFormat.OpenMath }
            .Select(format => (
                Format: format,
                File: $"{kind}-{index:D2}.{(format == MathBlockFormulaFormat.OpenMath ? "openmath" : "mathml")}.xml",
                Text: MathBlockFormulaInterchange.Export(program, format, "result")))
            .ToList();
        if (Environment.GetEnvironmentVariable("MATHBLOCKS_SYMPY_EXPORTS") is { Length: > 0 } target)
        {
            foreach (var (_, file, exported) in exports)
                File.WriteAllText(Path.Combine(target, file), exported);
        }

        var rows = string.Equals(kind, "numbers", StringComparison.Ordinal) ? NumberRows : VectorRows;
        var folder = Path.Combine(AppContext.BaseDirectory, "SymPy");
        var valuesPath = Path.Combine(folder, "values.json");
        using var saved = File.Exists(valuesPath) ? JsonDocument.Parse(File.ReadAllText(valuesPath)) : null;
        foreach (var (_, file, exported) in exports)
        {
            Assert.Equal(program.Fingerprint, MathBlockFormulaInterchange.Import(exported).Fingerprint);
            Assert.Equal(ours.Length, rows.Length);
            for (var element = 0; element < ours.Length; element++)
            {
                var readerValue = (float)EvaluateWithSymPyReaderTable(exported, rows[element]);
                Assert.InRange(
                    ours[element],
                    readerValue - (Math.Abs(readerValue) * 1e-5f),
                    readerValue + (Math.Abs(readerValue) * 1e-5f));
            }
            if (saved is not null)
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

    private static double EvaluateWithSymPyReaderTable(string xml, Dictionary<string, double> row)
    {
        var root = XDocument.Parse(xml).Root ?? throw new InvalidOperationException("Missing root element.");
        var body = root.Elements().First();
        if (string.Equals(body.Name.LocalName, "semantics", StringComparison.Ordinal))
            body = body.Elements().First();
        else if (string.Equals(body.Name.LocalName, "OMATTR", StringComparison.Ordinal))
            body = body.Elements().Last();
        return (double)ReadNode(body, row, new Dictionary<string, object>(StringComparer.Ordinal));
    }

    private static object ReadNode(XElement element, Dictionary<string, double> row, Dictionary<string, object> known)
    {
        var tag = element.Name.LocalName;
        object result = tag switch
        {
            "share" or "OMR" => known[(element.Attribute("src")?.Value ?? element.Attribute("href")!.Value)[1..]],
            "ci" or "OMV" => row[string.Equals(tag, "OMV", StringComparison.Ordinal)
                ? element.Attribute("name")!.Value
                : element.Value.Trim()],
            "cn" or "OMI" or "OMF" => ReadNumber(element),
            "csymbol" or "OMS" => ReadConstant(element),
            "apply" or "OMA" => ReadApplication(element, row, known),
            _ => throw new InvalidOperationException($"Unknown element '{tag}'.")
        };
        if (element.Attribute("id") is { Value: var id })
            known[id] = result;
        return result;
    }

    private static double ReadNumber(XElement element)
    {
        var tag = element.Name.LocalName;
        if (string.Equals(tag, "OMI", StringComparison.Ordinal))
            return double.Parse(element.Value.Trim(), NumberStyles.Integer, CultureInfo.InvariantCulture);
        if (string.Equals(tag, "OMF", StringComparison.Ordinal))
        {
            return element.Attribute("hex") is { Value: var hex }
                ? BitConverter.UInt64BitsToDouble(Convert.ToUInt64(hex, 16))
                : double.Parse(element.Attribute("dec")!.Value, NumberStyles.Float, CultureInfo.InvariantCulture);
        }
        return string.Equals(element.Attribute("type")?.Value, "hexdouble", StringComparison.Ordinal)
            ? BitConverter.UInt64BitsToDouble(Convert.ToUInt64(element.Value.Trim(), 16))
            : double.Parse(element.Value.Trim(), NumberStyles.Integer, CultureInfo.InvariantCulture);
    }

    private static (string Dictionary, string Name) ReadSymbol(XElement element)
    {
        var name = string.Equals(element.Name.LocalName, "OMS", StringComparison.Ordinal)
            ? element.Attribute("name")!.Value
            : element.Value.Trim();
        return (element.Attribute("cd")!.Value, name);
    }

    private static double ReadConstant(XElement element) => ReadSymbol(element) switch
    {
        ("nums1", "pi") => Math.PI,
        ("nums1", "e") => Math.E,
        var symbol => throw new InvalidOperationException($"Unknown constant '{symbol.Dictionary}:{symbol.Name}'.")
    };

    private static object ReadApplication(XElement element, Dictionary<string, double> row, Dictionary<string, object> known)
    {
        var children = element.Elements().ToList();
        var (dictionary, name) = ReadSymbol(children[0]);
        var operands = children.Skip(1).Select(child => ReadNode(child, row, known)).ToArray();
        if (dictionary.StartsWith("mathblocks_formula_operations", StringComparison.Ordinal))
        {
            return name switch
            {
                "op.vector.repeat.v1" => operands[0],
                "op.vector.length.v1" => double.NaN,
                "op.scalar.square-root.v1" or "op.vector.square-root.v1" => Math.Sqrt((double)operands[0]),
                "op.scalar.minimum.v1" or "op.vector.minimum.v1" => Math.Min((double)operands[0], (double)operands[1]),
                "op.scalar.maximum.v1" or "op.vector.maximum.v1" => Math.Max((double)operands[0], (double)operands[1]),
                "op.vector.add.v1" => (double)operands[0] + (double)operands[1],
                "op.vector.subtract.v1" => (double)operands[0] - (double)operands[1],
                "op.vector.multiply.v1" => (double)operands[0] * (double)operands[1],
                "op.vector.divide.v1" => (double)operands[0] / (double)operands[1],
                "op.vector.power.v1" => Math.Pow((double)operands[0], (double)operands[1]),
                "op.vector.sine.v1" => Math.Sin((double)operands[0]),
                "op.vector.exponential.v1" => Math.Exp((double)operands[0]),
                "op.vector.natural-logarithm.v1" => Math.Log((double)operands[0]),
                "op.vector.absolute.v1" => Math.Abs((double)operands[0]),
                "op.vector.scale.v1" => (double)operands[0] * (double)operands[1],
                "op.scalar.select.v1" => (bool)operands[0] ? operands[1] : operands[2],
                "op.scalar.reciprocal.v1" => 1d / (double)operands[0],
                "op.boolean-vector.all.v1" => (bool)operands[0],
                "op.elementwise.scalar.sine.v1" => double.Sin((double)operands[0]),
                "op.elementwise-valid.scalar.sine.v1" => double.IsFinite(double.Sin((double)operands[0])),
                "op.elementwise.scalar.minimum.v1" => double.Min((double)operands[0], (double)operands[1]),
                "op.elementwise-valid.scalar.minimum.v1" => double.IsFinite(double.Min((double)operands[0], (double)operands[1])),
                "op.elementwise.scalar.maximum.v1" => double.Max((double)operands[0], (double)operands[1]),
                "op.elementwise-valid.scalar.maximum.v1" => double.IsFinite(double.Max((double)operands[0], (double)operands[1])),
                "op.elementwise.scalar.divide.v1" => (double)operands[0] / (double)operands[1],
                "op.elementwise-valid.scalar.divide.v1" => (double)operands[1] != 0d && double.IsFinite((double)operands[0] / (double)operands[1]),
                _ => throw new InvalidOperationException($"Unknown extension symbol '{dictionary}:{name}'.")
            };
        }
        return (dictionary, name) switch
        {
            ("arith1", "plus") => operands.Sum(value => (double)value),
            ("arith1", "times") => operands.Aggregate(1d, (product, value) => product * (double)value),
            ("arith1", "minus") => (double)operands[0] - (double)operands[1],
            ("arith1", "unary_minus") => -(double)operands[0],
            ("arith1", "divide") => (double)operands[0] / (double)operands[1],
            ("arith1", "power") => Math.Pow((double)operands[0], (double)operands[1]),
            ("arith1", "abs") => Math.Abs((double)operands[0]),
            ("arith1", "root") => Math.Pow((double)operands[0], 1d / (double)operands[1]),
            ("transc1", "exp") => Math.Exp((double)operands[0]),
            ("transc1", "ln") => Math.Log((double)operands[0]),
            ("transc1", "log") => Math.Log((double)operands[1], (double)operands[0]),
            ("transc1", "sin") => Math.Sin((double)operands[0]),
            ("set1", "set") => operands.Cast<double>().ToArray(),
            ("minmax1", "max") => ((double[])operands[0]).Max(),
            ("minmax1", "min") => ((double[])operands[0]).Min(),
            _ => throw new InvalidOperationException($"Unknown standard symbol '{dictionary}:{name}'.")
        };
    }
}
