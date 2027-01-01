using System.Buffers;
using System.Text;
using System.Xml;

namespace Supprocom.MathBlocks;

public static partial class MathBlockOpenMath
{
    private static readonly Encoding StrictUtf8 = new UTF8Encoding(false, true);

    /// <summary>Exports a typed program as canonical UTF-8 bytes in its lowest covering profile.</summary>
    public static byte[] ExportUtf8(MathBlockProgram program)
    {
        ArgumentNullException.ThrowIfNull(program);
        return ExportUtf8Core(program, SelectProfile(program, PublishedProfiles));
    }

    /// <summary>Exports a typed program as canonical UTF-8 bytes in the specified profile.</summary>
    public static byte[] ExportUtf8(
        MathBlockProgram program,
        MathBlockOpenMathProfileDescriptor profile)
    {
        RequireExportProfile(program, profile);
        return ExportUtf8Core(program, profile);
    }

    /// <summary>Gets the exact canonical UTF-8 byte count in the program's lowest covering profile.</summary>
    public static int GetUtf8ByteCount(MathBlockProgram program)
    {
        ArgumentNullException.ThrowIfNull(program);
        return ExportUtf8Core(program, SelectProfile(program, PublishedProfiles)).Length;
    }

    /// <summary>Gets the exact canonical UTF-8 byte count in the specified profile.</summary>
    public static int GetUtf8ByteCount(
        MathBlockProgram program,
        MathBlockOpenMathProfileDescriptor profile)
    {
        RequireExportProfile(program, profile);
        return ExportUtf8Core(program, profile).Length;
    }

    /// <summary>Tries to write canonical UTF-8 into a supplied destination.</summary>
    public static bool TryWriteUtf8(
        MathBlockProgram program,
        Span<byte> destination,
        out int bytesWritten)
    {
        ArgumentNullException.ThrowIfNull(program);
        return TryWriteUtf8Core(
            program,
            SelectProfile(program, PublishedProfiles),
            destination,
            out bytesWritten);
    }

    /// <summary>Tries to write canonical UTF-8 in the specified profile into a supplied destination.</summary>
    public static bool TryWriteUtf8(
        MathBlockProgram program,
        MathBlockOpenMathProfileDescriptor profile,
        Span<byte> destination,
        out int bytesWritten)
    {
        RequireExportProfile(program, profile);
        return TryWriteUtf8Core(program, profile, destination, out bytesWritten);
    }

    /// <summary>Writes canonical UTF-8 through a caller-owned buffer writer.</summary>
    public static void WriteUtf8(
        MathBlockProgram program,
        IBufferWriter<byte> destination)
    {
        ArgumentNullException.ThrowIfNull(program);
        ArgumentNullException.ThrowIfNull(destination);
        WriteUtf8Core(program, SelectProfile(program, PublishedProfiles), destination);
    }

    /// <summary>Writes canonical UTF-8 in the specified profile through a caller-owned buffer writer.</summary>
    public static void WriteUtf8(
        MathBlockProgram program,
        MathBlockOpenMathProfileDescriptor profile,
        IBufferWriter<byte> destination)
    {
        RequireExportProfile(program, profile);
        ArgumentNullException.ThrowIfNull(destination);
        WriteUtf8Core(program, profile, destination);
    }

    /// <summary>Writes canonical UTF-8 to a caller-owned stream.</summary>
    public static void WriteUtf8(MathBlockProgram program, Stream destination)
    {
        ArgumentNullException.ThrowIfNull(program);
        ArgumentNullException.ThrowIfNull(destination);
        if (!destination.CanWrite)
            throw new ArgumentException("The destination stream is not writable.", nameof(destination));
        WriteUtf8Core(program, SelectProfile(program, PublishedProfiles), destination);
    }

    /// <summary>Writes canonical UTF-8 in the specified profile to a caller-owned stream.</summary>
    public static void WriteUtf8(
        MathBlockProgram program,
        MathBlockOpenMathProfileDescriptor profile,
        Stream destination)
    {
        RequireExportProfile(program, profile);
        ArgumentNullException.ThrowIfNull(destination);
        if (!destination.CanWrite)
            throw new ArgumentException("The destination stream is not writable.", nameof(destination));
        WriteUtf8Core(program, profile, destination);
    }

    /// <summary>Writes canonical characters to a caller-owned text writer.</summary>
    public static void Write(MathBlockProgram program, TextWriter destination)
    {
        ArgumentNullException.ThrowIfNull(program);
        ArgumentNullException.ThrowIfNull(destination);
        WriteCore(program, SelectProfile(program, PublishedProfiles), destination);
    }

    /// <summary>Writes canonical characters in the specified profile to a caller-owned text writer.</summary>
    public static void Write(
        MathBlockProgram program,
        MathBlockOpenMathProfileDescriptor profile,
        TextWriter destination)
    {
        RequireExportProfile(program, profile);
        ArgumentNullException.ThrowIfNull(destination);
        WriteCore(program, profile, destination);
    }

    private static void RequireExportProfile(
        MathBlockProgram program,
        MathBlockOpenMathProfileDescriptor profile)
    {
        ArgumentNullException.ThrowIfNull(program);
        ArgumentNullException.ThrowIfNull(profile);
        RequireProfileOperations(program, profile);
    }

    // Every writer makes the whole document in memory first: nothing reaches a destination when the program cannot be written.
    private static byte[] ExportUtf8Core(
        MathBlockProgram program,
        MathBlockOpenMathProfileDescriptor profile)
    {
        using var stream = new MemoryStream();
        try
        {
            using var writer = XmlWriter.Create(stream, CreateWriterSettings(StrictUtf8));
            WriteDocument(writer, program, profile);
        }
        // A memory stream refuses only a document longer than its byte count can be.
        catch (IOException)
        {
            throw new OverflowException();
        }
        return stream.ToArray();
    }

    private static bool TryWriteUtf8Core(
        MathBlockProgram program,
        MathBlockOpenMathProfileDescriptor profile,
        Span<byte> destination,
        out int bytesWritten)
    {
        var document = ExportUtf8Core(program, profile);
        var fits = document.AsSpan().TryCopyTo(destination);
        bytesWritten = fits ? document.Length : 0;
        return fits;
    }

    private static void WriteUtf8Core(
        MathBlockProgram program,
        MathBlockOpenMathProfileDescriptor profile,
        IBufferWriter<byte> destination) =>
        destination.Write(ExportUtf8Core(program, profile));

    private static void WriteUtf8Core(
        MathBlockProgram program,
        MathBlockOpenMathProfileDescriptor profile,
        Stream destination)
    {
        destination.Write(ExportUtf8Core(program, profile));
        destination.Flush();
    }

    private static void WriteCore(
        MathBlockProgram program,
        MathBlockOpenMathProfileDescriptor profile,
        TextWriter destination)
    {
        destination.Write(ExportCharacters(program, profile));
        destination.Flush();
    }

    // An array, because TextWriter passes array-backed memory on to its asynchronous overloads.
    private static char[] ExportCharacters(
        MathBlockProgram program,
        MathBlockOpenMathProfileDescriptor profile) =>
        StrictUtf8.GetChars(ExportUtf8Core(program, profile));
}
