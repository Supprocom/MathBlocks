using System.Reflection;

namespace Supprocom.MathBlocks;

// Test-assembly bridge for linked Core sources (such as MathBlockSoftDouble) so they invoke
// the library's live MathBlockTrace without registering a duplicate EventSource name.
internal static class MathBlockTrace
{
    private static readonly Type LibraryTraceType = typeof(MathBlockCatalog).Assembly
        .GetType("Supprocom.MathBlocks.MathBlockTrace", throwOnError: true)!;

    private static readonly Action<int> RecordBranchDelegate = CreateDelegate<Action<int>>("RecordBranch", [typeof(int)]);

    private static readonly Action<int, long, long> RecordLimitDelegate = CreateDelegate<Action<int, long, long>>(
        "RecordLimit",
        [typeof(int), typeof(long), typeof(long)]);

    private static readonly Action<int> RecordSaturationDelegate = CreateDelegate<Action<int>>("RecordSaturation", [typeof(int)]);

    private static readonly Action<int> RecordSkipDelegate = CreateDelegate<Action<int>>("RecordSkip", [typeof(int)]);

    internal static void RecordBranch(int siteId) => RecordBranchDelegate(siteId);

    internal static void RecordLimit(int siteId, long observed, long limit) => RecordLimitDelegate(siteId, observed, limit);

    internal static void RecordSaturation(int siteId) => RecordSaturationDelegate(siteId);

    internal static void RecordSkip(int siteId) => RecordSkipDelegate(siteId);

    private static TDelegate CreateDelegate<TDelegate>(string methodName, Type[] parameterTypes)
        where TDelegate : Delegate =>
        (TDelegate)Delegate.CreateDelegate(
            typeof(TDelegate),
            LibraryTraceType.GetMethod(methodName, BindingFlags.Static | BindingFlags.NonPublic, parameterTypes)!);
}
