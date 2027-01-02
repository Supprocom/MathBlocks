namespace Supprocom.MathBlocks;

internal static partial class MathBlockOpenMath
{
    /// <summary>Writes canonical UTF-8 asynchronously to a caller-owned stream.</summary>
    public static async Task WriteUtf8Async(
        MathBlockProgram program,
        Stream destination,
        CancellationToken cancellationToken = default)
    {
        ArgumentNullException.ThrowIfNull(program);
        ArgumentNullException.ThrowIfNull(destination);
        if (!destination.CanWrite)
            throw new ArgumentException("The destination stream is not writable.", nameof(destination));

        cancellationToken.ThrowIfCancellationRequested();
        await WriteUtf8CoreAsync(
                program,
                SelectProfile(program, PublishedProfiles),
                destination,
                cancellationToken)
            .ConfigureAwait(false);
    }

    /// <summary>Writes canonical characters asynchronously to a caller-owned text writer.</summary>
    public static async Task WriteAsync(
        MathBlockProgram program,
        TextWriter destination,
        CancellationToken cancellationToken = default)
    {
        ArgumentNullException.ThrowIfNull(program);
        ArgumentNullException.ThrowIfNull(destination);

        cancellationToken.ThrowIfCancellationRequested();
        await WriteCoreAsync(
                program,
                SelectProfile(program, PublishedProfiles),
                destination,
                cancellationToken)
            .ConfigureAwait(false);
    }

    private static async Task WriteUtf8CoreAsync(
        MathBlockProgram program,
        MathBlockOpenMathProfileDescriptor profile,
        Stream destination,
        CancellationToken cancellationToken)
    {
        var document = ExportUtf8Core(program, profile);
        cancellationToken.ThrowIfCancellationRequested();
        await destination.WriteAsync(document.AsMemory(), cancellationToken).ConfigureAwait(false);
        cancellationToken.ThrowIfCancellationRequested();
        await destination.FlushAsync(cancellationToken).ConfigureAwait(false);
    }

    private static async Task WriteCoreAsync(
        MathBlockProgram program,
        MathBlockOpenMathProfileDescriptor profile,
        TextWriter destination,
        CancellationToken cancellationToken)
    {
        var document = ExportCharacters(program, profile);
        cancellationToken.ThrowIfCancellationRequested();
        await destination.WriteAsync(document.AsMemory(), cancellationToken).ConfigureAwait(false);
        cancellationToken.ThrowIfCancellationRequested();
        await destination.FlushAsync(cancellationToken).ConfigureAwait(false);
    }
}
