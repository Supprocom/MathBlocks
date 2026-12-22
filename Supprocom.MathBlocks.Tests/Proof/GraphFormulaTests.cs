using System.Globalization;
using Xunit.Abstractions;

namespace Supprocom.MathBlocks.Tests.Proof;

/// <summary>
/// The comparison behind the graph on the website: three formulas on 1,000,000 fixed rows, each computed by an ordinary CUDA kernel, by ordinary C# and by MathBlocks on CUDA
/// and on CoreCLR. The test counts the rows whose bits differ. For MathBlocks, CUDA against CoreCLR, the count must be 0, with and without fused multiply-add. For the ordinary
/// kernels against ordinary C# it prints the counts and asserts nothing: they belong to the compiler and the machine.
/// To run: <c>dotnet test --filter FullyQualifiedName~GraphFormulaTests</c> on a machine with a CUDA device; the output is in the test log (--logger "console;verbosity=detailed").
/// </summary>
public sealed class GraphFormulaTests(ITestOutputHelper output)
{
    private const int Rows = GraphFormulas.Rows;

    /// <summary>MathBlocks on CUDA equals MathBlocks on CoreCLR on every row of every formula, under NVRTC's defaults and under --fmad=false.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    [Trait("Category", "CudaExecution")]
    public void MathBlocksCUDAEqualsMathBlocksCoreCLROnEveryRowAndTheOrdinaryKernelsAreCounted()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");
        var (x, y) = GraphFormulas.CreateRows();
        var expressions = GraphFormulas.CreatePrograms().Select(MathBlockFusedExpression.Create).ToArray();
        var inputs = new Dictionary<string, MathBlockValue>(StringComparer.Ordinal) { ["x"] = MathBlockValue.Vector(x), ["y"] = MathBlockValue.Vector(y) };
        var ordinaryCSharp = new int[expressions.Length][];
        var mathBlocksCoreClr = new int[expressions.Length][];
        for (var formula = 0; formula < expressions.Length; formula++)
        {
            var current = formula;
            ordinaryCSharp[formula] = [.. Enumerable.Range(0, Rows).Select(row => Bits(GraphFormulas.OrdinaryCSharp(current, x[row], y[row])))];
            var result = expressions[formula].EvaluateCoreCLR(inputs, new Dictionary<string, MathBlockValue>(StringComparer.Ordinal))
                .Outputs["r"];
            Assert.True(result.IsValid, $"MathBlocks on CoreCLR gave an invalid result for {GraphFormulas.Names[formula]}: {result.InvalidReason}");
            mathBlocksCoreClr[formula] = [.. result.AsVector().ToArray().Select(Bits)];
            output.WriteLine($"{GraphFormulas.Names[formula]}: MathBlocks on CoreCLR against ordinary C#: {Describe(mathBlocksCoreClr[formula], ordinaryCSharp[formula], x, y)}");
        }

        var source = GraphFormulas.OrdinaryCuda + string.Concat(expressions.Select(expression => expression.CudaSource + "\n"));
        var mathBlocksDifferences = 0;
        foreach (var fusedMultiplyAdd in new[] { true, false })
        {
            using var session = new ProofDeviceSession(source, "graph-formulas.cu", fusedMultiplyAdd);
            var label = fusedMultiplyAdd ? "default options (fused multiply-add on)" : "--fmad=false";
            var deviceX = session.Allocate(sizeof(float) * (long)Rows);
            var deviceY = session.Allocate(sizeof(float) * (long)Rows);
            ProofDeviceSession.Upload(deviceX, x);
            ProofDeviceSession.Upload(deviceY, y);
            for (var formula = 0; formula < expressions.Length; formula++)
            {
                var ordinary = RunOrdinary(session, formula, deviceX, deviceY);
                var mathBlocks = RunMathBlocks(session, expressions[formula], deviceX, deviceY);
                output.WriteLine($"{label}, {GraphFormulas.Names[formula]}:");
                output.WriteLine($"  ordinary CUDA against ordinary C#: {Describe(ordinary, ordinaryCSharp[formula], x, y)}");
                var own = Describe(mathBlocks, mathBlocksCoreClr[formula], x, y);
                output.WriteLine($"  MathBlocks on CUDA against MathBlocks on CoreCLR: {own}");
                mathBlocksDifferences += mathBlocks.Where((bits, row) => bits != mathBlocksCoreClr[formula][row]).Count();
            }
        }
        Assert.Equal(0, mathBlocksDifferences);
    }

    private static int[] RunOrdinary(ProofDeviceSession session, int formula, ulong deviceX, ulong deviceY)
    {
        var result = session.Allocate(sizeof(float) * (long)Rows);
        ProofDeviceSession.Launch(session.Function($"o{formula + 1}"), session.Arguments(deviceX, deviceY, result, Rows), Rows);
        ProofDeviceSession.Synchronize();
        return ProofDeviceSession.DownloadInts(result, Rows);
    }

    private static int[] RunMathBlocks(ProofDeviceSession session, MathBlockFusedExpression expression, ulong deviceX, ulong deviceY)
    {
        var result = session.Allocate(sizeof(float) * (long)Rows);
        var validity = session.Allocate(sizeof(int) * (long)Rows);
        var invalidMask = session.Allocate(sizeof(ulong));
        ProofDeviceSession.Upload(invalidMask, [0f, 0f]);
        var arguments = session.Arguments(
            session.UploadPointers(deviceX, deviceY),
            0UL,
            0UL,
            (ulong)Rows,
            session.UploadPointers(result),
            session.UploadPointers(validity),
            invalidMask);
        ProofDeviceSession.Launch(session.Function(expression.CudaKernelName), arguments, Rows);
        ProofDeviceSession.Synchronize();
        Assert.True(ProofDeviceSession.DownloadInts(validity, Rows).All(flag => flag != 0), "A MathBlocks row was marked invalid.");
        return ProofDeviceSession.DownloadInts(result, Rows);
    }

    private static int Bits(float value) => BitConverter.SingleToInt32Bits(value);

    // Position on the number line as an integer, so that the distance between two floats in units in the last place is a subtraction.
    private static long Ordered(int bits) => bits < 0 ? int.MinValue - (long)bits : bits;

    // The rows whose bits differ, by size in units in the last place, with the largest; and a check that flipping one bit of one equal row adds exactly one.
    private static string Describe(int[] first, int[] second, float[] x, float[] y)
    {
        var buckets = new int[4];
        var differing = 0;
        long largest = 0;
        var worst = -1;
        var flipRow = -1;
        for (var row = 0; row < Rows; row++)
        {
            if (first[row] == second[row])
            {
                flipRow = flipRow < 0 ? row : flipRow;
                continue;
            }
            differing++;
            var ulps = Math.Abs(Ordered(first[row]) - Ordered(second[row]));
            buckets[ulps == 1 ? 0 : ulps <= 10 ? 1 : ulps <= 100 ? 2 : 3]++;
            if (ulps > largest)
            {
                largest = ulps;
                worst = row;
            }
        }
        var text = string.Create(CultureInfo.InvariantCulture, $"{differing} of {Rows} rows differ (1 ulp {buckets[0]}, 2-10 {buckets[1]}, 11-100 {buckets[2]}, over 100 {buckets[3]})");
        if (worst >= 0)
        {
            text += string.Create(
                CultureInfo.InvariantCulture,
                $"; largest {largest} ulp at row {worst}: x={x[worst]:R} y={y[worst]:R} first={BitConverter.Int32BitsToSingle(first[worst]):R} second={BitConverter.Int32BitsToSingle(second[worst]):R}");
        }
        var flipped = (int[])first.Clone();
        flipped[flipRow] ^= 1;
        var flippedDifferences = Enumerable.Range(0, Rows).Count(row => flipped[row] != second[row]);
        Assert.Equal(differing + 1, flippedDifferences);
        return text;
    }
}
