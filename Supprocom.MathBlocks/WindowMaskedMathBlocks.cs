using System.Diagnostics.CodeAnalysis;

namespace Supprocom.MathBlocks;

/// <summary>
/// The <c>window-masked.*</c> forms <c>(series..., presence, params..., width, maxMissing, fill)</c> and their
/// <c>window-masked-valid.*</c> siblings without fill, for the window.* sources the pattern search admits. Each is the
/// window.* lift evaluated on the present slots of the window (see <see cref="MathBlockMaskedWindowForm"/>).
/// </summary>
internal static class WindowMaskedMathBlocks
{
    internal const string FormFamily = "window-masked";
    internal const string ValidityFamily = "window-masked-valid";

    // The admitted sources, in order of use in the passers; vector.rank, which the search excludes, is last.
    internal static readonly string[] Sources =
    [
        "vector.minimum", "vector.mean", "statistics.root-mean-square", "vector.arg-minimum",
        "vector.standardize", "statistics.sample-standard-deviation", "statistics.population-standard-deviation",
        "path.total-variation", "path.maximum-decline", "vector.maximum", "vector.sum",
        "path.maximum-relative-decline", "vector.l1-norm", "statistics.population-excess-kurtosis",
        "information.gini-impurity", "path.turning-point-count", "information.shannon-entropy",
        "information.binary-shannon-entropy", "statistics.population-skewness", "vector.l2-norm",
        "vector.arg-maximum", "path.zero-crossing-count",
        "vector.median", "vector.quantile", "vector.geometric-mean", "statistics.autocorrelation",
        "statistics.central-moment", "statistics.raw-moment", "statistics.interquartile-range",
        "statistics.median-absolute-deviation", "statistics.linear-slope", "statistics.linear-intercept",
        "statistics.linear-r-squared", "statistics.pearson-correlation", "statistics.population-covariance",
        "statistics.sample-covariance", "statistics.population-variance", "statistics.sample-variance",
        "statistics.weighted-mean", "statistics.weighted-population-variance", "path.quadratic-variation",
        "path.power-variation", "path.longest-true-run", "information.renyi-entropy", "information.tsallis-entropy", "vector.rank"
    ];

    private sealed record MaskedEntry(
        MathBlockMaskedWindowForm Form,
        MathBlockOperation FormOperation,
        MathBlockOperation ValidityOperation);

    private static readonly Lazy<MaskedEntry[]> entries = new(CreateEntries);
    private static readonly Lazy<MathBlockOperation[]> operations = new(CreateOperations);

    internal static MathBlockOperation[] Operations => operations.Value;

    internal static bool TryGetEntry(MathBlockOperation operation, [NotNullWhen(true)] out MathBlockMaskedWindowForm? form, out bool validity)
    {
        var all = entries.Value;
        for (var index = 0; index < all.Length; index++)
        {
            var isForm = ReferenceEquals(all[index].FormOperation, operation);
            if (!isForm && !ReferenceEquals(all[index].ValidityOperation, operation))
                continue;
            form = all[index].Form;
            validity = !isForm;
            return true;
        }

        form = null;
        validity = false;
        return false;
    }

    private static MaskedEntry[] CreateEntries()
    {
        var all = WindowMathBlocks.Entries;
        var result = new MaskedEntry[Sources.Length];
        for (var index = 0; index < Sources.Length; index++)
        {
            var entry = Find(all, Sources[index]);
            var form = new MathBlockMaskedWindowForm(entry.Form);
            result[index] = new MaskedEntry(form, CreateForm(entry, form), CreateValidity(entry, form));
        }
        return result;
    }

    private static MathBlockOperation[] CreateOperations()
    {
        var all = entries.Value;
        var result = new MathBlockOperation[all.Length * 2];
        for (var index = 0; index < all.Length; index++)
        {
            result[index * 2] = all[index].FormOperation;
            result[index * 2 + 1] = all[index].ValidityOperation;
        }
        return result;
    }

    private static MathBlockWindowEntry Find(IReadOnlyList<MathBlockWindowEntry> entries, string source)
    {
        for (var index = 0; index < entries.Count; index++)
            if (entries[index].Form.Kernel is not MathBlockWindowAccurateKernel &&
                string.Equals(entries[index].Form.Source.Identifier, source, StringComparison.Ordinal))
                return entries[index];
        throw new InvalidOperationException($"The window source '{source}' is not registered.");
    }

    // The unmasked regression sample with a presence input of all true after the series and maxMissing 0 before the fill.
    private static MathBlockValue[] CreateSample(MathBlockWindowEntry entry, bool withFill)
    {
        var inputs = entry.FormOperation.RegressionCases[0].Inputs;
        var sourceArity = entry.Form.SourceArity;
        var seriesCount = 0;
        while (seriesCount < sourceArity && entry.Form.IsSeries(seriesCount))
            seriesCount++;
        var length = inputs[0].Type.Kind == MathBlockValueKind.Vector
            ? inputs[0].AsVector().Count
            : inputs[0].AsBooleanVector().Count;
        var sample = new List<MathBlockValue>(sourceArity + 4);
        for (var index = 0; index < seriesCount; index++)
            sample.Add(inputs[index]);
        var present = new bool[length];
        for (var row = 0; row < length; row++)
            present[row] = true;
        sample.Add(MathBlockValue.BooleanVector(present));
        for (var index = seriesCount; index < sourceArity; index++)
            sample.Add(inputs[index]);
        sample.Add(inputs[sourceArity]);
        sample.Add(MathBlockValue.Scalar(0f));
        if (withFill)
            sample.Add(inputs[sourceArity + 1]);
        return [.. sample];
    }

    // The gather path of a form or sibling, for every source, as an operation outside the registry: the reference the sliding
    // paths are proven bit for bit against. The tests reach it by reflection.
    internal static MathBlockOperation CreateGatherReference(string source, bool validity)
    {
        var entry = Find(WindowMathBlocks.Entries, source);
        var form = new MathBlockMaskedWindowForm(entry.Form);
        return validity ? CreateValidity(entry, form, gather: true) : CreateForm(entry, form, gather: true);
    }

    private static MathBlockOperation CreateForm(MathBlockWindowEntry entry, MathBlockMaskedWindowForm form, bool gather = false)
    {
        MathBlockEvaluator evaluate = gather ? form.EvaluateFormGather : form.EvaluateForm;
        var sample = CreateSample(entry, withFill: true);
        var regression = entry.FormOperation.RegressionCases[0];
        var operation = MathBlockOperationFactory.Create(
            $"{FormFamily}.{entry.Form.Source.Identifier}",
            form.FormArity,
            form.FormTypeResolver,
            evaluate,
            sample,
            regression.Expected,
            regression.Tolerance,
            16,
            MathBlockCausalityInfo.Trailing(form.FormArity - 3));
        operation.TypeSignatureFactory = () => form.CreateSignature(operation.Identity, validity: false);
        return operation;
    }

    private static MathBlockOperation CreateValidity(MathBlockWindowEntry entry, MathBlockMaskedWindowForm form, bool gather = false)
    {
        MathBlockEvaluator evaluate = gather ? form.EvaluateValidityGather : form.EvaluateValidity;
        var sample = CreateSample(entry, withFill: false);
        var operation = MathBlockOperationFactory.Create(
            $"{ValidityFamily}.{entry.Form.Source.Identifier}",
            form.ValidityArity,
            form.ValidityTypeResolver,
            evaluate,
            sample,
            entry.ValidityOperation.RegressionCases[0].Expected,
            performanceIterations: 16,
            causality: MathBlockCausalityInfo.Trailing(form.ValidityArity - 2));
        operation.TypeSignatureFactory = () => form.CreateSignature(operation.Identity, validity: true);
        return operation;
    }
}
