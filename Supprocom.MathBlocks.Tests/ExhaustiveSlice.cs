using System.Globalization;
using System.Runtime.InteropServices;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Selects slice <see cref="Index"/> of <see cref="Count"/> of an exhaustive input space that is split into chunks. The environment variable MB_EXHAUSTIVE_SLICE holds "k/n"; unset means "0/1", the whole space.
/// The slices of one chunk space are contiguous, disjoint and together complete.
/// </summary>
[StructLayout(LayoutKind.Auto)]
internal readonly struct ExhaustiveSlice
{
    public const string VariableName = "MB_EXHAUSTIVE_SLICE";

    public ExhaustiveSlice(int index, int count)
    {
        if (count < 1 || index < 0 || index >= count)
            throw new ArgumentException(string.Create(CultureInfo.InvariantCulture, $"{VariableName} slice {index}/{count} is invalid: need n >= 1 and 0 <= k < n."));
        Index = index;
        Count = count;
    }

    public int Index { get; }

    public int Count { get; }

    /// <summary>Reads the slice from MB_EXHAUSTIVE_SLICE; throws when it is set and malformed.</summary>
    public static ExhaustiveSlice FromEnvironment() => Parse(Environment.GetEnvironmentVariable(VariableName));

    /// <summary>Parses "k/n"; null or empty is the whole space, 0/1. Anything else that is not two integers with 0 &lt;= k &lt; n and n &gt;= 1 throws.</summary>
    public static ExhaustiveSlice Parse(string? text)
    {
        if (string.IsNullOrEmpty(text))
            return new ExhaustiveSlice(0, 1);
        var slash = text.IndexOf('/', StringComparison.Ordinal);
        if (slash < 0
            || !int.TryParse(text.AsSpan(0, slash), NumberStyles.None, CultureInfo.InvariantCulture, out var index)
            || !int.TryParse(text.AsSpan(slash + 1), NumberStyles.None, CultureInfo.InvariantCulture, out var count))
            throw new FormatException($"{VariableName}='{text}' is malformed: expected k/n with integers 0 <= k < n, for example 2/8.");
        return new ExhaustiveSlice(index, count);
    }

    /// <summary>The chunks [First, End) of a space of <paramref name="chunks"/> chunks that this slice covers; empty (First == End) when there are more slices than chunks.</summary>
    public (int First, int End) Chunks(int chunks) => (
        (int)((long)Index * chunks / Count),
        (int)((long)(Index + 1) * chunks / Count));

    /// <summary>The text "slice k/n".</summary>
    public override string ToString() => string.Create(CultureInfo.InvariantCulture, $"slice {Index}/{Count}");
}
