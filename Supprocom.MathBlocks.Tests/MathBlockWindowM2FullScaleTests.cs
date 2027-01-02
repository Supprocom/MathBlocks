using System.Reflection;
using static Supprocom.MathBlocks.Tests.MathBlockWindowM2TestSupport;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies the M2 window forms at the full series length.</summary>
public sealed class MathBlockWindowM2FullScaleTests
{
    private const int FullLength = 302_893;
    private const float Sentinel = 4_321.75f;

    private static readonly Func<MathBlockValue, string, IReadOnlyList<MathBlockValue>, IReadOnlyList<int>, float, IReadOnlyList<MathBlockValue>> EvaluateWindowBatch =
        typeof(MathBlockCatalog).Assembly
            .GetType("Supprocom.MathBlocks.MathBlocksWindowBatch", throwOnError: true)!
            .GetMethod(
                "Evaluate",
                BindingFlags.Public | BindingFlags.Static,
                [typeof(MathBlockValue), typeof(string), typeof(IReadOnlyList<MathBlockValue>), typeof(IReadOnlyList<int>), typeof(float)])!
            .CreateDelegate<Func<MathBlockValue, string, IReadOnlyList<MathBlockValue>, IReadOnlyList<int>, float, IReadOnlyList<MathBlockValue>>>();

    private static readonly int[] Widths = [2, 17, 96];

    private static readonly Lazy<(string Name, float[] Series, MathBlockValue Value)[]> CachedFullScaleSeries =
        new(() =>
        {
            var list = new List<(string Name, float[] Series, MathBlockValue Value)>();
            foreach (var (name, series) in MathBlockWindowFastPathTests.CreateSeries(FullLength, 302_893))
            {
                if (string.Equals(name, "constant", StringComparison.Ordinal) ||
                    string.Equals(name, "signed-zeros", StringComparison.Ordinal))
                    continue;
                list.Add((name, series, MathBlockValue.VectorOwned(series, default)));
            }

            return [.. list];
        });

    private sealed record WorkItem(string Name, float[] Series, MathBlockValue Value, int Width, float[] Parameters);

    /// <summary>Gets the sources whose window forms have an M2 kernel.</summary>
    public static TheoryData<string> Sources => [.. KernelSources];

    /// <summary>Gets the input families of the exactness tests.</summary>
    public static TheoryData<string> Families => MathBlockWindowAccurateTests.Families;

    /// <summary>
    /// Verifies the kernel forms and siblings equal the direct lift bit for bit at 302,893 rows and widths 2, 17 and
    /// 96, on series with signed zeros, ties, constant runs and monotone runs.
    /// </summary>
    [Theory]
    [MemberData(nameof(Sources))]
    [Trait("Category", "WindowFullScale")]
    public void KernelRowsEqualTheDirectLiftBitForBit(string source)
    {
        var parameterSets = MathBlockWindowFastPathTests.Parameters(source)
            .Where(p => p.Length == 0 || p[0] is 0.3f or 0.5f or 1f)
            .ToArray();
        var seriesItems = CachedFullScaleSeries.Value;
        var work = new WorkItem[seriesItems.Length * Widths.Length * parameterSets.Length];
        var write = 0;
        for (var seriesIndex = 0; seriesIndex < seriesItems.Length; seriesIndex++)
        {
            var (name, series, value) = seriesItems[seriesIndex];
            for (var widthIndex = 0; widthIndex < Widths.Length; widthIndex++)
            {
                var width = Widths[widthIndex];
                for (var paramIndex = 0; paramIndex < parameterSets.Length; paramIndex++)
                    work[write++] = new WorkItem(name, series, value, width, parameterSets[paramIndex]);
            }
        }

        // EvaluateDirectTriple uses up to 4 threads per item; cap outer parallelism so total threads stay within ProcessorCount.
        var outerDegree = Math.Clamp(Environment.ProcessorCount / 4, 1, work.Length);
        var perItem = new List<string>[work.Length];
        var formOp = MathBlockWindowTestSupport.Form(source);
        var validityOp = MathBlockWindowTestSupport.Validity(source);
        _ = Parallel.For(0, work.Length, new ParallelOptions { MaxDegreeOfParallelism = outerDegree }, index =>
            perItem[index] = CompareCached(source, formOp, validityOp, work[index], outerDegree == 1));

        var failures = new List<string>();
        for (var index = 0; index < perItem.Length; index++)
            failures.AddRange(perItem[index]);

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures.Take(40)));
    }

    private static List<string> CompareCached(
        string source,
        MathBlockOperation formOp,
        MathBlockOperation validityOp,
        WorkItem item,
        bool runKernelsInParallel)
    {
        var failures = new List<string>();
        var sourceInputs = new MathBlockValue[1 + item.Parameters.Length];
        sourceInputs[0] = item.Value;
        for (var index = 0; index < item.Parameters.Length; index++)
            sourceInputs[index + 1] = MathBlockValue.Scalar(item.Parameters[index]);
        var secondFill = item.Series[^1];
        var firstInputs = MathBlockWindowTestSupport.FormInputs(sourceInputs, item.Width, MathBlockValue.Scalar(Sentinel));
        var secondInputs = MathBlockWindowTestSupport.FormInputs(sourceInputs, item.Width, MathBlockValue.Scalar(secondFill));
        var validityInputs = MathBlockWindowTestSupport.ValidityInputs(sourceInputs, item.Width);
        var (expectedFirst, expectedSecond, expectedValidity) = EvaluateDirectTriple(
            source,
            firstInputs,
            secondInputs,
            validityInputs,
            secondFill);

        MathBlockValue actualFirst = default;
        MathBlockValue actualSecond = default;
        MathBlockValue actualValidity = default;
        if (runKernelsInParallel)
        {
            Parallel.Invoke(
                new ParallelOptions { MaxDegreeOfParallelism = Math.Clamp(Environment.ProcessorCount, 1, 3) },
                () => actualFirst = formOp.Evaluate(firstInputs),
                () => actualSecond = formOp.Evaluate(secondInputs),
                () => actualValidity = validityOp.Evaluate(validityInputs));
        }
        else
        {
            actualFirst = formOp.Evaluate(firstInputs);
            actualSecond = formOp.Evaluate(secondInputs);
            actualValidity = validityOp.Evaluate(validityInputs);
        }

        var firstDiff = Difference(expectedFirst, actualFirst);
        if (firstDiff is not null)
            failures.Add($"{source} {item.Name} w={item.Width} p=[{string.Join(',', item.Parameters)}] fill={Sentinel}: form {firstDiff}");
        var secondDiff = Difference(expectedSecond, actualSecond);
        if (secondDiff is not null)
            failures.Add($"{source} {item.Name} w={item.Width} p=[{string.Join(',', item.Parameters)}] fill={secondFill}: form {secondDiff}");
        var validity = Difference(expectedValidity, actualValidity);
        if (validity is not null)
            failures.Add($"{source} {item.Name} w={item.Width}: sibling {validity}");
        return failures;
    }

    /// <summary>Verifies every row of the six accurate forms against exact arithmetic at 302,893 rows and widths 2, 17 and 96.</summary>
    [Theory]
    [MemberData(nameof(Families))]
    [Trait("Category", "WindowFullScale")]
    public void AccurateRowsAreTheExactValues(string family)
    {
        var x = MathBlockWindowAccurateTests.CreateFamily(family, FullLength, 302_893);
        var reference = new MathBlockWindowExactReference(x);
        var perWidthFailures = new List<string>[Widths.Length];
        var degree = Math.Clamp(Environment.ProcessorCount, 1, Widths.Length);
        _ = Parallel.For(0, Widths.Length, new ParallelOptions { MaxDegreeOfParallelism = degree }, index =>
            perWidthFailures[index] = MathBlockWindowAccurateTests.CheckExact(family, x, reference, Widths[index]));

        var failures = perWidthFailures.SelectMany(items => items).Take(40).ToArray();
        Assert.True(failures.Length == 0, string.Join(Environment.NewLine, failures));
    }

    /// <summary>Verifies the batch equals each supported form evaluated alone at 302,893 rows.</summary>
    [Fact]
    [Trait("Category", "WindowFullScale")]
    public void BatchEqualsEachFormEvaluatedAlone()
    {
        var x = MathBlockValue.VectorOwned(MathBlockWindowAccurateTests.CreateFamily("random-walk", FullLength, 7), default);
        var identities = new List<string>();
        foreach (var identity in MathBlocksWindowBatchTests.Identities)
            identities.Add(identity);
        var failures = new string?[identities.Count];
        var degree = Math.Clamp(Environment.ProcessorCount, 1, Math.Min(4, identities.Count));
        _ = Parallel.For(0, identities.Count, new ParallelOptions { MaxDegreeOfParallelism = degree }, index =>
        {
            var identity = identities[index];
            var operation = MathBlocksWindowBatchTests.Resolve(identity);
            foreach (var parameters in MathBlocksWindowBatchTests.Parameters(identity).Take(1))
            {
                var results = EvaluateWindowBatch(x, identity, parameters, Widths, 0f);
                for (var widthIndex = 0; widthIndex < Widths.Length; widthIndex++)
                {
                    var alone = operation.Evaluate([x, .. parameters, MathBlockValue.Scalar(Widths[widthIndex]), MathBlockValue.Scalar(0f)]);
                    var difference = Difference(alone, results[widthIndex]);
                    if (difference is not null)
                    {
                        failures[index] = $"{identity} w={Widths[widthIndex]}: {difference}";
                        return;
                    }
                }
            }
        });

        for (var index = 0; index < failures.Length; index++)
            Assert.True(failures[index] is null, failures[index]);
    }
}
