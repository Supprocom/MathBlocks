using System.Collections.ObjectModel;
using System.Diagnostics.Tracing;
using System.Reflection;
using System.Runtime.InteropServices;
using Supprocom.MathBlocks.Cuda;
using Driver = Supprocom.MathBlocks.Tests.MathBlockCudaWorkerTestsBaseOpcodeDispatch.CudaDriver;
using static Supprocom.MathBlocks.Tests.LaunchMemory;

namespace Supprocom.MathBlocks.Tests;

/// <summary>Verifies the CUDA device trace bitmask defaults to null, activates live on CUDA, and bridges observed words to MathBlockEvents.</summary>
[Trait("Category", "CudaDevice")]
public sealed class MathBlockDeviceTraceTests
{
    private const string EventSourceName = "Supprocom-MathBlocks";
    private const string TraceFlagsSymbol = "mathblocks_device_trace_flags";
    private const string SetTraceFlagsKernelName = "mathblocks_test_set_trace_flags";
    private const string TraceProbeKernelName = "mathblocks_test_trace_probe";
    private const int TraceWordCount = 8;

    private static readonly string ConsumerKernelSource = string.Join(
        "\n",
        "extern \"C\" __global__ void mathblocks_test_set_trace_flags(unsigned int* flags)",
        "{",
        "    if (blockIdx.x == 0 && threadIdx.x == 0)",
        "        mathblocks_device_trace_flags = flags;",
        "}",
        "",
        "extern \"C\" __global__ void mathblocks_test_trace_probe(",
        "    int branch_site,",
        "    int secondary_branch_site,",
        "    int limit_site,",
        "    int saturation_site,",
        "    int skip_site,",
        "    int input_value,",
        "    int* output_value)",
        "{",
        "    if (blockIdx.x != 0)",
        "        return;",
        "    if (threadIdx.x == 0)",
        "    {",
        "        RecordBranch(branch_site);",
        "        *output_value = (input_value * 3) + 7;",
        "    }",
        "    else if (threadIdx.x == 1)",
        "    {",
        "        RecordLimit(limit_site, 100ll, 64ll);",
        "    }",
        "    else if (threadIdx.x == 2)",
        "    {",
        "        RecordSaturation(saturation_site);",
        "    }",
        "    else if (threadIdx.x == 3)",
        "    {",
        "        RecordSkip(skip_site);",
        "    }",
        "    else if (threadIdx.x == 4)",
        "    {",
        "        RecordBranch(secondary_branch_site);",
        "    }",
        "}",
        "");

    /// <summary>Verifies both generated CUDA modules carry the live-activatable device trace prelude and recorders.</summary>
    [Fact]
    public void DeviceModulesExposeLiveActivatableDeviceTracePrelude()
    {
        AssertTracePreludePresent(MathBlockCudaDeviceModule.Source);
        AssertTracePreludePresent(MathBlockCudaTypeRuleModule.Source);
    }

    /// <summary>Verifies device trace flags default to null, record exact site bits when bound on the CUDA device, emit EventSource observations, and return to null cleanly.</summary>
    [Fact]
    [Trait("Category", "CudaDevice")]
    public void DeviceTraceFlagsDefaultToNullActivateLiveOnCudaAndEmitEventSourceObservations()
    {
        Assert.True(CudaTestDevice.Available, "A CUDA device is required.");

        const int branchSite = 160;
        const int limitSite = 161;
        const int saturationSite = 162;
        const int skipSite = 163;
        const int secondaryBranchSite = 35;
        const uint expectedWord1 = 1u << (secondaryBranchSite & 31);
        const uint expectedWord5 =
            (1u << (branchSite & 31)) |
            (1u << (limitSite & 31)) |
            (1u << (saturationSite & 31)) |
            (1u << (skipSite & 31));

        var module = IntPtr.Zero;
        var setFlagsKernel = IntPtr.Zero;
        var flagsActivated = false;
        var buffers = new List<ulong>(2);
        try
        {
            Driver.Initialize();
            var composedSource = MathBlockCudaTypeRuleModule.Source + "\n" + ConsumerKernelSource;
            var ptx = MathBlockCudaTestPtx.CompileSource(
                composedSource,
                "mathblocks-device-trace-probe.cu",
                MathBlockCudaTestPtx.Architecture);
            Driver.Require(Driver.cuModuleLoadData(out module, ptx), "cuModuleLoadData");
            Driver.Require(Driver.cuModuleGetFunction(out setFlagsKernel, module, SetTraceFlagsKernelName), "cuModuleGetFunction");
            Driver.Require(Driver.cuModuleGetFunction(out var probeKernel, module, TraceProbeKernelName), "cuModuleGetFunction");
            Driver.Require(
                Driver.cuModuleGetGlobal(out var flagsGlobal, out var flagsGlobalBytes, module, TraceFlagsSymbol),
                "cuModuleGetGlobal");

            Assert.NotEqual(0ul, flagsGlobal);
            Assert.Equal((ulong)sizeof(ulong), flagsGlobalBytes.ToUInt64());
            Assert.Equal(0ul, ReadUInt64(flagsGlobal));

            const int flagsByteCount = TraceWordCount * sizeof(uint);
            var flagsBuffer = Allocate(flagsByteCount, buffers);
            var outputDevice = Allocate(sizeof(int), buffers);
            Driver.Require(Driver.cuMemsetD8(flagsBuffer, 0, new UIntPtr(flagsByteCount)), "cuMemsetD8");

            var defaultResult = RunProbe(
                probeKernel,
                branchSite,
                secondaryBranchSite,
                limitSite,
                saturationSite,
                skipSite,
                11,
                outputDevice);
            Assert.Equal(40, defaultResult);
            AssertAllTraceWordsZero(ReadTraceFlags(flagsBuffer, TraceWordCount));

            SetTraceFlags(setFlagsKernel, flagsBuffer);
            flagsActivated = true;
            Assert.Equal(flagsBuffer, ReadUInt64(flagsGlobal));

            var activeResult = RunProbe(
                probeKernel,
                branchSite,
                secondaryBranchSite,
                limitSite,
                saturationSite,
                skipSite,
                19,
                outputDevice);
            Assert.Equal(64, activeResult);

            var observedWords = ReadTraceFlags(flagsBuffer, TraceWordCount);
            AssertObservedBitmasks(observedWords, expectedWord1, expectedWord5);
            AssertObservedEventsEmitted(observedWords, expectedWord1, expectedWord5);

            SetTraceFlags(setFlagsKernel, 0ul);
            flagsActivated = false;
            Assert.Equal(0ul, ReadUInt64(flagsGlobal));

            Driver.Require(Driver.cuMemsetD8(flagsBuffer, 0, new UIntPtr(flagsByteCount)), "cuMemsetD8");
            var resetResult = RunProbe(
                probeKernel,
                branchSite,
                secondaryBranchSite,
                limitSite,
                saturationSite,
                skipSite,
                23,
                outputDevice);
            Assert.Equal(76, resetResult);
            AssertAllTraceWordsZero(ReadTraceFlags(flagsBuffer, TraceWordCount));
        }
        finally
        {
            if (flagsActivated)
                ResetTraceFlagsBestEffort(setFlagsKernel);
            for (var index = 0; index < buffers.Count; index++)
                _ = Driver.cuMemFree(buffers[index]);
            if (module != IntPtr.Zero)
                _ = Driver.cuModuleUnload(module);
        }
    }

    private static void AssertTracePreludePresent(string source)
    {
        Assert.Contains("__device__ unsigned int* mathblocks_device_trace_flags = nullptr;", source, StringComparison.Ordinal);
        Assert.Contains("mathblocks_trace_record(int site_id)", source, StringComparison.Ordinal);
        Assert.Contains("atomicOr(&flags[(site_id >> 5) & 7], 1u << (site_id & 31));", source, StringComparison.Ordinal);
        Assert.Contains("RecordBranch(int site_id)", source, StringComparison.Ordinal);
        Assert.Contains("RecordLimit(int site_id, long long observed, long long limit)", source, StringComparison.Ordinal);
        Assert.Contains("RecordSaturation(int site_id)", source, StringComparison.Ordinal);
        Assert.Contains("RecordSkip(int site_id)", source, StringComparison.Ordinal);
    }

    private static void AssertAllTraceWordsZero(uint[] words)
    {
        Assert.Equal(TraceWordCount, words.Length);
        for (var wordIndex = 0; wordIndex < words.Length; wordIndex++)
            Assert.Equal(0u, words[wordIndex]);
    }

    private static void AssertObservedBitmasks(uint[] observedWords, uint expectedWord1, uint expectedWord5)
    {
        Assert.Equal(TraceWordCount, observedWords.Length);
        for (var wordIndex = 0; wordIndex < observedWords.Length; wordIndex++)
        {
            var expected = wordIndex switch
            {
                1 => expectedWord1,
                5 => expectedWord5,
                _ => 0u
            };
            Assert.Equal(expected, observedWords[wordIndex]);
        }
    }

    private static void AssertObservedEventsEmitted(uint[] observedWords, uint expectedWord1, uint expectedWord5)
    {
        var observeDeviceTraceFlags = BindDeviceTraceFlagsObserved();
        using var listener = new CapturingEventListener();

        for (var wordIndex = 0; wordIndex < observedWords.Length; wordIndex++)
        {
            if (observedWords[wordIndex] != 0u)
                observeDeviceTraceFlags(wordIndex, unchecked((int)observedWords[wordIndex]));
        }

        var recorded = listener.Snapshot();
        var observedEventCount = 0;
        for (var index = 0; index < recorded.Length; index++)
        {
            if (recorded[index].EventId == 8)
                observedEventCount++;
        }

        Assert.Equal(2, observedEventCount);
        Assert.Contains(
            recorded,
            item => item.EventId == 8 &&
                    string.Equals(item.EventName, "DeviceTraceFlagsObserved", StringComparison.Ordinal) &&
                    item.Payload is [1, int mask] &&
                    mask == unchecked((int)expectedWord1));
        Assert.Contains(
            recorded,
            item => item.EventId == 8 &&
                    string.Equals(item.EventName, "DeviceTraceFlagsObserved", StringComparison.Ordinal) &&
                    item.Payload is [5, int mask] &&
                    mask == unchecked((int)expectedWord5));
    }

    private static int RunProbe(
        IntPtr probeKernel,
        int branchSite,
        int secondaryBranchSite,
        int limitSite,
        int saturationSite,
        int skipSite,
        int inputValue,
        ulong outputDevice)
    {
        var host = new List<IntPtr>(7);
        try
        {
            IntPtr[] arguments =
            [
                Box(branchSite, host),
                Box(secondaryBranchSite, host),
                Box(limitSite, host),
                Box(saturationSite, host),
                Box(skipSite, host),
                Box(inputValue, host),
                Box(outputDevice, host)
            ];
            LaunchKernel(probeKernel, 32, arguments);
            return ReadInt32(outputDevice);
        }
        finally
        {
            FreeHost(host);
        }
    }

    private static void SetTraceFlags(IntPtr setFlagsKernel, ulong flagsBuffer)
    {
        var host = new List<IntPtr>(1);
        try
        {
            LaunchKernel(setFlagsKernel, 1, [Box(flagsBuffer, host)]);
        }
        finally
        {
            FreeHost(host);
        }
    }

    private static void ResetTraceFlagsBestEffort(IntPtr setFlagsKernel)
    {
        var hostPointer = Marshal.AllocHGlobal(sizeof(ulong));
        var parameterArray = Marshal.AllocHGlobal(IntPtr.Size);
        try
        {
            Marshal.WriteInt64(hostPointer, 0L);
            Marshal.WriteIntPtr(parameterArray, 0, hostPointer);
            _ = Driver.cuLaunchKernel(setFlagsKernel, 1, 1, 1, 1, 1, 1, 0, IntPtr.Zero, parameterArray, IntPtr.Zero);
            _ = Driver.cuStreamSynchronize(IntPtr.Zero);
        }
        finally
        {
            Marshal.FreeHGlobal(parameterArray);
            Marshal.FreeHGlobal(hostPointer);
        }
    }

    private static void LaunchKernel(IntPtr function, uint blockX, IntPtr[] arguments)
    {
        var parameterArray = Marshal.AllocHGlobal(arguments.Length * IntPtr.Size);
        try
        {
            for (var index = 0; index < arguments.Length; index++)
                Marshal.WriteIntPtr(parameterArray, index * IntPtr.Size, arguments[index]);
            Driver.Require(
                Driver.cuLaunchKernel(function, 1, 1, 1, blockX, 1, 1, 0, IntPtr.Zero, parameterArray, IntPtr.Zero),
                "cuLaunchKernel");
            Driver.Require(Driver.cuStreamSynchronize(IntPtr.Zero), "cuStreamSynchronize");
        }
        finally
        {
            Marshal.FreeHGlobal(parameterArray);
        }
    }

    private static uint[] ReadTraceFlags(ulong flagsBuffer, int wordCount)
    {
        var byteCount = checked(wordCount * sizeof(uint));
        var staging = Marshal.AllocHGlobal(byteCount);
        try
        {
            Driver.Require(
                Driver.cuMemcpyDtoH(staging, flagsBuffer, new UIntPtr((uint)byteCount)),
                "cuMemcpyDtoH");
            var raw = new int[wordCount];
            Marshal.Copy(staging, raw, 0, wordCount);
            var words = new uint[wordCount];
            for (var index = 0; index < wordCount; index++)
                words[index] = unchecked((uint)raw[index]);
            return words;
        }
        finally
        {
            Marshal.FreeHGlobal(staging);
        }
    }

    private static int ReadInt32(ulong devicePointer)
    {
        var staging = Marshal.AllocHGlobal(sizeof(int));
        try
        {
            Driver.Require(
                Driver.cuMemcpyDtoH(staging, devicePointer, new UIntPtr(sizeof(int))),
                "cuMemcpyDtoH");
            return Marshal.ReadInt32(staging);
        }
        finally
        {
            Marshal.FreeHGlobal(staging);
        }
    }

    private static ulong ReadUInt64(ulong devicePointer)
    {
        var staging = Marshal.AllocHGlobal(sizeof(ulong));
        try
        {
            Driver.Require(
                Driver.cuMemcpyDtoH(staging, devicePointer, new UIntPtr(sizeof(ulong))),
                "cuMemcpyDtoH");
            return unchecked((ulong)Marshal.ReadInt64(staging));
        }
        finally
        {
            Marshal.FreeHGlobal(staging);
        }
    }

    private static void FreeHost(List<IntPtr> allocations)
    {
        for (var index = 0; index < allocations.Count; index++)
            Marshal.FreeHGlobal(allocations[index]);
    }

    private static Action<int, int> BindDeviceTraceFlagsObserved()
    {
        var eventsType = typeof(MathBlockDomainOptions).Assembly.GetType(
            "Supprocom.MathBlocks.MathBlockEvents",
            throwOnError: true)
            ?? throw new InvalidOperationException("Supprocom.MathBlocks.MathBlockEvents was not found.");
        var logField = eventsType.GetField("Log", BindingFlags.NonPublic | BindingFlags.Static)
            ?? throw new InvalidOperationException("MathBlockEvents.Log was not found.");
        var logInstance = logField.GetValue(null)
            ?? throw new InvalidOperationException("MathBlockEvents.Log was null.");
        var method = eventsType.GetMethod("DeviceTraceFlagsObserved", BindingFlags.NonPublic | BindingFlags.Instance)
            ?? throw new InvalidOperationException("MathBlockEvents.DeviceTraceFlagsObserved was not found.");
        return method.CreateDelegate<Action<int, int>>(logInstance);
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
