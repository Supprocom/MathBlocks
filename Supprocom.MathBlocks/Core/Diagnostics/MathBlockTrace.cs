using System.Runtime.CompilerServices;

namespace Supprocom.MathBlocks;

internal static class MathBlockTrace
{
    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    internal static void RecordBranch(int siteId)
    {
        if (MathBlockEvents.Log.IsEnabled())
            MathBlockEvents.Log.NumericBranchTaken(siteId);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    internal static void RecordLimit(int siteId, long observed, long limit)
    {
        if (MathBlockEvents.Log.IsEnabled())
            MathBlockEvents.Log.LimitReached(siteId, observed, limit);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    internal static void RecordSaturation(int siteId)
    {
        if (MathBlockEvents.Log.IsEnabled())
            MathBlockEvents.Log.ValueSaturated(siteId);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    internal static void RecordSkip(int siteId)
    {
        if (MathBlockEvents.Log.IsEnabled())
            MathBlockEvents.Log.WorkSkipped(siteId);
    }
}
