using System.Globalization;
using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests.TwinProof;

/// <summary>
/// The CoreCLR safety proof of the 18 identities on 0.7.0-local.4, in the normal suite. Every route of PatternResearcher's complete-source evaluation (the five public
/// EvaluateCoreCLR overloads of the contract, per block, and the one-row call, per row) must give the oracle's value bits and validity on every row of the input-class matrix
/// and of the real market columns; non-finite arguments give an invalid row with the value zero; the output has the input's length; the label is Pointwise and a row never
/// reads another row; and no domain option changes any of them.
/// </summary>
public sealed class TwinSafetyTests
{
    private const int Rows = 1500;
    private const int MaximumFailures = 20;

    private static readonly double[] Probes =
    [
        0d, -0d, 1d, -1d, 0.5d, -2.5d, 3d, 400d, 1e200d, 1e308d, -1e308d, double.MaxValue, -double.MaxValue, double.Epsilon, -double.Epsilon,
        double.NaN, double.PositiveInfinity, double.NegativeInfinity
    ];

    /// <summary>
    /// Verifies the five overloads per block and the one-row call per row give the oracle's bits and validity for every identity pair, argument mix and input class (Typical, Counts,
    /// Extreme, NearOverflow, Subnormal, SubnormalResult, Invalid-class, DomainEdge, Mixed and the real columns), and so agree with each other bit for bit.
    /// </summary>
    [Fact]
    public void EveryCpuRouteGivesTheOraclesBitsAndValidityOverTheClassMatrix()
    {
        var sets = TwinSets.ForRows(Rows, includeReal: true, nonFinite: false);
        ReportRealSkip();
        var failures = new List<string>();
        for (var identityIndex = 0; identityIndex < TwinIdentity.All.Length; identityIndex++)
        {
            var identity = TwinIdentity.All[identityIndex];
            var shapes = TwinArgument.Shapes(identity.Arity);
            for (var shapeIndex = 0; shapeIndex < shapes.Length; shapeIndex++)
            {
                for (var setIndex = 0; setIndex < sets.Length; setIndex++)
                    CheckRoutes(identity, shapes[shapeIndex], sets[setIndex], failures);
            }
        }

        TwinBar.Fail("CPU routes against the oracle", failures);
    }

    /// <summary>
    /// Verifies a row with a NaN or an infinite argument is invalid with the value zero, and every other probe row is the oracle's, through the row reference that
    /// PatternResearcher's per-row evaluation uses, over every pair of 18 probes.
    /// </summary>
    [Fact]
    public void NonFiniteArgumentsGiveAnInvalidRowWithTheValueZero()
    {
        var failures = new List<string>();
        for (var identityIndex = 0; identityIndex < TwinIdentity.All.Length; identityIndex++)
        {
            var identity = TwinIdentity.All[identityIndex];
            var pairs = identity.Arity == 1 ? 1 : Probes.Length;
            for (var first = 0; first < Probes.Length; first++)
            {
                for (var second = 0; second < pairs; second++)
                    CheckProbe(identity, Probes[first], identity.Arity == 1 ? 0d : Probes[second], failures);
            }
        }

        TwinBar.Fail("Row reference with non-finite arguments", failures);
    }

    /// <summary>Verifies the label of every identity (the 18, and the two value forms that ride along) is Pointwise, and the output has the input's length for every argument mix.</summary>
    [Fact]
    public void TheLabelIsPointwiseAndTheOutputHasTheInputLength()
    {
        var failures = new List<string>();
        int[] lengths = [1, 2, 7, 300];
        for (var identityIndex = 0; identityIndex < TwinIdentity.All.Length; identityIndex++)
        {
            var identity = TwinIdentity.All[identityIndex];
            foreach (var name in new[] { identity.FormIdentity, identity.SiblingIdentity })
            {
                if (MathBlockCatalog.Standard.Get(name[..^2], 1).Causality.Kind != MathBlockCausality.Pointwise)
                    failures.Add(name + " is not labelled Pointwise.");
            }

            var shapes = TwinArgument.Shapes(identity.Arity);
            for (var shapeIndex = 0; shapeIndex < shapes.Length; shapeIndex++)
            {
                for (var lengthIndex = 0; lengthIndex < lengths.Length; lengthIndex++)
                    CheckLength(identity, shapes[shapeIndex], lengths[lengthIndex], failures);
            }
        }

        TwinBar.Fail("Label and output length", failures);
    }

    /// <summary>Verifies series of different lengths are refused by every allocating overload, as an invalid value or by the type rule, for every binary identity.</summary>
    [Fact]
    public void ALengthMismatchIsRefused()
    {
        var failures = new List<string>();
        for (var identityIndex = 0; identityIndex < TwinIdentity.All.Length; identityIndex++)
        {
            var identity = TwinIdentity.All[identityIndex];
            if (identity.Arity != 2)
                continue;
            var left = MathBlockValue.Vector([1d, 2d, 3d, 4d, 5d]);
            var right = MathBlockValue.Vector([1d, 2d, 3d, 4d, 5d, 6d]);
            var form = MathBlockCudaDeviceModule.GetOperation(identity.FormIdentity);
            var sibling = MathBlockCudaDeviceModule.GetOperation(identity.SiblingIdentity);
            var formInputs = TwinCpu.FormInputs(identity, left, right, TwinCpu.Fill);
            var siblingInputs = TwinCpu.SiblingInputs(identity, left, right);
            if (!Refused(() => form.EvaluateCoreCLR(formInputs).IsValid) || !Refused(() => sibling.EvaluateCoreCLR(siblingInputs).IsValid))
                failures.Add(identity.Source + ": the params overload accepted series of different lengths.");
            if (!Refused(() => form.EvaluateCoreCLR(formInputs, MathBlockDomainOptions.Default).IsValid) || !Refused(() => sibling.EvaluateCoreCLR(siblingInputs, MathBlockDomainOptions.Default).IsValid))
                failures.Add(identity.Source + ": the list overload accepted series of different lengths.");
            var output = new double[6];
            if (!Refused(() => form.EvaluateCoreCLR(formInputs, output, MathBlockDomainOptions.Default).IsValid) || !Refused(() => sibling.EvaluateCoreCLR(siblingInputs, output, MathBlockDomainOptions.Default).IsValid))
                failures.Add(identity.Source + ": the span overload accepted series of different lengths.");
        }

        TwinBar.Fail("Length mismatch", failures);
    }

    /// <summary>Verifies empty inputs give the same outcome (valid with no rows, or invalid) on every overload, for every identity pair.</summary>
    [Fact]
    public void EmptyInputsGiveOneOutcomeOnEveryOverload()
    {
        var failures = new List<string>();
        var empty = MathBlockValue.Vector(Array.Empty<double>());
        for (var identityIndex = 0; identityIndex < TwinIdentity.All.Length; identityIndex++)
        {
            var identity = TwinIdentity.All[identityIndex];
            var form = MathBlockCudaDeviceModule.GetOperation(identity.FormIdentity);
            var formInputs = TwinCpu.FormInputs(identity, empty, empty, TwinCpu.Fill);
            var siblingInputs = TwinCpu.SiblingInputs(identity, empty, empty);
            var allocating = form.EvaluateCoreCLR(formInputs);
            var rows = allocating.IsValid ? allocating.AsVector().Count : -1;
            var viaList = form.EvaluateCoreCLR(formInputs, MathBlockDomainOptions.Default);
            var viaSpan = form.EvaluateCoreCLR(formInputs, new double[1], MathBlockDomainOptions.Default);
            var viaRows = form.EvaluateCoreCLR(formInputs, new double[1], new bool[1], MathBlockDomainOptions.Default);
            var sibling = MathBlockCudaDeviceModule.GetOperation(identity.SiblingIdentity).EvaluateCoreCLR(siblingInputs);
            var siblingRows = sibling.IsValid ? sibling.AsBooleanVector().Count : -1;
            if (viaList.IsValid != allocating.IsValid || viaSpan.IsValid != allocating.IsValid || viaRows.IsValid != allocating.IsValid || sibling.IsValid != allocating.IsValid ||
                siblingRows != rows || (allocating.IsValid && (rows != 0 || viaSpan.Rows != 0 || viaRows.Rows != 0)))
            {
                failures.Add(string.Create(CultureInfo.InvariantCulture, $"{identity.Source}: empty inputs give valid {allocating.IsValid}/{viaList.IsValid}/{viaSpan.IsValid}/{viaRows.IsValid}/{sibling.IsValid} with rows {rows}/{viaSpan.Rows}/{viaRows.Rows}/{siblingRows}."));
            }
        }

        TwinBar.Fail("Empty inputs", failures);
    }

    /// <summary>
    /// Verifies the 18 identities are in the catalog, labelled Pointwise and in the set that the causality check sweeps (every Pointwise operation of the standard catalog, see
    /// <c>MathBlockCausalityTests.CausalLabelsHoldUnderLaterAndOutOfWindowPerturbations</c>), runs that check on each of them, and confirms directly that changing one row leaves every other row's value and validity unchanged.
    /// </summary>
    [Fact]
    public void ARowNeverReadsAnotherRow()
    {
        var failures = new List<string>();
        var set = TwinSets.ForRows(64, includeReal: false, nonFinite: false)[0];
        for (var identityIndex = 0; identityIndex < TwinIdentity.All.Length; identityIndex++)
        {
            var identity = TwinIdentity.All[identityIndex];
            foreach (var name in new[] { identity.FormIdentity, identity.SiblingIdentity })
            {
                var operation = MathBlockCatalog.Standard.Get(name[..^2], 1);
                if (operation.Causality.Kind != MathBlockCausality.Pointwise)
                    failures.Add(name + " is not Pointwise.");
                var violations = MathBlockCausalityChecks.Check(operation);
                for (var violationIndex = 0; violationIndex < violations.Count; violationIndex++)
                    failures.Add(violations[violationIndex]);
            }

            CheckPerturbation(identity, set, failures);
        }

        TwinBar.Fail("Pointwise causality", failures);
    }

    /// <summary>
    /// Verifies no identity honours a domain option: none of the 20 forms and siblings lists a limit set by a MathBlockDomainOptions property beyond the device module's
    /// module-wide limits, which every operation lists (taken from scalar.add@1, which reads none of them), and each route gives the same bits and validity under the
    /// smallest and the largest legal option sets as under the defaults.
    /// </summary>
    [Fact]
    public void NoDomainOptionChangesTheseIdentities()
    {
        var failures = new List<string>();
        var set = TwinSets.ForRows(Rows, includeReal: false, nonFinite: false)[8];
        MathBlockDomainOptions[] variants = [TwinOptions.Smallest(), TwinOptions.Largest()];
        var moduleWide = new HashSet<string>(StringComparer.Ordinal);
        var reference = MathBlockCatalog.Standard.Get("scalar.add", 1).Limits;
        for (var limitIndex = 0; limitIndex < reference.Count; limitIndex++)
        {
            if (reference[limitIndex].Option is { } option && option.StartsWith("MathBlockDomainOptions.", StringComparison.Ordinal))
                moduleWide.Add(reference[limitIndex].Name);
        }

        Console.WriteLine("Module-wide domain-option limits listed by scalar.add@1: " + moduleWide.Count.ToString(CultureInfo.InvariantCulture));
        for (var identityIndex = 0; identityIndex < TwinIdentity.All.Length; identityIndex++)
        {
            var identity = TwinIdentity.All[identityIndex];
            foreach (var name in new[] { identity.FormIdentity, identity.SiblingIdentity })
            {
                var limits = MathBlockCatalog.Standard.Get(name[..^2], 1).Limits;
                for (var limitIndex = 0; limitIndex < limits.Count; limitIndex++)
                {
                    if (limits[limitIndex].Option is { } option && option.StartsWith("MathBlockDomainOptions.", StringComparison.Ordinal) &&
                        !moduleWide.Contains(limits[limitIndex].Name))
                        failures.Add(name + " lists the limit " + limits[limitIndex].Name + " set by " + option + ".");
                }
            }

            var shape = TwinArgument.Shapes(identity.Arity)[0];
            var (first, second) = TwinArgument.Make(shape, set);
            var baseline = TwinCpu.Run("span+rowValid", identity, first, second, Rows, TwinCpu.Fill, MathBlockDomainOptions.Default);
            for (var variantIndex = 0; variantIndex < variants.Length; variantIndex++)
            {
                for (var routeIndex = 0; routeIndex < TwinCpu.Routes.Length; routeIndex++)
                {
                    var actual = TwinCpu.Run(TwinCpu.Routes[routeIndex], identity, first, second, Rows, TwinCpu.Fill, variants[variantIndex]);
                    Compare(identity.Source + " options " + variantIndex.ToString(CultureInfo.InvariantCulture) + " " + TwinCpu.Routes[routeIndex], baseline, actual, failures);
                }
            }
        }

        TwinBar.Fail("Domain options", failures);
    }

    private static void ReportRealSkip()
    {
        if (TwinRealData.Get() is null)
            Console.WriteLine($"Real market class skipped: {TwinRealData.SkipReason}");
    }

    // Runs every route on one identity, argument mix and class, and compares it with the oracle.
    private static void CheckRoutes(TwinIdentity identity, TwinShape shape, TwinSet set, List<string> failures)
    {
        var (first, second) = TwinArgument.Make(shape, set);
        var expected = ExpectedRows(identity, first, second, Rows, TwinCpu.Fill);
        for (var routeIndex = 0; routeIndex < TwinCpu.Routes.Length && failures.Count < MaximumFailures; routeIndex++)
        {
            var route = TwinCpu.Routes[routeIndex];
            var label = string.Concat(identity.Source, " ", shape.ToString(), " class ", set.Name, " route ", route);
            Compare(label, expected, TwinCpu.Run(route, identity, first, second, Rows, TwinCpu.Fill, MathBlockDomainOptions.Default), failures);
        }
    }

    private static TwinRows ExpectedRows(TwinIdentity identity, TwinArgument first, TwinArgument second, int count, double fill)
    {
        var values = new double[count];
        var valid = new bool[count];
        for (var row = 0; row < count; row++)
        {
            valid[row] = TwinOracle.Expected(identity, first.At(row), second.At(row), out var value);
            values[row] = valid[row] ? value : fill;
        }

        return new TwinRows(values, valid);
    }

    private static void Compare(string label, TwinRows expected, TwinRows actual, List<string> failures)
    {
        for (var row = 0; row < expected.Values.Length && failures.Count < MaximumFailures; row++)
        {
            if (actual.Valid[row] != expected.Valid[row] || BitConverter.DoubleToInt64Bits(actual.Values[row]) != BitConverter.DoubleToInt64Bits(expected.Values[row]))
                failures.Add(string.Create(CultureInfo.InvariantCulture, $"{label} row {row}: expected {expected.Values[row]:R}/{expected.Valid[row]}, actual {actual.Values[row]:R}/{actual.Valid[row]}"));
        }
    }

    private static void CheckProbe(TwinIdentity identity, double x, double y, List<string> failures)
    {
        var arguments = identity.Arity == 1 ? new[] { x } : new[] { x, y };
        var (computed, value) = MathBlockElementwiseRowReference.Row(identity.Source, arguments);
        var expectedValid = TwinOracle.Expected(identity, x, y, out var expectedValue);
        var nonFinite = !double.IsFinite(x) || (identity.Arity == 2 && !double.IsFinite(y));
        var label = string.Create(CultureInfo.InvariantCulture, $"{identity.Source}({x:R}, {y:R})");
        if (computed != expectedValid || (nonFinite && computed))
            failures.Add(label + ": the row reference gave validity " + computed.ToString() + ", expected " + expectedValid.ToString() + ".");
        else if (!computed && BitConverter.DoubleToInt64Bits(value) != 0L)
            failures.Add(string.Create(CultureInfo.InvariantCulture, $"{label}: an invalid row holds {value:R}, not 0.0."));
        else if (computed && BitConverter.DoubleToInt64Bits(value) != BitConverter.DoubleToInt64Bits(expectedValue))
            failures.Add(string.Create(CultureInfo.InvariantCulture, $"{label}: expected {expectedValue:R}, actual {value:R}."));
        else if (computed && TwinOracle.IsExact(identity) && BitConverter.DoubleToInt64Bits(value) != BitConverter.DoubleToInt64Bits(TwinOracle.Plain(identity, x, y)))
            failures.Add(label + ": the value is not the plain arithmetic result.");
    }

    private static void CheckLength(TwinIdentity identity, TwinShape shape, int length, List<string> failures)
    {
        var set = TwinSets.ForRows(length, includeReal: false, nonFinite: false)[0];
        var (first, second) = TwinArgument.Make(shape, set);
        var left = first.ToValue();
        var right = second.ToValue();
        var types = identity.Arity == 1 ? new[] { left.Type } : new[] { left.Type, right.Type };
        var formTypes = new List<MathBlockType>(types) { MathBlockType.Scalar() };
        var form = MathBlockCudaDeviceModule.GetOperation(identity.FormIdentity);
        var sibling = MathBlockCudaDeviceModule.GetOperation(identity.SiblingIdentity);
        var formType = form.ResolveOutputType(formTypes);
        var siblingType = sibling.ResolveOutputType(types);
        var rows = TwinCpu.Run("params", identity, first, second, length, TwinCpu.Fill, MathBlockDomainOptions.Default);
        var label = string.Create(CultureInfo.InvariantCulture, $"{identity.Source} {shape} n={length}");
        if (rows.Values.Length != length || rows.Valid.Length != length)
            failures.Add(label + ": the output length is not the input length.");
        if (formType.Kind != MathBlockValueKind.Vector || formType.Rows != length || siblingType.Kind != MathBlockValueKind.BooleanVector || siblingType.Rows != length)
            failures.Add(label + ": the declared output type is " + formType.ToString() + " and " + siblingType.ToString() + ".");
    }

    // The value and validity of every row but one stay as they were when that one row's arguments change.
    private static void CheckPerturbation(TwinIdentity identity, TwinSet set, List<string> failures)
    {
        var shape = TwinArgument.Shapes(identity.Arity)[0];
        var (first, second) = TwinArgument.Make(shape, set);
        var baseline = TwinCpu.Run("params", identity, first, second, set.First.Length, TwinCpu.Fill, MathBlockDomainOptions.Default);
        int[] changed = [0, 31, 63];
        for (var changeIndex = 0; changeIndex < changed.Length; changeIndex++)
        {
            var row = changed[changeIndex];
            var firstValues = (double[])set.First.Clone();
            var secondValues = (double[])set.Second.Clone();
            firstValues[row] = 7.25d;
            secondValues[row] = -3d;
            var perturbed = TwinCpu.Run("params", identity, new TwinArgument(firstValues, 0d), new TwinArgument(secondValues, 0d), firstValues.Length, TwinCpu.Fill, MathBlockDomainOptions.Default);
            for (var other = 0; other < firstValues.Length; other++)
            {
                if (other != row && (perturbed.Valid[other] != baseline.Valid[other] || BitConverter.DoubleToInt64Bits(perturbed.Values[other]) != BitConverter.DoubleToInt64Bits(baseline.Values[other])))
                    failures.Add(string.Create(CultureInfo.InvariantCulture, $"{identity.Source}: changing row {row} changed row {other}."));
            }
        }
    }

    private static bool Refused(Func<bool> accepted)
    {
        try
        {
            return !accepted();
        }
        catch (InvalidOperationException)
        {
            return true;
        }
    }
}
