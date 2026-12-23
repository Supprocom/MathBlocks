using static Supprocom.MathBlocks.Tests.MathBlockWindowTestSupport;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// window.statistics.pseudomedian finds the median of the pair averages by counting with at most three walks, an
/// approximation where the wanted rank is not beside a trial value. This bounds its error against the source on each window.
/// </summary>
public sealed class MathBlockWindowPseudomedianTests
{
    private const string Source = "statistics.pseudomedian";

    /// <summary>The root mean square error is at most a tenth of the statistic's own spread from window to window.</summary>
    [Theory]
    [InlineData("noise")]
    [InlineData("trend")]
    [InlineData("walk")]
    [InlineData("cauchy")]
    [InlineData("ties")]
    public void ErrorIsBelowATenthOfTheSpread(string kind)
    {
        const int Windows = 3_000;
        foreach (var width in new[] { 1, 2, 3, 12, 89, 256 })
        {
            var rows = Windows + width - 1;
            var random = new Random(41 + width);
            var walk = 100.0;
            var series = new float[rows];
            for (var row = 0; row < rows; row++)
            {
                var normal = Math.Sqrt(-2 * Math.Log(1 - random.NextDouble())) * Math.Cos(2 * Math.PI * random.NextDouble());
                walk += normal;
                series[row] = kind switch
                {
                    "noise" => (float)normal,
                    "trend" => (float)((0.5 * row) + (3 * normal)),
                    "walk" => (float)walk,
                    "cauchy" => (float)Math.Tan(Math.PI * (random.NextDouble() - 0.5)),
                    _ => random.Next(5)
                };
            }

            var values = Form(Source).Evaluate(
                [MathBlockValue.Vector(series), MathBlockValue.Scalar(width), MathBlockValue.Scalar(0f)]).AsVector();
            var operation = MathBlockCatalog.Standard.Get(Source);
            var exact = new double[Windows];
            var square = 0.0;
            for (var start = 0; start < Windows; start++)
            {
                exact[start] = operation.Evaluate([MathBlockValue.Vector(series.AsSpan(start, width).ToArray())]).AsScalar();
                var error = values[start + width - 1] - exact[start];
                square += error * error;
            }

            var mean = exact.Average();
            var spread = Math.Sqrt(exact.Average(value => (value - mean) * (value - mean)));
            var rootMeanSquare = Math.Sqrt(square / Windows);
            Assert.True(rootMeanSquare <= 0.1 * spread, $"{kind} w={width}: error {rootMeanSquare:G3}, spread {spread:G3}.");
        }
    }
}
