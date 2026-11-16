using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests.TwinProof;

/// <summary>
/// The CPU routes of PatternResearcher's complete-source evaluation, reached through <see cref="MathBlockCudaDeviceModule.GetOperation(string)"/>: the five public EvaluateCoreCLR
/// overloads of the contract (params, list, list with domain options, span output, span output with row validity), each run per block, and the same params call on one-row inputs
/// per row. Every route returns the value form's rows and the sibling's validity.
/// </summary>
internal static class TwinCpu
{
    /// <summary>The fill that the value form is given when a test does not choose one.</summary>
    internal const double Fill = -98_765.25d;

    /// <summary>The routes, in the order of the contract's overloads, then the per-row call.</summary>
    internal static readonly string[] Routes = ["params", "list", "list+options", "span", "span+rowValid", "per-row"];

    /// <summary>Gets the inputs of the value form: the arguments (the second only for a binary source) and the fill.</summary>
    internal static MathBlockValue[] FormInputs(TwinIdentity identity, MathBlockValue first, MathBlockValue second, double fill)
    {
        if (identity.Arity == 1)
            return [first, MathBlockValue.Scalar(fill)];
        return [first, second, MathBlockValue.Scalar(fill)];
    }

    /// <summary>Gets the inputs of the validity sibling: the arguments.</summary>
    internal static MathBlockValue[] SiblingInputs(TwinIdentity identity, MathBlockValue first, MathBlockValue second)
    {
        if (identity.Arity == 1)
            return [first];
        return [first, second];
    }

    /// <summary>Runs a route over <paramref name="count"/> rows of the two arguments.</summary>
    internal static TwinRows Run(string route, TwinIdentity identity, TwinArgument first, TwinArgument second, int count, double fill, MathBlockDomainOptions options)
    {
        var form = MathBlockCudaDeviceModule.GetOperation(identity.FormIdentity);
        var sibling = MathBlockCudaDeviceModule.GetOperation(identity.SiblingIdentity);
        var left = first.ToValue();
        var right = second.ToValue();
        var formInputs = FormInputs(identity, left, right, fill);
        var siblingInputs = SiblingInputs(identity, left, right);
        switch (route)
        {
            case "params":
                return FromValues(form.EvaluateCoreCLR(formInputs), sibling.EvaluateCoreCLR(siblingInputs));
            case "list":
                return FromValues(form.EvaluateCoreCLR((IReadOnlyList<MathBlockValue>)formInputs), sibling.EvaluateCoreCLR((IReadOnlyList<MathBlockValue>)siblingInputs));
            case "list+options":
                return FromValues(form.EvaluateCoreCLR(formInputs, options), sibling.EvaluateCoreCLR(siblingInputs, options));
            case "span":
                return RunSpan(form, sibling, formInputs, siblingInputs, count, options);
            case "span+rowValid":
                return RunSpanWithValidity(form, formInputs, count, options);
            case "per-row":
                return RunRows(form, sibling, identity, first, second, count, fill);
            default:
                throw new ArgumentOutOfRangeException(nameof(route), route, "The route is not one of the six.");
        }
    }

    private static TwinRows FromValues(MathBlockValue form, MathBlockValue sibling)
    {
        if (!form.IsValid || !sibling.IsValid)
            throw new InvalidOperationException("The call was invalid as a whole: " + form.InvalidReason + " " + sibling.InvalidReason);
        return new TwinRows(form.AsVector().ToArray(), sibling.AsBooleanVector().ToArray());
    }

    private static TwinRows RunSpan(
        MathBlockCudaOperationContract form,
        MathBlockCudaOperationContract sibling,
        MathBlockValue[] formInputs,
        MathBlockValue[] siblingInputs,
        int count,
        MathBlockDomainOptions options)
    {
        var values = new double[count];
        var flags = new double[count];
        var formResult = form.EvaluateCoreCLR(formInputs, values, options);
        var siblingResult = sibling.EvaluateCoreCLR(siblingInputs, flags, options);
        if (!formResult.IsValid || !siblingResult.IsValid || formResult.Rows != count || siblingResult.Rows != count)
            throw new InvalidOperationException("The span call was invalid or returned a wrong row count.");
        var valid = new bool[count];
        for (var row = 0; row < count; row++)
            valid[row] = flags[row] != 0d;
        return new TwinRows(values, valid);
    }

    private static TwinRows RunSpanWithValidity(MathBlockCudaOperationContract form, MathBlockValue[] formInputs, int count, MathBlockDomainOptions options)
    {
        var values = new double[count];
        var valid = new bool[count];
        var result = form.EvaluateCoreCLR(formInputs, values, valid, options);
        if (!result.IsValid || result.Rows != count)
            throw new InvalidOperationException("The span call with row validity was invalid or returned a wrong row count.");
        return new TwinRows(values, valid);
    }

    // The one-row call of each row, as the per-row evaluation of PatternResearcher makes it: the params overload on one-row vectors, or on the scalar of a mixed shape.
    private static TwinRows RunRows(
        MathBlockCudaOperationContract form,
        MathBlockCudaOperationContract sibling,
        TwinIdentity identity,
        TwinArgument first,
        TwinArgument second,
        int count,
        double fill)
    {
        var values = new double[count];
        var valid = new bool[count];
        for (var row = 0; row < count; row++)
        {
            var left = first.ToRowValue(row);
            var right = second.ToRowValue(row);
            var rowForm = FromValues(form.EvaluateCoreCLR(FormInputs(identity, left, right, fill)), sibling.EvaluateCoreCLR(SiblingInputs(identity, left, right)));
            values[row] = rowForm.Values[0];
            valid[row] = rowForm.Valid[0];
        }

        return new TwinRows(values, valid);
    }
}
