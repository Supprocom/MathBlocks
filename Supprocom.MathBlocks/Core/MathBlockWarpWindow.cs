namespace Supprocom.MathBlocks;

// How the threads of a warp share one window, slot by slot (window.statistics.spearman-correlation), one source for the
// plan and the device.
internal static class MathBlockWarpWindow
{
    // The threads that share one window: the 32 of a warp when the block size is a multiple of 32, and one otherwise.
    public static int Lanes(int blockSize)
    {
        return blockSize % 32 == 0 ? 32 : 1;
    }

    // The most slots of a window of width members that one of those threads does.
    public static long Slots(long width, int blockSize)
    {
        int lanes = Lanes(blockSize);
        return (width + lanes - 1L) / lanes;
    }
}
