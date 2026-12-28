namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies the version 2 contract for the five fast-approximate operations and the preserved exact version 1 operation.</summary>
public sealed class MathBlockVersion2ContractTests
{
    private const string TheilSenIdentifier = "statistics.theil-sen-slope";
    private const string PseudomedianIdentifier = "statistics.pseudomedian";
    private const string WindowPseudomedianIdentifier = "window.statistics.pseudomedian";
    private const string WindowPseudomedianValidIdentifier = "window-valid.statistics.pseudomedian";
    private const string WindowTheilSenIdentifier = "window.statistics.theil-sen-slope";
    private const string WindowTheilSenValidIdentifier = "window-valid.statistics.theil-sen-slope";

    private const string FormulaProfile2Group =
        "https://raw.githubusercontent.com/Supprocom/MathBlocks/main/formula/v2/mathblocks_formula_profile2.cdg";

    private static readonly (string Identifier, int Arity)[] BumpedOperations =
    [
        (PseudomedianIdentifier, 1),
        (WindowPseudomedianIdentifier, 3),
        (WindowPseudomedianValidIdentifier, 2),
        (WindowTheilSenIdentifier, 4),
        (WindowTheilSenValidIdentifier, 3)
    ];

    /// <summary>Gets the five bumped operation identifiers and their arities.</summary>
    public static TheoryData<string, int> BumpedOperationData => new()
    {
        { PseudomedianIdentifier, 1 },
        { WindowPseudomedianIdentifier, 3 },
        { WindowPseudomedianValidIdentifier, 2 },
        { WindowTheilSenIdentifier, 4 },
        { WindowTheilSenValidIdentifier, 3 }
    };

    /// <summary>Gets the deterministic width-9 windows for exact all-pairs Theil-Sen verification.</summary>
    public static TheoryData<float[], float[]> WidthNineTheilSenWindows => new()
    {
        { [0f, 1f, 2f, 3f, 4f, 5f, 6f, 7f, 8f], [2f, -1f, 3f, 0f, 5f, -2f, 4f, 1f, 6f] },
        { [-4f, -4f, -1f, 0f, 2f, 2f, 5f, 9f, 10f], [3f, -1f, 3f, 0f, 0f, 4f, -2f, 7f, 7f] },
        { [0f, 0.5f, 1.5f, 4f, 4.5f, 6f, 9.5f, 12f, 16f], [-3f, -1.5f, 2f, 2f, -0.5f, 5f, 3.5f, 8f, 10.5f] }
    };

    /// <summary>Gets the deterministic length-16 inputs for exact all-pairs pseudomedian verification.</summary>
    public static TheoryData<float[]> LengthSixteenPseudomedianInputs => new()
    {
        { [10f, -4f, 3f, 0f, -0f, 7f, 2f, 2f, -9f, 15f, 1.5f, -3.5f, 8f, 4f, -1f, 6f] },
        { [0f, -0f, 0f, -0f, 1f, 1f, -1f, -1f, 2f, 2f, -2f, -2f, 0.25f, -0.25f, 3f, -3f] },
        { [0.1f, 0.3f, 0.7f, 1.2f, 1.8f, 2.5f, 3.3f, 4.9f, 5.1f, 6.4f, 7.7f, 8.2f, 9.6f, 10.1f, 11.8f, 13.3f] }
    };

    /// <summary>Verifies version 2 lookup succeeds with version 2 and the @2 identity for all five bumped operations.</summary>
    [Theory]
    [MemberData(nameof(BumpedOperationData))]
    public void GetVersion2ReturnsBumpedOperation(string identifier, int arity)
    {
        var operation = MathBlockCatalog.Standard.Get(identifier, 2);

        Assert.Equal(2, operation.Version);
        Assert.Equal($"{identifier}@2", operation.Identity);
        Assert.Equal(arity, operation.Arity);
    }

    /// <summary>Verifies default and version 1 lookup and program builder calls throw KeyNotFoundException pointing to version 2.</summary>
    [Theory]
    [MemberData(nameof(BumpedOperationData))]
    public void GetAndApplyVersion1ThrowNamingVersion2(string identifier, int arity)
    {
        var defaultLookup = Assert.Throws<KeyNotFoundException>(() => MathBlockCatalog.Standard.Get(identifier));
        var explicitLookup = Assert.Throws<KeyNotFoundException>(() => MathBlockCatalog.Standard.Get(identifier, 1));
        Assert.Contains("2", defaultLookup.Message, StringComparison.Ordinal);
        Assert.Contains("2", explicitLookup.Message, StringComparison.Ordinal);

        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var inputs = new int[arity];
        for (var index = 0; index < arity; index++)
            inputs[index] = builder.Input($"x{index}", index == 0 ? MathBlockType.Vector(length: 4) : MathBlockType.Scalar());

        var defaultApply = Assert.Throws<KeyNotFoundException>(() => builder.Apply(identifier, inputs: inputs));
        var explicitApply = Assert.Throws<KeyNotFoundException>(() => builder.Apply(identifier, 1, inputs));
        Assert.Contains("2", defaultApply.Message, StringComparison.Ordinal);
        Assert.Contains("2", explicitApply.Message, StringComparison.Ordinal);
    }

    /// <summary>Verifies formula and OpenMath program imports naming version 1 of the bumped operations throw FormatException pointing to version 2.</summary>
    [Fact]
    public void FormulaAndOpenMathImportsOfVersion1ThrowNamingVersion2()
    {
        foreach (var (identifier, arity) in BumpedOperations)
        {
            var bindings = new Dictionary<string, MathBlockType>(StringComparer.Ordinal);
            var mathMlArgs = new System.Text.StringBuilder();
            var openMathArgs = new System.Text.StringBuilder();
            for (var index = 0; index < arity; index++)
            {
                var name = $"x{index}";
                bindings.Add(name, index == 0 ? MathBlockType.Vector(length: 4) : MathBlockType.Scalar());
                mathMlArgs.Append("<ci>").Append(name).Append("</ci>");
                openMathArgs.Append("<OMV name=\"").Append(name).Append("\"/>");
            }

            AssertFormulaImportPointsToVersion2(
                $"<math xmlns=\"http://www.w3.org/1998/Math/MathML\"><apply><csymbol>{identifier}@1</csymbol>{mathMlArgs}</apply></math>",
                MathBlockFormulaFormat.ContentMathMl,
                bindings);
            AssertFormulaImportPointsToVersion2(
                $"<math xmlns=\"http://www.w3.org/1998/Math/MathML\"><apply><csymbol>op.{identifier}.v1</csymbol>{mathMlArgs}</apply></math>",
                MathBlockFormulaFormat.ContentMathMl,
                bindings);
            AssertFormulaImportPointsToVersion2(
                $"<OMOBJ xmlns=\"http://www.openmath.org/OpenMath\"><OMA><OMS name=\"{identifier}@1\"/>{openMathArgs}</OMA></OMOBJ>",
                MathBlockFormulaFormat.OpenMath,
                bindings);
            AssertFormulaImportPointsToVersion2(
                $"<OMOBJ xmlns=\"http://www.openmath.org/OpenMath\" cdgroup=\"{FormulaProfile2Group}\"><OMA><OMS cd=\"mathblocks_formula_operations2\" name=\"op.{identifier}.v1\"/>{openMathArgs}</OMA></OMOBJ>",
                MathBlockFormulaFormat.OpenMath,
                bindings);
        }

        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var input = builder.Input("x", MathBlockType.Vector(length: 4));
        var program = builder.Output("result", builder.Apply("vector.median", 1, input)).Build();
        var profile1Document = MathBlockOpenMath.Export(program, MathBlockOpenMath.Profile);
        var retiredDocument = profile1Document.Replace(
            "cd=\"mathblocks_operations1\" name=\"op.vector.median.v1\"",
            "cd=\"mathblocks_operations1\" name=\"op.statistics.pseudomedian.v1\"",
            StringComparison.Ordinal);
        Assert.NotEqual(profile1Document, retiredDocument, StringComparer.Ordinal);
        var openMathException = Assert.Throws<FormatException>(() => MathBlockOpenMath.Import(retiredDocument));
        Assert.Contains("2", openMathException.Message, StringComparison.Ordinal);
    }

    /// <summary>Verifies window.statistics.theil-sen-slope@2 equals exact all-pairs median at width 9.</summary>
    [Theory]
    [MemberData(nameof(WidthNineTheilSenWindows))]
    public void WindowTheilSenVersion2IsExactAtWidthNine(float[] x, float[] y)
    {
        ArgumentNullException.ThrowIfNull(x);
        ArgumentNullException.ThrowIfNull(y);
        var operation = MathBlockCatalog.Standard.Get(WindowTheilSenIdentifier, 2);
        var result = operation.Evaluate([MathBlockValue.Vector(x), MathBlockValue.Vector(y), MathBlockValue.Scalar(9f), MathBlockValue.Scalar(-99f)]);
        var expected = ExactAllPairsTheilSenMedian(x, y);

        Assert.True(result.IsValid, result.InvalidReason);
        Assert.Equal(BitConverter.SingleToInt32Bits(expected), BitConverter.SingleToInt32Bits(result.AsVector()[8]));
    }

    /// <summary>Verifies statistics.pseudomedian@2 and window.statistics.pseudomedian@2 equal exact all-pairs Hodges-Lehmann median at length 16.</summary>
    [Theory]
    [MemberData(nameof(LengthSixteenPseudomedianInputs))]
    public void PseudomedianVersion2IsExactAtLengthSixteen(float[] values)
    {
        ArgumentNullException.ThrowIfNull(values);
        var scalarOperation = MathBlockCatalog.Standard.Get(PseudomedianIdentifier, 2);
        var windowOperation = MathBlockCatalog.Standard.Get(WindowPseudomedianIdentifier, 2);
        var expected = ExactAllPairsPseudomedian(values);

        var scalarResult = scalarOperation.Evaluate([MathBlockValue.Vector(values)]);
        var windowResult = windowOperation.Evaluate([MathBlockValue.Vector(values), MathBlockValue.Scalar(16f), MathBlockValue.Scalar(-99f)]);

        Assert.True(scalarResult.IsValid, scalarResult.InvalidReason);
        Assert.True(windowResult.IsValid, windowResult.InvalidReason);
        Assert.Equal(BitConverter.SingleToInt32Bits(expected), BitConverter.SingleToInt32Bits(scalarResult.AsScalar()));
        Assert.Equal(BitConverter.SingleToInt32Bits(expected), BitConverter.SingleToInt32Bits(windowResult.AsVector()[15]));
    }

    /// <summary>Verifies controlled divergence above the exactness boundary for Theil-Sen width 10 and pseudomedian length 17.</summary>
    [Fact]
    public void Version2ApproximationsDifferFromExactAllPairsAboveThreshold()
    {
        float[] theilSenX = [0f, 1f, 2f, 3f, 4f, 5f, 6f, 7f, 8f, 9f];
        float[] theilSenY = [0f, 1f, 3f, 2f, 7f, 5f, 11f, 8f, 13f, 40f];
        var windowTheilSen = MathBlockCatalog.Standard.Get(WindowTheilSenIdentifier, 2);
        var theilSenResult = windowTheilSen.Evaluate(
            [MathBlockValue.Vector(theilSenX), MathBlockValue.Vector(theilSenY), MathBlockValue.Scalar(10f), MathBlockValue.Scalar(-99f)]);
        var exactTheilSen = ExactAllPairsTheilSenMedian(theilSenX, theilSenY);
        Assert.True(theilSenResult.IsValid, theilSenResult.InvalidReason);
        Assert.Equal(1.75f, exactTheilSen);
        Assert.NotEqual(exactTheilSen, theilSenResult.AsVector()[9]);

        float[] pseudomedianValues = [0f, 1f, 2f, 3f, 4f, 5f, 10f, 11f, 12f, 20f, 25f, 30f, 50f, 80f, 120f, 200f, 300f];
        var scalarPseudomedian = MathBlockCatalog.Standard.Get(PseudomedianIdentifier, 2);
        var windowPseudomedian = MathBlockCatalog.Standard.Get(WindowPseudomedianIdentifier, 2);
        var scalarResult = scalarPseudomedian.Evaluate([MathBlockValue.Vector(pseudomedianValues)]);
        var windowResult = windowPseudomedian.Evaluate([MathBlockValue.Vector(pseudomedianValues), MathBlockValue.Scalar(17f), MathBlockValue.Scalar(-99f)]);
        var exactPseudomedian = ExactAllPairsPseudomedian(pseudomedianValues);
        Assert.True(scalarResult.IsValid, scalarResult.InvalidReason);
        Assert.True(windowResult.IsValid, windowResult.InvalidReason);
        Assert.Equal(25f, exactPseudomedian);
        Assert.NotEqual(exactPseudomedian, scalarResult.AsScalar());
        Assert.Equal(BitConverter.SingleToInt32Bits(scalarResult.AsScalar()), BitConverter.SingleToInt32Bits(windowResult.AsVector()[16]));
    }

    /// <summary>Verifies statistics.theil-sen-slope@1 remains registered at version 1 and equals exact all-pairs median on lengths 10, 17, and 25.</summary>
    [Fact]
    public void StatisticsTheilSenVersion1RemainsExactAllPairs()
    {
        var defaultOperation = MathBlockCatalog.Standard.Get(TheilSenIdentifier);
        var version1Operation = MathBlockCatalog.Standard.Get(TheilSenIdentifier, 1);

        Assert.Same(defaultOperation, version1Operation);
        Assert.Equal(1, version1Operation.Version);
        Assert.Equal($"{TheilSenIdentifier}@1", version1Operation.Identity);

        float[] witnessX = [0f, 1f, 2f, 3f, 4f, 5f, 6f, 7f, 8f, 9f];
        float[] witnessY = [0f, 1f, 3f, 2f, 7f, 5f, 11f, 8f, 13f, 40f];
        var witnessResult = version1Operation.Evaluate([MathBlockValue.Vector(witnessX), MathBlockValue.Vector(witnessY)]);
        Assert.True(witnessResult.IsValid, witnessResult.InvalidReason);
        Assert.Equal(BitConverter.SingleToInt32Bits(ExactAllPairsTheilSenMedian(witnessX, witnessY)), BitConverter.SingleToInt32Bits(witnessResult.AsScalar()));

        foreach (var length in new[] { 10, 17, 25 })
        {
            var x = new float[length];
            var y = new float[length];
            for (var index = 0; index < length; index++)
            {
                x[index] = index + (index % 3 == 1 ? 0.5f : 0f);
                y[index] = ((index * 7) % 11) - 5;
            }

            var result = version1Operation.Evaluate([MathBlockValue.Vector(x), MathBlockValue.Vector(y)]);
            var expected = ExactAllPairsTheilSenMedian(x, y);
            Assert.True(result.IsValid, result.InvalidReason);
            Assert.Equal(BitConverter.SingleToInt32Bits(expected), BitConverter.SingleToInt32Bits(result.AsScalar()));
        }
    }

    private static void AssertFormulaImportPointsToVersion2(
        string source,
        MathBlockFormulaFormat format,
        Dictionary<string, MathBlockType> bindings)
    {
        var exception = Assert.Throws<FormatException>(() => MathBlockFormulaInterchange.Import(source, format, bindings, "result"));
        Assert.Contains("2", exception.Message, StringComparison.Ordinal);
    }

    // Matches MathBlockWindowTheilSenSlopeKernel.EvaluateSlopes when there are no mixed signed zero slopes.
    private static float ExactAllPairsTheilSenMedian(float[] x, float[] y)
    {
        var slopes = new List<float>();
        for (var first = 0; first < x.Length; first++)
        {
            for (var second = first + 1; second < x.Length; second++)
            {
                var difference = x[second] - x[first];
                if (difference != 0f)
                    slopes.Add((y[second] - y[first]) / difference);
            }
        }

        slopes.Sort();
        var count = slopes.Count;
        if ((count & 1) != 0)
            return slopes[count / 2];
        var lower = slopes[(count - 1) / 2];
        var upper = slopes[count / 2];
        return (lower * 0.5f) + (upper * 0.5f);
    }

    // Matches the exact median of all Hodges-Lehmann pair averages (x[i] + x[j]) / 2f for 0 <= i <= j < n with zeros normalized to +0f.
    private static float ExactAllPairsPseudomedian(float[] values)
    {
        var count = values.Length;
        var pairs = new List<float>(count * (count + 1) / 2);
        for (var first = 0; first < count; first++)
        {
            var left = values[first] + 0f;
            for (var second = first; second < count; second++)
                pairs.Add((left + (values[second] + 0f)) * 0.5f);
        }

        pairs.Sort();
        var total = pairs.Count;
        var lower = pairs[(total - 1) / 2];
        var upper = pairs[total / 2];
        if (lower == 0f && upper == 0f)
            return 0f;
        var sum = lower + upper;
        return float.IsFinite(sum) ? sum * 0.5f : (lower * 0.5f) + (upper * 0.5f);
    }
}
