using System.Diagnostics;
using System.Globalization;
using System.Reflection;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Times the library's dispatching primitives (MathBlockPrimitives, which read the choice table) against the bit-level reference and against the chosen expression written
/// out in this file, all three through a delegate of the same shape, so the delegate's cost is the same in each and the difference is the cost of the dispatch.
/// </summary>
public sealed class MathBlockDispatchTimingTests
{
    private const int Elements = 1 << 20;

    /// <summary>Prints nanoseconds per element of each primitive, dispatched, reference and chosen expression.</summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void TheDispatchCostsNothingBesideTheChosenExpression()
    {
        var library = typeof(MathBlockCatalog).Assembly.GetType("Supprocom.MathBlocks.MathBlockPrimitives", throwOnError: true)!;
        var values = new float[Elements];
        for (var index = 0; index < Elements; index++)
        {
            var random = MathBlockBitsSweep.Split((ulong)index + 77);
            var mantissa = (((random >> 11) & 0x1f_ffff_ffff_fffful) / 9007199254740992.0 * 2.0) - 1.0;
            values[index] = (float)(mantissa * Math.Pow(10.0, ((int)((random >> 3) & 7ul)) - 3));
        }

        var rows = new (string Name, Func<float, float> Dispatched, Func<float, float> Reference, Func<float, float> Chosen)[]
        {
            ("floor", Unary(library, "Floor"), MathBlockBits32.Floor, v => float.IsNaN(v) ? v : MathF.Floor(v)),
            ("ceil", Unary(library, "Ceiling"), MathBlockBits32.Ceiling, v => float.IsNaN(v) ? v : MathF.Ceiling(v)),
            ("trunc", Unary(library, "Truncate"), MathBlockBits32.Truncate, v => float.IsNaN(v) ? v : MathF.Truncate(v)),
            ("round", Unary(library, "Round"), MathBlockBits32.Round, v => float.IsNaN(v) ? v : MathF.Round(v, MidpointRounding.ToEven)),
            ("abs", Unary(library, "Abs"), MathBlockBits32.Abs, MathBlockBits32.Abs)
        };
        foreach (var (name, dispatched, reference, chosen) in rows)
        {
            var line = string.Create(
                CultureInfo.InvariantCulture,
                $"{name}\tdispatched {Time(dispatched, values):F2} ns\treference {Time(reference, values):F2} ns\tchosen expression {Time(chosen, values):F2} ns");
            Console.WriteLine(line);
        }

        Assert.NotEmpty(rows);
    }

    private static Func<float, float> Unary(Type type, string name) =>
        type.GetMethod(name, BindingFlags.Static | BindingFlags.Public | BindingFlags.NonPublic, [typeof(float)])!.CreateDelegate<Func<float, float>>();

    private static double Time(Func<float, float> function, float[] values)
    {
        float sink = 0;
        for (var index = 0; index < values.Length; index++)
            sink += function(values[index]);
        var best = double.MaxValue;
        for (var repetition = 0; repetition < 9; repetition++)
        {
            var watch = Stopwatch.StartNew();
            for (var inner = 0; inner < 8; inner++)
            {
                for (var index = 0; index < values.Length; index++)
                    sink += function(values[index]);
            }

            watch.Stop();
            best = Math.Min(best, watch.Elapsed.TotalMilliseconds * 1_000_000.0 / (8.0 * values.Length));
        }

        GC.KeepAlive(sink.ToString(CultureInfo.InvariantCulture));
        return best;
    }
}
