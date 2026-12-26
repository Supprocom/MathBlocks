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

    private static readonly Func<bool[], bool, MathBlockValue> CreateOwnedBooleanVector =
        typeof(MathBlockValue)
            .GetMethod("BooleanVector", BindingFlags.NonPublic | BindingFlags.Static, [typeof(bool[]), typeof(bool)])!
            .CreateDelegate<Func<bool[], bool, MathBlockValue>>();

    private static readonly Func<MathBlockOperation, IReadOnlyList<MathBlockValue>, MathBlockType, MathBlockValue> EvaluateResolvedValid =
        typeof(MathBlockOperation)
            .GetMethod("EvaluateResolvedValid", BindingFlags.NonPublic | BindingFlags.Instance, [typeof(IReadOnlyList<MathBlockValue>), typeof(MathBlockType)])!
            .CreateDelegate<Func<MathBlockOperation, IReadOnlyList<MathBlockValue>, MathBlockType, MathBlockValue>>();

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
        var isDistanceCorrelation = string.Equals(source, "statistics.distance-correlation", StringComparison.Ordinal);
        var isPseudomedian = string.Equals(source, "statistics.pseudomedian", StringComparison.Ordinal);
        var series = SeriesCount(source);
        var count = presence.Length;
        var valid = new bool[count];
        var values = new float[count];
        Array.Fill(values, fill);

        var (vectors, boolVectors, floatBuffers, boolBuffers, wrapped, inputs, windowTypes, allInputsValid) =
            InitializeReferenceBuffers(sourceInputs, series, width);

        var outputTypes = new MathBlockType[width + 1];
        var outputResolved = new bool[width + 1];
        var offsets = new int[width];
        var pseudomedianUnit = sourceInputs[0].Type.Unit;
        for (var end = width - 1; end < count; end++)
        {
            if (!presence[end])
                continue;
            var start = end - width + 1;
            var gathered = 0;
            for (var slot = 0; slot < width; slot++)
                if (presence[start + slot])
                    offsets[gathered++] = slot;
            if (width - gathered > maxMissing)
                continue;

            PopulateReferenceInputs(
                sourceInputs, series, vectors, boolVectors, floatBuffers, boolBuffers, wrapped, inputs, start, offsets, gathered);
            if (isDistanceCorrelation)
            {
                var (computed, value) = MathBlockWindowTestSupport.WindowAlone(source, inputs);
                if (computed)
                    (valid[end], values[end]) = (true, value);
                continue;
            }

            // window.statistics.pseudomedian is an approximation: the unmasked form on the present values alone is its reference.
            if (isPseudomedian)
            {
                MathBlockValue[] alone = [.. inputs, MathBlockValue.Scalar(gathered)];
                if (!MathBlockWindowTestSupport.Validity(source).Evaluate(alone).AsBooleanVector()[gathered - 1])
                    continue;
                valid[end] = true;
                values[end] = MathBlockWindowTestSupport.Form(source)
                    .Evaluate([.. alone, MathBlockValue.Scalar(0f, pseudomedianUnit)]).AsVector()[gathered - 1];
                continue;
            }

            var result = allInputsValid
                ? EvaluateResolvedValid(operation, inputs, ResolveReferenceOutputType(operation, sourceInputs, series, windowTypes, outputTypes, outputResolved, gathered))
                : operation.Evaluate(inputs);

            if (!result.IsValid)
                continue;
            valid[end] = true;
            values[end] = lastRow
                ? result.AsVector()[gathered - 1]
                : indexSource ? offsets[(int)result.AsScalar()] : result.AsScalar();
        }

        return (valid, values);
    }

    private static (
        float[]?[] Vectors,
        bool[]?[] BoolVectors,
        float[]?[][] FloatBuffers,
        bool[]?[][] BoolBuffers,
        MathBlockValue[][] Wrapped,
        MathBlockValue[] Inputs,
        MathBlockType[] WindowTypes,
        bool AllInputsValid) InitializeReferenceBuffers(MathBlockValue[] sourceInputs, int series, int width)
    {
        var vectors = new float[]?[series];
        var boolVectors = new bool[]?[series];
        var floatBuffers = new float[]?[series][];
        var boolBuffers = new bool[]?[series][];
        var wrapped = new MathBlockValue[series][];
        var inputs = new MathBlockValue[sourceInputs.Length];
        var windowTypes = new MathBlockType[sourceInputs.Length];
        var allInputsValid = true;
        for (var index = 0; index < sourceInputs.Length; index++)
        {
            var input = sourceInputs[index];
            if (!input.IsValid)
                allInputsValid = false;
            if (index >= series)
            {
                inputs[index] = input;
                windowTypes[index] = input.Type;
                continue;
            }

            wrapped[index] = new MathBlockValue[width + 1];
            if (input.Type.Kind == MathBlockValueKind.Vector)
            {
                if (input.IsValid)
                    vectors[index] = input.AsVector().ToArray();
                floatBuffers[index] = new float[width + 1][];
            }
            else
            {
                if (input.IsValid)
                    boolVectors[index] = input.AsBooleanVector().ToArray();
                boolBuffers[index] = new bool[width + 1][];
            }
        }

        return (vectors, boolVectors, floatBuffers, boolBuffers, wrapped, inputs, windowTypes, allInputsValid);
    }

    private static MathBlockType ResolveReferenceOutputType(
        MathBlockOperation operation,
        MathBlockValue[] sourceInputs,
        int series,
        MathBlockType[] windowTypes,
        MathBlockType[] outputTypes,
        bool[] outputResolved,
        int gathered)
    {
        if (!outputResolved[gathered])
        {
            for (var index = 0; index < series; index++)
            {
                var input = sourceInputs[index];
                windowTypes[index] = input.Type.Kind == MathBlockValueKind.Vector
                    ? MathBlockType.Vector(input.Type.Unit, gathered)
                    : MathBlockType.BooleanVector(gathered);
            }

            outputTypes[gathered] = operation.ResolveOutputType(windowTypes);
            outputResolved[gathered] = true;
        }

        return outputTypes[gathered];
    }

    private static void PopulateReferenceInputs(
        MathBlockValue[] sourceInputs,
        int series,
        float[]?[] vectors,
        bool[]?[] boolVectors,
        float[]?[][] floatBuffers,
        bool[]?[][] boolBuffers,
        MathBlockValue[][] wrapped,
        MathBlockValue[] inputs,
        int start,
        int[] offsets,
        int gathered)
    {
        for (var index = 0; index < series; index++)
        {
            if (vectors[index] is { } vector)
            {
                var buffer = floatBuffers[index][gathered];
                if (buffer is null)
                {
                    buffer = new float[gathered];
                    floatBuffers[index][gathered] = buffer;
                    wrapped[index][gathered] = MathBlockValue.VectorOwned(buffer, sourceInputs[index].Type.Unit);
                }

                for (var slot = 0; slot < gathered; slot++)
                    buffer[slot] = vector[start + offsets[slot]];
                inputs[index] = wrapped[index][gathered];
            }
            else if (boolVectors[index] is { } flags)
            {
                var buffer = boolBuffers[index][gathered];
                if (buffer is null)
                {
                    buffer = new bool[gathered];
                    boolBuffers[index][gathered] = buffer;
                    wrapped[index][gathered] = CreateOwnedBooleanVector(buffer, true);
                }

                for (var slot = 0; slot < gathered; slot++)
                    buffer[slot] = flags[start + offsets[slot]];
                inputs[index] = wrapped[index][gathered];
            }
        }
    }

    public static bool BitsEqual(float left, float right) =>
        BitConverter.SingleToInt32Bits(left) == BitConverter.SingleToInt32Bits(right);
}
