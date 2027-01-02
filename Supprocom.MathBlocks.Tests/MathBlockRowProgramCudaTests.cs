using System.Collections;
using static Supprocom.MathBlocks.Tests.MathBlockFusedTestSupport;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Compares every row kernel behind a failed step with the card, in fused expressions.</summary>
[Collection("CudaCard")]
public sealed class MathBlockRowProgramCudaTests
{
    // The factors of a column behind an overflow: square(p) * q is q where p is 1, and +infinity, -infinity or NaN
    // where p is 1e30 and q is 1, -1 or 0.
    private static readonly (float P, float Q)[] Patterns =
        [(1f, 2f), (1e30f, 1f), (1f, 0.5f), (1e30f, -1f), (1f, 3f), (1e30f, 0f), (1f, -1f), (1f, 0f)];

    private static readonly MathBlockDomainOptions Options = new() { IncompleteBetaMaximumIterations = 1 };

    /// <summary>
    /// Every operation of the fused table that computes rows, with infinities and NaN in its number columns, over 3, 4 and 5 rows: CoreCLR
    /// and the card give the same values, invalid state and reason, invalid mask, row validity and non-convergence counts. So do the two
    /// cases worked out by hand.
    /// </summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    [Trait("Category", "CudaExecution")]
    public void EveryRowKernelBehindAFailedStepMatchesTheCard()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var cases = new List<(string Name, MathBlockFusedExpression Expression, Dictionary<string, MathBlockValue> Inputs)>();
        foreach (var (identity, arguments, elementwise) in TableOperations())
        {
            var expression = Behind(identity, arguments, elementwise);
            for (var rows = 3; rows <= 5; rows++)
                for (var shift = 0; shift < Patterns.Length; shift++)
                    cases.Add(($"{identity}, {rows} rows, shift {shift}", expression, Inputs(rows, shift)));
        }

        var (form, formInputs) = MathBlockRowProgramTests.FormBehindAnOverflow();
        cases.Add(("form behind an overflow", form, formInputs));
        foreach (var rows in new[] { 1, 3, 4, 5, 1025 })
        {
            var (expression, inputs) = MathBlockRowProgramTests.PositivePartBehindAnOverflow(rows);
            cases.Add(($"positive part, {rows} rows", expression, inputs));
        }

        var source = string.Join('\n', cases.Select(item => item.Expression).Distinct().Select(expression => expression.CudaSource));
        var results = MathBlockCudaFusedHarness.Run(
            source,
            false,
            [.. cases.Select(item => item.Expression)],
            [.. cases.Select(item => (IReadOnlyDictionary<string, MathBlockValue>)item.Inputs)],
            [.. cases.Select(_ => (IReadOnlyDictionary<string, MathBlockValue>?)null)],
            Options);

        for (var index = 0; index < cases.Count; index++)
        {
            var (name, expression, inputs) = cases[index];
            var expected = expression.EvaluateCoreCLR(inputs, null, Options);
            var actual = results[index];
            Assert.True(expected.InvalidMask == actual.InvalidMask, $"{name}: mask {actual.InvalidMask}, expected {expected.InvalidMask}.");
            Assert.Equal(
                expected.NonConvergedEvaluations.OrderBy(pair => pair.Key, StringComparer.Ordinal),
                actual.NonConvergedEvaluations.OrderBy(pair => pair.Key, StringComparer.Ordinal));
            foreach (var (output, value) in expected.Outputs)
            {
                AssertSameValue(value, actual.Outputs[output], $"{name} output {output}");
                AssertSameValue(expected.Validity[output], actual.Validity[output], $"{name} validity {output}");
            }
        }
    }

    // The operations of the fused table that compute rows: the argument kinds of a pointwise operation, and for an
    // elementwise form or sibling its numbers, with the fill of a form last.
    private static IEnumerable<(string Identity, string[] Arguments, bool Elementwise)> TableOperations()
    {
        var table = typeof(MathBlockOperation).Assembly.GetType("Supprocom.MathBlocks.MathBlockFusedOperations", throwOnError: true)!;
        foreach (var entry in ((IEnumerable)table.GetProperty("All")!.GetValue(null)!).Cast<object>())
        {
            object? Read(string property) => entry.GetType().GetProperty(property)!.GetValue(entry);
            var identity = (string)Read("Identity")!;
            var elementwise = (bool)Read("IsElementwise")!;
            if (!elementwise)
            {
                string[] kinds = [.. ((IEnumerable)Read("Arguments")!).Cast<object>().Select(kind => kind.ToString()!)];
                // Creating a complex value and taking a part of it compute no row of their own, but the card marks
                // them too, so they are compared like the rest.
                yield return (identity, kinds, false);
                continue;
            }

            var source = identity[(identity.IndexOf('.', StringComparison.Ordinal) + 1)..identity.IndexOf('@', StringComparison.Ordinal)];
            var arity = MathBlockCatalog.Standard.Get(source).Arity;
            var arguments = Enumerable.Repeat("Number", arity).ToList();
            if (!identity.StartsWith("elementwise-valid.", StringComparison.Ordinal))
                arguments.Add("Scalar");
            yield return (identity, [.. arguments], true);
        }
    }

    // A program of one operation whose number columns come from steps that overflow.
    private static MathBlockFusedExpression Behind(string identity, string[] arguments, bool elementwise)
    {
        var builder = new MathBlockProgramBuilder(MathBlockCatalog.Standard);
        var columns = new int[3];
        for (var index = 0; index < columns.Length; index++)
        {
            var p = builder.Input($"p{index}", MathBlockType.Vector());
            var q = builder.Input($"q{index}", MathBlockType.Vector());
            columns[index] = builder.Apply("vector.multiply", 1, builder.Apply("vector.square", 1, p), q);
        }

        var scalar = builder.Input("s", MathBlockType.Scalar());
        var numbers = 0;
        var flags = 0;
        var inputs = new int[arguments.Length];
        for (var index = 0; index < inputs.Length; index++)
        {
            inputs[index] = arguments[index] switch
            {
                "Number" => columns[numbers++],
                "Scalar" => scalar,
                "Flag" => builder.Apply("vector.less-than", 1, columns[flags], columns[++flags]),
                "Complex" => builder.Apply("complex-vector.create", 1, columns[0], columns[1]),
                _ => throw new InvalidOperationException($"No argument of kind {arguments[index]}.")
            };
            // A selection takes its numbers from other columns than its condition compares.
            if (!elementwise && string.Equals(arguments[index], "Flag", StringComparison.Ordinal) && arguments.Contains("Number"))
                numbers = 1;
        }

        var at = identity.IndexOf('@', StringComparison.Ordinal);
        var node = builder.Apply(identity[..at], 1, inputs);
        if (identity.StartsWith("complex-vector.create", StringComparison.Ordinal))
        {
            builder.Output("real", builder.Apply("complex-vector.real", 1, node));
            builder.Output("imaginary", builder.Apply("complex-vector.imaginary", 1, node));
        }
        else
        {
            builder.Output("y", node);
        }

        return MathBlockFusedExpression.Create(builder.Build());
    }

    private static Dictionary<string, MathBlockValue> Inputs(int rows, int shift)
    {
        var inputs = new Dictionary<string, MathBlockValue>(StringComparer.Ordinal) { ["s"] = MathBlockValue.Scalar(2f) };
        for (var index = 0; index < 3; index++)
        {
            var pattern = Enumerable.Range(0, rows).Select(row => Patterns[(row + shift + (index * 3)) % Patterns.Length]).ToArray();
            inputs[$"p{index}"] = MathBlockValue.Vector(pattern.Select(pair => pair.P));
            inputs[$"q{index}"] = MathBlockValue.Vector(pattern.Select(pair => pair.Q));
        }

        return inputs;
    }
}
