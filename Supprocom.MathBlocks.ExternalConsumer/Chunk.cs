namespace Supprocom.MathBlocks.ExternalConsumer;

// The cases that one launch runs, and the arena image that holds them. Pointers inside the image are offsets from the arena start;
// the run phase adds the device address of the arena. A chunk of level 0 has children of level 1 that hold the same cases in smaller
// launches, and those have children of level 2 with one case each: when a launch fails (an illegal address ends the CUDA context), the
// run phase runs the children instead, so the failing case is found and named and the others still run.
internal sealed class Chunk
{
    public int Id { get; set; }
    public required int Level { get; init; }
    public PlacedCase[] Cases { get; set; } = [];
    public Chunk[] Children { get; set; } = [];
    public int ArenaBytes { get; set; }
    public int SlotBase { get; set; }
    public int SlotCount { get; set; }

    public string Name => $"L{Level}-{Id:D5}";
}
