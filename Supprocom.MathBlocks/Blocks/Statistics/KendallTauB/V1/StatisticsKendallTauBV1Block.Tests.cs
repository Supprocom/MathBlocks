namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies the <c>statistics.kendall-tau-b@1</c> operation contract and Knight (1966) merge-sort parity against the direct pairwise reference.</summary>
public sealed class StatisticsKendallTauBV1BlockTests
{
    /// <summary>Checks the <c>statistics.kendall-tau-b@1</c> operation contract.</summary>
    [Fact]
    [Trait("Category", "BlockContract")]
    public void ContractIsValid() => MathBlockFeatureContractAssertions.Verify("statistics.kendall-tau-b@1");

    /// <summary>Checks the <c>statistics.kendall-tau-b@1</c> warm latency bar.</summary>
    [Fact]
    [Trait("Category", "Performance")]
    public void WarmLatencyIsWithinItsBar() => MathBlockFeatureContractAssertions.VerifyWarmLatency("statistics.kendall-tau-b@1");

    /// <summary>Verifies Knight (1966) O(n log n) Kendall tau-b matches the direct pairwise definition bit for bit across edge classes and sizes.</summary>
    [Fact]
    public void KnightMergeSortMatchesDirectPairwiseReferenceBitForBit()
    {
        var state = 0x2026_1209_CAFE_BEEFUL;
        int[] sizes = [0, 1, 2, 3, 4, 7, 12, 33, 89, 256, 300];
        var windowOp = MathBlockCatalog.Standard.Get("window.statistics.kendall-tau-b", 1);
        for (var sizeIndex = 0; sizeIndex < sizes.Length; sizeIndex++)
        {
            var n = sizes[sizeIndex];
            for (var kind = 0; kind < 8; kind++)
            {
                var left = BuildSeries(ref state, n, kind, salt: 0);
                var right = BuildSeries(ref state, n, kind, salt: 1);
                var expected = PairwiseReference(left, right);
                var actual = MathBlockStatistics.KendallTauB(left, right);
                AssertSameBits(expected, actual);

                if (n >= 12)
                {
                    var winVal = windowOp.Evaluate([MathBlockValue.Vector(left), MathBlockValue.Vector(right), MathBlockValue.Scalar(12f), MathBlockValue.Scalar(-7f)]).AsVector();
                    for (var end = 11; end < Math.Min(n, 36); end++)
                    {
                        var refWin = PairwiseReference(left.AsSpan(end - 11, 12), right.AsSpan(end - 11, 12));
                        var expRow = float.IsFinite(refWin) ? refWin : -7f;
                        AssertSameBits(expRow, winVal[end]);
                    }
                }
            }
        }
    }

    private static float[] BuildSeries(ref ulong state, int n, int kind, int salt)
    {
        var values = new float[n];
        for (var i = 0; i < n; i++)
        {
            var word = NextUInt32(ref state);
            var unit = (word & 0x00FF_FFFFu) / 16777216f;
            values[i] = kind switch
            {
                0 => unit * 20f - 10f,
                1 => (word % 4u) - 2f,
                2 => 5.5f,
                3 => salt == 0 ? i : n - i,
                4 => (word & 1u) == 0u ? -0f : 0f,
                5 => BitConverter.Int32BitsToSingle((int)(1u + (word % 0x007F_FFFFu))) * ((word & 1u) == 0u ? -1f : 1f),
                6 => (unit * 2f - 1f) * 3.0e38f,
                _ => (word % 3u) == 0u ? -0f : ((word & 1u) - 0.5f) * 1e-38f
            };
        }

        return values;
    }

    private static uint NextUInt32(ref ulong state)
    {
        state += 0x9E37_79B9_7F4A_7C15UL;
        var z = state;
        z = (z ^ (z >> 30)) * 0xBF58_476D_1CE4_E5B9UL;
        z = (z ^ (z >> 27)) * 0x94D0_49BB_1331_11EBUL;
        return (uint)((z ^ (z >> 31)) >> 32);
    }

    private static float PairwiseReference(ReadOnlySpan<float> left, ReadOnlySpan<float> right)
    {
        long concordant = 0;
        long discordant = 0;
        long leftTies = 0;
        long rightTies = 0;
        for (var first = 0; first < left.Length; first++)
        {
            for (var second = first + 1; second < left.Length; second++)
            {
                var leftSign = MathF.Sign(left[first] - left[second]);
                var rightSign = MathF.Sign(right[first] - right[second]);
                if (leftSign == 0 && rightSign == 0)
                    continue;
                if (leftSign == 0)
                    leftTies++;
                else if (rightSign == 0)
                    rightTies++;
                else if (leftSign == rightSign)
                    concordant++;
                else
                    discordant++;
            }
        }

        return (concordant - discordant) / MathF.Sqrt((float)(concordant + discordant + leftTies) * (concordant + discordant + rightTies));
    }

    private static void AssertSameBits(float expected, float actual)
    {
        if (float.IsNaN(expected))
        {
            Assert.True(float.IsNaN(actual));
            return;
        }

        Assert.Equal(BitConverter.SingleToInt32Bits(expected), BitConverter.SingleToInt32Bits(actual));
    }
}
