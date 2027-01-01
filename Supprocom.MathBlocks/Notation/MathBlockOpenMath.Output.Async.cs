using System.Globalization;

namespace Supprocom.MathBlocks;

public static partial class MathBlockOpenMath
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
        // The whole document is written to memory first: nothing reaches the destination when
        // the program cannot be written.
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

    // An array, because TextWriter passes array-backed memory on to its asynchronous overloads.
    private static char[] ExportCharacters(
        MathBlockProgram program,
        MathBlockOpenMathProfileDescriptor profile)
    {
        using var text = new StringWriter(CultureInfo.InvariantCulture);
        WriteCore(program, profile, text);
        var builder = text.GetStringBuilder();
        var characters = new char[builder.Length];
        builder.CopyTo(0, characters, builder.Length);
        return characters;
    }
}
