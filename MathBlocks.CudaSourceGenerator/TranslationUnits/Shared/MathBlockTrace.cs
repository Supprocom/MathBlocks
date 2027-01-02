using System;
using Supprocom.CSharp2CUDA;

namespace Supprocom.MathBlocks;

// The card's body of Supprocom.MathBlocks/Core/Diagnostics/MathBlockTrace.cs.
// Each recorder is declared [CudaExternal] so every translation unit emits direct calls to the
// single header-defined inline device functions (backed by mathblocks_device_trace_flags)
// without emitting duplicate device symbols across units.
internal static class MathBlockTrace
{
    [CudaExternal]
    internal static void RecordBranch(int siteId) => throw new NotSupportedException();

    [CudaExternal]
    internal static void RecordLimit(int siteId, long observed, long limit) => throw new NotSupportedException();

    [CudaExternal]
    internal static void RecordSaturation(int siteId) => throw new NotSupportedException();

    [CudaExternal]
    internal static void RecordSkip(int siteId) => throw new NotSupportedException();
}
