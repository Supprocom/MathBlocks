using System.Runtime.CompilerServices;

namespace Supprocom.MathBlocks;

// Flags seen as the bytes they are, so that a run of flags is read and written as one word.
internal static class MathBlockFlagBytes
{
    // A bool is one byte holding 0 or 1, so a flag is read and written as that byte.
    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    [UnnecessaryGuardGuard.GuardBoundary]
    internal static ref byte Of(ref bool first) => ref Unsafe.As<bool, byte>(ref first);

    // Every bit pattern of the word is a value, and the caller's loop bound keeps the read inside the flags.
    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    [UnnecessaryGuardGuard.GuardBoundary]
    internal static T Read<T>(ref byte first)
        where T : unmanaged => Unsafe.ReadUnaligned<T>(ref first);
}
