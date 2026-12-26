using System.Reflection;

namespace Supprocom.MathBlocks.Tests;

// The window forms' own internal registry (the same instances MathBlockCatalog.Standard registers), reached by
// reflection, as other tests reach internal CUDA entry points.
internal static class MathBlockWindowTestSupport
{
    private static readonly Lazy<MathBlockRegistry> windowed = new(() => (MathBlockRegistry)typeof(MathBlockCatalog)
        .GetProperty("Windowed", BindingFlags.NonPublic | BindingFlags.Static)!
        .GetValue(null)!);

    internal static readonly Func<bool[], bool, MathBlockValue> CreateOwnedBooleanVector =
        typeof(MathBlockValue)
            .GetMethod("BooleanVector", BindingFlags.NonPublic | BindingFlags.Static, [typeof(bool[]), typeof(bool)])!
            .CreateDelegate<Func<bool[], bool, MathBlockValue>>();

    private static readonly Func<MathBlockOperation, IReadOnlyList<MathBlockValue>, MathBlockType, MathBlockValue> EvaluateResolvedValid =
        typeof(MathBlockOperation)
            .GetMethod("EvaluateResolvedValid", BindingFlags.NonPublic | BindingFlags.Instance, [typeof(IReadOnlyList<MathBlockValue>), typeof(MathBlockType)])!
            .CreateDelegate<Func<MathBlockOperation, IReadOnlyList<MathBlockValue>, MathBlockType, MathBlockValue>>();

    // The 53 sources of design section 2 (D5), in design order.
    public static readonly string[] SourceIdentifiers =
    [
        "statistics.autocorrelation", "statistics.central-moment", "statistics.distance-correlation",
        "statistics.interquartile-range", "statistics.kendall-tau-b", "statistics.linear-intercept",
        "statistics.linear-r-squared", "statistics.linear-slope", "statistics.median-absolute-deviation",
        "statistics.pearson-correlation", "statistics.population-covariance",
        "statistics.population-excess-kurtosis", "statistics.population-skewness",
        "statistics.population-standard-deviation", "statistics.population-variance", "statistics.pseudomedian",
        "statistics.raw-moment", "statistics.root-mean-square", "statistics.sample-covariance",
        "statistics.sample-standard-deviation", "statistics.sample-variance", "statistics.spearman-correlation",
        "statistics.theil-sen-slope", "statistics.weighted-mean", "statistics.weighted-population-variance",
        "path.longest-true-run", "path.maximum-decline", "path.maximum-relative-decline", "path.power-variation",
        "path.quadratic-variation", "path.recurrence-rate", "path.total-variation", "path.turning-point-count",
        "path.zero-crossing-count", "path.first-passage-index",
        "information.shannon-entropy", "information.renyi-entropy", "information.tsallis-entropy",
        "information.gini-impurity", "information.binary-shannon-entropy",
        "vector.sum", "vector.mean", "vector.minimum", "vector.maximum", "vector.geometric-mean",
        "vector.l1-norm", "vector.l2-norm", "vector.median", "vector.quantile",
        "vector.arg-maximum", "vector.arg-minimum",
        "vector.rank", "vector.standardize"
    ];

    public static MathBlockRegistry Windowed => windowed.Value;

    public static int WindowFormVersion(string source) =>
        string.Equals(source, "statistics.pseudomedian", StringComparison.Ordinal) ||
        string.Equals(source, "statistics.theil-sen-slope", StringComparison.Ordinal)
            ? 2
            : 1;

    public static int SourceVersion(string source) =>
        string.Equals(source, "statistics.pseudomedian", StringComparison.Ordinal) ? 2 : 1;

    public static MathBlockOperation Form(string source) => Windowed.Get($"window.{source}", WindowFormVersion(source));

    public static MathBlockOperation Validity(string source) => Windowed.Get($"window-valid.{source}", WindowFormVersion(source));

    public static int SourceArity(string source) => MathBlockCatalog.Standard.Get(source, SourceVersion(source)).Arity;

    // Builds seeded source inputs of length count whose windows of the given width cover both computed rows and
    // source-invalid rows: a constant run (flat windows), ties, zeros, and probability rows that only sum to one
    // on aligned windows. Parameters come from the form's regression sample.
    public static MathBlockValue[] CreateSourceInputs(string source, int count, int width, int seed)
    {
        var random = new Random(seed);
        var sample = Form(source).RegressionCases[0].Inputs;
        var arity = SourceArity(source);
        var inputs = new MathBlockValue[arity];
        var seriesIndex = 0;
        for (var index = 0; index < arity; index++)
        {
            var kind = sample[index].Type.Kind;
            if (kind == MathBlockValueKind.BooleanVector)
            {
                var flags = new bool[count];
                for (var row = 0; row < count; row++)
                    flags[row] = random.Next(3) != 0;
                inputs[index] = CreateOwnedBooleanVector(flags, true);
            }
            else if (kind == MathBlockValueKind.Vector)
            {
                inputs[index] = MathBlockValue.VectorOwned(
                    CreateSeries(source, seriesIndex, count, width, random),
                    sample[index].Type.Unit);
                seriesIndex++;
            }
            else
            {
                inputs[index] = sample[index];
            }
        }
        return inputs;
    }

    private static float[] CreateSeries(string source, int seriesIndex, int count, int width, Random random)
    {
        var values = new float[count];
        if (source.StartsWith("information.", StringComparison.Ordinal))
        {
            var cell = new float[width];
            var total = 0f;
            for (var index = 0; index < width; index++)
                total += cell[index] = 0.1f + random.NextSingle();
            for (var row = 0; row < count; row++)
                values[row] = cell[row % width] / total;
            for (var row = count / 2; row < Math.Min(count, count / 2 + 3); row++)
                values[row] *= 1.5f;
            return values;
        }
        if (string.Equals(source, "path.zero-crossing-count", StringComparison.Ordinal) ||
            string.Equals(source, "path.turning-point-count", StringComparison.Ordinal))
        {
            for (var row = 0; row < count; row++)
                values[row] = random.Next(8) == 0 ? 0f : random.NextSingle() * 2f - 1f;
            return values;
        }
        if (string.Equals(source, "path.first-passage-index", StringComparison.Ordinal))
        {
            // The sample threshold is 4, so the series crosses it in some windows and not in others.
            for (var row = 0; row < count; row++)
                values[row] = 1f + random.NextSingle() * 3.5f;
            return values;
        }
        if (seriesIndex == 1 && source.StartsWith("statistics.weighted-", StringComparison.Ordinal))
        {
            for (var row = 0; row < count; row++)
                values[row] = random.Next(10) == 0 ? 0f : random.NextSingle();
            return values;
        }
        for (var row = 0; row < count; row++)
        {
            var value = 0.5f + random.NextSingle() * 1.5f;
            values[row] = random.Next(4) == 0 ? MathF.Round(value * 4f, MidpointRounding.ToEven) / 4f : value;
        }
        var flatStart = seriesIndex == 0 ? count / 3 : (2 * count) / 3;
        var flatLength = Math.Min(count - flatStart, width + 3);
        for (var row = flatStart; row < flatStart + flatLength; row++)
            values[row] = 1.25f;
        return values;
    }

    // Row t of the reference is the Standard source operation on freshly copied slices t - width + 1 .. t. It does
    // not use the window lift. Rows not in the stride are left unchecked.
    public static (bool[] Checked, bool[] Valid, float[] Values) Reference(
        string source,
        MathBlockValue[] sourceInputs,
        int count,
        int width,
        int stride = 1)
    {
        var operation = MathBlockCatalog.Standard.Get(source, SourceVersion(source));
        var isChecked = new bool[count];
        var valid = new bool[count];
        var values = new float[count];
        var rows = count - width + 1;
        var isDistanceCorrelation = string.Equals(source, "statistics.distance-correlation", StringComparison.Ordinal);
        // window.statistics.pseudomedian and window.statistics.theil-sen-slope are approximations of their sources, whose errors
        // are bounded in their own test classes: their references are the forms on the window alone, so no row depends on values outside its window.
        var isPseudomedian = string.Equals(source, "statistics.pseudomedian", StringComparison.Ordinal);
        var isTheilSen = string.Equals(source, "statistics.theil-sen-slope", StringComparison.Ordinal);
        var isWindowAlone = isDistanceCorrelation || isPseudomedian || isTheilSen;
        var vectors = new float[]?[sourceInputs.Length];
        var booleanVectors = new bool[]?[sourceInputs.Length];
        var windowTypes = new MathBlockType[sourceInputs.Length];
        var allInputsValid = true;
        for (var index = 0; index < sourceInputs.Length; index++)
        {
            var input = sourceInputs[index];
            if (!input.IsValid)
                allInputsValid = false;
            if (input.Type.Kind == MathBlockValueKind.Vector)
            {
                if (input.IsValid)
                    vectors[index] = input.AsVector().ToArray();
                windowTypes[index] = MathBlockType.Vector(input.Type.Unit, width);
            }
            else if (input.Type.Kind == MathBlockValueKind.BooleanVector)
            {
                if (input.IsValid)
                    booleanVectors[index] = input.AsBooleanVector().ToArray();
                windowTypes[index] = MathBlockType.BooleanVector(width);
            }
            else
            {
                windowTypes[index] = input.Type;
            }
        }

        if (rows > 0)
        {
            if (!allInputsValid)
            {
                ReferenceFallback(source, operation, sourceInputs, vectors, booleanVectors, count, width, stride, isChecked, valid, values);
            }
            else
            {
                RunChunkedReference(
                    source,
                    operation,
                    sourceInputs,
                    vectors,
                    booleanVectors,
                    windowTypes,
                    isDistanceCorrelation,
                    isWindowAlone,
                    count,
                    width,
                    stride,
                    isChecked,
                    valid,
                    values);
            }
        }
        for (var row = 0; row < width - 1; row++)
            isChecked[row] = true;
        return (isChecked, valid, values);
    }

    private static void RunChunkedReference(
        string source,
        MathBlockOperation operation,
        MathBlockValue[] sourceInputs,
        float[]?[] vectors,
        bool[]?[] booleanVectors,
        MathBlockType[] windowTypes,
        bool isDistanceCorrelation,
        bool isWindowAlone,
        int count,
        int width,
        int stride,
        bool[] isChecked,
        bool[] valid,
        float[] values)
    {
        var rows = count - width + 1;
        var formOp = isWindowAlone ? Form(source) : null;
        var validityOp = isWindowAlone ? Validity(source) : null;
        var widthScalar = MathBlockValue.Scalar(width);
        var oracleFill = isDistanceCorrelation ? -1f : -98_765.25f;
        var oracleFillBits = BitConverter.SingleToInt32Bits(oracleFill);
        var fillUnit = string.Equals(source, "statistics.theil-sen-slope", StringComparison.Ordinal)
            ? sourceInputs[1].Type.Unit.Divide(sourceInputs[0].Type.Unit)
            : sourceInputs[0].Type.Unit;
        var fillScalar = isDistanceCorrelation
            ? MathBlockValue.Scalar(oracleFill)
            : MathBlockValue.Scalar(oracleFill, fillUnit);
        MathBlockType outputType = default;
        MathBlockType validityOutputType = default;
        MathBlockType formOutputType = default;
        if (isWindowAlone)
        {
            validityOutputType = validityOp!.ResolveOutputType([.. windowTypes, MathBlockType.Scalar()]);
            formOutputType = formOp!.ResolveOutputType([.. windowTypes, MathBlockType.Scalar(), fillScalar.Type]);
        }
        else
        {
            outputType = operation.ResolveOutputType(windowTypes);
        }

        var degree = Math.Max(1, Environment.ProcessorCount);
        var chunkCount = Math.Min(rows, Math.Max(degree * 4, (rows + 8191) / 8192));
        _ = Parallel.For(0, chunkCount, new ParallelOptions { MaxDegreeOfParallelism = degree }, chunk =>
        {
            var startOffset = (int)((long)rows * chunk / chunkCount);
            var endOffset = (int)((long)rows * (chunk + 1) / chunkCount);
            var arity = sourceInputs.Length;
            var (window, vectorBuffers, booleanBuffers) = CreateChunkWindowBuffers(sourceInputs, vectors, booleanVectors, width);

            MathBlockValue[]? validityInputs = null;
            MathBlockValue[]? formInputs = null;
            if (isWindowAlone)
            {
                validityInputs = new MathBlockValue[arity + 1];
                formInputs = new MathBlockValue[arity + 2];
                Array.Copy(window, validityInputs, arity);
                Array.Copy(window, formInputs, arity);
                validityInputs[arity] = widthScalar;
                formInputs[arity] = widthScalar;
                formInputs[arity + 1] = fillScalar;
            }

            for (var offset = startOffset; offset < endOffset; offset++)
            {
                var end = offset + width - 1;
                if (stride != 1 && offset % stride != 0 && end != count - 1)
                    continue;
                for (var index = 0; index < arity; index++)
                {
                    if (vectors[index] is { } vector)
                        vector.AsSpan(offset, width).CopyTo(vectorBuffers[index]);
                    else if (booleanVectors[index] is { } booleanVector)
                        booleanVector.AsSpan(offset, width).CopyTo(booleanBuffers[index]);
                }

                isChecked[end] = true;
                if (isWindowAlone)
                {
                    var formResult = EvaluateResolvedValid(formOp!, formInputs!, formOutputType);
                    var rowValue = formResult.AsVector()[width - 1];
                    var rowValid = BitConverter.SingleToInt32Bits(rowValue) != oracleFillBits ||
                                   EvaluateResolvedValid(validityOp!, validityInputs!, validityOutputType).AsBooleanVector()[width - 1];
                    valid[end] = rowValid;
                    if (rowValid)
                        values[end] = rowValue;
                    continue;
                }

                var result = EvaluateResolvedValid(operation, window, outputType);
                valid[end] = result.IsValid;
                if (result.IsValid)
                {
                    values[end] = result.Type.Kind == MathBlockValueKind.Scalar
                        ? result.AsScalar()
                        : result.AsVector()[width - 1];
                }
            }
        });
    }

    private static (MathBlockValue[] Window, float[]?[] VectorBuffers, bool[]?[] BooleanBuffers) CreateChunkWindowBuffers(
        MathBlockValue[] sourceInputs,
        float[]?[] vectors,
        bool[]?[] booleanVectors,
        int width)
    {
        var arity = sourceInputs.Length;
        var window = new MathBlockValue[arity];
        var vectorBuffers = new float[]?[arity];
        var booleanBuffers = new bool[]?[arity];
        for (var index = 0; index < arity; index++)
        {
            var input = sourceInputs[index];
            if (vectors[index] is not null)
            {
                var buffer = new float[width];
                vectorBuffers[index] = buffer;
                window[index] = MathBlockValue.VectorOwned(buffer, input.Type.Unit);
            }
            else if (booleanVectors[index] is not null)
            {
                var buffer = new bool[width];
                booleanBuffers[index] = buffer;
                window[index] = CreateOwnedBooleanVector(buffer, true);
            }
            else
            {
                window[index] = input;
            }
        }
        return (window, vectorBuffers, booleanBuffers);
    }

    private static void ReferenceFallback(
        string source,
        MathBlockOperation operation,
        MathBlockValue[] sourceInputs,
        float[]?[] vectors,
        bool[]?[] booleanVectors,
        int count,
        int width,
        int stride,
        bool[] isChecked,
        bool[] valid,
        float[] values)
    {
        var rows = count - width + 1;
        _ = Parallel.For(0, rows, new ParallelOptions { MaxDegreeOfParallelism = Math.Max(1, Environment.ProcessorCount) }, offset =>
        {
            var end = offset + width - 1;
            if (stride != 1 && offset % stride != 0 && end != count - 1)
                return;
            var window = new MathBlockValue[sourceInputs.Length];
            for (var index = 0; index < window.Length; index++)
            {
                var input = sourceInputs[index];
                if (vectors[index] is { } vector)
                    window[index] = MathBlockValue.Vector(vector.AsSpan(offset, width).ToArray(), input.Type.Unit);
                else if (booleanVectors[index] is { } booleanVector)
                    window[index] = MathBlockValue.BooleanVector(booleanVector.AsSpan(offset, width).ToArray());
                else
                    window[index] = input;
            }
            if (string.Equals(source, "statistics.distance-correlation", StringComparison.Ordinal))
            {
                isChecked[end] = true;
                (valid[end], values[end]) = WindowAlone(source, window);
                return;
            }
            if (string.Equals(source, "statistics.pseudomedian", StringComparison.Ordinal) ||
                string.Equals(source, "statistics.theil-sen-slope", StringComparison.Ordinal))
            {
                MathBlockValue[] alone = [.. window, MathBlockValue.Scalar(width)];
                isChecked[end] = true;
                valid[end] = Validity(source).Evaluate(alone).AsBooleanVector()[width - 1];
                if (valid[end])
                {
                    var fillUnit = string.Equals(source, "statistics.theil-sen-slope", StringComparison.Ordinal)
                        ? window[1].Type.Unit.Divide(window[0].Type.Unit)
                        : window[0].Type.Unit;
                    values[end] = Form(source).Evaluate([.. alone, MathBlockValue.Scalar(0f, fillUnit)]).AsVector()[width - 1];
                }
                return;
            }
            var result = operation.Evaluate(window);
            isChecked[end] = true;
            valid[end] = result.IsValid;
            if (result.IsValid)
            {
                values[end] = result.Type.Kind == MathBlockValueKind.Scalar
                    ? result.AsScalar()
                    : result.AsVector()[width - 1];
            }
        });
    }

    // The window form on the window's own values as the whole series: the reference of a form whose row is an
    // approximation of its source (distance correlation, tested against the exact value in its own class). It depends on
    // the window alone, so a form slid along a series has to give its bits.
    public static (bool Valid, float Value) WindowAlone(string source, MathBlockValue[] window)
    {
        var width = window[0].AsVector().Count;
        var valid = Validity(source).Evaluate(ValidityInputs(window, width)).AsBooleanVector()[width - 1];
        var value = Form(source).Evaluate(FormInputs(window, width, MathBlockValue.Scalar(0f))).AsVector()[width - 1];
        return (valid, value);
    }

    public static MathBlockValue[] FormInputs(
        MathBlockValue[] sourceInputs,
        int width,
        MathBlockValue fill) =>
        [.. sourceInputs, MathBlockValue.Scalar(width), fill];

    public static MathBlockValue[] ValidityInputs(MathBlockValue[] sourceInputs, int width) =>
        [.. sourceInputs, MathBlockValue.Scalar(width)];

    // Compares a form and its sibling with the reference row by row, bit for bit, and returns readable failures.
    public static List<string> Compare(
        string source,
        int width,
        float fill,
        MathBlockValue form,
        MathBlockValue validity,
        (bool[] Checked, bool[] Valid, float[] Values) reference)
    {
        var failures = new List<string>();
        if (!form.IsValid || !validity.IsValid)
        {
            failures.Add($"{source} w={width}: whole output invalid ({form.InvalidReason ?? validity.InvalidReason}).");
            return failures;
        }
        var values = form.AsVector();
        var flags = validity.AsBooleanVector();
        if (values.Count != reference.Values.Length || flags.Count != reference.Values.Length)
        {
            failures.Add($"{source} w={width}: length {values.Count}/{flags.Count}, expected {reference.Values.Length}.");
            return failures;
        }
        for (var row = 0; row < reference.Values.Length && failures.Count < 8; row++)
        {
            if (!reference.Checked[row])
                continue;
            var expected = reference.Valid[row] ? reference.Values[row] : fill;
            if (BitConverter.SingleToInt32Bits(values[row]) != BitConverter.SingleToInt32Bits(expected))
            {
                failures.Add($"{source} w={width} row {row}: value {values[row]:R}, expected {expected:R} " +
                             $"(source {(reference.Valid[row] ? "valid" : "invalid or warm-up")}).");
            }
            if (flags[row] != reference.Valid[row])
                failures.Add($"{source} w={width} row {row}: validity {flags[row]}, expected {reference.Valid[row]}.");
        }
        return failures;
    }
}
