namespace Supprocom.MathBlocks.Tests;

/// <summary>A lock between processes, held as a file that nobody else can open.</summary>
internal static class FileLock
{
    /// <summary>Opens the file for this process alone, waiting while another holds it; disposing the stream releases it.</summary>
    internal static FileStream Acquire(string path)
    {
        while (true)
        {
            try
            {
                return new FileStream(path, FileMode.OpenOrCreate, FileAccess.ReadWrite, FileShare.None);
            }
            catch (IOException exception) when (exception.GetType() == typeof(IOException))
            {
                Thread.Sleep(25);
            }
        }
    }
}
