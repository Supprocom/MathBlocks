using System.Collections.ObjectModel;
using System.Diagnostics.Tracing;
using System.Reflection;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies live-activatable diagnostics events and traced configuration defaults.</summary>
public sealed class MathBlockDiagnosticsEventsTests
{
    private const string EventSourceName = "Supprocom-MathBlocks";

    /// <summary>Verifies reading unset option properties emits ConfigDefaultApplied events naming each property.</summary>
    [Fact]
    public void UnsetOptionPropertiesEmitConfigDefaultAppliedEvents()
    {
        using var listener = new CapturingEventListener();
        var domain = new MathBlockDomainOptions();
        var interchange = new MathBlockFormulaInterchangeOptions();

        Assert.Equal(20, domain.MaximumExplicitSubsetSize);
        Assert.Equal(2e-6f, domain.IncompleteBetaTolerance);
        Assert.Equal(MathBlockNonConvergencePolicy.Estimate, domain.IncompleteBetaNonConvergence);
        Assert.Equal(6 * 16 * 1024 * 1024, interchange.MaximumDocumentCharacters);
        Assert.Equal(256, interchange.MaximumExpressionDepth);
        Assert.False(interchange.RequireCanonicalSource);

        var recorded = listener.Snapshot();
        AssertConfigDefaultEvent(recorded, nameof(MathBlockDomainOptions.MaximumExplicitSubsetSize), 20L);
        AssertConfigDefaultEvent(
            recorded,
            nameof(MathBlockDomainOptions.IncompleteBetaTolerance),
            BitConverter.SingleToInt32Bits(2e-6f));
        AssertConfigDefaultEvent(
            recorded,
            nameof(MathBlockDomainOptions.IncompleteBetaNonConvergence),
            (long)MathBlockNonConvergencePolicy.Estimate);
        AssertConfigDefaultEvent(
            recorded,
            nameof(MathBlockFormulaInterchangeOptions.MaximumDocumentCharacters),
            6L * 16 * 1024 * 1024);
        AssertConfigDefaultEvent(recorded, nameof(MathBlockFormulaInterchangeOptions.MaximumExpressionDepth), 256L);
        AssertConfigDefaultEvent(recorded, nameof(MathBlockFormulaInterchangeOptions.RequireCanonicalSource), 0L);
    }

    /// <summary>Verifies reading explicitly initialized option properties does not emit ConfigDefaultApplied for those properties.</summary>
    [Fact]
    public void ExplicitlyInitializedOptionPropertiesDoNotEmitConfigDefaultAppliedEvents()
    {
        using var listener = new CapturingEventListener();
        var domain = new MathBlockDomainOptions { MaximumMatrixSize = 16 };
        var interchange = new MathBlockFormulaInterchangeOptions
        {
            MaximumExpressionDepth = 64,
            RequireCanonicalSource = true
        };

        Assert.Equal(16, domain.MaximumMatrixSize);
        Assert.Equal(64, interchange.MaximumExpressionDepth);
        Assert.True(interchange.RequireCanonicalSource);

        var recorded = listener.Snapshot();
        Assert.DoesNotContain(
            recorded,
            item => item.EventId == 1 &&
                    item.Payload.Length >= 1 &&
                    string.Equals(item.Payload[0] as string, nameof(MathBlockDomainOptions.MaximumMatrixSize), StringComparison.Ordinal));
        Assert.DoesNotContain(
            recorded,
            item => item.EventId == 1 &&
                    item.Payload.Length >= 1 &&
                    string.Equals(item.Payload[0] as string, nameof(MathBlockFormulaInterchangeOptions.MaximumExpressionDepth), StringComparison.Ordinal));
        Assert.DoesNotContain(
            recorded,
            item => item.EventId == 1 &&
                    item.Payload.Length >= 1 &&
                    string.Equals(item.Payload[0] as string, nameof(MathBlockFormulaInterchangeOptions.RequireCanonicalSource), StringComparison.Ordinal));
    }

    /// <summary>Verifies MathBlockTrace recorders emit the matching MathBlockEvents entries when enabled.</summary>
    [Fact]
    public void MathBlockTraceRecordersEmitMatchingEventsWhenEnabled()
    {
        var recordBranch = BindTraceMethod<Action<int>>("RecordBranch");
        var recordLimit = BindTraceMethod<Action<int, long, long>>("RecordLimit");
        var recordSaturation = BindTraceMethod<Action<int>>("RecordSaturation");
        var recordSkip = BindTraceMethod<Action<int>>("RecordSkip");

        using var listener = new CapturingEventListener();
        recordBranch(101);
        recordLimit(102, 50L, 48L);
        recordSaturation(103);
        recordSkip(104);

        var recorded = listener.Snapshot();
        Assert.Contains(
            recorded,
            item => item.EventId == 5 &&
                    string.Equals(item.EventName, "NumericBranchTaken", StringComparison.Ordinal) &&
                    item.Payload is [101]);
        Assert.Contains(
            recorded,
            item => item.EventId == 9 &&
                    string.Equals(item.EventName, "LimitReached", StringComparison.Ordinal) &&
                    item.Payload is [102, 50L, 48L]);
        Assert.Contains(
            recorded,
            item => item.EventId == 6 &&
                    string.Equals(item.EventName, "ValueSaturated", StringComparison.Ordinal) &&
                    item.Payload is [103]);
        Assert.Contains(
            recorded,
            item => item.EventId == 7 &&
                    string.Equals(item.EventName, "WorkSkipped", StringComparison.Ordinal) &&
                    item.Payload is [104]);
    }

    /// <summary>Verifies MathBlockTrace.RecordBranch allocates zero bytes when no listener is attached.</summary>
    [Fact]
    public void MathBlockTraceRecordBranchAllocatesZeroBytesWhenDisabled()
    {
        var recordBranch = BindTraceMethod<Action<int>>("RecordBranch");
        recordBranch(1);

        var smallest = long.MaxValue;
        for (var round = 0; round < 3; round++)
        {
            var before = GC.GetAllocatedBytesForCurrentThread();
            for (var index = 0; index < 256; index++)
                recordBranch(index);
            var allocated = GC.GetAllocatedBytesForCurrentThread() - before;
            if (allocated < smallest)
                smallest = allocated;
        }

        Assert.Equal(0L, smallest);
    }

    private static void AssertConfigDefaultEvent(RecordedEvent[] recorded, string propertyName, long expectedValue)
    {
        Assert.Contains(
            recorded,
            item => item.EventId == 1 &&
                    string.Equals(item.EventName, "ConfigDefaultApplied", StringComparison.Ordinal) &&
                    item.Payload.Length == 2 &&
                    string.Equals(item.Payload[0] as string, propertyName, StringComparison.Ordinal) &&
                    item.Payload[1] is long value &&
                    value == expectedValue);
    }

    private static TDelegate BindTraceMethod<TDelegate>(string methodName) where TDelegate : Delegate
    {
        var traceType = typeof(MathBlockDomainOptions).Assembly.GetType(
            "Supprocom.MathBlocks.MathBlockTrace",
            throwOnError: true)
            ?? throw new InvalidOperationException("Supprocom.MathBlocks.MathBlockTrace was not found.");
        var method = traceType.GetMethod(methodName, BindingFlags.NonPublic | BindingFlags.Static)
            ?? throw new InvalidOperationException($"MathBlockTrace.{methodName} was not found.");
        return method.CreateDelegate<TDelegate>();
    }

    private sealed record RecordedEvent(int EventId, string EventName, object?[] Payload);

    private sealed class CapturingEventListener : EventListener
    {
        private readonly int ownerThreadId = Environment.CurrentManagedThreadId;
        private readonly Lock gate = new();
        private readonly List<RecordedEvent> events = [];

        protected override void OnEventSourceCreated(EventSource eventSource)
        {
            if (string.Equals(eventSource.Name, EventSourceName, StringComparison.Ordinal))
                EnableEvents(eventSource, EventLevel.Verbose);
        }

        protected override void OnEventWritten(EventWrittenEventArgs eventData)
        {
            if (Environment.CurrentManagedThreadId != ownerThreadId)
                return;
            if (!string.Equals(eventData.EventSource.Name, EventSourceName, StringComparison.Ordinal))
                return;

            var payload = CopyPayload(eventData.Payload);
            lock (gate)
                events.Add(new RecordedEvent(eventData.EventId, eventData.EventName ?? string.Empty, payload));
        }

        internal RecordedEvent[] Snapshot()
        {
            lock (gate)
                return [.. events];
        }

        private static object?[] CopyPayload(ReadOnlyCollection<object?>? values)
        {
            if (values is null || values.Count == 0)
                return [];
            var copy = new object?[values.Count];
            for (var index = 0; index < values.Count; index++)
                copy[index] = values[index];
            return copy;
        }
    }
}
