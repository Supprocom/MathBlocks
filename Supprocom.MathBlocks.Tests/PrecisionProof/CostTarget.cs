using System.Runtime.Intrinsics.X86;

namespace Supprocom.MathBlocks.Tests.PrecisionProof;

/// <summary>Names the processor that a cost table was measured on.</summary>
internal static class CostTarget
{
    // UGG override: UGG7001
    // Why: the CPUID leaves of the brand string: the highest extended leaf query and the three leaves that hold the string.
    private const uint HighestExtendedLeaf = 0x8000_0000u, FirstBrandLeaf = 0x8000_0002u, LastBrandLeaf = 0x8000_0004u;

    // UGG override: UGG7001
    // Why: the layout of those leaves: three leaves of four registers of four bytes, in the order eax, ebx, ecx, edx.
    private const int BrandLeaves = 3, RegisterBytes = sizeof(uint), LeafBytes = 4 * RegisterBytes, EcxRegister = 2, EdxRegister = 3;

    /// <summary>
    /// Reads the brand string of the CPU from CPUID (leaves 0x80000002 to 0x80000004), with its runs of spaces made one. A processor that has no such leaves, and every non-x86
    /// one, is "unknown".
    /// </summary>
    internal static string Detect()
    {
        if (!X86Base.IsSupported || X86Base.CpuId(unchecked((int)HighestExtendedLeaf), 0).Eax < unchecked((int)LastBrandLeaf))
            return "unknown";
        var bytes = new byte[BrandLeaves * LeafBytes];
        for (var leaf = 0; leaf < BrandLeaves; leaf++)
        {
            var (eax, ebx, ecx, edx) = X86Base.CpuId(unchecked((int)FirstBrandLeaf) + leaf, 0);
            BitConverter.TryWriteBytes(bytes.AsSpan(leaf * LeafBytes, RegisterBytes), eax);
            BitConverter.TryWriteBytes(bytes.AsSpan((leaf * LeafBytes) + RegisterBytes, RegisterBytes), ebx);
            BitConverter.TryWriteBytes(bytes.AsSpan((leaf * LeafBytes) + (EcxRegister * RegisterBytes), RegisterBytes), ecx);
            BitConverter.TryWriteBytes(bytes.AsSpan((leaf * LeafBytes) + (EdxRegister * RegisterBytes), RegisterBytes), edx);
        }

        var words = System.Text.Encoding.ASCII.GetString(bytes).Replace('\0', ' ').Split(' ', StringSplitOptions.RemoveEmptyEntries);
        return words.Length == 0 ? "unknown" : string.Join(' ', words);
    }
}
