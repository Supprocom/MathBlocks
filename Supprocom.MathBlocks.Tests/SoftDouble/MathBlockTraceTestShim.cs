using System.Reflection;

namespace Supprocom.MathBlocks;

// Test-assembly bridge for linked Core sources (such as MathBlockSoftDouble) so they invoke
// the library's live MathBlockTrace without registering a duplicate EventSource name.
internal static class MathBlockTrace
{
    private static readonly Action<int> RecordSaturationDelegate = (Action<int>)Delegate.CreateDelegate(
        typeof(Action<int>),
        typeof(MathBlockCatalog).Assembly
            .GetType("Supprocom.MathBlocks.MathBlockTrace", throwOnError: true)!
            .GetMethod("RecordSaturation", BindingFlags.Static | BindingFlags.NonPublic, [typeof(int)])!);

    internal static void RecordSaturation(int siteId) => RecordSaturationDelegate(siteId);
}
