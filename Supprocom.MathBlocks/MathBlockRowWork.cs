namespace Supprocom.MathBlocks;

// The work of one row of a kernel, from the lightest to the heaviest.
internal enum MathBlockRowWork
{
    NotAsked,
    Block,
    EachRow,
    Iterating
}
