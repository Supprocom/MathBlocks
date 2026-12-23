using System.Reflection;
using static Supprocom.MathBlocks.Tests.MathBlockWindowTestSupport;

namespace Supprocom.MathBlocks.Tests;

// The window-masked forms' internal registry (reached by reflection like the Windowed one), the admitted source
// list, and a naive reference that drops the absent slots and evaluates the Standard source operation.
internal static class MathBlockWindowMaskedTestSupport
{
    private static readonly Lazy<MathBlockRegistry> masked = new(() => (MathBlockRegistry)typeof(MathBlockCatalog)
        .GetProperty("WindowedMasked", BindingFlags.NonPublic | BindingFlags.Static)!
        .GetValue(null)!);

    // The 46 admitted sources in usage order, vector.rank last.
    public static readonly string[] Sources =
    [
        "vector.minimum", "vector.mean", "statistics.root-mean-square", "vector.arg-minimum",
        "vector.standardize", "statistics.sample-standard-deviation", "statistics.population-standard-deviation",
        "path.total-variation", "path.maximum-decline", "vector.maximum", "vector.sum",
        "path.maximum-relative-decline", "vector.l1-norm", "statistics.population-excess-kurtosis",
        "information.gini-impurity", "path.turning-point-count", "information.shannon-entropy",
        "information.binary-shannon-entropy", "statistics.population-skewness", "vector.l2-norm",
        "vector.arg-maximum", "path.zero-crossing-count",
        "vector.median", "vector.quantile", "vector.geometric-mean", "statistics.autocorrelation",
        "statistics.central-moment", "statistics.raw-moment", "statistics.interquartile-range",
        "statistics.median-absolute-deviation", "statistics.linear-slope", "statistics.linear-intercept",
        "statistics.linear-r-squared", "statistics.pearson-correlation", "statistics.population-covariance",
        "statistics.sample-covariance", "statistics.population-variance", "statistics.sample-variance",
        "statistics.weighted-mean", "statistics.weighted-population-variance", "path.quadratic-variation",
        "path.power-variation", "path.longest-true-run", "information.renyi-entropy", "information.tsallis-entropy",
        "vector.rank"
    ];

    public static MathBlockRegistry Masked => masked.Value;

    public static MathBlockOperation MaskedForm(string source) => Masked.Get($"window-masked.{source}");

    public static MathBlockOperation MaskedValidity(string source) => Masked.Get($"window-masked-valid.{source}");

    public static int SeriesCount(string source)
    {
        var sample = Windowed.Get($"window.{source}").RegressionCases[0].Inputs;
        var count = 0;
        while (count < SourceArity(source) &&
            sample[count].Type.Kind is MathBlockValueKind.Vector or MathBlockValueKind.BooleanVector)
            count++;
        return count;
    }

    // (series..., presence, params..., width, maxMissing[, fill]) from the unmasked source inputs.
    public static MathBlockValue[] MaskedInputs(
        string source,
        MathBlockValue[] sourceInputs,
        bool[] presence,
        int width,
        int maxMissing,
        float fill,
        bool withFill)
    {
        var series = SeriesCount(source);
        var list = new List<MathBlockValue>();
        for (var index = 0; index < series; index++)
            list.Add(sourceInputs[index]);
        list.Add(MathBlockValue.BooleanVector(presence));
        for (var index = series; index < sourceInputs.Length; index++)
            list.Add(sourceInputs[index]);
        list.Add(MathBlockValue.Scalar(width));
        list.Add(MathBlockValue.Scalar(maxMissing));
        if (withFill)
            list.Add(MathBlockValue.Scalar(fill, FillUnit(source)));
        return [.. list];
    }

    public static MathBlockValue[] UnmaskedInputs(string source, MathBlockValue[] sourceInputs, int width, float fill) =>
        [.. sourceInputs, MathBlockValue.Scalar(width), MathBlockValue.Scalar(fill, FillUnit(source))];

    public static MathBlockUnit FillUnit(string source) => MaskedForm(source).RegressionCases[0].Inputs[^1].Type.Unit;

    // Row t: slot t present, at most maxMissing absent, then the source on the present values of the window.
    public static (bool[] Valid, float[] Values) Reference(
        string source,
        MathBlockValue[] sourceInputs,
        bool[] presence,
        int width,
        int maxMissing,
        float fill)
    {
        var operation = MathBlockCatalog.Standard.Get(source);
        var lastRow = string.Equals(source, "vector.rank", StringComparison.Ordinal) ||
            string.Equals(source, "vector.standardize", StringComparison.Ordinal);
        var indexSource = string.Equals(source, "vector.arg-minimum", StringComparison.Ordinal) ||
            string.Equals(source, "vector.arg-maximum", StringComparison.Ordinal);
        var series = SeriesCount(source);
        var count = presence.Length;
        var valid = new bool[count];
        var values = new float[count];
        Array.Fill(values, fill);
        var offsets = new List<int>();
        for (var end = width - 1; end < count; end++)
        {
            var start = end - width + 1;
            offsets.Clear();
            for (var slot = 0; slot < width; slot++)
                if (presence[start + slot])
                    offsets.Add(slot);
            if (!presence[end] || width - offsets.Count > maxMissing)
                continue;
            var inputs = new MathBlockValue[sourceInputs.Length];
            for (var index = 0; index < inputs.Length; index++)
            {
                if (index >= series)
                    inputs[index] = sourceInputs[index];
                else if (sourceInputs[index].Type.Kind == MathBlockValueKind.Vector)
                    inputs[index] = MathBlockValue.Vector(
                        offsets.Select(slot => sourceInputs[index].AsVector()[start + slot]).ToArray(),
                        sourceInputs[index].Type.Unit);
                else
                    inputs[index] = MathBlockValue.BooleanVector(
                        offsets.Select(slot => sourceInputs[index].AsBooleanVector()[start + slot]).ToArray());
            }
            if (string.Equals(source, "statistics.distance-correlation", StringComparison.Ordinal))
            {
                var (computed, value) = MathBlockWindowTestSupport.WindowAlone(source, inputs);
                if (computed)
                    (valid[end], values[end]) = (true, value);
                continue;
            }
            // window.statistics.pseudomedian is an approximation: the unmasked form on the present values alone is its reference.
            if (string.Equals(source, "statistics.pseudomedian", StringComparison.Ordinal))
            {
                MathBlockValue[] alone = [.. inputs, MathBlockValue.Scalar(offsets.Count)];
                if (!MathBlockWindowTestSupport.Validity(source).Evaluate(alone).AsBooleanVector()[offsets.Count - 1])
                    continue;
                valid[end] = true;
                values[end] = MathBlockWindowTestSupport.Form(source)
                    .Evaluate([.. alone, MathBlockValue.Scalar(0f, inputs[0].Type.Unit)]).AsVector()[offsets.Count - 1];
                continue;
            }
            if (string.Equals(source, "statistics.theil-sen-slope", StringComparison.Ordinal))
            {
                var exact = MathBlockTheilSenReference.Window(inputs[0].AsVector().ToArray(), inputs[1].AsVector().ToArray());
                if (!exact.Valid)
                    continue;
                valid[end] = true;
                values[end] = exact.Value;
                continue;
            }
            var result = operation.Evaluate(inputs);
            if (!result.IsValid)
                continue;
            valid[end] = true;
            values[end] = lastRow
                ? result.AsVector()[offsets.Count - 1]
                : indexSource ? offsets[(int)result.AsScalar()] : result.AsScalar();
        }
        return (valid, values);
    }

    public static bool BitsEqual(float left, float right) =>
        BitConverter.SingleToInt32Bits(left) == BitConverter.SingleToInt32Bits(right);
}
