using System.Runtime.InteropServices;
using Driver = Supprocom.MathBlocks.Tests.MathBlockCudaWorkerTestsBaseOpcodeDispatch.CudaDriver;

namespace Supprocom.MathBlocks.Tests;

/// <summary>The memory of a test's own kernel launch: device buffers and host cells that hold the parameters, each recorded in a list for the caller to free.</summary>
internal static class LaunchMemory
{
    /// <summary>Allocates a device buffer of the given bytes.</summary>
    internal static ulong Allocate(int bytes, List<ulong> buffers)
    {
        Driver.Require(Driver.cuMemAlloc(out var pointer, new UIntPtr((uint)bytes)), "cuMemAlloc");
        buffers.Add(pointer);
        return pointer;
    }

    /// <summary>Puts an int parameter in a host cell.</summary>
    internal static IntPtr Box(int value, List<IntPtr> host)
    {
        var pointer = Marshal.AllocHGlobal(sizeof(int));
        Marshal.WriteInt32(pointer, value);
        host.Add(pointer);
        return pointer;
    }

    /// <summary>Puts a float parameter in a host cell.</summary>
    internal static IntPtr Box(float value, List<IntPtr> host)
    {
        var pointer = Marshal.AllocHGlobal(sizeof(float));
        Marshal.WriteInt32(pointer, BitConverter.SingleToInt32Bits(value));
        host.Add(pointer);
        return pointer;
    }

    /// <summary>Puts a pointer or other 64-bit parameter in a host cell.</summary>
    internal static IntPtr Box(ulong value, List<IntPtr> host)
    {
        var pointer = Marshal.AllocHGlobal(sizeof(ulong));
        Marshal.WriteInt64(pointer, unchecked((long)value));
        host.Add(pointer);
        return pointer;
    }
}
