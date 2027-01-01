using System.Reflection;
using System.Runtime.CompilerServices;
using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Pins what one evaluation on a short list allocates: the types array that the type rule reads, what the rule itself
/// allocates, the result, and what the operation's work takes. Memory is counted for the calling thread, so no clock matters.
/// </summary>
public sealed class MathBlockShortCallTests
{
    private const int LongListLength = 100_000;
    private const BindingFlags Internal = BindingFlags.Instance | BindingFlags.Static | BindingFlags.NonPublic;

    private static readonly Func<MathBlockOperation, IReadOnlyList<MathBlockValue>, MathBlockType, MathBlockValue> EvaluateResolved =
        typeof(MathBlockOperation)
            .GetMethod("EvaluateResolvedValid", Internal, [typeof(IReadOnlyList<MathBlockValue>), typeof(MathBlockType)])!
            .CreateDelegate<Func<MathBlockOperation, IReadOnlyList<MathBlockValue>, MathBlockType, MathBlockValue>>();

    private static readonly Func<MathBlockOperation, MathBlockType[], MathBlockType> ResolveRule =
        typeof(MathBlockOperation)
            .GetMethod("ResolveEvaluationType", Internal)!
            .CreateDelegate<Func<MathBlockOperation, MathBlockType[], MathBlockType>>();

    private static readonly MethodInfo FindKernel = typeof(MathBlockOperation).Assembly
        .GetType("Supprocom.MathBlocks.MathBlockSpanKernels", throwOnError: true)!
        .GetMethod("Find", Internal)!;

    // What is measured is stored here, so the runtime cannot drop the allocation.
    private static MathBlockValue keptValue;
    private static object? keptArray;

    /// <summary>
    /// Verifies, for every operation outside the window and elementwise forms, that a call adds one types array to the
    /// evaluation, and that an operation with a span kernel allocates nothing beyond its result and the kernel's own work.
    /// </summary>
    [Fact]
    public void ShortCallAllocatesTheTypesTheResultAndTheWork()
    {
        var failures = new List<string>();
        foreach (var operation in MathBlockCatalog.Standard.Operations)
        {
            if (operation.Identifier.StartsWith("window", StringComparison.Ordinal) ||
                operation.Identifier.StartsWith("elementwise", StringComparison.Ordinal))
            {
                continue;
            }

            MathBlockValue[] inputs = [.. operation.RegressionCases[0].Inputs];
            var types = inputs.Select(input => input.Type).ToArray();
            var outputType = operation.ResolveOutputType(types);
            var call = Allocated(() => keptValue = operation.Evaluate(inputs));
            var evaluation = Allocated(() => keptValue = EvaluateResolved(operation, inputs, outputType));
            var typeArray = Allocated(() => keptArray = new MathBlockType[operation.Arity]);
            var rule = Allocated(() => ResolveRule(operation, types));
            if (call > typeArray + rule + evaluation)
                failures.Add($"{operation.Identity}: a call takes {call} bytes, more than {typeArray} + {rule} + {evaluation}.");

            // Scalar operations work on their values alone.
            var name = operation.Identifier;
            if ((name.StartsWith("scalar.", StringComparison.Ordinal) || name.StartsWith("boolean.", StringComparison.Ordinal) ||
                 name.StartsWith("complex.", StringComparison.Ordinal)) && evaluation != 0)
            {
                failures.Add($"{operation.Identity}: the evaluation of scalars takes {evaluation} bytes.");
            }

            if (FindKernel.Invoke(null, [operation.Identity]) is null || !keptValue.IsValid ||
                outputType.Kind is not (MathBlockValueKind.Vector or MathBlockValueKind.BooleanVector))
            {
                continue;
            }

            var contract = MathBlockCudaDeviceModule.GetOperation(operation.Identity);
            var result = ResultBytes(keptValue, out var rows);
            var output = new float[rows];
            var work = Allocated(() => contract.EvaluateCoreCLR(inputs, output, MathBlockDomainOptions.Default));
            if (evaluation > result + work)
                failures.Add($"{operation.Identity}: the evaluation takes {evaluation} bytes, more than {result} + {work}.");
        }

        Assert.NotNull(keptArray);
        Assert.True(failures.Count == 0, string.Join(Environment.NewLine, failures));
    }

    /// <summary>Verifies that the thread's context holds no numeric result alive after a call.</summary>
    [Fact]
    public void NumericResultIsNotKept() =>
        AssertCollected(EvaluateAndDrop("vector.add@1", [LongList(), LongList()]));

    /// <summary>Verifies that the thread's context holds no flag result alive after a call.</summary>
    [Fact]
    public void FlagResultIsNotKept() =>
        AssertCollected(EvaluateAndDrop("vector.greater-than@1", [LongList(), LongList()]));

    /// <summary>
    /// Verifies that the thread's context holds the options of a call no longer than the call, when the kernel refuses the
    /// inputs and when it throws.
    /// </summary>
    /// <param name="count">A count above the options' limit, which is refused, or a negative one, which throws.</param>
    [Theory]
    [InlineData(5f)]
    [InlineData(-1f)]
    public void OptionsOfAFailedCallAreNotKept(float count) => AssertCollected(FailAndDrop(count));

    private static MathBlockValue LongList() => MathBlockValue.Vector(Enumerable.Repeat(1f, LongListLength));

    // Not inlined, so no local of the caller keeps the result alive.
    [MethodImpl(MethodImplOptions.NoInlining)]
    private static WeakReference EvaluateAndDrop(string identity, MathBlockValue[] inputs)
    {
        var result = Operation(identity).Evaluate(inputs);
        Assert.True(result.IsValid);
        object collection = result.Type.Kind == MathBlockValueKind.BooleanVector ? result.AsBooleanVector() : result.AsVector();
        return new WeakReference(collection.GetType().GetField("values", Internal)!.GetValue(collection));
    }

    [MethodImpl(MethodImplOptions.NoInlining)]
    private static WeakReference FailAndDrop(float count)
    {
        var options = new MathBlockDomainOptions { MaximumGeneratedVectorLength = 1 };
        var result = Operation("vector.repeat@1").Evaluate([MathBlockValue.Scalar(1f), MathBlockValue.Scalar(count)], options);
        Assert.False(result.IsValid);
        return new WeakReference(options);
    }

    private static void AssertCollected(WeakReference reference)
    {
        GC.Collect();
        GC.WaitForPendingFinalizers();
        GC.Collect();
        Assert.False(reference.IsAlive);
    }

    private static MathBlockOperation Operation(string identity) =>
        MathBlockCatalog.Standard.Operations.Single(operation => string.Equals(operation.Identity, identity, StringComparison.Ordinal));

    // The bytes of a vector result: its array and the value's collection object.
    private static long ResultBytes(MathBlockValue value, out int rows)
    {
        var flags = value.Type.Kind == MathBlockValueKind.BooleanVector;
        var count = flags ? value.AsBooleanVector().Count : value.AsVector().Count;
        rows = count;
        var numbers = new float[count];
        var collection = Allocated(() => keptValue = MathBlockValue.VectorOwned(numbers, default));
        var array = flags ? Allocated(() => keptArray = new bool[count]) : Allocated(() => keptArray = new float[count]);
        return collection + array;
    }

    // The bytes of one run, after the runs that fill the caches.
    private static long Allocated(Action action)
    {
        action();
        action();
        var before = GC.GetAllocatedBytesForCurrentThread();
        action();
        return GC.GetAllocatedBytesForCurrentThread() - before;
    }
}
