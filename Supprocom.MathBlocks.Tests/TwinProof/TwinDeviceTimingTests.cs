using System.Globalization;

namespace Supprocom.MathBlocks.Tests.TwinProof;

/// <summary>
/// The speed proof of the device route: the module's own grid-striped dispatch, run with the opcode of each contract, over 262,144 and 1,048,576 rows of every input class
/// (including NaN and infinities, and the Mixed class whose 32 lanes cycle through the classes), timed with CUDA events as the median of five batches of four launches after a
/// warm-up batch, in nanoseconds per row. The comparable 0.6.1-era operation is the same source's scalar operation through the scalar family's dispatch, one row per thread, measured
/// on the same class in the same run. The table goes to device-timing.tsv.
/// </summary>
public sealed class TwinDeviceTimingTests
{
    private const int LargeRows = 1_048_576;
    private const int SmallRows = 262_144;

    /// <summary>Verifies bars (i) and (ii), growth linear in the row count (iii) and the absolute budget (iv) for every identity on the device.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    [Trait("Category", "Performance")]
    public void TheDeviceDispatchIsConsistentlyFastAndWithinTwiceTheScalarFamilyDispatch()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        if (TwinRealData.Get() is null)
            Console.WriteLine(string.Create(CultureInfo.InvariantCulture, $"Real market class skipped: {TwinRealData.SkipReason}"));
        var cells = new List<TwinCell>();
        MeasureSize(SmallRows, cells);
        MeasureSize(LargeRows, cells);
        TwinBar.Annotate(cells);
        _ = TwinBar.Publish("device-timing.tsv", cells);
        var failures = new List<string>();
        failures.AddRange(TwinBar.CheckWorstClassWithinTwiceMedian(cells));
        failures.AddRange(TwinBar.CheckMixedWarpWithinTwiceMedian(cells));
        failures.AddRange(TwinBar.CheckLinearInRows(cells));
        failures.AddRange(TwinBar.CheckWithinTwiceReference(cells));
        TwinBar.Fail("Device route", failures);
    }

    private static void MeasureSize(int rows, List<TwinCell> cells)
    {
        var sets = TwinSets.ForRows(rows, includeReal: true, nonFinite: true);
        using var rig = new TwinDeviceRig(rows, null);
        var label = string.Create(CultureInfo.InvariantCulture, $"rows={rows}");
        for (var setIndex = 0; setIndex < sets.Length; setIndex++)
        {
            rig.Upload(sets[setIndex].First, sets[setIndex].Second);
            for (var identityIndex = 0; identityIndex < TwinIdentity.All.Length; identityIndex++)
            {
                var identity = TwinIdentity.All[identityIndex];
                var reference = rig.TimeReference(identity);
                var form = rig.TimeTwin(identity, false);
                var sibling = rig.TimeTwin(identity, true);
                cells.Add(new TwinCell(identity.FormIdentity, "device", sets[setIndex].Name, label, rows, form, identity.ScalarIdentity, reference));
                cells.Add(new TwinCell(identity.SiblingIdentity, "device", sets[setIndex].Name, label, rows, sibling, identity.ScalarIdentity, reference));
            }
        }
    }
}
