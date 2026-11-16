using System.Globalization;
using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests.TwinProof;

/// <summary>
/// The speed proof of the CPU routes, one fact per source (the value form and its sibling together): per block, the span overload over 262,144 and 1,048,576 rows of every input
/// class, in nanoseconds per row; per row, the one-row params call, in nanoseconds per call. Each is the median of five repeats after a warm-up. The comparable 0.6.1-era operation is
/// the vector operation with the same arithmetic per block (vector.greater-than for minimum and maximum, which have no vector twin) and the scalar operation per row, each measured on
/// the same class in the same run. The tables go to cpu-block-&lt;source&gt;.tsv and cpu-row-&lt;source&gt;.tsv.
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

    private static void Measure(int index)
    {
        var identity = TwinIdentity.All[index];
        if (TwinRealData.Get() is null)
            Console.WriteLine(string.Create(CultureInfo.InvariantCulture, $"Real market class skipped: {TwinRealData.SkipReason}"));
        var block = new List<TwinCell>();
        MeasureBlock(identity, SmallSets.Value, block);
        MeasureBlock(identity, LargeSets.Value, block);
        TwinBar.Annotate(block);
        _ = TwinBar.Publish(string.Concat("cpu-block-", identity.ShortName, ".tsv"), block);
        var rows = new List<TwinCell>();
        MeasureRows(identity, LargeSets.Value, rows);
        TwinBar.Annotate(rows);
        _ = TwinBar.Publish(string.Concat("cpu-row-", identity.ShortName, ".tsv"), rows);
        var failures = new List<string>();
        failures.AddRange(TwinBar.CheckWorstClassWithinTwiceMedian(block));
        failures.AddRange(TwinBar.CheckWithinTwiceReference(block));
        failures.AddRange(TwinBar.CheckLinearInRows(block));
        failures.AddRange(TwinBar.CheckWorstClassWithinTwiceMedian(rows));
        failures.AddRange(TwinBar.CheckWithinTwiceReference(rows));
        TwinBar.Fail(identity.Source, failures);
    }

    // The span overload of the form and of the sibling, and of the vector operation, on every class of one size.
    private static void MeasureBlock(TwinIdentity identity, TwinSet[] sets, List<TwinCell> cells)
    {
        var form = MathBlockCudaDeviceModule.GetOperation(identity.FormIdentity);
        var sibling = MathBlockCudaDeviceModule.GetOperation(identity.SiblingIdentity);
        var reference = MathBlockCudaDeviceModule.GetOperation(identity.VectorReferenceIdentity);
        var options = MathBlockDomainOptions.Default;
        for (var setIndex = 0; setIndex < sets.Length; setIndex++)
        {
            var set = sets[setIndex];
            var count = set.First.Length;
            var left = MathBlockValue.Vector(set.First);
            var right = MathBlockValue.Vector(set.Second);
            var formInputs = TwinCpu.FormInputs(identity, left, right, TwinCpu.Fill);
            var siblingInputs = TwinCpu.SiblingInputs(identity, left, right);
            var output = new double[count];
            var referenceOutput = new double[count];
            var referenceNanoseconds = TwinTiming.NanosecondsPerRow(() => _ = reference.EvaluateCoreCLR(siblingInputs, referenceOutput, options), count);
            var formNanoseconds = TwinTiming.NanosecondsPerRow(() => _ = form.EvaluateCoreCLR(formInputs, output, options), count);
            var siblingNanoseconds = TwinTiming.NanosecondsPerRow(() => _ = sibling.EvaluateCoreCLR(siblingInputs, output, options), count);
            var label = string.Create(CultureInfo.InvariantCulture, $"rows={count}");
            cells.Add(new TwinCell(identity.FormIdentity, "cpu-block", set.Name, label, count, formNanoseconds, identity.VectorReferenceIdentity, referenceNanoseconds));
            cells.Add(new TwinCell(identity.SiblingIdentity, "cpu-block", set.Name, label, count, siblingNanoseconds, identity.VectorReferenceIdentity, referenceNanoseconds));
        }
    }

    // The one-row params call of the form and of the sibling, and of the scalar operation, over the first calls of every class.
    private static void MeasureRows(TwinIdentity identity, TwinSet[] sets, List<TwinCell> cells)
    {
        var form = MathBlockCudaDeviceModule.GetOperation(identity.FormIdentity);
        var sibling = MathBlockCudaDeviceModule.GetOperation(identity.SiblingIdentity);
        var scalar = MathBlockCatalog.Standard.Get(identity.Source, 1);
        for (var setIndex = 0; setIndex < sets.Length; setIndex++)
        {
            var set = sets[setIndex];
            var formCalls = new MathBlockValue[Calls][];
            var siblingCalls = new MathBlockValue[Calls][];
            var scalarCalls = new MathBlockValue[Calls][];
            for (var call = 0; call < Calls; call++)
            {
                var left = MathBlockValue.Vector([set.First[call]]);
                var right = MathBlockValue.Vector([set.Second[call]]);
                formCalls[call] = TwinCpu.FormInputs(identity, left, right, TwinCpu.Fill);
                siblingCalls[call] = TwinCpu.SiblingInputs(identity, left, right);
                scalarCalls[call] = TwinCpu.SiblingInputs(identity, MathBlockValue.Scalar(set.First[call]), MathBlockValue.Scalar(set.Second[call]));
            }

            var scalarNanoseconds = TwinTiming.NanosecondsPerRow(() => RunCalls(scalarCalls, inputs => scalar.Evaluate(inputs)), Calls);
            var formNanoseconds = TwinTiming.NanosecondsPerRow(() => RunCalls(formCalls, inputs => form.EvaluateCoreCLR(inputs)), Calls);
            var siblingNanoseconds = TwinTiming.NanosecondsPerRow(() => RunCalls(siblingCalls, inputs => sibling.EvaluateCoreCLR(inputs)), Calls);
            var label = string.Create(CultureInfo.InvariantCulture, $"calls={Calls}");
            cells.Add(new TwinCell(identity.FormIdentity, "cpu-row", set.Name, label, Calls, formNanoseconds, identity.ScalarIdentity, scalarNanoseconds));
            cells.Add(new TwinCell(identity.SiblingIdentity, "cpu-row", set.Name, label, Calls, siblingNanoseconds, identity.ScalarIdentity, scalarNanoseconds));
        }
    }

    private static void RunCalls(MathBlockValue[][] calls, Func<MathBlockValue[], MathBlockValue> evaluate)
    {
        for (var call = 0; call < calls.Length; call++)
            _ = evaluate(calls[call]);
    }
}
