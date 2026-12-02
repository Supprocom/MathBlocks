using System.Reflection;
using Supprocom.MathBlocks.Cuda;
using Supprocom.MathBlocks.Tests.Proof;

namespace Supprocom.MathBlocks.Tests.PrecisionProof;

/// <summary>
/// CUDA events on the stream of a resident program, so the time is the device's own for the launches between <see cref="Begin"/> and <see cref="End"/>, like the other device timing of the proof
/// (<see cref="VectorBlockDevice"/>). The program's stream is private and was created non-blocking, so events on the default stream would not bracket it; it is read by reflection.
/// </summary>
internal sealed class CostEventTimer : IDisposable
{
    private readonly IntPtr stream;
    private readonly IntPtr started;
    private readonly IntPtr finished;

    private CostEventTimer(IntPtr stream)
    {
        this.stream = stream;
        VectorBlockDriver.Initialize();
        VectorBlockDriver.Require(VectorBlockDriver.cuEventCreate(out started, 0), "cuEventCreate");
        VectorBlockDriver.Require(VectorBlockDriver.cuEventCreate(out finished, 0), "cuEventCreate");
    }

    /// <summary>Creates the timer for a program, or returns null when the program's stream cannot be read (the caller then times with a stopwatch and says so in the timer column).</summary>
    internal static CostEventTimer? TryCreate(MathBlocksCUDAProgram program)
    {
        var field = typeof(MathBlocksCUDAProgram).GetField("stream", BindingFlags.Instance | BindingFlags.NonPublic);
        return field?.GetValue(program) is IntPtr handle && handle != IntPtr.Zero ? new CostEventTimer(handle) : null;
    }

    /// <summary>Records the start event on the program's stream.</summary>
    internal void Begin() => VectorBlockDriver.Require(VectorBlockDriver.cuEventRecord(started, stream), "cuEventRecord");

    /// <summary>Records the end event, waits for it and returns the milliseconds since <see cref="Begin"/>.</summary>
    internal double End()
    {
        VectorBlockDriver.Require(VectorBlockDriver.cuEventRecord(finished, stream), "cuEventRecord");
        VectorBlockDriver.Require(VectorBlockDriver.cuEventSynchronize(finished), "cuEventSynchronize");
        VectorBlockDriver.Require(VectorBlockDriver.cuEventElapsedTime(out var milliseconds, started, finished), "cuEventElapsedTime");
        return milliseconds;
    }

    /// <summary>Destroys the events.</summary>
    public void Dispose()
    {
        _ = VectorBlockDriver.cuEventDestroy(started);
        _ = VectorBlockDriver.cuEventDestroy(finished);
    }
}
