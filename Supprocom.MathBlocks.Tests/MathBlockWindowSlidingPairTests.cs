namespace Supprocom.MathBlocks.Tests;

using static Supprocom.MathBlocks.Tests.MathBlockWindowTestSupport;

// The pairwise median forms carry their sorted pair values from one window to the next. These series make that state
// hard: zeros of both signs at the median, ties, underflow to zero, and pairs that overflow and later leave the window.
public sealed class MathBlockWindowSlidingPairTests
{
    private static readonly float[] Signed = [-0f, 0f, -1f, 1f, 0.5f, -float.Epsilon, float.Epsilon];

    private static readonly float[] Huge = [-0f, 0f, -1f, 1f, 2f, float.MaxValue, -float.MaxValue, float.Epsilon];

    [Theory]
    [InlineData("statistics.theil-sen-slope")]
    [InlineData("statistics.pseudomedian")]
    public void EveryRowHasTheBitsOfTheSourceOnItsWindow(string source)
    {
        const int Rows = 600;
        const float Fill = -98_765.25f;
        var failures = new List<string>();
        foreach (var alphabet in new[] { Signed, Huge })
        foreach (var width in new[] { 1, 2, 3, 4, 5, 8, 9, 16 })
        {
            var random = new Random(7_000 + width);
            var inputs = new MathBlockValue[SourceArity(source)];
            for (var index = 0; index < inputs.Length; index++)
            {
                var series = new float[Rows];
                for (var row = 0; row < Rows; row++)
                    series[row] = alphabet[random.Next(row < Rows / 2 && (index > 0 || inputs.Length == 1) ? 3 : alphabet.Length)];
                inputs[index] = MathBlockValue.Vector(series);
            }

            var form = Form(source).Evaluate(FormInputs(inputs, width, MathBlockValue.Scalar(Fill)));
            var validity = Validity(source).Evaluate(ValidityInputs(inputs, width));
            var reference = Reference(source, inputs, Rows, width);
            failures.AddRange(Compare(source, width, Fill, form, validity, reference));
        }

        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures));
    }
}
