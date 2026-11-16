using System.Globalization;
using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests.TwinProof;

/// <summary>
/// The speed proof of the CPU routes, one fact per source (the value form and its sibling together), in the call shape of PatternResearcher's GenericCandidateBlockEvaluator, which serves
/// per block and per row alike: inputs are fresh vectors (a copy of each operand's rows) plus the trailing fill scalar, and a twin is one call of the span overload with row validity and
/// one MathBlockDomainOptions, writing the value form's rows and the sibling's validity together. Per block that is 262,144 and 1,048,576 rows of every input class, in nanoseconds per
/// row; per row it is the same call with one-row vectors, in nanoseconds per call. The comparable 0.6.1-era operation is the vector operation with the same arithmetic (vector.greater-than
/// for minimum and maximum, which have no vector twin) through the span overload without row validity on the same inputs, measured on the same class in the same run. The value form and
/// the sibling are one call, so both identities carry the same time. PatternResearcher replaces every non-finite operand row with 0 and marks it invalid itself before it calls MathBlocks,
/// so the twins never see a non-finite value on the CPU: the table has no non-finite class on the CPU routes, and that is not a gap for that route; the device table and the row-reference
/// safety tests cover non-finite arguments. Only the contract call is timed: the vector inputs, the fill scalar, the options and the output arrays are built once per class, outside the timer. Each time is the median of five repeats after a warm-up. The tables go to cpu-block-&lt;source&gt;.tsv and cpu-row-&lt;source&gt;.tsv.
/// </summary>
public sealed class TwinCpuTimingTests
{
    private const int LargeRows = 1_048_576;
    private const int SmallRows = 262_144;
    private const int Calls = 5_000;

    private static readonly Lazy<TwinSet[]> LargeSets = new(() => TwinSets.ForRows(LargeRows, includeReal: true, nonFinite: false));
    private static readonly Lazy<TwinSet[]> SmallSets = new(() => TwinSets.ForRows(SmallRows, includeReal: true, nonFinite: false));

    /// <summary>Times scalar.absolute through both CPU routes and checks bars (i), (iii) and (iv).</summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void AbsoluteIsConsistentlyFastOnTheCpuRoutes() => Measure(0);

    /// <summary>Times scalar.add through both CPU routes and checks bars (i), (iii) and (iv).</summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void AddIsConsistentlyFastOnTheCpuRoutes() => Measure(1);

    /// <summary>Times scalar.subtract through both CPU routes and checks bars (i), (iii) and (iv).</summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void SubtractIsConsistentlyFastOnTheCpuRoutes() => Measure(2);

    /// <summary>Times scalar.divide through both CPU routes and checks bars (i), (iii) and (iv).</summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void DivideIsConsistentlyFastOnTheCpuRoutes() => Measure(3);

    /// <summary>Times scalar.natural-logarithm through both CPU routes and checks bars (i), (iii) and (iv).</summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void NaturalLogarithmIsConsistentlyFastOnTheCpuRoutes() => Measure(4);

    /// <summary>Times scalar.square through both CPU routes and checks bars (i), (iii) and (iv).</summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void SquareIsConsistentlyFastOnTheCpuRoutes() => Measure(5);

    /// <summary>Times scalar.square-root through both CPU routes and checks bars (i), (iii) and (iv).</summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void SquareRootIsConsistentlyFastOnTheCpuRoutes() => Measure(6);

    /// <summary>Times scalar.multiply through both CPU routes and checks bars (i), (iii) and (iv).</summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void MultiplyIsConsistentlyFastOnTheCpuRoutes() => Measure(7);

    /// <summary>Times scalar.minimum (the sibling, with its value form) through both CPU routes and checks bars (i), (iii) and (iv).</summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void MinimumIsConsistentlyFastOnTheCpuRoutes() => Measure(8);

    /// <summary>Times scalar.maximum (the sibling, with its value form) through both CPU routes and checks bars (i), (iii) and (iv).</summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void MaximumIsConsistentlyFastOnTheCpuRoutes() => Measure(9);

    private const string Note = "# The twins and the 0.6.1-era comparators are timed in PatternResearcher's call shape (vector inputs plus the fill scalar; span overload, with row validity for the twins; only the call is timed). PatternResearcher replaces non-finite operand rows by 0 and marks them invalid before calling, so no non-finite class exists on the CPU routes.\n";

    private static void Measure(int index)
    {
        var identity = TwinIdentity.All[index];
        if (TwinRealData.Get() is null)
            Console.WriteLine(string.Create(CultureInfo.InvariantCulture, $"Real market class skipped: {TwinRealData.SkipReason}"));
        var block = new List<TwinCell>();
        MeasureBlock(identity, SmallSets.Value, block);
        MeasureBlock(identity, LargeSets.Value, block);
        TwinBar.Annotate(block);
        _ = TwinBar.Publish(string.Concat("cpu-block-", identity.ShortName, ".tsv"), block, Note);
        var rows = new List<TwinCell>();
        MeasureRows(identity, LargeSets.Value, rows);
        TwinBar.Annotate(rows);
        _ = TwinBar.Publish(string.Concat("cpu-row-", identity.ShortName, ".tsv"), rows, Note);
        var failures = new List<string>();
        failures.AddRange(TwinBar.CheckWorstClassWithinTwiceMedian(block));
        failures.AddRange(TwinBar.CheckWithinTwiceReference(block));
        failures.AddRange(TwinBar.CheckLinearInRows(block));
        failures.AddRange(TwinBar.CheckWorstClassWithinTwiceMedian(rows));
        failures.AddRange(TwinBar.CheckWithinTwiceReference(rows));
        TwinBar.Fail(identity.Source, failures);
    }

    // The inputs of a call as PatternResearcher builds them: fresh vectors from the operand rows and, for the twin, the trailing fill scalar. They are built once, outside the timer.
    private static (MathBlockValue[] Twin, MathBlockValue[] Reference) BuildInputs(TwinIdentity identity, double[] first, double[] second, int offset, int count)
    {
        var left = MathBlockValue.Vector(first.AsSpan(offset, count).ToArray());
        var right = identity.Arity == 2 ? MathBlockValue.Vector(second.AsSpan(offset, count).ToArray()) : left;
        return (TwinCpu.FormInputs(identity, left, right, TwinCpu.Fill), TwinCpu.SiblingInputs(identity, left, right));
    }

    // Per block: the whole class in one call of each. Only the contract call is inside the timer; the inputs, the options and the output arrays are built once.
    private static void MeasureBlock(TwinIdentity identity, TwinSet[] sets, List<TwinCell> cells)
    {
        var form = MathBlockCudaDeviceModule.GetOperation(identity.FormIdentity);
        var reference = MathBlockCudaDeviceModule.GetOperation(identity.VectorReferenceIdentity);
        var options = new MathBlockDomainOptions();
        for (var setIndex = 0; setIndex < sets.Length; setIndex++)
        {
            var set = sets[setIndex];
            var count = set.First.Length;
            var (twinInputs, referenceInputs) = BuildInputs(identity, set.First, set.Second, 0, count);
            var output = new double[count];
            var rowValid = new bool[count];
            var referenceNanoseconds = TwinTiming.NanosecondsPerRow(() => _ = reference.EvaluateCoreCLR(referenceInputs, output, options), count);
            var twinNanoseconds = TwinTiming.NanosecondsPerRow(() => _ = form.EvaluateCoreCLR(twinInputs, output, rowValid, options), count);
            var label = string.Create(CultureInfo.InvariantCulture, $"rows={count}");
            cells.Add(new TwinCell(identity.FormIdentity, "cpu-block", set.Name, label, count, twinNanoseconds, identity.VectorReferenceIdentity, referenceNanoseconds));
            cells.Add(new TwinCell(identity.SiblingIdentity, "cpu-block", set.Name, label, count, twinNanoseconds, identity.VectorReferenceIdentity, referenceNanoseconds));
        }
    }

    // Per row: the same call with rows = 1 over the first calls of every class, with the one-row inputs of every call built once, outside the timer.
    private static void MeasureRows(TwinIdentity identity, TwinSet[] sets, List<TwinCell> cells)
    {
        var form = MathBlockCudaDeviceModule.GetOperation(identity.FormIdentity);
        var reference = MathBlockCudaDeviceModule.GetOperation(identity.VectorReferenceIdentity);
        var options = new MathBlockDomainOptions();
        var output = new double[1];
        var rowValid = new bool[1];
        for (var setIndex = 0; setIndex < sets.Length; setIndex++)
        {
            var set = sets[setIndex];
            var twinCalls = new MathBlockValue[Calls][];
            var referenceCalls = new MathBlockValue[Calls][];
            for (var call = 0; call < Calls; call++)
                (twinCalls[call], referenceCalls[call]) = BuildInputs(identity, set.First, set.Second, call, 1);
            var referenceNanoseconds = TwinTiming.NanosecondsPerRow(() => RunReference(reference, referenceCalls, output, options), Calls);
            var twinNanoseconds = TwinTiming.NanosecondsPerRow(() => RunTwin(form, twinCalls, output, rowValid, options), Calls);
            var label = string.Create(CultureInfo.InvariantCulture, $"calls={Calls}");
            cells.Add(new TwinCell(identity.FormIdentity, "cpu-row", set.Name, label, Calls, twinNanoseconds, identity.VectorReferenceIdentity, referenceNanoseconds));
            cells.Add(new TwinCell(identity.SiblingIdentity, "cpu-row", set.Name, label, Calls, twinNanoseconds, identity.VectorReferenceIdentity, referenceNanoseconds));
        }
    }

    private static void RunTwin(MathBlockCudaOperationContract form, MathBlockValue[][] calls, double[] output, bool[] rowValid, MathBlockDomainOptions options)
    {
        for (var index = 0; index < calls.Length; index++)
            _ = form.EvaluateCoreCLR(calls[index], output, rowValid, options);
    }

    private static void RunReference(MathBlockCudaOperationContract reference, MathBlockValue[][] calls, double[] output, MathBlockDomainOptions options)
    {
        for (var index = 0; index < calls.Length; index++)
            _ = reference.EvaluateCoreCLR(calls[index], output, options);
    }
}
