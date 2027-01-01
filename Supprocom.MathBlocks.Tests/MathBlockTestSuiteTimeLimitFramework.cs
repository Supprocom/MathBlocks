using System.Diagnostics;
using System.Globalization;
using System.Reflection;
using System.Text;
using Xunit.Abstractions;
using Xunit.Sdk;

[assembly: Xunit.TestFramework("Supprocom.MathBlocks.Tests.MathBlockTestSuiteTimeLimitFramework", "Supprocom.MathBlocks.Tests")]

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Enforces a hard 30-minute execution time limit on every <c>Supprocom.MathBlocks.Tests</c> run by terminating the test host process
/// from a dedicated background watchdog thread if the suite has not finished before the deadline. A run that finishes after
/// more than 15 minutes prints one line that says so.
/// </summary>
public sealed class MathBlockTestSuiteTimeLimitFramework : XunitTestFramework
{
    // UGG override: UGG7001
    // Why: hard 30-minute limit on the entire test suite run.
    internal const int MaximumDurationMinutes = 30;

    internal static readonly TimeSpan MaximumDuration = TimeSpan.FromMinutes(MaximumDurationMinutes);

    // UGG override: UGG7001
    // Why: a full run above 15 minutes passes, and its line says that the next patch should make the tests faster.
    internal static readonly TimeSpan NotedDuration = TimeSpan.FromMinutes(15);

    // UGG override: UGG7001
    // Why: half-second polling interval for the dedicated time-limit watchdog thread.
    private static readonly TimeSpan PollInterval = TimeSpan.FromMilliseconds(500);

    private readonly WatchdogState state;

    /// <summary>Initializes the test framework and starts the 30-minute suite watchdog thread.</summary>
    public MathBlockTestSuiteTimeLimitFramework(IMessageSink messageSink)
        : base(messageSink)
    {
        var startedAt = Stopwatch.GetTimestamp();
        var watchdogState = new WatchdogState(startedAt);
        state = watchdogState;
#pragma warning disable CA2000 // Disposed by Xunit.Sdk.TestFramework.DisposalTracker in TestFramework.Dispose().
        DisposalTracker.Add(new DiscoveryCompletionGuard(watchdogState));
#pragma warning restore CA2000

        var watchdog = new Thread(() => EnforceTimeLimit(startedAt, watchdogState))
        {
            IsBackground = true,
            Name = "MathBlockTestSuiteTimeLimit"
        };
        watchdog.Start();
    }

    /// <inheritdoc />
    protected override ITestFrameworkExecutor CreateExecutor(AssemblyName assemblyName) =>
        new TimeLimitExecutor(assemblyName, SourceInformationProvider, DiagnosticMessageSink, state);

    // The line for a finished run, or null for one that took no more than 15 minutes.
    internal static string? SlowRunNote(TimeSpan elapsed) => elapsed <= NotedDuration
        ? null
        : string.Create(
            CultureInfo.InvariantCulture,
            $"SLOW TEST RUN: Supprocom.MathBlocks.Tests took {elapsed.TotalMinutes:F1} minutes, more than {NotedDuration.TotalMinutes:F0}. The next patch should make the tests faster.");

    private static void EnforceTimeLimit(long startedAt, WatchdogState state)
    {
        while (!state.IsCompleted)
        {
            var elapsed = Stopwatch.GetElapsedTime(startedAt);
            if (elapsed >= MaximumDuration)
            {
                AbortOnTimeLimit(elapsed);
                return;
            }

            var remaining = MaximumDuration - elapsed;
            Thread.Sleep(remaining < PollInterval ? remaining : PollInterval);
        }
    }

    private static void AbortOnTimeLimit(TimeSpan elapsed)
    {
        try
        {
            var message = string.Create(
                CultureInfo.InvariantCulture,
                $"CRITICAL ERROR: Supprocom.MathBlocks.Tests exceeded the {MaximumDurationMinutes}-minute test suite time limit ({MaximumDuration:c}); elapsed {elapsed:c}. Terminating the test run.{Environment.NewLine}");
            var bytes = Encoding.UTF8.GetBytes(message);
            using var standardError = Console.OpenStandardError();
            standardError.Write(bytes);
            standardError.Flush();
        }
        finally
        {
            using var currentProcess = Process.GetCurrentProcess();
            currentProcess.Kill();
        }
    }

    private sealed class WatchdogState(long startedAt)
    {
        private int executionStarted;
        private int completed;

        public TimeSpan Elapsed => Stopwatch.GetElapsedTime(startedAt);

        public bool IsCompleted => Volatile.Read(ref completed) != 0;

        public void MarkExecutionStarted() => Volatile.Write(ref executionStarted, 1);

        public void MarkCompleted() => Volatile.Write(ref completed, 1);

        public void MarkDiscoveryCompletedIfNotExecuting()
        {
            if (Volatile.Read(ref executionStarted) == 0)
                _ = Interlocked.CompareExchange(ref completed, 1, 0);
        }
    }

    private sealed class DiscoveryCompletionGuard(WatchdogState state) : IDisposable
    {
        public void Dispose() => state.MarkDiscoveryCompletedIfNotExecuting();
    }

    private sealed class TimeLimitExecutor(
        AssemblyName assemblyName,
        ISourceInformationProvider sourceInformationProvider,
        IMessageSink diagnosticMessageSink,
        WatchdogState state) : XunitTestFrameworkExecutor(assemblyName, sourceInformationProvider, diagnosticMessageSink)
    {
        protected override void RunTestCases(
            IEnumerable<IXunitTestCase> testCases,
            IMessageSink executionMessageSink,
            ITestFrameworkExecutionOptions executionOptions)
        {
            state.MarkExecutionStarted();
            var sink = new CompletionMessageSink(executionMessageSink, DiagnosticMessageSink, state);
            base.RunTestCases(testCases, sink, executionOptions);
        }
    }

    private sealed class CompletionMessageSink(IMessageSink inner, IMessageSink diagnostics, WatchdogState state) : LongLivedMarshalByRefObject, IMessageSink
    {
        public bool OnMessage(IMessageSinkMessage message)
        {
            var result = inner.OnMessage(message);
            if (message is ITestAssemblyFinished)
            {
                state.MarkCompleted();
                if (SlowRunNote(state.Elapsed) is { } note)
                    _ = diagnostics.OnMessage(new DiagnosticMessage(note));
            }

            return result;
        }
    }
}
