using System.Diagnostics;
using System.Globalization;
using System.Text;
using Soft = MathBlockSoftDouble;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// CoreCLR timing of every soft-double candidate against the hardware double, on typical operands and on the class-mixed operands of the proof (the cost must not depend on the data).
/// It picks the faster proven candidate per operation for CoreCLR. Set MATHBLOCKS_SOFTDOUBLE_TIMING_TSV to a file to receive the table.
/// </summary>
public sealed class MathBlockSoftDoubleTimingTests
{
    private const int Rows = 1 << 20;
    private const int Repeats = 7;

    private static readonly (string Operation, string Candidate, Func<ulong[], ulong[], ulong[], ulong> Run)[] Cases =
    [
        ("add", "ulong", (a, b, c) => { ulong acc = 0; for (var i = 0; i < a.Length; i++) acc ^= Soft.Add(a[i], b[i]); return acc; }),
        ("sub", "ulong", (a, b, c) => { ulong acc = 0; for (var i = 0; i < a.Length; i++) acc ^= Soft.Sub(a[i], b[i]); return acc; }),
        ("mul", "ulong", (a, b, c) => { ulong acc = 0; for (var i = 0; i < a.Length; i++) acc ^= Soft.Mul(a[i], b[i]); return acc; }),
        ("mul", "uint-words", (a, b, c) => { ulong acc = 0; for (var i = 0; i < a.Length; i++) acc ^= Soft.MulWords(a[i], b[i]); return acc; }),
        ("div", "long-division", (a, b, c) => { ulong acc = 0; for (var i = 0; i < a.Length; i++) acc ^= Soft.Div(a[i], b[i]); return acc; }),
        ("div", "newton", (a, b, c) => { ulong acc = 0; for (var i = 0; i < a.Length; i++) acc ^= Soft.DivNewton(a[i], b[i]); return acc; }),
        ("sqrt", "digit-pairs", (a, b, c) => { ulong acc = 0; for (var i = 0; i < a.Length; i++) acc ^= Soft.Sqrt(a[i]); return acc; }),
        ("sqrt", "newton", (a, b, c) => { ulong acc = 0; for (var i = 0; i < a.Length; i++) acc ^= Soft.SqrtNewton(a[i]); return acc; }),
        ("fma", "ulong", (a, b, c) => { ulong acc = 0; for (var i = 0; i < a.Length; i++) acc ^= Soft.Fma(a[i], b[i], c[i]); return acc; }),
        ("fma", "uint-words", (a, b, c) => { ulong acc = 0; for (var i = 0; i < a.Length; i++) acc ^= Soft.FmaWords(a[i], b[i], c[i]); return acc; }),
        ("floor", "bits", (a, b, c) => { ulong acc = 0; for (var i = 0; i < a.Length; i++) acc ^= Soft.Floor(a[i]); return acc; }),
        ("ceiling", "bits", (a, b, c) => { ulong acc = 0; for (var i = 0; i < a.Length; i++) acc ^= Soft.Ceiling(a[i]); return acc; }),
        ("truncate", "bits", (a, b, c) => { ulong acc = 0; for (var i = 0; i < a.Length; i++) acc ^= Soft.Truncate(a[i]); return acc; }),
        ("round-half-even", "bits", (a, b, c) => { ulong acc = 0; for (var i = 0; i < a.Length; i++) acc ^= Soft.RoundHalfEven(a[i]); return acc; }),
        ("round-half-away", "bits", (a, b, c) => { ulong acc = 0; for (var i = 0; i < a.Length; i++) acc ^= Soft.RoundHalfAway(a[i]); return acc; }),
        ("scaleb", "bits", (a, b, c) => { ulong acc = 0; for (var i = 0; i < a.Length; i++) acc ^= Soft.ScaleB(a[i], (int)(b[i] >> 56) - 128); return acc; }),
        ("to-single", "bits", (a, b, c) => { ulong acc = 0; for (var i = 0; i < a.Length; i++) acc ^= Soft.ToSingle(a[i]); return acc; }),
        ("from-single", "bits", (a, b, c) => { ulong acc = 0; for (var i = 0; i < a.Length; i++) acc ^= Soft.FromSingle((uint)a[i]); return acc; }),
        ("from-int64", "bits", (a, b, c) => { ulong acc = 0; for (var i = 0; i < a.Length; i++) acc ^= Soft.FromInt64((long)a[i]); return acc; }),
        ("to-int64", "bits", (a, b, c) => { ulong acc = 0; for (var i = 0; i < a.Length; i++) acc ^= (ulong)Soft.ToInt64(a[i]); return acc; }),
        ("add", "hardware", (a, b, c) => { ulong acc = 0; for (var i = 0; i < a.Length; i++) acc ^= SoftDoubleProof.Bits(SoftDoubleProof.Dbl(a[i]) + SoftDoubleProof.Dbl(b[i])); return acc; }),
        ("mul", "hardware", (a, b, c) => { ulong acc = 0; for (var i = 0; i < a.Length; i++) acc ^= SoftDoubleProof.Bits(SoftDoubleProof.Dbl(a[i]) * SoftDoubleProof.Dbl(b[i])); return acc; }),
        ("div", "hardware", (a, b, c) => { ulong acc = 0; for (var i = 0; i < a.Length; i++) acc ^= SoftDoubleProof.Bits(SoftDoubleProof.Dbl(a[i]) / SoftDoubleProof.Dbl(b[i])); return acc; }),
        ("sqrt", "hardware", (a, b, c) => { ulong acc = 0; for (var i = 0; i < a.Length; i++) acc ^= SoftDoubleProof.Bits(Math.Sqrt(SoftDoubleProof.Dbl(a[i]))); return acc; }),
        ("fma", "hardware", (a, b, c) => { ulong acc = 0; for (var i = 0; i < a.Length; i++) acc ^= SoftDoubleProof.Bits(Math.FusedMultiplyAdd(SoftDoubleProof.Dbl(a[i]), SoftDoubleProof.Dbl(b[i]), SoftDoubleProof.Dbl(c[i]))); return acc; }),
        ("floor", "hardware", (a, b, c) => { ulong acc = 0; for (var i = 0; i < a.Length; i++) acc ^= SoftDoubleProof.Bits(Math.Floor(SoftDoubleProof.Dbl(a[i]))); return acc; })
    ];

    private static double Best(Func<ulong[], ulong[], ulong[], ulong> run, ulong[] a, ulong[] b, ulong[] c)
    {
        _ = run(a, b, c);
        var best = double.MaxValue;
        for (var repeat = 0; repeat < Repeats; repeat++)
        {
            var clock = Stopwatch.StartNew();
            _ = run(a, b, c);
            best = Math.Min(best, clock.Elapsed.TotalMilliseconds * 1e6 / a.Length);
        }

        return best;
    }

    private static string CpuModel()
    {
        try
        {
            foreach (var line in File.ReadLines("/proc/cpuinfo"))
            {
                if (line.StartsWith("model name", StringComparison.Ordinal))
                    return line[(line.IndexOf(':', StringComparison.Ordinal) + 1)..].Trim();
            }
        }
        catch (IOException)
        {
        }

        return "unknown";
    }

    /// <summary>Writes the table of nanoseconds per operation of every candidate on this CPU, for typical and for class-mixed operands.</summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void TimeTheCandidatesOnTheCoreClr()
    {
        var rng = new Random(99);
        ulong[] ta = new ulong[Rows], tb = new ulong[Rows], tc = new ulong[Rows], ma = new ulong[Rows], mb = new ulong[Rows], mc = new ulong[Rows];
        for (var i = 0; i < Rows; i++)
        {
            ta[i] = SoftDoubleProof.Bits(1.0 + (rng.NextDouble() * 100.0));
            tb[i] = SoftDoubleProof.Bits(0.5 + (rng.NextDouble() * 100.0));
            tc[i] = SoftDoubleProof.Bits(rng.NextDouble() * 100.0);
            ma[i] = SoftDoubleProof.Pattern(rng, rng.Next(SoftDoubleProof.ClassCount));
            mb[i] = SoftDoubleProof.Pattern(rng, rng.Next(SoftDoubleProof.ClassCount));
            mc[i] = SoftDoubleProof.Pattern(rng, rng.Next(SoftDoubleProof.ClassCount));
        }

        var cpu = CpuModel();
        var table = new StringBuilder("operation\tcandidate\troute\ttarget\tns_per_op_typical\tns_per_op_class_mixed\n");
        foreach (var (operation, candidate, run) in Cases)
        {
            var typical = Best(run, ta, tb, tc);
            var mixed = Best(run, ma, mb, mc);
            table.Append(CultureInfo.InvariantCulture, $"{operation}\t{candidate}\tcoreclr\t{cpu}\t{typical:F2}\t{mixed:F2}\n");
        }

        var path = Environment.GetEnvironmentVariable("MATHBLOCKS_SOFTDOUBLE_TIMING_TSV");
        if (!string.IsNullOrEmpty(path))
            File.WriteAllText(path, table.ToString());
        Assert.Contains("div\tnewton", table.ToString(), StringComparison.Ordinal);
    }
}
