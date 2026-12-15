namespace Supprocom.MathBlocks.Tests;

// Shared helpers for the fast-window tests. Because Supprocom.MathBlocks now executes every window form through a
// direct kernel with no per-window lift in the product assembly, DirectReference builds the test-only direct per-window
// oracle registry over MathBlockCatalog.Standard's source operations.
internal static class MathBlockWindowM2TestSupport
{
    private static readonly Lazy<MathBlockRegistry> directReference = new(CreateDirectReference);

    // The M1 sources whose window forms had an M2 kernel.
    public static readonly string[] KernelSources =
    [
        "vector.minimum", "vector.maximum", "vector.arg-minimum", "vector.arg-maximum", "vector.median", "vector.quantile"
    ];

    // The six window-accurate.* names.
    public static readonly string[] AccurateNames =
    [
        "sum", "mean", "population-variance", "sample-variance", "population-standard-deviation",
        "sample-standard-deviation"
    ];

    public static MathBlockRegistry DirectReference => directReference.Value;

    public static MathBlockOperation DirectForm(string source) => DirectReference.Get($"window.{source}");

    public static MathBlockOperation DirectValidity(string source) => DirectReference.Get($"window-valid.{source}");

    public static MathBlockOperation AccurateForm(string name) => MathBlockWindowTestSupport.Windowed.Get($"window-accurate.{name}");

    public static MathBlockOperation AccurateValidity(string name) =>
        MathBlockWindowTestSupport.Windowed.Get($"window-accurate-valid.{name}");

    // Describes the first difference between two values: type, invalid state and reason, then row bits.
    public static string? Difference(MathBlockValue expected, MathBlockValue actual)
    {
        if (expected.Type != actual.Type)
            return $"type {actual.Type}, expected {expected.Type}";
        if (expected.IsValid != actual.IsValid)
            return $"valid {actual.IsValid}, expected {expected.IsValid} ({expected.InvalidReason ?? actual.InvalidReason})";
        if (!expected.IsValid)
        {
            return string.Equals(expected.InvalidReason, actual.InvalidReason, StringComparison.Ordinal)
                ? null
                : $"reason '{actual.InvalidReason}', expected '{expected.InvalidReason}'";
        }
        if (expected.Type.Kind == MathBlockValueKind.BooleanVector)
        {
            var left = expected.AsBooleanVector().ToArray();
            var right = actual.AsBooleanVector().ToArray();
            for (var row = 0; row < left.Length; row++)
                if (left[row] != right[row])
                    return $"row {row}: {right[row]}, expected {left[row]}";
            return null;
        }
        var values = expected.AsVector().ToArray();
        var others = actual.AsVector().ToArray();
        for (var row = 0; row < values.Length; row++)
        {
            if (BitConverter.SingleToInt32Bits(values[row]) != BitConverter.SingleToInt32Bits(others[row]))
            {
                return string.Create(
                    System.Globalization.CultureInfo.InvariantCulture,
                    $"row {row}: {others[row]:R} (bits {BitConverter.SingleToInt32Bits(others[row]):X8}), expected {values[row]:R} (bits {BitConverter.SingleToInt32Bits(values[row]):X8})");
            }
        }
        return null;
    }

    private static MathBlockRegistry CreateDirectReference()
    {
        var operations = new List<MathBlockOperation>();
        foreach (var catalogForm in MathBlockWindowTestSupport.Windowed.Operations)
        {
            const string prefix = "window.";
            if (!catalogForm.Identity.StartsWith(prefix, StringComparison.Ordinal))
                continue;
            var sourceId = catalogForm.Identity[prefix.Length..];
            var sourceIdentifier = sourceId[..^2];
            var catalogValidity = MathBlockWindowTestSupport.Windowed.Get("window-valid." + sourceIdentifier);
            var sourceOp = MathBlockCatalog.Standard.Get(sourceIdentifier);
            var lastRow = string.Equals(sourceIdentifier, "vector.rank", StringComparison.Ordinal) ||
                string.Equals(sourceIdentifier, "vector.standardize", StringComparison.Ordinal);
            var sample = catalogForm.RegressionCases[0];
            var series = new bool[sourceOp.Arity];
            for (var index = 0; index < series.Length; index++)
            {
                series[index] = sample.Inputs[index].Type.Kind is
                    MathBlockValueKind.Vector or MathBlockValueKind.BooleanVector;
            }

            operations.Add(new MathBlockOperation(
                "window." + sourceIdentifier,
                1,
                catalogForm.Arity,
                catalogForm.ResolveOutputType,
                inputs => EvaluateDirectLift(sourceOp, catalogForm, series, lastRow, validityOnly: false, inputs),
                [sample],
                catalogForm.PerformanceCase,
                catalogForm.Causality));

            var validSample = catalogValidity.RegressionCases[0];
            operations.Add(new MathBlockOperation(
                "window-valid." + sourceIdentifier,
                1,
                catalogValidity.Arity,
                catalogValidity.ResolveOutputType,
                inputs => EvaluateDirectLift(sourceOp, catalogValidity, series, lastRow, validityOnly: true, inputs),
                [validSample],
                catalogValidity.PerformanceCase,
                catalogValidity.Causality));
        }

        return new MathBlockRegistry(operations);
    }

    private static MathBlockValue EvaluateDirectLift(
        MathBlockOperation source,
        MathBlockOperation template,
        bool[] series,
        bool lastRow,
        bool validityOnly,
        IReadOnlyList<MathBlockValue> inputs)
    {
        var type = template.ResolveOutputType(inputs.Select(static input => input.Type).ToArray());
        var count = -1;
        for (var index = 0; index < source.Arity; index++)
        {
            if (!series[index])
                continue;
            var length = inputs[index].Type.Kind == MathBlockValueKind.Vector
                ? inputs[index].AsVector().Count
                : inputs[index].AsBooleanVector().Count;
            if (count < 0)
                count = length;
            else if (count != length)
                return MathBlockValue.Invalid(type, "The window series lengths differ.");
        }

        var widthValue = inputs[source.Arity].AsScalar();
        if (!(widthValue >= 1f && widthValue <= int.MaxValue && widthValue == MathF.Truncate(widthValue)))
        {
#pragma warning disable CA2208
            throw new ArgumentOutOfRangeException("value", "Expected a positive integer.");
#pragma warning restore CA2208
        }
        var width = (int)widthValue;
        if (width > count)
            return MathBlockValue.Invalid(type, "The width is outside the sequence domain.");

        var fill = validityOnly ? 0f : inputs[source.Arity + 1].AsScalar();
        var windowInputs = new MathBlockValue[source.Arity];
        var vectors = new float[]?[source.Arity];
        var booleanVectors = new bool[]?[source.Arity];
        var units = new MathBlockUnit[source.Arity];
        for (var index = 0; index < source.Arity; index++)
        {
            if (!series[index])
            {
                windowInputs[index] = inputs[index];
            }
            else if (inputs[index].Type.Kind == MathBlockValueKind.Vector)
            {
                vectors[index] = inputs[index].AsVector().ToArray();
                units[index] = inputs[index].Type.Unit;
            }
            else
            {
                booleanVectors[index] = inputs[index].AsBooleanVector().ToArray();
            }
        }

        var values = validityOnly ? null : new float[count];
        var valid = validityOnly ? new bool[count] : null;
        if (values is not null)
        {
            for (var row = 0; row < width - 1; row++)
                values[row] = fill;
        }

        for (var end = width - 1; end < count; end++)
        {
            var start = end - width + 1;
            for (var index = 0; index < source.Arity; index++)
            {
                if (vectors[index] is { } vector)
                    windowInputs[index] = MathBlockValue.Vector(vector.AsSpan(start, width).ToArray(), units[index]);
                else if (booleanVectors[index] is { } booleanVector)
                    windowInputs[index] = MathBlockValue.BooleanVector(booleanVector.AsSpan(start, width).ToArray());
            }

            var result = source.Evaluate(windowInputs);
            if (valid is not null)
                valid[end] = result.IsValid;
            if (values is not null)
            {
                values[end] = !result.IsValid
                    ? fill
                    : !lastRow
                        ? result.AsScalar()
                        : result.AsVector()[width - 1];
            }
        }

        return validityOnly
            ? MathBlockValue.BooleanVector(valid!)
            : MathBlockValue.Vector(values!, type.Unit);
    }
}
