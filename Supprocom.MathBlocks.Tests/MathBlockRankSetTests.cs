namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// The set of ranks of the order-statistic windows (MathBlockRankSet) against a plain sorted list: sets in small clusters with
/// long empty stretches between them, at capacities around the sizes of a word and of what one word of each level covers,
/// after random additions and removals.
/// </summary>
public sealed unsafe class MathBlockRankSetTests
{
    /// <summary>Checks Kth, Next, Previous, Advance, Retreat and CountBelow while members come and go.</summary>
    /// <param name="capacity">The ranks of the set, 0 to capacity - 1.</param>
    [Theory]
    [InlineData(1)]
    [InlineData(63)]
    [InlineData(64)]
    [InlineData(65)]
    [InlineData(4_095)]
    [InlineData(4_096)]
    [InlineData(4_097)]
    [InlineData(262_143)]
    [InlineData(262_144)]
    [InlineData(262_145)]
    [InlineData(800_000)]
    public void TheSetAnswersAsASortedListDoes(int capacity)
    {
        var random = new Random(capacity);
        var words = new ulong[MathBlockRankSet.WordCount(capacity)];
        var counts = new int[MathBlockRankSet.CountLength(capacity)];
        var members = new List<int>();
        fixed (ulong* word = words)
        fixed (int* count = counts)
        {
            MathBlockRankSet.Clear(word, count, capacity);
            for (var round = 0; round < 60; round++)
            {
                // A cluster of neighbours enters, then some members or a whole run of them leave.
                var start = round % 7 == 0 ? 0 : round % 7 == 1 ? capacity - 1 : random.Next(capacity);
                var length = random.Next(1, 200);
                for (var rank = start; rank < capacity && rank < start + length; rank += random.Next(1, 4))
                {
                    var at = members.BinarySearch(rank);
                    if (at >= 0)
                        continue;
                    members.Insert(~at, rank);
                    MathBlockRankSet.Add(word, count, capacity, rank);
                }

                var leaving = round % 5 == 4 ? members.Count / 2 : random.Next(members.Count / 4 + 1);
                var from = random.Next(members.Count - leaving + 1);
                for (var index = 0; index < leaving; index++)
                {
                    var at = round % 5 == 4 ? from : random.Next(members.Count);
                    MathBlockRankSet.Remove(word, count, capacity, members[at]);
                    members.RemoveAt(at);
                }

                Check(word, count, capacity, members, random);
            }

            while (members.Count > 0)
            {
                MathBlockRankSet.Remove(word, count, capacity, members[^1]);
                members.RemoveAt(members.Count - 1);
            }
        }

        Assert.All(words, value => Assert.Equal(0UL, value));
        Assert.All(counts, value => Assert.Equal(0, value));
    }

    private static void Check(ulong* words, int* counts, int capacity, List<int> members, Random random)
    {
        for (var trial = 0; trial < 60 && members.Count > 0; trial++)
        {
            var k = random.Next(members.Count);
            Assert.Equal(members[k], MathBlockRankSet.Kth(words, counts, capacity, k));

            // From a member, from a neighbour of one and from any rank.
            var rank = (trial % 3) switch
            {
                0 => members[k],
                1 => Math.Clamp(members[k] + random.Next(-65, 66), 0, capacity - 1),
                _ => random.Next(capacity)
            };
            var found = members.BinarySearch(rank);
            var below = found >= 0 ? found : ~found;
            var above = found >= 0 ? found + 1 : ~found;
            Assert.Equal(below, MathBlockRankSet.CountBelow(words, counts, capacity, rank));
            if (above < members.Count)
                Assert.Equal(members[above], MathBlockRankSet.Next(words, capacity, rank));
            if (below > 0)
                Assert.Equal(members[below - 1], MathBlockRankSet.Previous(words, capacity, rank));

            var up = trial % 2 == 0 ? members.Count - above : random.Next(members.Count - above + 1);
            Assert.Equal(up == 0 ? rank : members[above + up - 1], MathBlockRankSet.Advance(words, capacity, rank, up));
            var down = trial % 2 == 0 ? below : random.Next(below + 1);
            Assert.Equal(down == 0 ? rank : members[below - down], MathBlockRankSet.Retreat(words, capacity, rank, down));
        }
    }
}
