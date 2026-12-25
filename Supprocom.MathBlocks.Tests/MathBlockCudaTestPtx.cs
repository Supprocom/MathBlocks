using System.Collections.Concurrent;
using Supprocom.MathBlocks.Cuda;

namespace Supprocom.MathBlocks.Tests;

/// <summary>
/// Compiles a consumer source after the device module once per distinct compile input and hands the same PTX to every harness; each harness still
/// loads and unloads its own module. When the environment variable <c>MATHBLOCKS_TEST_PTX_CACHE</c> names a directory, the PTX is also shared between
/// test processes through it. The file has no test-framework dependency.
/// </summary>
internal static class MathBlockCudaTestPtx
{
    private const string DirectoryVariable = "MATHBLOCKS_TEST_PTX_CACHE";

    private static readonly ConcurrentDictionary<string, SourceEntry> Compiled = new(StringComparer.Ordinal);
    private static readonly Lazy<string[]> CompileOptions = new(MathBlockCudaTestModuleCache.DeviceCompileOptions);

    /// <summary>Gets the PTX of <see cref="MathBlockCudaDeviceModule.CompilePtx(string, string)"/> for the source. Needs a device.</summary>
    internal static byte[] Compile(string consumerSource, string sourceName)
    {
        var key = MathBlockCudaTestModuleCache.Key(MathBlockCudaDeviceModule.ComposeSource(consumerSource), sourceName, CompileOptions.Value);
        var entry = Compiled.GetOrAdd(
            key,
            static (name, source) => new SourceEntry(name, source.consumerSource, source.sourceName),
            (consumerSource, sourceName));
        try
        {
            return entry.Value;
        }
        catch
        {
            // A failed compile is not kept: the next caller compiles again.
            _ = Compiled.TryRemove(new KeyValuePair<string, SourceEntry>(key, entry));
            throw;
        }
    }

    private sealed class SourceEntry
    {
        private readonly string key;
        private readonly string consumerSource;
        private readonly string sourceName;
        private readonly Lazy<byte[]> compiled;

        public SourceEntry(string key, string consumerSource, string sourceName)
        {
            this.key = key;
            this.consumerSource = consumerSource;
            this.sourceName = sourceName;
            compiled = new Lazy<byte[]>(Load);
        }

        public byte[] Value => compiled.Value;

        private byte[] Load() => ReadOrCompile(key, consumerSource, sourceName);
    }

    private static byte[] ReadOrCompile(string key, string consumerSource, string sourceName)
    {
        var directory = Environment.GetEnvironmentVariable(DirectoryVariable);
        if (string.IsNullOrEmpty(directory))
            return MathBlockCudaDeviceModule.CompilePtx(consumerSource, sourceName);
        _ = Directory.CreateDirectory(directory);
        var path = Path.Combine(directory, key + ".ptx");
        using var held = Acquire(Path.Combine(directory, key + ".lock"));
        if (File.Exists(path))
            return File.ReadAllBytes(path);
        var ptx = MathBlockCudaDeviceModule.CompilePtx(consumerSource, sourceName);
        var temporary = Path.Combine(directory, key + "." + Guid.NewGuid().ToString("N") + ".tmp");
        File.WriteAllBytes(temporary, ptx);
        File.Move(temporary, path, overwrite: true);
        return ptx;
    }

    // Held while one process looks for the file and compiles it; the other waits here. The lock file stays.
    private static FileStream Acquire(string path)
    {
        while (true)
        {
            try
            {
                return new FileStream(path, FileMode.OpenOrCreate, FileAccess.ReadWrite, FileShare.None);
            }
            catch (IOException exception) when (exception.GetType() == typeof(IOException))
            {
                Thread.Sleep(100);
            }
        }
    }
}
