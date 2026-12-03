namespace Supprocom.MathBlocks.Tests.PrecisionProof;

/// <summary>
/// A source of real PatternResearcher columns for the Real class of the cost matrix. Implementations read only /home/claude/data/patternresearcher or /home/claude/data/cbtf and only rows dated before 2024-12-20,
/// and throw on anything else (<see cref="RealDataLoader"/>). TODO(I1): the layout under /home/claude/data/patternresearcher is not clear from its folder names (dated run folders of 2026, clean, locks, caches),
/// so only the cbtf frames are implemented; a source for PatternResearcher's own column files needs the Supervisor to name the files and their format.
/// </summary>
internal interface IRealColumnSource
{
    /// <summary>Loads the columns, or returns null when the data is not on this machine.</summary>
    RealColumns? Load();
}
