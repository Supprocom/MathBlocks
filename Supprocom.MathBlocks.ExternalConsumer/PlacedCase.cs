namespace Supprocom.MathBlocks.ExternalConsumer;

// Where one case sits in its chunk's arena: slot numbers (counted from the first slot of the chunk) and byte offsets of payloads.
internal sealed class PlacedCase
{
    public required GateCase Case { get; init; }
    public int FirstSlot { get; set; }
    public int OutputSlot1 { get; set; }
    public int[] ExtraSlots { get; set; } = [];
    public int OutputSlot2 { get; set; }
    public int[] InputCapacity { get; set; } = [];
    public int[] InputPayload { get; set; } = [];
    public int OutputPayload1 { get; set; } = -1;
    public int Scratch1 { get; set; } = -1;
    public int OutputPayload2 { get; set; } = -1;
    public int Scratch2 { get; set; } = -1;
    public int FinalSlot => Case.Chain is null ? OutputSlot1 : OutputSlot2;
    public int FinalPayload => Case.Chain is null ? OutputPayload1 : OutputPayload2;
}
