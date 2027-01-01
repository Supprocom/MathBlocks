using System.Globalization;
using System.Reflection;
using Supprocom.MathBlocks.Cuda;
using Xunit.Abstractions;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Pins what the span overload EvaluateCoreCLR(ReadOnlySpan{MathBlockValue}, Span{float}, MathBlockDomainOptions) does for
/// every result kind and under Double precision. The comparison with Evaluate over the whole catalogue is in
/// SpanOverloadUnitParityTests.
/// </summary>
/// <remarks>
/// How invalid is reported: a result that is invalid in Evaluate gives MathBlockEvaluation.IsValid false, Rows equal to the
/// invalid value's declared Type.Rows, and NonConvergedCount of the evaluation; no exception. The output span is then
/// unspecified: the span kernels (vector arithmetic, window and elementwise forms) have written the rows they computed
/// (some of them non-finite), the allocating fallback has not touched it. The caller must size the span for the rows of the
/// input even for an invalid result (a span kernel checks the length before it writes).
/// </remarks>
public sealed class MathBlockEvaluateIntoCatalogTests(ITestOutputHelper output)
{
    private const string RefusalMessage = "The operation does not return a vector or a Boolean vector.";
    private const int InvalidBufferLength = 4_096;

    private static readonly Type ContextType = typeof(MathBlockOperation).Assembly.GetType("Supprocom.MathBlocks.MathBlockDomainContext", throwOnError: true)!;

    private static readonly MethodInfo EvaluateWithContext = typeof(MathBlockOperation).GetMethod(
        "Evaluate",
        BindingFlags.Instance | BindingFlags.NonPublic,
        null,
        [typeof(IReadOnlyList<MathBlockValue>), ContextType],
        null)!;

    private static readonly PropertyInfo NonConvergedProperty = ContextType.GetProperty("NonConverged", BindingFlags.Instance | BindingFlags.NonPublic)!;

    // Every option field that exists, away from its default (the values are small so the operations stay fast and the
    // iteration budgets run out sooner, which exercises the non-converged count).
    // The precision stays Single here, because an operation that does not support Double is refused at the gate of both
    // routes; the Double option set below carries the same values with Double and is pinned by its own Fact.
    internal static readonly MathBlockDomainOptions NonDefault = CreateNonDefault(InternalPrecisionReflection.SinglePrecision);

    private static readonly MathBlockDomainOptions NonDefaultDouble = CreateNonDefault(InternalPrecisionReflection.DoublePrecision);

    private static MathBlockDomainOptions CreateNonDefault(object precision) =>
        InternalPrecisionReflection.SetPrecisionAndRoute(
            new MathBlockDomainOptions
            {
                MaximumExplicitSubsetSize = 3,
                MaximumStateCount = 7,
                MaximumGeneratedVectorLength = 5,
                MaximumSubmodularSetFunctionValues = 4,
                MaximumShapleyCoalitionValues = 4,
                MaximumChoquetPlayerCount = 3,
                MaximumMaximalMinorColumns = 3,
                MaximumTotallyNonnegativeSize = 3,
                MaximumMatrixSize = 3,
                MaximumIterationCount = 7,
                IncompleteBetaMaximumIterations = 2,
                IncompleteBetaTolerance = 0.25f,
                IncompleteBetaNonConvergence = MathBlockNonConvergencePolicy.Invalid,
                MatrixExponentialTaylorTerms = 2,
                CubeRootNewtonSteps = 1,
                JacobiRotationMultiplier = 1,
                JacobiNonConvergence = MathBlockNonConvergencePolicy.Invalid
            },
            precision,
            InternalPrecisionReflection.EmulatedRoute);

    /// <summary>Verifies the two non-default option sets, which the catalogue walk also runs, change every option field.</summary>
    [Fact]
    public void NonDefaultOptionSetsChangeEveryField()
    {
        foreach (var property in typeof(MathBlockDomainOptions).GetProperties(BindingFlags.Instance | BindingFlags.Public))
        {
            var defaultValue = property.GetValue(MathBlockDomainOptions.Default);
            Assert.True(
                !Equals(defaultValue, property.GetValue(NonDefault)) || !Equals(defaultValue, property.GetValue(NonDefaultDouble)),
                property.Name + " has its default value in both non-default option sets.");
            output.WriteLine("non-default option field: " + property.Name);
        }

        Assert.NotEqual(
            InternalPrecisionReflection.GetPrecision(MathBlockDomainOptions.Default),
            InternalPrecisionReflection.GetPrecision(NonDefaultDouble));
        Assert.NotEqual(
            InternalPrecisionReflection.GetDoubleRoute(MathBlockDomainOptions.Default),
            InternalPrecisionReflection.GetDoubleRoute(NonDefaultDouble));
        output.WriteLine("non-default option field: Precision");
        output.WriteLine("non-default option field: DoubleRoute");
    }

    /// <summary>
    /// Pins the span overload for every result kind: a vector is written as floats, a Boolean vector as 1 and 0 with its
    /// row count, and every other kind is refused with an InvalidOperationException and a fixed message.
    /// </summary>
    [Fact]
    public void ResultKindsOfTheSpanOverloadArePinned()
    {
        var firstOperation = new Dictionary<MathBlockValueKind, MathBlockOperation>();
        foreach (var operation in MathBlockCatalog.Standard.Operations)
        {
            var result = Expected(operation, operation.PerformanceCase.Inputs.ToArray(), MathBlockDomainOptions.Default).Value;
            if (result is { IsValid: true } valid)
                firstOperation.TryAdd(valid.Type.Kind, operation);
        }

        var failures = new List<string>();
        foreach (var kind in Enum.GetValues<MathBlockValueKind>())
        {
            if (!firstOperation.TryGetValue(kind, out var operation))
            {
                output.WriteLine($"{kind}: no registered operation returns this kind");
                continue;
            }

            var contract = MathBlockCudaDeviceModule.GetOperation(operation.Identity);
            var inputs = operation.PerformanceCase.Inputs.ToArray();
            var expected = Expected(operation, inputs, MathBlockDomainOptions.Default).Value!.Value;
            var buffer = new float[InvalidBufferLength];
            if (kind is MathBlockValueKind.Vector or MathBlockValueKind.BooleanVector)
            {
                var evaluation = contract.EvaluateCoreCLR(inputs, buffer, MathBlockDomainOptions.Default);
                var rows = kind == MathBlockValueKind.Vector ? expected.AsVector().Count : expected.AsBooleanVector().Count;
                output.WriteLine($"{kind} ({operation.Identity}): supported, {(kind == MathBlockValueKind.Vector ? "floats" : "1f and 0f")}, rows {evaluation.Rows}");
                if (!evaluation.IsValid || evaluation.Rows != rows)
                    failures.Add($"{kind}: {evaluation}, expected {rows} rows");
                continue;
            }

            var exception = Assert.Throws<InvalidOperationException>(
                () => contract.EvaluateCoreCLR(inputs, new float[InvalidBufferLength], MathBlockDomainOptions.Default));
            Assert.Equal(RefusalMessage, exception.Message);
            Assert.Throws<InvalidOperationException>(
                () => contract.EvaluateCoreCLR(inputs, Array.Empty<float>(), MathBlockDomainOptions.Default));
            output.WriteLine($"{kind} ({operation.Identity}): refused, InvalidOperationException \"{exception.Message}\" (MathBlockCudaOperationContract.CopyResult default branch)");
        }

        // A Boolean vector writes 1f and 0f, row for row.
        var greater = MathBlockCudaDeviceModule.GetOperation("vector.greater-than@1");
        var flags = new float[3];
        var flagEvaluation = greater.EvaluateCoreCLR(
            [MathBlockValue.Vector([1f, 2f, 3f]), MathBlockValue.Vector([2f, 2f, 2f])], flags, MathBlockDomainOptions.Default);
        Assert.Equal(3, flagEvaluation.Rows);
        Assert.Equal([0f, 0f, 1f], flags);
        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures));
    }

    /// <summary>
    /// Under Double precision (with every other option away from its default) the span overload gives the outcome of
    /// Evaluate on every registered operation: an operation without a Double implementation throws the same exception
    /// from both, so no span kernel (they are Single code) ever runs in Double.
    /// </summary>
    [Fact]
    public void DoublePrecisionOutcomeOfTheSpanOverloadEqualsEvaluate()
    {
        var failures = new List<string>();
        var threw = 0;
        foreach (var operation in MathBlockCatalog.Standard.Operations)
        {
            var contract = MathBlockCudaDeviceModule.GetOperation(operation.Identity);
            var inputs = operation.PerformanceCase.Inputs.ToArray();
            Exception? expectedError = null;
            try
            {
                _ = operation.Evaluate(inputs, NonDefaultDouble);
            }
            catch (Exception exception) when (exception is ArgumentException or InvalidOperationException or NotSupportedException)
            {
                expectedError = exception;
            }

            var actual = Actual(contract, inputs, NonDefaultDouble, new float[InvalidBufferLength]);
            if (expectedError is null)
            {
                if (actual.Error is not null)
                    failures.Add($"{operation.Identity}: Evaluate ran in Double, the span overload threw {actual.Error.GetType().Name}: {actual.Error.Message}");
                continue;
            }

            threw++;
            if (actual.Error is null)
                failures.Add($"{operation.Identity}: Evaluate threw {expectedError.GetType().Name}, the span overload returned {actual.Evaluation}");
            else if (actual.Error.GetType() != expectedError.GetType() || !string.Equals(actual.Error.Message, expectedError.Message, StringComparison.Ordinal))
                failures.Add($"{operation.Identity}: Evaluate threw {expectedError.GetType().Name}: {expectedError.Message}; the span overload threw {actual.Error.GetType().Name}: {actual.Error.Message}");
        }

        output.WriteLine(string.Create(CultureInfo.InvariantCulture, $"operations refused in Double by both routes: {threw}"));
        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures.Take(40)));
    }

    private static (MathBlockValue? Value, long NonConverged, Exception? Error) Expected(
        MathBlockOperation operation,
        MathBlockValue[] inputs,
        MathBlockDomainOptions options)
    {
        var context = Activator.CreateInstance(ContextType, BindingFlags.Instance | BindingFlags.NonPublic, null, [options, true], CultureInfo.InvariantCulture)!;
        try
        {
            var value = (MathBlockValue)EvaluateWithContext.Invoke(operation, [inputs, context])!;
            return (value, (long)NonConvergedProperty.GetValue(context)!, null);
        }
        catch (TargetInvocationException exception)
        {
            return (null, 0, exception.InnerException);
        }
    }

    // CA1031: every exception of the span overload is part of the outcome that is compared.
#pragma warning disable CA1031
    private static (MathBlockEvaluation? Evaluation, Exception? Error) Actual(
        MathBlockCudaOperationContract contract,
        MathBlockValue[] inputs,
        MathBlockDomainOptions options,
        float[] buffer)
    {
        try
        {
            return (contract.EvaluateCoreCLR(inputs, buffer, options), null);
        }
        catch (Exception exception)
        {
            return (null, exception);
        }
    }
#pragma warning restore CA1031
}
