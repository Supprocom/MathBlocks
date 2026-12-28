using System.Diagnostics;

namespace Supprocom.MathBlocks;

// One array per input count and thread, so a call that needs an argument array of its operation's arity allocates nothing
// after the first. The table grows to the largest arity seen. A rented array is out of the table until it is returned, so
// a call that reenters gets its own.
internal static class MathBlockArityCache
{
    public static T[] Rent<T>(ref T[]?[]? table, int arity)
    {
        if (table is null || table.Length <= arity)
        {
            // UGG override: UGG7001
            // Why: index arity requires a table length of at least arity + 1 slots (indices 0..arity).
            Array.Resize(ref table, arity + 1);
        }
        var array = table[arity] ?? new T[arity];
        table[arity] = null;
        return array;
    }

    // The array is cleared, so it holds no value alive between calls.
    public static void Return<T>(T[]?[]? table, T[] array)
    {
        array.AsSpan().Clear();
        var target = table ?? throw new UnreachableException("Return is only called after Rent allocates the table.");
        target[array.Length] = array;
    }
}
