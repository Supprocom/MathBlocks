namespace Supprocom.MathBlocks.Tests.Proof;

/// <summary>
/// An independent evaluation of the six sequence operations, written from the design's semantics and not from the library's code: per row it checks the chaining rule
/// of the counts, the availability of every row read, and the arithmetic, and gives the value (the fill where the row is not valid) and the row's validity.
/// The kernel tests also pass it values that a vector cannot hold (NaNs and infinities).
/// </summary>
internal static class SequenceOracle
{
    /// <summary>Runs the named operation with integer parameters: k as <paramref name="first"/> for lead and lag, start and end for the others.</summary>
    internal static (float[] Values, bool[] Valid) Run(string name, float[] series, bool[] availability, float[] counts, long first, long second, float fill = SequenceOps.Fill) =>
        name switch
        {
            "lead" => Lead(series, availability, counts, first, fill),
            SequenceOps.Lag => Lag(series, availability, counts, first, fill),
            SequenceOps.FirstTrue => FirstTrue(series, availability, counts, first, second, fill),
            "sum-over-offsets" => Reduce(series, availability, counts, first, second, sum: true, fill),
            "maximum-over-offsets" => Reduce(series, availability, counts, first, second, sum: false, fill),
            "prefix-difference-over-offsets" => PrefixDifference(series, availability, counts, first, second, fill),
            _ => throw new ArgumentOutOfRangeException(nameof(name), name, "The operation is not one of the six.")
        };

    // Rows t..t+k are chained when t+k exists and counts[t+k] >= k.
    private static (float[] Values, bool[] Valid) Lead(float[] x, bool[] availability, float[] counts, long k, float fill)
    {
        var values = new float[x.Length];
        var valid = new bool[x.Length];
        for (var row = 0; row < x.Length; row++)
        {
            var target = row + k;
            var ok = target < x.Length && counts[(int)target] >= k && availability[(int)target];
            valid[row] = ok;
            values[row] = ok ? x[(int)target] : fill;
        }

        return (values, valid);
    }

    // Rows t-k..t are chained when counts[t] >= k.
    private static (float[] Values, bool[] Valid) Lag(float[] x, bool[] availability, float[] counts, long k, float fill)
    {
        var values = new float[x.Length];
        var valid = new bool[x.Length];
        for (var row = 0; row < x.Length; row++)
        {
            var ok = row >= k && counts[row] >= k && availability[(int)(row - k)];
            valid[row] = ok;
            values[row] = ok ? x[(int)(row - k)] : fill;
        }

        return (values, valid);
    }

    // Offsets are tried in order; an offset that is not reachable or reads an unavailable row invalidates the row, and the first non-zero predicate (negative zero is false) ends the scan.
    private static (float[] Values, bool[] Valid) FirstTrue(float[] p, bool[] availability, float[] counts, long start, long end, float fill)
    {
        var values = new float[p.Length];
        var valid = new bool[p.Length];
        for (var row = 0; row < p.Length; row++)
        {
            var ok = true;
            var result = SequenceOps.NoMatch;
            for (var offset = start; offset <= end; offset++)
            {
                var target = row + offset;
                var reachable = target >= 0 && target < p.Length && (offset < 0 ? counts[row] >= -offset : counts[(int)target] >= offset);
                if (!reachable || !availability[(int)target])
                {
                    ok = false;
                    break;
                }

                if (p[(int)target] != 0f)
                {
                    result = offset;
                    break;
                }
            }

            valid[row] = ok;
            values[row] = ok ? result : fill;
        }

        return (values, valid);
    }

    // The span start..end must lie in the series and be chained, every row in it must be available, and a sum must stay finite at every step. The sum starts at positive zero;
    // the maximum starts at negative infinity and uses Math.Max, which orders negative zero below positive zero.
    // The first NaN of a span keeps its bits: Math.Max leaves the bits of the NaN it returns to the runtime, so that rule is written out.
    private static (float[] Values, bool[] Valid) Reduce(float[] x, bool[] availability, float[] counts, long start, long end, bool sum, float fill)
    {
        var values = new float[x.Length];
        var valid = new bool[x.Length];
        var before = start < 0 ? -start : 0L;
        var after = end > 0 ? end : 0L;
        for (var row = 0; row < x.Length; row++)
        {
            var last = row + after;
            var ok = row + start >= 0 && counts[row] >= before && last < x.Length && counts[(int)last] >= after;
            var result = sum ? 0f : float.NegativeInfinity;
            for (var offset = start; ok && offset <= end; offset++)
            {
                var index = (int)(row + offset);
                if (!availability[index])
                {
                    ok = false;
                }
                else if (sum)
                {
                    result += x[index];
                    ok = float.IsFinite(result);
                }
                else
                {
                    result = float.IsNaN(result) ? result : float.IsNaN(x[index]) ? x[index] : Math.Max(result, x[index]);
                }
            }

            valid[row] = ok;
            values[row] = ok ? result : fill;
        }

        return (values, valid);
    }

    // A segment starts at row 0 and at every row with a zero count. Inside a segment the prefix starts at zero and adds zero for an unavailable row. The window start..end is valid
    // when both ends lie in the row's segment, no unavailable row lies between them, and the difference of the two prefixes is finite.
    private static (float[] Values, bool[] Valid) PrefixDifference(float[] x, bool[] availability, float[] counts, long start, long end, float fill)
    {
        var n = x.Length;

        // An offset past either end of the series selects no row: clamping it keeps row + offset inside the range of a long.
        start = Math.Clamp(start, -n, n);
        end = Math.Clamp(end, -n, n);
        var segmentStart = new int[n];
        var segmentEnd = new int[n];
        var prefixBefore = new float[n];
        var prefixThrough = new float[n];
        var missingBefore = new int[n];
        var missingThrough = new int[n];
        for (var row = 0; row < n; row++)
        {
            var begins = row == 0 || counts[row] == 0f;
            segmentStart[row] = begins ? row : segmentStart[row - 1];
            prefixBefore[row] = begins ? 0f : prefixThrough[row - 1];
            missingBefore[row] = begins ? 0 : missingThrough[row - 1];
            prefixThrough[row] = prefixBefore[row] + (availability[row] ? x[row] : 0f);
            missingThrough[row] = missingBefore[row] + (availability[row] ? 0 : 1);
        }

        for (var row = n - 1; row >= 0; row--)
            segmentEnd[row] = row + 1 < n && counts[row + 1] != 0f ? segmentEnd[row + 1] : row;
        var values = new float[n];
        var valid = new bool[n];
        for (var row = 0; row < n; row++)
        {
            var low = row + start;
            var high = row + end;
            var ok = low >= segmentStart[row] && high <= segmentEnd[row];
            var difference = 0f;
            if (ok)
            {
                difference = prefixThrough[(int)high] - prefixBefore[(int)low];
                ok = missingBefore[(int)low] == missingThrough[(int)high] && float.IsFinite(difference);
            }

            valid[row] = ok;
            values[row] = ok ? difference : fill;
        }

        return (values, valid);
    }
}
