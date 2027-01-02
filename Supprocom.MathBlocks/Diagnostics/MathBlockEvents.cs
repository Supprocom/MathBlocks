using System.Diagnostics.Tracing;

namespace Supprocom.MathBlocks;

[EventSource(Name = "Supprocom-MathBlocks")]
internal sealed class MathBlockEvents : EventSource
{
    internal static readonly MathBlockEvents Log = new();

    private MathBlockEvents()
    {
    }

    [Event(1, Level = EventLevel.Informational)]
    internal void ConfigDefaultApplied(string setting, long value) => WriteEvent(1, setting, value);

    [Event(2, Level = EventLevel.Informational)]
    internal void ConfigDefaultTextApplied(string setting, string value) => WriteEvent(2, setting, value);

    [Event(3, Level = EventLevel.Verbose)]
    internal void ConfigLimitReached(string setting, long observed, long limit) => WriteEvent(3, setting, observed, limit);

    [Event(4, Level = EventLevel.Warning)]
    internal void OperationEvaluationFailed(string identity, string exceptionType) => WriteEvent(4, identity, exceptionType);

    [Event(5, Level = EventLevel.Verbose)]
    internal void NumericBranchTaken(int siteId) => WriteEvent(5, siteId);

    [Event(6, Level = EventLevel.Verbose)]
    internal void ValueSaturated(int siteId) => WriteEvent(6, siteId);

    [Event(7, Level = EventLevel.Verbose)]
    internal void WorkSkipped(int siteId) => WriteEvent(7, siteId);

    [Event(8, Level = EventLevel.Verbose)]
    internal void DeviceTraceFlagsObserved(int wordIndex, int mask) => WriteEvent(8, wordIndex, mask);

    [Event(9, Level = EventLevel.Verbose)]
    internal void LimitReached(int siteId, long observed, long limit) => WriteEvent(9, siteId, observed, limit);
}
