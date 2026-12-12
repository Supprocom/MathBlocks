namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies the <c>vector.rank@1</c> operation contract.</summary>
public sealed class VectorRankV1BlockTests
{
    /// <summary>Checks the <c>vector.rank@1</c> operation contract.</summary>
    [Fact]
    [Trait("Category", "BlockContract")]
    public void ContractIsValid() => MathBlockFeatureContractAssertions.Verify("vector.rank@1");

    /// <summary>Verifies index-sort midrank assignment matches direct pairwise rank counting bit for bit across widths and value classes.</summary>
    [Fact]
    public void IndexSortRankMatchesDirectPairwiseReferenceBitForBit()
    {
        ulong state = 0x51A7_E3D9_9B42_17C5UL;
        int[] lengths = [0, 1, 2, 3, 7, 8, 9, 15, 16, 17, 63, 64, 65, 89, 256, 257, 513];
        foreach (var length in lengths)
        {
            var data = new float[length];
            for (var trial = 0; trial < 4; trial++)
            {
                for (var index = 0; index < length; index++)
                {
                    var bits = Next(ref state);
                    data[index] = trial switch
                    {
                        0 => ((long)(bits % 2001UL) - 1000L) * 0.125f,
                        1 => ((long)(bits % 7UL) - 3L) * 0.5f,
                        2 => (bits & 3UL) switch { 0 => -0.0f, 1 => +0.0f, 2 => -1e-42f, _ => 1e-42f },
                        _ => ((bits & 1UL) == 0 ? 1f : -1f) * (1e35f * ((bits % 17UL) + 1UL))
                    };
                }

                var actual = MathBlockVectorMath.Rank(data);
                Assert.Equal(length, actual.Length);
                for (var position = 0; position < length; position++)
                {
                    var lower = 0;
                    var equal = 0;
                    for (var other = 0; other < length; other++)
                    {
                        if (data[other] < data[position])
                            lower++;
                        else if (data[other] == data[position])
                            equal++;
                    }

                    var expected = lower + ((equal + 1f) / 2f);
                    Assert.Equal(BitConverter.SingleToInt32Bits(expected), BitConverter.SingleToInt32Bits(actual[position]));
                }
            }
        }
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
