using System.Reflection;

namespace Supprocom.MathBlocks.Tests;

// Shared helpers for the M2 fast-window tests. The direct lift of the window forms stays reachable through the
// internal WindowMathBlocks.CreateDirectReference registry builder, reached by reflection like the Windowed registry.
internal static class MathBlockWindowM2TestSupport
{
    private static readonly Lazy<MathBlockRegistry> directReference = new(() => (MathBlockRegistry)typeof(MathBlockCatalog)
        .Assembly
        .GetType("Supprocom.MathBlocks.WindowMathBlocks", throwOnError: true)!
        .GetMethod("CreateDirectReference", BindingFlags.NonPublic | BindingFlags.Static)!
        .Invoke(null, null)!);

    private static readonly Lazy<Dictionary<string, DirectEntryAccessor>> directEntries = new(BuildDirectEntries);

    // The M1 sources whose window forms have an M2 kernel.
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

    // Evaluates the direct lift once with validity capture, deriving the second fill's vector and the validity sibling's
    // vector without repeating the window walk across the series.
    public static (MathBlockValue FirstForm, MathBlockValue SecondForm, MathBlockValue Validity) EvaluateDirectTriple(
        string source,
        MathBlockValue[] firstFormInputs,
        MathBlockValue[] secondFormInputs,
        MathBlockValue[] validityInputs,
        float secondFill)
    {
        var accessor = directEntries.Value[source];
        var (firstForm, capturedValid) = accessor.EvaluateCapturing(firstFormInputs);
        if (!firstForm.IsValid || capturedValid is null)
            return (firstForm, accessor.FormOperation.Evaluate(secondFormInputs), accessor.ValidityOperation.Evaluate(validityInputs));

        var firstSpan = firstForm.AsVector();
        var secondValues = new float[firstSpan.Count];
        for (var row = 0; row < secondValues.Length; row++)
            secondValues[row] = capturedValid[row] ? firstSpan[row] : secondFill;
        var secondForm = MathBlockValue.Vector(secondValues, firstForm.Type.Unit);
        var validity = MathBlockValue.BooleanVector(capturedValid);
        return (firstForm, secondForm, validity);
    }

    private static Dictionary<string, DirectEntryAccessor> BuildDirectEntries()
    {
        var assembly = typeof(MathBlockCatalog).Assembly;
        var windowBlocks = assembly.GetType("Supprocom.MathBlocks.WindowMathBlocks", throwOnError: true)!;
        var sourcesField = windowBlocks.GetField("Sources", BindingFlags.NonPublic | BindingFlags.Static)
            ?? (MemberInfo?)windowBlocks.GetProperty("Sources", BindingFlags.NonPublic | BindingFlags.Static);
        var sources = (Array)(sourcesField is FieldInfo field ? field.GetValue(null)! : ((PropertyInfo)sourcesField!).GetValue(null)!);
        var createEntry = windowBlocks.GetMethod("CreateEntry", BindingFlags.NonPublic | BindingFlags.Static)!;
        var captureType = assembly.GetType("Supprocom.MathBlocks.MathBlockWindowValidityCapture", throwOnError: true)!;
        var validProperty = captureType.GetProperty("Valid", BindingFlags.NonPublic | BindingFlags.Instance)!;
        var evaluateWith = typeof(MathBlockOperation).GetMethod("EvaluateWith", BindingFlags.NonPublic | BindingFlags.Instance)!;
        var map = new Dictionary<string, DirectEntryAccessor>(StringComparer.Ordinal);
        foreach (var definition in sources)
        {
            var entry = createEntry.Invoke(null, [definition, true])!;
            var entryType = entry.GetType();
            var form = entryType.GetProperty("Form", BindingFlags.NonPublic | BindingFlags.Public | BindingFlags.Instance)!.GetValue(entry)!;
            var formOp = (MathBlockOperation)entryType.GetProperty("FormOperation", BindingFlags.NonPublic | BindingFlags.Public | BindingFlags.Instance)!.GetValue(entry)!;
            var validityOp = (MathBlockOperation)entryType.GetProperty("ValidityOperation", BindingFlags.NonPublic | BindingFlags.Public | BindingFlags.Instance)!.GetValue(entry)!;
            var evaluateForm = form.GetType().GetMethods(BindingFlags.NonPublic | BindingFlags.Instance)
                .Single(method => string.Equals(method.Name, "EvaluateForm", StringComparison.Ordinal) && method.GetParameters().Length == 3);
            var identifier = formOp.Identifier["window.".Length..];
            map[identifier] = new DirectEntryAccessor(form, formOp, validityOp, evaluateForm, evaluateWith, captureType, validProperty);
        }

        return map;
    }

    private sealed class DirectEntryAccessor(
        object form,
        MathBlockOperation formOperation,
        MathBlockOperation validityOperation,
        MethodInfo evaluateForm,
        MethodInfo evaluateWith,
        Type captureType,
        PropertyInfo validProperty)
    {
        public MathBlockOperation FormOperation { get; } = formOperation;

        public MathBlockOperation ValidityOperation { get; } = validityOperation;

        public (MathBlockValue Form, bool[]? Valid) EvaluateCapturing(MathBlockValue[] inputs)
        {
            var capture = Activator.CreateInstance(captureType)!;
            Func<IReadOnlyList<MathBlockValue>, MathBlockValue> callback =
                formInputs => (MathBlockValue)evaluateForm.Invoke(form, [formInputs, null, capture])!;
            var value = (MathBlockValue)evaluateWith.Invoke(FormOperation, [inputs, callback])!;
            var valid = (bool[]?)validProperty.GetValue(capture);
            return (value, valid);
        }
    }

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
}
