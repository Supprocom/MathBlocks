using System.Globalization;

namespace Supprocom.MathBlocks.ExternalConsumer;

// CoreCLR against CoreCLR: the span evaluation and the window batch, both public, against the ordinary evaluation of the same inputs.
// No device is involved.
internal static class GateCrossCheck
{
    private static readonly string[] BatchForms =
    [
        "window.vector.minimum@1", "window.vector.maximum@1", "window.vector.arg-minimum@1", "window.vector.arg-maximum@1",
        "window.vector.median@1", "window.vector.quantile@1", "window-accurate.sum@1", "window-accurate.mean@1",
        "window-accurate.population-variance@1", "window-accurate.sample-variance@1",
        "window-accurate.population-standard-deviation@1", "window-accurate.sample-standard-deviation@1"
    ];

    // Prints one line per class and every difference; returns the number of differences.
    public static int Run(GateCase[] cases)
    {
        int spanChecked = 0, spanThrew = 0, batchChecked = 0, batchWidthOne = 0, differences = 0;
        foreach (var item in cases)
        {
            if (item.Chain is not null || item.CoreClrError is not null || item.Patches.Count > 0)
                continue;
            var outputKind = item.Expected.Type.Kind;
            if (item.Expected.IsValid && outputKind is MathBlockValueKind.Vector or MathBlockValueKind.BooleanVector)
            {
                spanChecked++;
                var rows = GateValues.Flat(item.Expected);
                var buffer = new float[rows.Length];
                try
                {
                    var evaluation = item.Contract.EvaluateCoreCLR(item.Inputs, buffer, MathBlockDomainOptions.Default);
                    var same = evaluation.IsValid && evaluation.Rows == rows.Length &&
                               rows.Select(BitConverter.SingleToInt32Bits).SequenceEqual(buffer.Select(BitConverter.SingleToInt32Bits));
                    if (!same)
                    {
                        differences++;
                        GatePhases.Say($"CROSS-CHECK DIFFERENT span vs ordinary [{item.Group}] {item.Identity} | {item.Label} | span valid {evaluation.IsValid} rows {evaluation.Rows}; ordinary {GateValues.Describe(item.Expected)}; span values {string.Join(',', buffer.Take(8).Select(GateValues.Hex))}");
                    }
                }
                // A span evaluation that throws where the ordinary one answered is a difference.
#pragma warning disable CA1031
                catch (Exception exception)
#pragma warning restore CA1031
                {
                    spanThrew++;
                    differences++;
                    GatePhases.Say($"CROSS-CHECK DIFFERENT span vs ordinary [{item.Group}] {item.Identity} | {item.Label} | span threw {exception.GetType().Name}: {exception.Message}");
                }
            }
            if (Array.IndexOf(BatchForms, item.Identity) >= 0 && item.Inputs.Length >= 3 && item.Inputs[^2].Type.Kind == MathBlockValueKind.Scalar
                && item.Inputs.All(value => value.IsValid) && item.Inputs[0].Type.Kind == MathBlockValueKind.Vector)
                differences += CheckBatch(item, ref batchChecked, ref batchWidthOne);
        }
        GatePhases.Say(string.Create(
            CultureInfo.InvariantCulture,
            $"CoreCLR cross-check: span evaluation vs ordinary on {spanChecked} cases ({spanThrew} threw); window batch vs ordinary on {batchChecked} cases ({batchWidthOne} with width 1); differences {differences}"));
        return differences;
    }

    private static int CheckBatch(GateCase item, ref int checkedCount, ref int widthOne)
    {
        var widthValue = item.Inputs[^2].AsScalar();
        if (widthValue != MathF.Floor(widthValue) || widthValue < -1e6f || widthValue > 1e6f)
            return 0;
        checkedCount++;
        widthOne += widthValue == 1f ? 1 : 0;
        try
        {
            var batch = MathBlocksWindowBatch.Evaluate(
                item.Inputs[0],
                item.Identity,
                [.. item.Inputs.Skip(1).Take(item.Inputs.Length - 3)],
                [(int)widthValue],
                item.Inputs[^1].AsScalar())[0];
            if (GateValues.Differences(item.Expected, batch).Length == 0)
                return 0;
            GatePhases.Say($"CROSS-CHECK DIFFERENT batch vs ordinary [{item.Group}] {item.Identity} | {item.Label} | batch {GateValues.Describe(batch)}; ordinary {GateValues.Describe(item.Expected)}");
        }
        // A batch that throws where the ordinary evaluation answered is a difference.
#pragma warning disable CA1031
        catch (Exception exception)
#pragma warning restore CA1031
        {
            GatePhases.Say($"CROSS-CHECK DIFFERENT batch vs ordinary [{item.Group}] {item.Identity} | {item.Label} | batch threw {exception.GetType().Name}: {exception.Message}");
        }
        return 1;
    }
}
