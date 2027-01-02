using System.Reflection;
using System.Runtime.ExceptionServices;
using static Supprocom.MathBlocks.Tests.MathBlockWindowM2TestSupport;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies the window batch against each form evaluated alone.</summary>
public sealed class MathBlocksWindowBatchTests
{
    private const BindingFlags StaticFlags = BindingFlags.Static | BindingFlags.Public | BindingFlags.NonPublic;
    private const BindingFlags InstanceFlags = BindingFlags.Instance | BindingFlags.Public | BindingFlags.NonPublic;
    private const float Sentinel = 31.5f;

    private static readonly Assembly Library = typeof(MathBlockValue).Assembly;
    private static readonly Type WindowBatchType = Library.GetType("Supprocom.MathBlocks.MathBlocksWindowBatch", throwOnError: true)!;
    private static readonly Type WindowBatchResultType = Library.GetType("Supprocom.MathBlocks.MathBlockWindowBatchResult", throwOnError: true)!;

    private static readonly MethodInfo EvaluateFourArgMethod = WindowBatchType.GetMethod(
        "Evaluate",
        StaticFlags,
        null,
        [typeof(MathBlockValue), typeof(string), typeof(IReadOnlyList<int>), typeof(float)],
        null)!;

    private static readonly MethodInfo EvaluateFiveArgMethod = WindowBatchType.GetMethod(
        "Evaluate",
        StaticFlags,
        null,
        [typeof(MathBlockValue), typeof(string), typeof(IReadOnlyList<MathBlockValue>), typeof(IReadOnlyList<int>), typeof(float)],
        null)!;

    private static readonly MethodInfo EvaluateWithValidityMethod = WindowBatchType.GetMethod(
        "EvaluateWithValidity",
        StaticFlags,
        null,
        [typeof(string), typeof(IReadOnlyList<MathBlockValue>)],
        null)!;

    private static readonly MethodInfo ResultValuesGetter =
        WindowBatchResultType.GetProperty("Values", InstanceFlags)!.GetGetMethod(nonPublic: true)!;

    private static readonly MethodInfo ResultValidityGetter =
        WindowBatchResultType.GetProperty("Validity", InstanceFlags)!.GetGetMethod(nonPublic: true)!;

    private static readonly int[] Widths = [1, 2, 3, 17, 96, 0, -1, 400, 401];

    /// <summary>Gets every form identity the batch supports.</summary>
    public static TheoryData<string> Identities =>
    [
        .. KernelSources.Select(source => $"window.{source}@1"),
        .. AccurateNames.Select(name => $"window-accurate.{name}@1")
    ];

    /// <summary>
    /// Verifies each width's result is bit-identical to the form evaluated alone at that width, including the
    /// type and the invalid state and reason of out-of-domain widths.
    /// </summary>
    [Theory]
    [MemberData(nameof(Identities))]
    public void EachWidthEqualsTheFormEvaluatedAlone(string identity)
    {
        ArgumentException.ThrowIfNullOrEmpty(identity);
        var operation = Resolve(identity);
        var random = new Random(41);
        var values = new float[400];
        for (var row = 0; row < values.Length; row++)
            values[row] = row is >= 100 and < 220 ? 7f : random.Next(5) == 0 ? -0f : random.NextSingle() * 50f;
        var series = MathBlockValue.Vector(values);
        foreach (var parameters in Parameters(identity))
        {
            var results = parameters.Length == 0
                ? EvaluateBatch(series, identity, Widths, Sentinel)
                : EvaluateBatch(series, identity, parameters, Widths, Sentinel);

            Assert.Equal(Widths.Length, results.Count);
            for (var index = 0; index < Widths.Length; index++)
            {
                var alone = operation.Evaluate([series, .. parameters, MathBlockValue.Scalar(Widths[index]), MathBlockValue.Scalar(Sentinel)]);
                var difference = Difference(alone, results[index]);
                Assert.True(difference is null, $"{identity} w={Widths[index]}: {difference}");
            }
        }
    }

    /// <summary>Verifies the paired entry point equals the form and its sibling evaluated separately.</summary>
    [Theory]
    [MemberData(nameof(Identities))]
    public void ValuesAndValidityEqualTheTwoIdentitiesEvaluatedSeparately(string identity)
    {
        ArgumentException.ThrowIfNullOrEmpty(identity);
        var operation = Resolve(identity);
        var sibling = MathBlockWindowTestSupport.Windowed.Get(SiblingIdentifier(identity));
        var random = new Random(43);
        var values = new float[300];
        for (var row = 0; row < values.Length; row++)
            values[row] = row is >= 50 and < 80 ? 3f : random.NextSingle() * 4f;
        var series = MathBlockValue.Vector(values);
        foreach (var parameters in Parameters(identity))
        {
            foreach (var width in new[] { 1, 2, 9, 300, 301, 0 })
            {
                foreach (var fill in new[] { Sentinel, float.NaN })
                {
                    MathBlockValue[] inputs = [series, .. parameters, MathBlockValue.Scalar(width), MathBlockValue.Scalar(fill)];
                    var result = EvaluateBatchWithValidity(identity, inputs);

                    var valuesDifference = Difference(operation.Evaluate(inputs), result.Values);
                    var validityDifference = Difference(sibling.Evaluate(inputs[..^1]), result.Validity);
                    Assert.True(valuesDifference is null, $"{identity} w={width} fill={fill}: values {valuesDifference}");
                    Assert.True(validityDifference is null, $"{identity} w={width} fill={fill}: validity {validityDifference}");
                }
            }
        }
    }

    /// <summary>Verifies an invalid series gives each width the form's own invalid result.</summary>
    [Fact]
    public void AnInvalidSeriesGivesTheFormsInvalidResult()
    {
        var series = MathBlockValue.Invalid(MathBlockType.Vector(), "upstream");
        foreach (var identity in new[] { "window-accurate.sum@1", "window.vector.minimum@1" })
        {
            var results = EvaluateBatch(series, identity, [2, 3], Sentinel);
            foreach (var (width, result) in new[] { 2, 3 }.Zip(results))
            {
                var alone = Resolve(identity).Evaluate([series, MathBlockValue.Scalar(width), MathBlockValue.Scalar(Sentinel)]);
                Assert.Null(Difference(alone, result));
                Assert.Equal("upstream", result.InvalidReason);
            }
        }
    }

    /// <summary>Verifies unsupported forms and wrong parameter counts are rejected with the form named.</summary>
    [Fact]
    public void UnsupportedFormsAreRejectedByName()
    {
        var series = MathBlockValue.Vector([1f, 2f, 3f]);
        foreach (var identity in new[]
                 {
                     "window.vector.sum@1", "window.statistics.population-variance@1", "window-valid.vector.minimum@1",
                     "window-accurate-valid.sum@1", "vector.minimum@1", "window-accurate.sum", "window-accurate.sum@2"
                 })
        {
            var exception = Assert.Throws<ArgumentException>(() => EvaluateBatch(series, identity, [2], 0f));
            Assert.Contains($"'{identity}'", exception.Message, StringComparison.Ordinal);
            var paired = Assert.Throws<ArgumentException>(
                () => EvaluateBatchWithValidity(identity, [series, MathBlockValue.Scalar(2f), MathBlockValue.Scalar(0f)]));
            Assert.Contains($"'{identity}'", paired.Message, StringComparison.Ordinal);
        }

        var quantile = Assert.Throws<ArgumentException>(() => EvaluateBatch(series, "window.vector.quantile@1", [2], 0f));
        Assert.Contains("'window.vector.quantile@1'", quantile.Message, StringComparison.Ordinal);
        Assert.Throws<ArgumentException>(
            () => EvaluateBatch(series, "window-accurate.mean@1", [MathBlockValue.Scalar(0.5f)], [2], 0f));
    }

    internal static MathBlockOperation Resolve(string identity) =>
        MathBlockWindowTestSupport.Windowed.Get(identity[..identity.LastIndexOf('@')]);

    internal static string SiblingIdentifier(string identity)
    {
        var identifier = identity[..identity.LastIndexOf('@')];
        return identifier.StartsWith("window-accurate.", StringComparison.Ordinal)
            ? $"window-accurate-valid.{identifier["window-accurate.".Length..]}"
            : $"window-valid.{identifier["window.".Length..]}";
    }

    internal static MathBlockValue[][] Parameters(string identity) =>
        identity.StartsWith("window.vector.quantile", StringComparison.Ordinal)
            ? [[MathBlockValue.Scalar(0.3f)], [MathBlockValue.Scalar(1f)], [MathBlockValue.Scalar(1.5f)]]
            : [[]];

    private static IReadOnlyList<MathBlockValue> EvaluateBatch(
        MathBlockValue series,
        string formIdentity,
        int[] widths,
        float fill) =>
        (IReadOnlyList<MathBlockValue>)Invoke(EvaluateFourArgMethod, null, [series, formIdentity, widths, fill])!;

    private static IReadOnlyList<MathBlockValue> EvaluateBatch(
        MathBlockValue series,
        string formIdentity,
        MathBlockValue[] parameters,
        int[] widths,
        float fill) =>
        (IReadOnlyList<MathBlockValue>)Invoke(EvaluateFiveArgMethod, null, [series, formIdentity, parameters, widths, fill])!;

    private static (MathBlockValue Values, MathBlockValue Validity) EvaluateBatchWithValidity(
        string formIdentity,
        MathBlockValue[] inputs)
    {
        var result = Invoke(EvaluateWithValidityMethod, null, [formIdentity, inputs])!;
        return (
            (MathBlockValue)Invoke(ResultValuesGetter, result, null)!,
            (MathBlockValue)Invoke(ResultValidityGetter, result, null)!);
    }

    private static object? Invoke(MethodInfo method, object? instance, object?[]? arguments)
    {
        try
        {
            return method.Invoke(instance, arguments);
        }
        catch (TargetInvocationException exception) when (exception.InnerException is not null)
        {
            ExceptionDispatchInfo.Capture(exception.InnerException).Throw();
            throw;
        }
    }
}
