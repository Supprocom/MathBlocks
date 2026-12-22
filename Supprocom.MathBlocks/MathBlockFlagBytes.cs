using System.Runtime.CompilerServices;

namespace Supprocom.MathBlocks;

// Flags seen as the bytes they are, so that a run of flags is read and written as one word.
internal static class MathBlockFlagBytes
{
    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    internal static ref byte Of(ref bool first)
    {
        // UGG override: UGG4002
        // Why: a bool is one byte holding 0 or 1, so a flag is read and written as that byte.
        return ref Unsafe.As<bool, byte>(ref first);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    internal static T Read<T>(ref byte first)
        where T : unmanaged
    {
        // UGG override: UGG4002
        // Why: every bit pattern of the word is a value, and the caller's loop bound keeps the read inside the flags.
        return Unsafe.ReadUnaligned<T>(ref first);
    }
}
