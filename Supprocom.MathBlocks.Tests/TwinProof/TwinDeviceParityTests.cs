using System.Globalization;
using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests.TwinProof;

/// <summary>
/// The device safety proof of the 18 identities. The module's own dispatch, run with the opcode of each contract on the module's compiled source, must give the value bits and the
/// validity of every row of the oracle (and so of the CPU routes) over the input-class matrix including NaN and infinities, which a vector cannot hold and which reach the device
/// directly; a non-finite row is invalid with the fill, which is 0.0 in the classes that hold them. The worker's planned route must give the CPU span route's rows, and the dispatch
/// must not move under any domain option set.
/// </summary>
public sealed class TwinDeviceParityTests
{
    private const int Rows = 8192;
    private const int MaximumFailures = 20;

    /// <summary>
    /// Verifies the module dispatch against the oracle and against the CPU span route for every identity pair, argument mix and class, with the scalar family's per-row dispatch
    /// as a second reference.
    /// </summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void TheModuleDispatchMatchesTheOracleAndTheCpuOverTheClassMatrix()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var sets = TwinSets.ForRows(Rows, includeReal: true, nonFinite: true);
        using var rig = new TwinDeviceRig(Rows, null);
        var failures = new List<string>();
        CompareAll(rig, sets, failures);
        TwinBar.Fail("Module dispatch", failures);
    }

    /// <summary>Verifies the dispatch is the same under the smallest and the largest domain option sets, compiled into the device source, as under the defaults.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void TheModuleDispatchIsUnchangedUnderTheDomainOptionSets()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var sets = TwinSets.ForRows(Rows, includeReal: false, nonFinite: true);
        MathBlockDomainOptions[] variants = [TwinOptions.Smallest(), TwinOptions.Largest()];
        var failures = new List<string>();
        for (var variantIndex = 0; variantIndex < variants.Length; variantIndex++)
        {
            using var rig = new TwinDeviceRig(Rows, variants[variantIndex]);
            CompareAll(rig, [sets[0], sets[6], sets[8]], failures);
        }

        TwinBar.Fail("Module dispatch under domain options", failures);
    }

    /// <summary>Verifies the worker's planned route (the compiled elementwise form and sibling, as the existing elementwise device tests run it) gives the CPU row-validity route's rows on every class a vector can hold.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void TheWorkerRouteMatchesTheCpuRows()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var sets = TwinSets.ForRows(Rows, includeReal: true, nonFinite: false);
        var worker = new MathBlocksCUDAWorker();
        var failures = new List<string>();
        for (var identityIndex = 0; identityIndex < TwinIdentity.All.Length; identityIndex++)
        {
            var identity = TwinIdentity.All[identityIndex];
            var shapes = TwinArgument.Shapes(identity.Arity);
            for (var shapeIndex = 0; shapeIndex < shapes.Length; shapeIndex++)
                CompareWorker(worker, identity, shapes[shapeIndex], sets, failures);
        }

        TwinBar.Fail("Worker route", failures);
    }

    private static void CompareAll(TwinDeviceRig rig, TwinSet[] sets, List<string> failures)
    {
        for (var identityIndex = 0; identityIndex < TwinIdentity.All.Length; identityIndex++)
        {
            var identity = TwinIdentity.All[identityIndex];
            var shapes = TwinArgument.Shapes(identity.Arity);
            for (var setIndex = 0; setIndex < sets.Length && failures.Count < MaximumFailures; setIndex++)
            {
                var set = sets[setIndex];
                rig.Upload(set.First, set.Second);
                for (var shapeIndex = 0; shapeIndex < shapes.Length; shapeIndex++)
                    CompareShape(rig, identity, shapes[shapeIndex], set, failures);
                var expected = Expected(identity, new TwinArgument(set.First, 0d), new TwinArgument(set.Second, 0d), 0d);
                CompareRows(identity.Source + " class " + set.Name + " scalar-family dispatch", expected, rig.RunReference(identity), failures);
            }
        }
    }

    private static void CompareShape(TwinDeviceRig rig, TwinIdentity identity, TwinShape shape, TwinSet set, List<string> failures)
    {
        var (first, second) = TwinArgument.Make(shape, set);
        var fill = string.Equals(set.Name, "Invalid", StringComparison.Ordinal) || string.Equals(set.Name, "Mixed", StringComparison.Ordinal) ? 0d : TwinCpu.Fill;
        var expected = Expected(identity, first, second, fill);
        var actual = rig.Run(identity, shape, first.Constant, second.Constant, fill);
        var label = string.Concat(identity.Source, " ", shape.ToString(), " class ", set.Name, " module dispatch");
        CompareRows(label, expected, actual, failures);
        if (fill == 0d)
            AssertInvalidRowsAreZero(label, actual, failures);
        CompareCpu(label, identity, first, second, set.First.Length, fill, actual, failures);
    }

    // Where every argument of the row is finite, the CPU span route must give the device's row: the same bits and validity.
    private static void CompareCpu(string label, TwinIdentity identity, TwinArgument first, TwinArgument second, int count, double fill, TwinRows device, List<string> failures)
    {
        var cpu = TwinCpu.Run("span+rowValid", identity, Sanitized(first), Sanitized(second), count, fill, MathBlockDomainOptions.Default);
        for (var row = 0; row < count && failures.Count < MaximumFailures; row++)
        {
            var finite = double.IsFinite(first.At(row)) && (identity.Arity == 1 || double.IsFinite(second.At(row)));
            if (finite && (cpu.Valid[row] != device.Valid[row] || BitConverter.DoubleToInt64Bits(cpu.Values[row]) != BitConverter.DoubleToInt64Bits(device.Values[row])))
                failures.Add(string.Create(CultureInfo.InvariantCulture, $"{label} row {row}: CPU {cpu.Values[row]:R}/{cpu.Valid[row]}, device {device.Values[row]:R}/{device.Valid[row]}"));
        }
    }

    // The argument with each NaN and infinity replaced by zero, so a vector can hold it; those rows are not compared.
    private static TwinArgument Sanitized(TwinArgument argument)
    {
        if (argument.Vector is null)
            return argument;
        var copy = new double[argument.Vector.Length];
        for (var row = 0; row < copy.Length; row++)
            copy[row] = double.IsFinite(argument.Vector[row]) ? argument.Vector[row] : 0d;
        return new TwinArgument(copy, 0d);
    }

    private static TwinRows Expected(TwinIdentity identity, TwinArgument first, TwinArgument second, double fill)
    {
        var count = first.Vector?.Length ?? second.Vector!.Length;
        var values = new double[count];
        var valid = new bool[count];
        for (var row = 0; row < count; row++)
        {
            valid[row] = TwinOracle.Expected(identity, first.At(row), second.At(row), out var value);
            values[row] = valid[row] ? value : fill;
        }

        return new TwinRows(values, valid);
    }

    private static void CompareRows(string label, TwinRows expected, TwinRows actual, List<string> failures)
    {
        for (var row = 0; row < expected.Values.Length && failures.Count < MaximumFailures; row++)
        {
            if (actual.Valid[row] != expected.Valid[row] || BitConverter.DoubleToInt64Bits(actual.Values[row]) != BitConverter.DoubleToInt64Bits(expected.Values[row]))
                failures.Add(string.Create(CultureInfo.InvariantCulture, $"{label} row {row}: expected {expected.Values[row]:R}/{expected.Valid[row]}, actual {actual.Values[row]:R}/{actual.Valid[row]}"));
        }
    }

    private static void AssertInvalidRowsAreZero(string label, TwinRows actual, List<string> failures)
    {
        for (var row = 0; row < actual.Values.Length && failures.Count < MaximumFailures; row++)
        {
            if (!actual.Valid[row] && BitConverter.DoubleToInt64Bits(actual.Values[row]) != 0L)
                failures.Add(string.Create(CultureInfo.InvariantCulture, $"{label} row {row}: an invalid row holds {actual.Values[row]:R}, not 0.0"));
        }
    }

    private static void CompareWorker(MathBlocksCUDAWorker worker, TwinIdentity identity, TwinShape shape, TwinSet[] sets, List<string> failures)
    {
        var (prototypeFirst, prototypeSecond) = TwinArgument.Make(shape, sets[0]);
        var formPrototype = TwinCpu.FormInputs(identity, prototypeFirst.ToValue(), prototypeSecond.ToValue(), TwinCpu.Fill);
        var siblingPrototype = TwinCpu.SiblingInputs(identity, prototypeFirst.ToValue(), prototypeSecond.ToValue());
        var form = MathBlockCatalog.Standard.Get(identity.FormIdentity[..^2], 1);
        var sibling = MathBlockCatalog.Standard.Get(identity.SiblingIdentity[..^2], 1);
        using var formProgram = worker.Compile(TwinPrograms.Build(form, formPrototype), TwinPrograms.Named(formPrototype));
        using var siblingProgram = worker.Compile(TwinPrograms.Build(sibling, siblingPrototype), TwinPrograms.Named(siblingPrototype));
        for (var setIndex = 0; setIndex < sets.Length && failures.Count < MaximumFailures; setIndex++)
        {
            var (first, second) = TwinArgument.Make(shape, sets[setIndex]);
            var cpu = TwinCpu.Run("span+rowValid", identity, first, second, Rows, TwinCpu.Fill, MathBlockDomainOptions.Default);
            formProgram.UploadInputs(TwinPrograms.Named(TwinCpu.FormInputs(identity, first.ToValue(), second.ToValue(), TwinCpu.Fill)));
            formProgram.ExecuteResident();
            siblingProgram.UploadInputs(TwinPrograms.Named(TwinCpu.SiblingInputs(identity, first.ToValue(), second.ToValue())));
            siblingProgram.ExecuteResident();
            var values = formProgram.ReadOutputs()["result"].AsVector().ToArray();
            var valid = siblingProgram.ReadOutputs()["result"].AsBooleanVector().ToArray();
            var label = string.Concat(identity.Source, " ", shape.ToString(), " class ", sets[setIndex].Name, " worker route");
            CompareRows(label, cpu, new TwinRows(values, valid), failures);
        }
    }
}
