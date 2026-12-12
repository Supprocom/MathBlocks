namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies the <c>statistics.spearman-correlation@1</c> operation contract.</summary>
public sealed class StatisticsSpearmanCorrelationV1BlockTests
{
    /// <summary>Checks the <c>statistics.spearman-correlation@1</c> operation contract.</summary>
    [Fact]
    [Trait("Category", "BlockContract")]
    public void ContractIsValid() => MathBlockFeatureContractAssertions.Verify("statistics.spearman-correlation@1");

    /// <summary>Verifies zero-allocation Spearman correlation and small-window fast path match PearsonCorrelation(Rank(x), Rank(y)) bit for bit across widths up to 4,100.</summary>
    [Fact]
    public void FusedSpearmanMatchesReferencePearsonOfDirectRanksBitForBit()
    {
        ulong state = 0x2C9F_6E1B_83D4_A705UL;
        int[] lengths = [1, 2, 3, 8, 12, 16, 17, 63, 64, 65, 89, 256, 513, 4100];
        foreach (var length in lengths)
        {
            var left = new float[length];
            var right = new float[length];
            var trials = length > 1000 ? 1 : 4;
            for (var trial = 0; trial < trials; trial++)
            {
                for (var index = 0; index < length; index++)
                {
                    left[index] = Sample(ref state, trial);
                    right[index] = Sample(ref state, trial);
                }

                var expected = MathBlockStatistics.PearsonCorrelation(DirectRanks(left), DirectRanks(right));
                var actual = MathBlockStatistics.SpearmanCorrelation(left, right);
                Assert.Equal(BitConverter.SingleToInt32Bits(expected), BitConverter.SingleToInt32Bits(actual));
                if (length <= 16)
                {
                    var windowed = MathBlockWindowTestSupport.Windowed
                        .Get("window.statistics.spearman-correlation")
                        .Evaluate([MathBlockValue.Vector(left), MathBlockValue.Vector(right), MathBlockValue.Scalar(length), MathBlockValue.Scalar(0f)])
                        .AsVector()
                        .Span[length - 1];
                    if (float.IsFinite(expected))
                        Assert.Equal(BitConverter.SingleToInt32Bits(expected), BitConverter.SingleToInt32Bits(windowed));
                }
            }
        }
    }

    private static float Sample(ref ulong state, int trial)
    {
        var bits = Next(ref state);
        return trial switch
        {
            0 => ((long)(bits % 4001UL) - 2000L) * 0.0625f,
            1 => ((long)(bits % 5UL) - 2L) * 0.5f,
            2 => (bits & 3UL) switch { 0 => -0.0f, 1 => +0.0f, 2 => -1e-41f, _ => 1e-41f },
            _ => ((bits & 1UL) == 0 ? 1f : -1f) * (1e30f * ((bits % 23UL) + 1UL))
        };
    }

    private static float[] DirectRanks(float[] values)
    {
        var result = new float[values.Length];
        for (var position = 0; position < values.Length; position++)
        {
            var lower = 0;
            var equal = 0;
            for (var other = 0; other < values.Length; other++)
            {
                if (values[other] < values[position])
                    lower++;
                else if (values[other] == values[position])
                    equal++;
            }

            result[position] = lower + ((equal + 1f) / 2f);
        }

        return result;
    }

    private static ulong Next(ref ulong state)
    {
        state += 0x9E37_79B9_7F4A_7C15UL;
        var z = state;
        z = (z ^ (z >> 30)) * 0xBF58_476D_1CE4_E5B9UL;
        z = (z ^ (z >> 27)) * 0x94D0_49BB_1331_11EBUL;
        return z ^ (z >> 31);
    }
}
