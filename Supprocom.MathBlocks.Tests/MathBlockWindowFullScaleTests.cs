using static Supprocom.MathBlocks.Tests.MathBlockWindowTestSupport;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies the CoreCLR window forms at the full PatternResearcher series length.</summary>
public sealed class MathBlockWindowFullScaleTests
{
    private const int FullLength = 302_893;
    private const float Sentinel = -98_765.25f;

    // These sources cost O(w^2) or more per row; at width 96 the reference checks every 97th row and the last row.
    private static readonly string[] QuadraticSources =
    [
        "statistics.theil-sen-slope", "statistics.pseudomedian", "statistics.distance-correlation"
    ];

    /// <summary>Gets every source identifier of the window forms.</summary>
    public static TheoryData<string> Sources => [.. SourceIdentifiers];

    /// <summary>
    /// Verifies form and sibling rows equal the source on each window bit for bit at 302,893 rows and widths 2,
    /// 17 and 96. The form and its sibling run concurrently.
    /// </summary>
    [Theory]
    [MemberData(nameof(Sources))]
    [Trait("Category", "WindowFullScale")]
    public void FullLengthRowsEqualTheSourceOnEachWindowBitForBit(string source)
    {
        var widths = new[] { 2, 17, 96 };
        var perWidth = new List<string>[widths.Length];
        var formOp = Form(source);
        var validityOp = Validity(source);
        var isQuadratic = QuadraticSources.Contains(source, StringComparer.Ordinal);
        // Run widths sequentially so Reference's chunked Parallel.For uses all cores without nested oversubscription.
        for (var index = 0; index < widths.Length; index++)
        {
            var width = widths[index];
            var sourceInputs = CreateSourceInputs(source, FullLength, width, 31_000 + width);
            var unit = formOp.ResolveOutputType(
                [.. sourceInputs.Select(input => input.Type), MathBlockType.Scalar(), MathBlockType.Scalar()]).Unit;
            MathBlockValue form = default;
            MathBlockValue validity = default;
            Parallel.Invoke(
                () => form = formOp.Evaluate(
                    FormInputs(sourceInputs, width, MathBlockValue.Scalar(Sentinel, unit))),
                () => validity = validityOp.Evaluate(ValidityInputs(sourceInputs, width)));
            var stride = width == 96 && isQuadratic ? 97 : 1;
            var reference = Reference(source, sourceInputs, FullLength, width, stride);
            perWidth[index] = Compare(source, width, Sentinel, form, validity, reference);
        }
        var failures = perWidth.SelectMany(items => items).ToList();

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures));
    }
}
