namespace Supprocom.MathBlocks;

// The card's body of MathBlockWindowRoot (Supprocom.MathBlocks/MathBlockWindowRoot.cs): the correctly rounded root of the
// Scalar unit, through the declaration of the Window unit.
internal static class MathBlockWindowRoot
{
    // Without the CudaDevice attribute, so the translator names it after its class: the card has one module for all units.
    public static float Of(float value) => global::WindowModule.mathblocks_square_root(value);
}
