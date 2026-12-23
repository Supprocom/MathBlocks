namespace Supprocom.MathBlocks;

// The rule of a masked window row, shared by CoreCLR and the device.
internal static class MathBlockMaskedGather
{
    // Whether the row is computed: the last slot of the window is present and at most maxMissing slots are absent.
    internal static bool IsAdmissible(bool lastPresent, int width, int count, int maxMissing)
    {
        return lastPresent && width - count <= maxMissing;
    }
}
